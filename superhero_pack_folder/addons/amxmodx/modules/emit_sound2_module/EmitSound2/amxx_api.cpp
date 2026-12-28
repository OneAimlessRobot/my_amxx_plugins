#include "hooks.h"
#include "utils.h"

svs_t *svs;
CMemory *g_pMemory;
module g_dllEngine;

CFunc g_hookFunc[] =
{
	DEFAULT("MSG_StartBitWriting","_Z19MSG_StartBitWritingP9sizebuf_s"),			//_StartBitWriting
	DEFAULT("MSG_WriteBits","_Z17MSG_WriteBits_apiji"),									//_WriteBits
	DEFAULT("MSG_WriteBitVec3Coord","_Z21MSG_WriteBitVec3CoordPKf"),					//_WriteBitVec3Coord
	DEFAULT("MSG_EndBitWriting","_Z17MSG_EndBitWritingP9sizebuf_s"),								//_EndBitWriting
	DEFAULT("SV_LookupSoundIndex","_Z19SV_LookupSoundIndexPKc"),	//_LookupSoundIndex
	DEFAULT("SZ_GetSpace","_Z11SZ_GetSpaceP9sizebuf_si"),					//_GetSpace
	DEFAULT("svs","g_psvs")																			//_SVS
};

static cell AMX_NATIVE_CALL emit_sound_two(AMX *amx,cell *params)
{
	int len;
	cell *cRet;
	int iparam1;		//index Host
	int iparam2;		//index Receiver
	int iparam3;		//channel
	char *temp;			//sample
	float fparam5;		//volume
	float fparam6;		//attn
	int iparam7;		//flags
	int iparam8;		//pitch
	vec3_t fparam9;		//pOrigin
	int soundIndex;		//soundIndex

	iparam1 = params[1];
	iparam2 = params[2];

	//if(!MF_IsPlayerValid(iparam1) && iparam1 != 0)
	//{
	//	MF_LogError(amx,AMX_ERR_NATIVE,"Invalid index \"%d\" player for parametr #1.",iparam1);
	//	return 0;
	//}
	//if(!MF_IsPlayerIngame(iparam1) && iparam1 != 0)
	//{
	//	MF_LogError(amx,AMX_ERR_NATIVE,"Not-ingame index \"%d\" player for parametr #1.",iparam1);
	//	return 0;
	//}

	if(!MF_IsPlayerValid(iparam2))
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Invalid index \"%d\" player for parametr #2.",iparam2);
		return 0;
	}
	if(!MF_IsPlayerIngame(iparam2))
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Not-ingame index \"%d\" player for parametr #2.",iparam2);
		return 0;
	}
	iparam3 = params[3];
	temp = MF_GetAmxString(amx,params[4],0,&len);
	fparam5 = amx_ctof(params[5]);
	fparam6 = amx_ctof(params[6]);
	iparam7 = params[7];
	iparam8 = params[8];
	cRet = MF_GetAmxAddr(amx,params[9]);
	fparam9[0] = amx_ctof(cRet[0]);
	fparam9[1] = amx_ctof(cRet[1]);
	fparam9[2] = amx_ctof(cRet[2]);

	if(fparam5 > 255.0)
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Emit_Sound: volume = %i",fparam5);
		return 0;
	}
	if(fparam6 < 0.0 || fparam6 > 4.0)
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Emit_Sound: attenuation = %i",fparam6);
		return 0;
	}
	if(iparam3 > 7)
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Emit_Sound: channel = %i",iparam3);
		return 0;
	}
	if(iparam8 > 255)
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Emit_Sound: pitch = %i",iparam8);
		return 0;
	}
	if(temp == NULL || *temp == NULL)
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Emit_Sound: passed NULL sample");
		return 0;
	}
	if(*temp == '!')
	{
		iparam7 |= SND_SENTENCE;
		soundIndex = atoi(temp + 1);
		if(soundIndex >= 1536)
		{
			MF_LogError(amx,AMX_ERR_NATIVE,"Emit_Sound: invalid sentence number %s",temp);
			return 0;
		}
	}
	else if(*temp == '#')
	{
		iparam7 = SND_SENTENCE;
		soundIndex = atoi(temp + 1) + 1536;
	}
	else
	{
		soundIndex = SOUND_INDEX(temp);
	}
	if(fparam5 != 255)
	{
		iparam7 |= SND_VOLUME;
	}
	if(fparam6 != 1.0)
	{
		iparam7 |= SND_ATTENUATION;
	}
	if(iparam8 != 100)
	{
		iparam7 |= SND_PITCH;
	}
	if(soundIndex > 255)
	{
		iparam7 |= SND_LARGE_INDEX;
	}
	Util::sendSound(iparam1,iparam2,iparam3,temp,soundIndex,fparam5,fparam6,iparam7,iparam8,fparam9);
	return 1;
}
static cell AMX_NATIVE_CALL test_emit_sound_two_lib(AMX *amx,cell *params){
	
	(void)amx;
	(void)params;
	
	printf("We have arrived to EmitSound library!\n");
	return 1;
	
}

AMX_NATIVE_INFO sound_Exports[] =
{
	{"emit_sound_two",		emit_sound_two},
	{"test_emit_sound_two_lib",		test_emit_sound_two_lib},
	{NULL,				NULL}
};

void OnAmxxAttach()
{
	g_pMemory = new CMemory;
	g_pMemory->findLibraryByAddress((void *)gpGlobals,&g_dllEngine);

	for(int i = 0; i < _End; i++)
	{
		CFunc *hook = &g_hookFunc[i];
		hook->lib = g_dllEngine;
	}
	if(Util::findFunc() == FALSE)
	{
		RETURN_META(MRES_IGNORED);
	}
	if(Util::findPointSVS() == FALSE)
	{
		RETURN_META(MRES_IGNORED);
	}
	test_emit_sound_two_lib(NULL,NULL);
	MF_AddNatives(sound_Exports);
	printf("We have arrived to EmitSound library!\n");
}
