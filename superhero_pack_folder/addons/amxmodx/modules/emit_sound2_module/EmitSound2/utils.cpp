#include "amxxmodule.h"
#include "hooks.h"

extern CMemory *g_pMemory;
extern svs_t *svs;

namespace Util
{
	char *ParseArg(char **line,int& state,char delimiter)
	{
		static char arg[3072];
		char *dest = arg;
		state = 0;

		while(**line)
		{
			if(isspace(**line))
			{
				if(state == 1)
				{
					break;
				}
				else if(!state)
				{
					(*line)++;
					continue;
				}
			}
			else if(state != 2)
			{
				state = 1;
			}
			if(**line == delimiter)
			{
				(*line)++;
				if(state == 2)
				{
					break;
				}
				state = 2;
				continue;
			}
			*dest++ = *(*line)++;
		}
		*dest = EOS;
		return arg;
	}
	BOOL ParseSig(signature *s)
	{
		char *arg;
		char tempbuf[256][3];
		char *str = new char[256];
		char *mask = new char[256];

		int len = 0,state = 0;
		while((arg = ParseArg(&s->str,state,'"')) && state)
		{
			strcpy(tempbuf[len],arg);
			len++;
		}
		for(int i = 0; i < len; i++)
		{
			mask[i] = (*tempbuf[i] == '?') ? '?' : 'x';
			str[i] = strtoul(tempbuf[i],NULL,16);
		}
		mask[len] = 0;
		str[len] = 0;

		s->str = str;
		s->mask = mask;
		s->len = len;
	
		return TRUE;
	}
	BOOL findFunc()
	{
		int findNum = 0;
		BOOL status = FALSE;
		for(int i = 0; i < _GetSpace + 1; i++)
		{
			CFunc *hook;
			hook = &g_hookFunc[i];
			ParseSig(&hook->sig);

			if(hook->sig.len == 0)
			{
				continue;
			}
			if((status = g_pMemory->findFunc(hook) ? TRUE : FALSE) == TRUE)
			{
				findNum++;
			}
		}
		return findNum >= _GetSpace ? TRUE : FALSE;
	}
	BOOL findPointSVS()
	{
		CFunc *hook = &g_hookFunc[_SVS];
	#ifdef __linux__
		hook->address = 0;
		g_pMemory->findFunc(hook);

		if(g_pMemory->findFunc(hook))
		{
			svs = (svs_s *)hook->address;
		}
		if(svs == NULL)
		{
			return FALSE;
		}
	#else
		char str[] = "#      name userid uniqueid frag time p";
		unsigned char pattern[] = "\x68\x00\x00\x00\x00\x53\x56";
		char mask[] = "xxxxxxx";

		size_t ptr;
		size_t tempbuf;
		size_t start = (size_t)hook->lib.base;
		size_t end = start + hook->lib.size;

		tempbuf = g_pMemory->findString(start,end,str);

		int found = 0;
		while(tempbuf)
		{
			*(size_t *)(pattern + 1) = tempbuf;
			if((ptr = g_pMemory->findAdress(start,end,pattern,mask)) != NULL)
			{
				found++;
			}
			tempbuf = g_pMemory->findString(tempbuf + 1,end,str);
		}
		if(found == 0)
		{
			return FALSE;
		}
		ptr += 13;
		svs = (svs_s *)(*(size_t **)ptr - 2);
	#endif
		return TRUE;
	};
	BOOL sendSound(int indexHost,int indexReceiver,int channel,const char *sample,int soundIndex,float volume,float attn,int flags,int pitch,const float *pOrigin)
	{
		if(!MF_IsPlayerIngame(indexReceiver))
		{
			return FALSE;
		}

		client_t *cl = &svs->clients[indexReceiver - 1];
		if(cl == NULL || &cl->message == NULL)
		{
			return FALSE;
		}

		WRITE_BYTE_BITS(&cl->message,SVC_SOUND);
		MESSAGE_BEGIN_BITS(&cl->message);
		WRITE_BITS(flags,9);
		if(flags & SND_VOLUME)
		{
			WRITE_BITS((uint32)(volume * 255),8);
		}
		if(flags & SND_ATTENUATION)
		{
			WRITE_BITS((uint32)(attn * 64),8);
		}
		WRITE_BITS(channel,3);
		WRITE_BITS(indexHost,11);
		WRITE_BITS(soundIndex,soundIndex <= 255 ? 8 : 16);
		WRITE_VECTOR_BITS(pOrigin);
		if(flags & SND_PITCH)
		{
			WRITE_BITS(pitch,8);
		}
		MESSAGE_END_BITS(&cl->message);
		return TRUE;
	}
}
