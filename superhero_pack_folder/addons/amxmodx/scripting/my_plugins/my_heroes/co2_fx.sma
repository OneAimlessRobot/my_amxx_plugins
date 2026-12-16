#define I_WANT_CONSTANTS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#include "../my_include/superheromod.inc"
#include "tranq_gun_inc/sh_molotov_fx.inc"
#include "co2_fx_inc/co2_fx.inc"
#include "tomie_yu_inc/tomie_yu.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"


#define PLUGIN "Superhero co2 fx"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


new UNCO2_TASKID

enum CO2_struct{

	Float:the_damage_res,
	who_co2ed_user
}

new player_CO2_structs[SH_MAXSLOTS+1][CO2_struct]

new on_co2_start_fwd,
	on_co2_end_fwd


public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	UNCO2_TASKID=allocate_typed_task_id(player_task)


	on_co2_start_fwd = CreateMultiForward("sh_on_co2_start_fwd",ET_CONTINUE, FP_CELL,FP_CELL, FP_FLOAT)
	on_co2_end_fwd = CreateMultiForward("sh_on_co2_end_fwd",ET_CONTINUE , FP_CELL, FP_CELL)
}
public plugin_cfg(){


	gHeroID = tomie_yu_hero_id()
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{	
	if(sh_is_active()&&is_user_alive(id)){
		unco2_user(id)
		

	}
}

public plugin_natives(){
	
	register_native("sh_co2_user","_sh_co2_user");
	register_native("sh_unco2_user","_sh_unco2_user");
}
public _sh_co2_user(iPlugin,iParams){
	
	new user = get_param(1),
		attacker = get_param(2)

	if ( !sh_is_active() ||!is_user_alive(user)||!is_user_connected(attacker)){

		return
	}
	
	new Float:the_time = get_param_f(3)
	new Float:fire_damage_res = get_param_f(4)
	if(!sh_get_id_bit(user,SH_IS_CO2)){
		co2_user(user, attacker,the_time,fire_damage_res)
	}
	
	
	
}

public _sh_unco2_user(iPlugin,iParams){
	
	new user=get_param(1)
	unco2_user(user)
	
	
	
}
public unco2_task(id){
	id-=UNCO2_TASKID

	unco2_user(id)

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
	
	if (!sh_is_active() || !is_user_alive(victim)) return DMG_FWD_PASS

	if((new_dmg_type!=SH_NEW_DMG_FIRE)){
		return DMG_FWD_PASS
	}

	if(sh_get_id_bit(victim, SH_IS_CO2)){
		damage = floatround(max_macro(0.0, float(damage) -(float(damage) * player_CO2_structs[victim][the_damage_res])))
		values_should_change = true
	}

	return DMG_FWD_PASS
}


co2_user(id, attacker, Float:the_time, Float:fire_damage_res){
	if(!sh_is_active()||!is_user_alive(id)||sh_get_id_bit(id,SH_IS_CO2)) return
	
	if(sh_get_id_bit(id,SH_IS_BURNING)){
		sh_unmolly_user(id,true)
	}

	sh_assign_id_bit(id,SH_IS_CO2,true)

	new bool:is_tomie_user=bool:sh_get_user_has_hero(id,gHeroID)

	new Float:time_to_apply_mult= (is_tomie_user?2.0:1.0)

	player_CO2_structs[id][the_damage_res] = fire_damage_res
	player_CO2_structs[id][who_co2ed_user] = attacker
	
	set_render_with_color_const(id,LTGREEN,1,50,50,1,_,
							the_time*time_to_apply_mult,_,_,kRenderNormal,PRIO_RENDER_EFFECT_ACTIVE)
	
	set_damage_icon(id,dmg_icon_sfx_flash,DMG_ICON_GAS,LineColors[LTGREEN],
							the_time*time_to_apply_mult)
	
	
	if (!ExecuteForward(on_co2_start_fwd, _,
								id,
								attacker,
								the_time*time_to_apply_mult)){

		server_print("Sh on co2 start forward execute error.");
	}
	set_task(the_time*time_to_apply_mult,"unco2_task",id+UNCO2_TASKID)
	
	
	
}
unco2_user(id){
	
	if(!sh_is_active()||!is_user_connected(id)) return

	remove_task(id+UNCO2_TASKID)
	if(sh_get_id_bit(id,SH_IS_CO2)){

		
		remove_glow_user(id,PRIO_RENDER_EFFECT_ACTIVE,_,kRenderNormal)
		set_damage_icon(id,dmg_icon_sfx_hide,DMG_ICON_GAS)
		sh_assign_id_bit(id,SH_IS_CO2,false)


		if (!ExecuteForward(on_co2_end_fwd, _,
									id,
									player_CO2_structs[id][who_co2ed_user])){

			server_print("Sh on co2 end forward execute error.");
		}

		player_CO2_structs[id][the_damage_res] = 0.0
		player_CO2_structs[id][who_co2ed_user] = -1
	}
	
	
}

public sh_client_death(id)
{
	unco2_user(id)
	
}



public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,UNCO2_TASKID,SH_MAXSLOTS)
	
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,UNCO2_TASKID,SH_MAXSLOTS)
	
}