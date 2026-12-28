#ifndef _HOOKS_H_
#define _HOOKS_H_

struct module
{
	void *base;
	void *handler;
	size_t size;
};

struct signature
{
	char *name;
	char *str;
	char *mask;
	size_t len;
};

struct CFunc
{
	BOOL done;
	module lib;
	signature sig;
	int offset;
	void *address;
	void *handler;
	unsigned char patchBytes[5];
	unsigned char originalBytes[5];
};

#ifdef __linux__
	#include <dlfcn.h>
	#include <sys/types.h>
	#include <sys/stat.h>
	#include <sys/mman.h>
	#include <unistd.h>

	#define	PAGE_SIZE 4096
	#define Align(e)		(void *)((long)e & ~(PAGE_SIZE - 1))
#else
	#include <psapi.h>
#endif

class CMemory
{
	public:
		CMemory(){};
		BOOL doPatch(CFunc *func);
		BOOL undoPatch(CFunc *func);
		BOOL AddHook(CFunc *func,void *pFunction);
		BOOL findLibraryByAddress(void *addr,module *lib);

		void *findFunc(CFunc *func);
		size_t findString(size_t start,size_t end,const char *str);
		size_t findAdress(size_t start,size_t end,unsigned char *pattern,char *mask);
	private:
		BOOL MemoryPatched(void *function);
};

#endif //_HOOKS_H_