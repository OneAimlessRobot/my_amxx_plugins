#if defined sh_wet_fx
  #endinput
#endif
#define sh_wet_fx

#define WET_TIME 4.0




forward sh_on_wet_start_fwd(id, attacker, Float:the_time)
forward sh_on_wet_end_fwd(id)

native sh_wet_user(id,attacker, Float:the_time = WET_TIME)
native sh_unwet_user(id)



/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang2070\\ f0\\ fs16 \n\\ par }
*/
