#define I_WANT_CONSTANTS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#include "../my_include/superheromod.inc"
#include "tranq_gun_inc/sh_molotov_fx.inc"
#include "wet_fx_inc/wet_fx.inc"
#include "shock_fx_inc/shock_fx.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"


#define WET_SHOCK_DMG_MULTIPLIER 2.5


#define CLEAN_THE_WITCH_BLEACH_HER_MELT_THE_SLUG_WITH_CLOROX 120.0


#define PLUGIN "Superhero wet fx"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


new UNWET_TASKID = -1
new generic_dmg_source_cleanse = -1

new on_wet_start_fwd,
	on_wet_end_fwd
public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	UNWET_TASKID=allocate_typed_task_id(player_task)


	on_wet_start_fwd = CreateMultiForward("sh_on_wet_start_fwd",ET_CONTINUE ,FP_CELL,FP_CELL, FP_FLOAT)
	on_wet_end_fwd = CreateMultiForward("sh_on_wet_end_fwd",ET_CONTINUE ,FP_CELL)


}
public plugin_cfg(){

	generic_dmg_source_cleanse = get_weapon_id_for_generic_dmg_source(SH_NEW_DMG_CLEANSE)
	
	
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{	
	if(sh_is_active()&&is_user_alive(id)){
		unwet_user(id)
		

	}
}

public plugin_natives(){
	
	register_native("sh_wet_user","_sh_wet_user");
	register_native("sh_unwet_user","_sh_unwet_user");
}
public _sh_wet_user(iPlugin,iParams){
	
	static user,
		attacker,
		Float:the_time;
	
	user=get_param(1)
	attacker= get_param(2)
	the_time = get_param_f(3)


	if(!sh_get_id_bit(user, SH_IS_WET)){
		wet_user(user,attacker, the_time)
	}
	
	
	
}

public _sh_unwet_user(iPlugin,iParams){
	
	new user=get_param(1)
	unwet_user(user)
	
	
	
}
public unwet_task(id){
	id-=UNWET_TASKID

	unwet_user(id)

}
wet_user(id,attacker, Float:the_time){

	if(!sh_is_active()||!is_user_alive(id)||!is_user_connected(attacker)||sh_get_id_bit(id, SH_IS_FROZEN)){
									
		return

	}



	
	
	if(sh_get_player_has_hero_prop(id,SH_PARASITE_HERO_I_HATE_THEM)){

		sh_extra_damage(id,attacker,
						floatround(CLEAN_THE_WITCH_BLEACH_HER_MELT_THE_SLUG_WITH_CLOROX),
						_,
						SH_DMG_MULT,
						_,_,_,_,
						SH_NEW_DMG_CLEANSE,
						generic_dmg_source_cleanse)
		
		if(!sh_get_id_bit(id,SH_IS_SHOCKED)){
			sh_shock_user(id,attacker,_,false,1.0)
		}

	}
	else{
		


		if(sh_get_id_bit(id,SH_IS_BURNING)){
			
			sh_unmolly_user(id,true)
	
		}
	}


	set_render_with_color_const(id,BABY_BLUE,1,50,50,1,_,the_time,0,_,kRenderNormal,PRIO_RENDER_EFFECT_ACTIVE)
	sh_assign_id_bit(id, SH_IS_WET, true)
	set_damage_icon(id,dmg_icon_sfx_flash,DMG_ICON_BATTERY,LineColors[BABY_BLUE],the_time)
	
	if (!ExecuteForward(on_wet_start_fwd, _,
								id,
								attacker,
								the_time)){

		server_print("Sh on wet start forward execute error.");
	}
	
	set_task(the_time,"unwet_task",id+UNWET_TASKID)
	
	
	
}
public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,UNWET_TASKID,SH_MAXSLOTS)
	
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,UNWET_TASKID,SH_MAXSLOTS)
	
}
unwet_user(id){
	
	if(!sh_is_active()||!is_user_connected(id)) return

	remove_task(id+UNWET_TASKID)
	if(sh_get_id_bit(id, SH_IS_WET)){
		
		remove_glow_user(id,PRIO_RENDER_EFFECT_ACTIVE,_,kRenderNormal)
		sh_assign_id_bit(id, SH_IS_WET, false)
		
		if (!ExecuteForward(on_wet_end_fwd, _,
									id)){

			server_print("Sh on wet end forward execute error.");
		}

	}

	
}

public sh_client_death(id)
{

	unwet_user(id)
	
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
	
	if (!sh_is_active() || !is_user_alive(victim) || !is_user_connected(attacker)|| (new_dmg_type!=SH_NEW_DMG_SHOCK)) return DMG_FWD_PASS

	if(sh_get_id_bit(victim, SH_IS_WET)){
		new Float:extraDamage = ((float(damage) * WET_SHOCK_DMG_MULTIPLIER) - float(damage))
		if (floatround(extraDamage)>0){
			damage+=floatround(extraDamage)
			values_should_change = true
		}
		return DMG_FWD_PASS
	}

	return DMG_FWD_PASS
}