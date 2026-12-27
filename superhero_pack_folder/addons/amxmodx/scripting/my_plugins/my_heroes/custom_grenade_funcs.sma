

#include "custom_grenade_funcs_preprocessor.inl"
#include "custom_grenade_funcs_global.inl"
#include "custom_grenade_funcs_timers.inl"
#include "custom_grenade_funcs_natives.inl"
#include "custom_grenade_funcs_callbacks.inl"
#include "custom_grenade_funcs_think_and_touch.inl"
#include "custom_grenade_funcs_spawning.inl"
#include "custom_grenade_funcs_weapon_control.inl"
#include "custom_grenade_funcs_payload.inl"
#include "custom_grenade_funcs_commands.inl"


switch_grenade_animation_on_player(id, cs_grenade_animation_sequences:the_sequence_id){



	native_playanim(id,_:the_sequence_id)

	
}

public play_animation_taskid(any:array[1],taskid){

	static id,
		cs_grenade_animation_sequences:the_sequence_to_play;

	id = taskid - IDLE_ANIMATION_AFTER_SHOOTING_TASKID

	the_sequence_to_play = array[0]

	native_playanim(id, the_sequence_to_play)

}
bool:is_weapon_id_grenade(wpn_id){

	return ((wpn_id==CSW_HEGRENADE)||(wpn_id==CSW_SMOKEGRENADE)||(wpn_id==CSW_FLASHBANG))

}

