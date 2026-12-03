#if defined sh_track_fx
  #endinput
#endif
#define sh_track_fx

#define RADIOACTIVE_DAMAGE_HEALTH_PCT 0.1

native track_user(id,attacker,do_damage=0,Float:damage_health_pct=0.1,Float:period,Float:the_time,sh_custom_color:track_color=LTBLUE, bool:detectors_only=false, Float:damage_vul_coeff_default = 1.5);