#if defined randomx_fast_random_generator
  #endinput
#endif
#define randomx_fast_random_generator
/* Number Generator
*
* (c) Copyright 2005 Rukia
*
* This file is provided as is (no warranties).
*/
#define CELL_MAX 2147483647
#define FLOAT_MAX 2147483647.0

native bool:generate_bool();
native generate_int(lower = 0,upper = CELL_MAX,iten = 1)
native Float:generate_float(Float:lower = 0.0,Float:upper = FLOAT_MAX ,iten = 1)
native generate_float_vector(Float:vec[],Float:lower = 0.0,Float:upper = FLOAT_MAX,iten = 1, idx_start = 0, idx_end = 2, total_len = 3);

native generate_int_vector(vec[], lower = 0,upper = 100, iten = 1, idx_start = 0, idx_end = 2, total_len = 3);

native generate_string(output[],len)
native generate_alpha_string(output[],len)
native generate_salt(salt_value[], len = 34)
native generate_array(output[],len)


/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang2070\\ f0\\ fs16 \n\\ par }
*/
