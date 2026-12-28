#ifndef _HOOK_H_
#define _HOOK_H_

#include "defs.h"
#include "hooker.h"

#define DEFAULT(b,c)														\
{																			\
	FALSE, {NULL,NULL,NULL}, {b,c,"",0}, 0, (void *)NULL, (void *)NULL, {}, {}	\
}																			\

enum HookFunc
{
	_StartBitWriting,
	_WriteBits,
	_WriteBitVec3Coord,
	_EndBitWriting,
	_LookupSoundIndex,
	_GetSpace,
	_SVS,
	_End
};

extern CFunc g_hookFunc[];

typedef void (*EngineStartBitWriting)(sizebuf_t *);
typedef void (*EngineWriteBits)(uint32,int);
typedef void (*EngineWriteBitVec3Coord)(const float *pOrigin);
typedef void (*EngineEndBitWriting)(sizebuf_t *);
typedef void *(*EngineGetSpace)(sizebuf_t *buf,unsigned int length);
typedef int (*EngineLookupSoundIndex)(const char *sample);

inline void MESSAGE_BEGIN_BITS(sizebuf_t *buf)
{
	return reinterpret_cast<EngineStartBitWriting>(g_hookFunc[_StartBitWriting].address)(buf);
}
inline void WRITE_BITS(uint32 data,int len)
{
	return reinterpret_cast<EngineWriteBits>(g_hookFunc[_WriteBits].address)(data,len);
}
inline void WRITE_VECTOR_BITS(const float *pOrigin)
{
	return reinterpret_cast<EngineWriteBitVec3Coord>(g_hookFunc[_WriteBitVec3Coord].address)(pOrigin);
}
inline void MESSAGE_END_BITS(sizebuf_t *buf)
{
	return reinterpret_cast<EngineEndBitWriting>(g_hookFunc[_EndBitWriting].address)(buf);
}
inline void *GET_SPACE(sizebuf_t *buf,unsigned int len)
{
	return reinterpret_cast<EngineGetSpace>(g_hookFunc[_GetSpace].address)(buf,len);
}
inline void WRITE_BYTE_BITS(sizebuf_t *buf,uint32 len)
{
	byte *ibuf;
	ibuf = (byte *)GET_SPACE(buf,1);
	*ibuf = (byte)len;
}
inline int SOUND_INDEX(const char *sample)
{
	return reinterpret_cast<EngineLookupSoundIndex>(g_hookFunc[_LookupSoundIndex].address)(sample);
}
#endif //_HOOK_H_
