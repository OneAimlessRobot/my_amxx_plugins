/*
(c) Copyright 2005, Rukia
  */

#include "./metamod_stuff_and_other_includes/generator.h"
#include "./metamod_stuff_and_other_includes/amxxmodule.h"

Generator generator;

static cell AMX_NATIVE_CALL generate_number(AMX *amx,cell *params)
{
	return generator.RandomInt(params[1],params[2],params[3]);
}

static cell AMX_NATIVE_CALL generate_float(AMX *amx,cell *params)
{
	return amx_ftoc(generator.RandomFloat(amx_ctof(params[1]),amx_ctof(params[2]), params[3]) );
}

static cell AMX_NATIVE_CALL generate_bool(AMX *amx,cell *params)
{
	return generator.RandomBool(params[1]);
}

static cell AMX_NATIVE_CALL generate_string(AMX *amx,cell *params)
{
	char* str = generator.RandomString(params[2]);
	return MF_SetAmxString( amx , params[1] , str , params[2] );
}

static cell AMX_NATIVE_CALL generate_alpha(AMX *amx,cell *params)
{
	char* str = generator.RandomAlpha(params[2]);
	return MF_SetAmxString( amx , params[1] , str , params[2] );
}

static cell AMX_NATIVE_CALL generate_salt(AMX *amx,cell *params)
{
	char* str = generator.RandomSalt(params[2]);
	return MF_SetAmxString( amx , params[1] , str , params[2] );
}

					
static cell AMX_NATIVE_CALL generate_array(AMX *amx,cell *params)
{
	int* array = MF_GetAmxAddr( amx, params[1] );
	int len = MF_GetAmxStringLen( array );
	if(params[2] > len) 
	{
		MF_LogError(amx,AMX_ERR_NATIVE,"Incorrect Length Specified");
		return -1;
	}
	array = generator.RandomArray(params[2]);
	return 1;
}
//(Float:vec[],Float:lower = 0.0,Float:upper = FLOAT_MAX,iten = 1, idx_start = 0, idx_end = 2, total_len = 3);
static cell AMX_NATIVE_CALL generate_float_vector(AMX *amx,cell *params)
{
	cell* array = MF_GetAmxAddr( amx, params[1] );
	int len = MF_GetAmxStringLen( array );
	int idx_start = params[5],
		idx_end = params[6],
		total_len = params[7];
	
	idx_start = clamp(idx_start,0,total_len-1);
	
	idx_end = clamp(idx_end,0,total_len-1);
	
	
	 
	
	for(int i=idx_start;i<=idx_end;i++){
		array[i] = amx_ftoc(generator.RandomFloat(amx_ctof(params[2]),amx_ctof(params[3]), params[4]) );
	}
	return 1;
}
//( vec[],lower = 1, upper = 100,iten = 1, idx_start = 0, idx_end = 2, total_len = 3);
static cell AMX_NATIVE_CALL generate_int_vector(AMX *amx,cell *params)
{
	cell* array = MF_GetAmxAddr( amx, params[1] );
	int len = MF_GetAmxStringLen( array );
	int idx_start = params[5],
		idx_end = params[6],
		total_len = params[7];
	
	idx_start = clamp(idx_start,0,total_len-1);
	
	idx_end = clamp(idx_end,0,total_len-1);
	
	
	 
	
	for(int i=idx_start;i<=idx_end;i++){
		array[i] = generator.RandomInt(params[2], params[3], params[4]);
	}
	return 1;
}

AMX_NATIVE_INFO number_exports[] = 
{
	{ "generate_int", generate_number },
	{ "generate_float", generate_float },
	{ "generate_bool", generate_bool },
	{ "generate_str", generate_string },
	{ "generate_alpha_str", generate_alpha },
	{ "generate_salt", generate_salt },
	{ "generate_array", generate_array },
	{ "generate_float_vector", generate_float_vector },
	{ "generate_int_vector", generate_int_vector },
	{ NULL, NULL }
};

void OnAmxxAttach()
{
	MF_AddNatives(number_exports);
}
