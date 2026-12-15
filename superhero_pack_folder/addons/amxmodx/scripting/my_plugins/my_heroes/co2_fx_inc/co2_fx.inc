#if defined sh_co2_fx
  #endinput
#endif
#define sh_co2_fx

#define CO2_TIME 30.0


forward sh_on_co2_start_fwd(id, attacker, Float:the_time)
forward sh_on_co2_end_fwd(id, attacker)


native sh_co2_user(id, attacker, Float:the_time = CO2_TIME, Float:fire_damage_res = 1.0)
native sh_unco2_user(id)



/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang2070\\ f0\\ fs16 \n\\ par }
*/
