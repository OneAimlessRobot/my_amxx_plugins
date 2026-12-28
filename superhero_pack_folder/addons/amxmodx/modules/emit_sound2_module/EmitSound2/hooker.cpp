#include "amxxmodule.h"
#include "hooker.h"

void *CMemory::findFunc(CFunc *ifunc)
{
	#ifdef __linux__
	if(ifunc == NULL || &ifunc->lib == NULL || *ifunc->sig.name == NULL)
	{
		return ifunc->address = NULL;
	}
	return ifunc->address = DLSYM((DLHANDLE)ifunc->lib.handler,ifunc->sig.name);
	#else
	if(ifunc == NULL || &ifunc->lib == NULL || *ifunc->sig.str == NULL)
	{
		return ifunc->address = NULL;
	}

	size_t i;
	unsigned char *tempbuf = (unsigned char *)ifunc->lib.base;
	unsigned char *endbuf = (unsigned char *)ifunc->lib.base + ifunc->lib.size - ifunc->sig.len;

	if(*ifunc->sig.mask && ifunc->sig.len)
	{
		while(tempbuf < endbuf)
		{
			for(i = 0; i < ifunc->sig.len; i++)
			{
				if((ifunc->sig.mask[i] != '?') && ((unsigned char)(ifunc->sig.str[i]) != tempbuf[i]))
				{
					break;
				}
			}
			if(i == ifunc->sig.len)
			{
				return ifunc->address = (void *)tempbuf;
			}
			tempbuf++;
		}
	}
	else
	{
		ifunc->sig.len = strlen(ifunc->sig.str);
		while(tempbuf < endbuf)
		{
			for(i = 0; i < ifunc->sig.len; i++)
			{
				if(tempbuf[i] != ifunc->sig.str[i])
				{
					break;
				}
			}
			if(i == ifunc->sig.len)
			{
				return ifunc->address = (void *)tempbuf;
			}
			tempbuf++;
		}
	}
	return ifunc->address = NULL;
	#endif
}
size_t CMemory::findString(size_t start,size_t end,const char *str)
{
	size_t len = strlen(str);

	unsigned char *tempbuf = (unsigned char *)(start);
	unsigned char *endbuf = (unsigned char *)(end - len);

	size_t i;
	while(tempbuf < endbuf)
	{
		for(i = 0; i < len; i++)
		{
			if(tempbuf[i] != str[i])
			{
				break;
			}
		}
		if(i == len)
		{
			return (size_t)(void *)tempbuf;
		}
		tempbuf++;
	}
	return NULL;
}
size_t CMemory::findAdress(size_t start,size_t end,unsigned char *pattern,char *mask)
{
	size_t len = strlen(mask);

	unsigned char *tempbuf = (unsigned char *)(start);
	unsigned char *endbuf = (unsigned char *)(end - len);

	size_t i = 0;
	while(tempbuf < endbuf)
	{
		for(i = 0; i < len; i++)
		{
			if((mask[i] != '?') && ((unsigned char)(pattern[i]) != tempbuf[i]))
			{
				break;
			}
		}
		if(i == len)
		{
			return (size_t)(void *)tempbuf;
		}
		tempbuf++;
	}
	return NULL;
}
#ifdef __linux__
long getBaseLen(void *baseAddress)
{
	pid_t pid = getpid();
	char file[255];
	char buffer[2048];
	snprintf(file,sizeof(file) - 1,"/proc/%d/maps",pid);
	FILE *fp = fopen(file,"rt");
	if(fp)
	{
		long length = 0;
		void *start = NULL;
		void *end = NULL;

		while(!feof(fp))
		{
			if(fgets(buffer,sizeof(buffer) - 1,fp) == NULL)
			{
				return 0;
			}
			sscanf(buffer,"%lx-%lx",reinterpret_cast<long unsigned int *>(&start),reinterpret_cast<long unsigned int *>(&end));
			if(start == baseAddress)
			{
				length = (long)end  - (long)start;

				int value;
				while(!feof(fp))
				{
					if(fgets(buffer,sizeof(buffer) - 1,fp) == NULL)
					{
						return 0;
					}
					sscanf(buffer,"%lx-%lx %*s %*s %*s %d",reinterpret_cast<long unsigned int *> (&start),reinterpret_cast<long unsigned int *>(&end),&value);
					if(!value)
					{		
						break;
					}
					else
					{
						length += (long)end  - (long)start;
					}
				}
				break;
			}
		}
		fclose(fp);
		return length;
	}
	return 0;
}
#endif
BOOL CMemory::findLibraryByAddress(void *addr,module *lib)
{
	if(!lib)
	{
		return FALSE;
	}
	#ifdef __linux__
		Dl_info info;
		if(!dladdr(addr,&info) || info.dli_fbase == NULL || info.dli_fname == NULL)
		{
			return FALSE;
		}
		lib->base = info.dli_fbase;
		lib->size = (size_t)getBaseLen(lib->base);
		lib->handler = dlopen(info.dli_fname,RTLD_NOW);
	#else
		HMODULE pHModule;
		if(GetModuleHandleEx(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS,(LPCSTR)addr,&pHModule))
		{
			HANDLE process = GetCurrentProcess();
			_MODULEINFO moduleInfo;

			if(GetModuleInformation(process,pHModule,&moduleInfo,sizeof(moduleInfo)))
			{
				CloseHandle(process);

				lib->base = moduleInfo.lpBaseOfDll;
				lib->size = (size_t)moduleInfo.SizeOfImage;
				lib->handler = pHModule;
				return TRUE;
			}
		}
	#endif
	return TRUE;
}
BOOL CMemory::doPatch(CFunc *ifunc)
{
	if(ifunc->done == FALSE)
	{
		if(MemoryPatched(ifunc->address))
		{
			memcpy(ifunc->address,ifunc->patchBytes,5);
			return ifunc->done = TRUE;
		}
	}
	return FALSE;
}
BOOL CMemory::undoPatch(CFunc *ifunc)
{
	if(ifunc->done == TRUE)
	{
		if(MemoryPatched(ifunc->address))
		{
			memcpy(ifunc->address,ifunc->originalBytes,5);
			ifunc->done = FALSE;
			return TRUE;
		}
	}
	return FALSE;
}
BOOL CMemory::AddHook(CFunc *ifunc,void *pFunction)
{
	if(ifunc == NULL || ifunc->address == NULL || pFunction == NULL)
	{
		return 0;
	}
	memcpy(ifunc->originalBytes,ifunc->address,5);

	ifunc->handler = pFunction;
	ifunc->patchBytes[0] = 0xE9;

	*((unsigned long *)(&ifunc->patchBytes[1])) = (unsigned long)ifunc->handler - (unsigned long)ifunc->address - 5;

	if(doPatch(ifunc))
	{
		return ifunc->done = TRUE;
	}
	return ifunc->done = FALSE;
}
BOOL CMemory::MemoryPatched(void *address)
{
	#ifdef __linux__
		void *alignedAddress = Align(address);
		return !mprotect(alignedAddress,sysconf(_SC_PAGESIZE),(PROT_READ|PROT_WRITE|PROT_EXEC));
	#else
		static DWORD oldProtection;
		return VirtualProtect(address,5,PAGE_EXECUTE_READWRITE,&oldProtection);
	#endif
}
