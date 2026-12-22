#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_PDATA_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#include "../my_include/superheromod.inc"
#include "tranq_gun_inc/sh_molotov_fx.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "chaff_fx_inc/chaff_fx.inc"
#include "track_fx_inc/track_fx.inc"
#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"


#define PLUGIN "Superhero track radiactive fx"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"

new RADIOACTIVE_TASK_ID

new generic_dmg_id_radiation_poison = -1


enum{
	
	TRACK_TASK_ATTACKER=0,
	TRACK_TASK_PLAYER_COUNT,
	TRACK_TASK_DO_DAMAGE,
	TRACK_TASK_DAMAGE_HEALTH_PCT,
	TRACK_TASK_TRACK_COLOR,
	TRACK_TASK_PERIOD,
	TRACK_TASK_CURR_IT,
	TRACK_DETECTORS_ONLY,
	NUM_INIT_TRACK_PARAMS


	
}

new dmg_source_name_short_tracked_vuln[SAFE_BUFFER_SIZE+1]="tracked_vuln"
new dmg_source_name_log_tracked_vuln[SAFE_BUFFER_SIZE+1]="tracked_vuln"
new custom_dmg_id_tracked_vuln

new Float:player_damage_vulns_mults[SH_MAXSLOTS+1]

public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	RADIOACTIVE_TASK_ID=allocate_typed_task_id(player_task)

	RegisterHam(Ham_TakeDamage, "player", "tracked_damage",1,true)


	custom_dmg_id_tracked_vuln=sh_log_custom_damage_source(-1,
				dmg_source_name_short_tracked_vuln,
				dmg_source_name_log_tracked_vuln,
				0)
}

public plugin_cfg(){

	generic_dmg_id_radiation_poison = get_weapon_id_for_generic_dmg_source(SH_NEW_DMG_RADIATION_POISON)
}
public plugin_natives(){

	register_native("track_user","_track_user");
}

public tracked_damage(id, idinflictor, attacker, Float:damage, damagebits)
{
	if(damage <= 0.0){

		return HAM_IGNORED
	}

	if(attacker == id) return HAM_IGNORED 
	
	if ( !sh_is_active() || !is_user_alive(id) || !is_user_connected(attacker)) return HAM_IGNORED


	new return_result= HAM_IGNORED

	new my_hitpoint_enum:the_hitpoint = my_hitpoint_enum:get_pdata_int(id, m_iLastHitGroup, XO_PLAYER)

	pev(id, pev_dmg_take, damage)


	if ( !is_user_connected(attacker)) return return_result
	
	static fx_num_vic,
			Float:extraDamage
	fx_num_vic = sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM);

	switch(fx_num_vic){

		case RADIOACTIVE:{ 
			extraDamage = (damage * player_damage_vulns_mults[id]) - damage
			if (floatround(extraDamage)>0){
				sh_extra_damage(id, attacker, floatround(extraDamage),
											the_hitpoint,
											_,_,_,_,_,
											SH_NEW_DMG_RADIATION_POISON,
											custom_dmg_id_tracked_vuln)
			}
		}
	
	}
	return return_result
	
}

public dmg_fwd_ret_id:sh_extra_damage_fwd_pre(&victim,
							&attacker,
							&damage,
							&my_hitpoint_enum:bodypart,
							&sh_damage_mode:dmgMode,
							&sh_extra_damage_flags:sh_extra_dmg_flags,
							const Float:dmgOrigin[3],
							&Float:punch_angle_multiplier,
							&dmg_type,
							const sh_thrash_brat_dmg_type:new_dmg_type,const custom_weapon_id,
							&bool:values_should_change){
	if(damage <= 0){
            
		return DMG_FWD_PASS
	}
	
	if (!sh_is_active() || !is_user_alive(victim) || !is_user_connected(attacker) || !(CUSTOM_DMG_TYPE_IS_SPECIAL(new_dmg_type))) return DMG_FWD_PASS

	static fx_id:fx_num_vic,
			Float:extraDamage;
	
	fx_num_vic=(get_id_fx_num(victim));
	
	switch(fx_num_vic){

		case RADIOACTIVE:{
			extraDamage = (float(damage) * player_damage_vulns_mults[victim])
			if (floatround(extraDamage)>0){
				
				damage+=floatround(extraDamage)
				values_should_change = true
			}
			return DMG_FWD_PASS
		}
	}

	return DMG_FWD_PASS
}

