#if defined sh_tranq_fx
  #endinput
#endif
#define sh_tranq_fx



#define SLEEP_TIME 15.0


forward sh_on_sleep_start_fwd(id, attacker, Float:the_time, Float:heal_hp_pct, bool:fever_dream, heroID)
forward sh_on_sleep_end_fwd(id, attacker, Float:the_time, Float:heal_hp_pct, bool:fever_dream, heroID)

native sh_sleep_user(id,attacker, Float:the_time = SLEEP_TIME, Float:heal_hp_pct = 0.15, bool:fever_dream = false, heroID)
native sh_unsleep_user(id)



/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang2070\\ f0\\ fs16 \n\\ par }
*/
