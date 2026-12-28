#ifndef _UTILS_H_
#define _UTILS_H_

namespace Util
{
	char *ParseArg(char **line,int& state,char delimiter);
	BOOL ParseSig(signature *s);
	BOOL findFunc();
	BOOL findPointSVS();
	BOOL sendSound(int indexHost,int indexReceiver,int channel,const char *sample,int soundIndex,float volume,float attn,int flags,int pitch,const float *pOrigin);
}

#endif //_UTILS_H_