#ifndef _DEFS_H_
#define _DEFS_H_

#include "amxxmodule.h"

#define SND_VOLUME							(1<<0)
#define SND_ATTENUATION						(1<<1)
#define SND_LARGE_INDEX						(1<<2)
#define SND_PITCH							(1<<3)
#define SND_SENTENCE						(1<<4)

#define EOS									'\0'
#define SVC_SOUND							6

typedef struct sizebuf_s
{
	char *name;
	int overflow; 
	byte *data;
	unsigned int maxsize;
	unsigned int cursize;
} sizebuf_t;
typedef struct client_s
{
	#ifdef __linux__
		char padding_0[0x74];		//+ |116
		sizebuf_t message;			//+ |20
		char padding_1[0x4E6C];		//+ |20076
		//Require:	20212
	#else
		char padding_0[0x7C];		//+ |124
		sizebuf_t message;			//+ |20
		char padding_1[0x4F88];		//+ |20360
		//Require:	20504
	#endif
} client_t;

typedef struct svs_s
{
	bool dll_initialized;
	client_t *clients;
	int maxclients;
	int maxclientslimit;

	//[..]
} svs_t;

#endif //_DEFS_H_