detect_user(id,enemy,Float:origin[3]={0.0,0.0,0.0}){



	if(!is_valid_ent(id)||!is_valid_ent(enemy)) return 


	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("HostagePos"), {0,0,0}, id)
	write_byte(1)
	write_byte(enemy)
	write_coord_f(origin[0])
	write_coord_f(origin[1])
	write_coord_f(origin[2])
	message_end()

	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("HostageK"), {0,0,0}, id)
	write_byte(enemy)
	message_end()


}
public track_task(any:array[NUM_INIT_TRACK_PARAMS+SH_MAXSLOTS+1],id){
	id-=RADIOACTIVE_TASK_ID
	if(!is_user_alive(id)){
		
		sh_uneffect_user(id);
		return
	}
	if(get_id_fx_num(id)!=RADIOACTIVE){

		return
	}
	static sh_custom_color:color_const;
	color_const=sh_custom_color:array[TRACK_TASK_TRACK_COLOR]
	new bool:detectors_only = false;
	detectors_only= bool:array[TRACK_DETECTORS_ONLY]
	if(!sh_get_id_bit(id, SH_IS_CHAFFED)){

		/*
		static client_name[128]
		get_user_name(id,client_name,127)
		*/
		static att_origin[3], eorigin[3],origin[3]
		static Float:Pos[3],Float:vEnd[3]
		
		get_user_origin(id, eorigin)
		IVecFVec(eorigin,vEnd)
		new sh_custom_color:color_const_arr[3];
		arrayset(color_const_arr,color_const,sizeof color_const_arr)
		if(is_user_alive(array[TRACK_TASK_ATTACKER])){

			if(((sh_get_player_has_hero_prop(array[TRACK_TASK_ATTACKER],SH_RADIO_DETECTOR_HERO)) && detectors_only)||!detectors_only){

				get_user_origin(array[TRACK_TASK_ATTACKER], att_origin)	
				
				detect_user(array[TRACK_TASK_ATTACKER],id,vEnd);
				IVecFVec(att_origin,Pos)
				laser_line(array[TRACK_TASK_ATTACKER],Pos,vEnd,true,color_const_arr,true)

			}
		}
		for(new i=0;i<array[1];i++){
			if(!is_user_alive(array[i+NUM_INIT_TRACK_PARAMS])){
			
				continue
			}

			if(((sh_get_player_has_hero_prop(array[i+NUM_INIT_TRACK_PARAMS],SH_RADIO_DETECTOR_HERO)) && detectors_only)||!detectors_only){

				get_user_origin(array[i+NUM_INIT_TRACK_PARAMS], origin)
				
				detect_user(array[i+NUM_INIT_TRACK_PARAMS],id,vEnd);
				IVecFVec(origin,Pos)
				laser_line(array[i+NUM_INIT_TRACK_PARAMS],Pos,vEnd,true,color_const_arr,true)
			}
			
		}
		set_render_with_color_const(id,color_const,1,80,-1,80,_,Float:array[TRACK_TASK_PERIOD],_,_,kRenderNormal,PRIO_RENDER_DELETE_INVISIBILITY)
	}
	if(array[TRACK_TASK_DO_DAMAGE]){
		sh_extra_damage(id,array[TRACK_TASK_ATTACKER],floatround(
								float(get_user_health(id))*
								Float:array[TRACK_TASK_DAMAGE_HEALTH_PCT]),
						_,_,_,_,_,_,
						SH_NEW_DMG_RADIATION_POISON,
						generic_dmg_id_radiation_poison)
	}
	if((array[TRACK_TASK_CURR_IT]>0)){
		
		set_damage_icon(id,dmg_icon_sfx_flash,DMG_ICON_RADIATION,LineColors[color_const],Float:array[TRACK_TASK_PERIOD])
		array[TRACK_TASK_CURR_IT]--
		set_task(Float:array[TRACK_TASK_PERIOD],"track_task",id+RADIOACTIVE_TASK_ID,array, sizeof(array))
	}
	else{
		sh_uneffect_user(id);

	}
}


public _track_user(iPlugins, iParams){

	new id=get_param(1),
		attacker=get_param(2),
		do_damage=get_param(3),
		Float:damage_health_pct=get_param_f(4),
		Float:period=get_param_f(5),
		Float:the_time=get_param_f(6),
		sh_custom_color:track_color=sh_custom_color:get_param(7),
		bool:detectors_only=bool:get_param(8),
		Float:track_damage_vuln_mult = get_param_f(9)


	
	if(!is_user_connected(id)||!is_user_connected(attacker)) return 

	new radioactive_times=floatround(the_time/period)
	static players[SH_MAXSLOTS]
	static team_name[32]
	new player_count;
	sh_set_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM,RADIOACTIVE);
	
	player_damage_vulns_mults[id] = track_damage_vuln_mult

	get_user_team(attacker,team_name,32)
	get_players(players,player_count,"eah",team_name)

	static any:array[NUM_INIT_TRACK_PARAMS+SH_MAXSLOTS+1]
	array[TRACK_TASK_ATTACKER] = attacker
	array[TRACK_TASK_PLAYER_COUNT] = player_count
	array[TRACK_TASK_DO_DAMAGE] = do_damage
	array[TRACK_TASK_DAMAGE_HEALTH_PCT] = damage_health_pct
	array[TRACK_TASK_TRACK_COLOR] = track_color
	array[TRACK_TASK_CURR_IT] = radioactive_times
	array[TRACK_TASK_PERIOD] = period
	array[TRACK_DETECTORS_ONLY] = detectors_only
	for(new i=0;i<player_count;i++){
		
		array[NUM_INIT_TRACK_PARAMS+i]=players[i]
	}
	track_task(array,id+RADIOACTIVE_TASK_ID)



}


public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,RADIOACTIVE_TASK_ID,SH_MAXSLOTS)
	
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,RADIOACTIVE_TASK_ID,SH_MAXSLOTS)
	
}