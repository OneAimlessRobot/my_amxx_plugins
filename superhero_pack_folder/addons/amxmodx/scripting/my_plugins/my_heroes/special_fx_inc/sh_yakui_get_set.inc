#if defined sh_yakui_get_set
  #endinput
#endif
#define sh_yakui_get_set


#define get_id_fx_num(%1)  fx_id:sh_get_id_custom_weapon_ammo_ammount((%1),SH_YAKUI_PILLGATLING_FX_NUM)
#define set_id_fx_num(%1,%2)  sh_set_id_custom_weapon_ammo_ammount((%1),SH_YAKUI_PILLGATLING_FX_NUM,(%2))


native yakui_get_hero_id()


native sh_get_pill_color(fx_id:fx_num,attacker,color[3])


native make_effect(vic,attacker,Float:the_time,gHeroId,fx_id:fx_num=fx_id:-1,bool:override=false)

/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang2070\\ f0\\ fs16 \n\\ par }
*/