bool:user_has_grenade_on(id,&my_weapon_ids:weapon_id=my_weapon_ids:0){

	if(!is_user_connected(id)) return false

	static my_weapon_ids:wpn_id,
		bool:result;
	
	wpn_id = my_weapon_ids:experimental_get_user_weapon_id_with_ent(id)

	result = is_weapon_id_grenade(wpn_id)

	weapon_id=(result?(wpn_id):my_weapon_ids:-1)

	return result

}
public plugin_init(){
	
	
	PLUGIN_ID_HERE = register_plugin(PLUGIN, VERSION, AUTHOR);
	
	for(new sh_grenade_type:i = sh_grenade_type:1; i<sh_grenade_type;i++ ){

		wlt_get_def_name(sh_grenade_structs_arr[i][sh_grenade_weapon_classid],
						
						sh_grenade_structs_arr[i][sh_grenade_def_wpn_name]
						
						,49)
		
		sh_grenade_structs_arr[i][has_think_callback] = (strlen(sh_grenade_structs_arr[i][field_think_payload_callback_name])>0)


		if(sh_grenade_structs_arr[i][has_think_callback]){

			sh_grenade_structs_arr[i][think_callback_id] =
			
				get_func_id(sh_grenade_structs_arr[i][field_think_payload_callback_name] )
			
		}

		sh_grenade_structs_arr[i][has_create_callback] = (strlen(sh_grenade_structs_arr[i][field_create_callback_name])>0)


		if(sh_grenade_structs_arr[i][has_create_callback]){

			sh_grenade_structs_arr[i][create_callback_id] =
			
				get_func_id(sh_grenade_structs_arr[i][field_create_callback_name] )
			
		}

	}

	register_forward(FM_CmdStart, "CmdStart");
	
	
	register_think(SH_CUSTOM_GRENADE_CLASSNAME,"sh_grenade_think")
	
	register_think(EFFECT_FIELD_CLASSNAME,"sh_effect_field_think")

	register_concmd("give_grenades", "give_grenades", ADMIN_IMMUNITY, "Give someone some test grenades. Parm1: part of playername. parm2: grenade type id, parm3: ammount, param4: give/take lancirano/lancirano grenades!")

	register_concmd("print_grenades", "print_grenades", ADMIN_IMMUNITY, "Print existing grenades. It will display id and description")

	pcvar_lancirano_speed_mult = create_cvar("sh_grenade_lancirano_speed_mult","3.0",_,_,true,1.5,true, 10.0)
	
	pcvar_lancirano_charge_speed_mult = create_cvar("sh_grenade_lancirano_charge_speed_mult","3.0",_,_,true,1.5,true, 5.0)
	
	pcvar_lancirano_cooldown_time_mult = create_cvar("sh_grenade_lancirano_cooldown_time_mult","3.0",_,_,true,0.1,true, 0.8)


	IDLE_ANIMATION_AFTER_SHOOTING_TASKID = allocate_typed_task_id(player_task)


	register_entity_as_wall_touchable(SH_CUSTOM_GRENADE_CLASSNAME,"sh_grenade_touch_things")
	register_custom_touchable(SH_CUSTOM_GRENADE_CLASSNAME,"sh_grenade_touch_things",player_vector,1)
	

	register_ham_for_weapon_bitsum(Ham_Weapon_PrimaryAttack,NADES_BITSUM,"nades_primary_attack",_,true,true)

	init_progress_bar_msg_var()

	init_gravity_pcvar()


	register_event("CurWeapon","event_curr_grenade","be", "1=1")

	init_monitor_entity_based_global_struct(grenade_cooldown_timer_timerstruct)

	init_monitor_entity_based_global_struct(grenade_charge_timer_timerstruct)
	

}
bool:user_has_any_custom_nades(id){

	if(!client_is_within_range(id)){

		return false
	}

	for(new sh_grenade_type:i = enum_one; i< sh_grenade_type; i++){
		
		if(curr_grenade_ammo[id][i]<=0){

			continue
		}

		return true
	
	}
	return false

}
bool:grenade_type_should_spawn_field(sh_grenade_type:the_gren_type){


	if(!sh_grenade_structs_arr[the_gren_type][create_effect_field]){

		return false

	}

	if((sh_grenade_structs_arr[the_gren_type][effect_field_duration] <
		sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_think_period]<=0.0)
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_duration]<=0.0)){


		return false


	}
	return true
}
public plugin_precache()
{

engfunc(EngFunc_PrecacheSound, "ambience/particle_suck2.wav")

engfunc(EngFunc_PrecacheSound, CUSTOM_GRENADE_BOUNCE_SOUND)

engfunc(EngFunc_PrecacheSound, FIELD_JOIN_SFX)

engfunc(EngFunc_PrecacheSound, GENERIC_PAIN_SOUND)


engfunc(EngFunc_PrecacheSound, THROWABLE_LAUNCH_SFX)

engfunc(EngFunc_PrecacheModel, SPHERE_MODEL)

engfunc(EngFunc_PrecacheSound, GENERIC_PICKUP_AMMO_SOUND)

engfunc(EngFunc_PrecacheSound, LANCIRANO_COCK_SOUND)

engfunc(EngFunc_PrecacheModel, LANCIRANO_V_MODEL)

engfunc(EngFunc_PrecacheSound, LANCIRANO_SOUND)

engfunc(EngFunc_PrecacheModel, LANCIRANO_P_MODEL)

engfunc(EngFunc_PrecacheModel, LANCIRANO_P_MODEL)

engfunc(EngFunc_PrecacheModel, LANCIRANO_PILL_MODEL)

engfunc(EngFunc_PrecacheSound, GENERIC_FIRE_EXTINGUISH_SOUND)

engfunc(EngFunc_PrecacheSound, GENERIC_HEALTH_PICKUP_SOUND)

for(new sh_grenade_type:i=sh_grenade_type:1;i<sh_grenade_type;i++){
	
	if(strlen(sh_grenade_structs_arr[i][sh_grenade_break_sound])>0){
		engfunc(EngFunc_PrecacheSound, sh_grenade_structs_arr[i][sh_grenade_break_sound])
	}

	if(strlen(sh_grenade_structs_arr[i][drone_sound_filename])>0){
	
		engfunc(EngFunc_PrecacheSound, sh_grenade_structs_arr[i][drone_sound_filename])
	
		sh_grenade_structs_arr[i][has_drone_sound] = true
	
	}
	else{
	
		sh_grenade_structs_arr[i][has_drone_sound] = false
	
	}
	if(strlen(sh_grenade_structs_arr[i][create_sound_filename])>0){
	
		engfunc(EngFunc_PrecacheSound, sh_grenade_structs_arr[i][create_sound_filename])
	
		sh_grenade_structs_arr[i][has_create_sound] = true
	
	}
	else{
	
		sh_grenade_structs_arr[i][has_create_sound] = false
	
	}

	engfunc(EngFunc_PrecacheModel, sh_grenade_structs_arr[i][sh_grenade_modelname])
	engfunc(EngFunc_PrecacheModel, sh_grenade_structs_arr[i][sh_grenade_v_modelname])
	engfunc(EngFunc_PrecacheModel, sh_grenade_structs_arr[i][sh_grenade_p_modelname])
}


}
public sh_client_death(id)
{
	reset_user_custom_grenades(id)
}

public sh_client_spawn(id)
{
	
	reset_grenade_cooldowns(id)

}
public client_connect(id){

	reset_user_custom_grenades(id)

}
public client_disconnected(id){

	reset_user_custom_grenades(id)

}



public sh_round_new(){

	remove_entity_name(EFFECT_FIELD_CLASSNAME)
	remove_entity_name(SH_CUSTOM_GRENADE_CLASSNAME)

}