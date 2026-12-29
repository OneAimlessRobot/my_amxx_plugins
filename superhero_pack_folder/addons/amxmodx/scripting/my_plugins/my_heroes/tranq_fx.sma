#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MISC_FUNCS_3
#define I_WANT_MISC_FUNCS_5
#define I_WANT_CUSTOM_COLORS
#define I_WANT_PDATA_ALIASES
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_MATH_VECTORS
#define I_WANT_MATH_FUNCS
#define I_WANT_INIT_UTILITIES
#define AUX_STUFF_GIVE_REAPI
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"

#include "../my_include/superheromod.inc"
#include "tranq_gun_inc/sh_tranq_fx.inc"
#include "hallucinate_fx_inc/hallucinate_fx.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"

#define CAN_SELF_SLEEP 1


#define SLEEP_SFX "shmod/larissa/sleep/snore.wav"


#define PLUGIN "Superhero tranq fx"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


#define SLEEP_PERIOD 0.25

stock const DEBUG = 0,
			SOUND_DEBUG = 0;

enum sleep_struct{

	Float:keep_angles[3],
	user_attacker,
	hero_id,
	Float:sleep_time_remaining,
	Float:user_initial_time,
	Float:user_heal_pct,
	bool:user_phase,
	bool:is_fever_dream




}

new global_sleep_struct_arr[SH_MAXSLOTS+1][sleep_struct]


new sleep_timer_timerstruct[init_timer_entity_struct] 
			
			= {"sleep_timer","sleep_timer_task",SLEEP_PERIOD,-1,-1}



new on_sleep_start_fwd,
	on_sleep_end_fwd
	

public plugin_init(){

register_plugin(PLUGIN, VERSION, AUTHOR);
register_forward(FM_CmdStart, "CmdStart");
RegisterHam(Ham_Player_PreThink,"player","Ham_PlayerPreThink",_,true)
register_forward(FM_UpdateClientData, "fm_UpdateClientDataPost", 1)

on_sleep_start_fwd = CreateMultiForward("sh_on_sleep_start_fwd",ET_CONTINUE ,FP_CELL,FP_CELL, FP_FLOAT, FP_FLOAT, FP_CELL, FP_CELL)
on_sleep_end_fwd = CreateMultiForward("sh_on_sleep_end_fwd",ET_CONTINUE ,FP_CELL,FP_CELL, FP_FLOAT, FP_FLOAT, FP_CELL, FP_CELL)


init_monitor_entity_based_global_struct(sleep_timer_timerstruct)


RegisterHookChain(RH_SV_StartSound, "rg_EmitSound",0)

}
/*


stock emit_sound_everyone_except(id,channel,
							const sound_sample[],
							Float:volume=VOL_NORM,
							Float:attn=ATTN_NORM,
							flags = 0,
							pitch=PITCH_NORM){	

*/
public is_asleep_callback(id, &bool:stored_result){

	if(DEBUG>0){

		server_print("We got a callback call!")
	}
	stored_result = sh_get_id_bit(id, SH_IS_SLEEPING)

}
//----------------------------------------------------------------------------------------------
public rg_EmitSound(const recipients,
						const entity,
						const channel,
						const sample[],
						const volume,
						Float:attenuation,
						const fFlags,
						const pitch)
{
	if(!sh_get_id_bitmask_direct(SH_IS_SLEEPING)){

		if(SOUND_DEBUG>1){


			server_print("No one was asleep!^n")
			
		}
		return HC_CONTINUE;

	}
	if(SOUND_DEBUG){


		server_print("Sample name: %s^n",sample)
		
	}
	if ( !sh_is_active() || (fFlags&SND_STOP) ){
		return HC_CONTINUE;
	}
	static func_id = -1

	if(func_id<0){

		func_id = get_func_id("is_asleep_callback")


	}
	if(!recipients){
		emit_sound_everyone_except(entity,channel,sample,(float(volume)/255.0),attenuation,fFlags,pitch,SOUND_DEBUG>0,func_id)
		return HC_SUPERCEDE;

	}

	if(!is_user_connected(recipients) ||!sh_get_id_bit(recipients, SH_IS_SLEEPING)){

		return HC_CONTINUE
	}
	if(is_user_alive(recipients)){
		return HC_SUPERCEDE
	}
	return HC_CONTINUE
}
public sleep_timer_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + SLEEP_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + SLEEP_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]

		if(!sh_get_id_bit(id, SH_IS_SLEEPING)){

			continue
		
		}
		if (!is_user_alive(id)){

			unsleep_user(id)
			continue
		}


		set_render_with_color_const(id,BLACK,1,255,255,(!global_sleep_struct_arr[id][user_phase])
												&&
						!global_sleep_struct_arr[id][is_fever_dream],1,SLEEP_PERIOD,_,_,kRenderNormal,PRIO_RENDER_DELETE_ASLEEP)
		
		if(user_has_weapon(id, CSW_KNIFE)&&(get_user_weapon(id)!=CSW_KNIFE)){
			sh_switch_weapon(id,CSW_KNIFE)
		}

		if(DEBUG){


			sh_chat_message(id,_,"Sleep time remaining: %0.2f", global_sleep_struct_arr[id][sleep_time_remaining])
		}
		
		if(sh_get_id_bit(id,SH_IS_SLEEPING)&&(global_sleep_struct_arr[id][sleep_time_remaining]>0.0)){
			global_sleep_struct_arr[id][sleep_time_remaining] =

					max_macro(global_sleep_struct_arr[id][sleep_time_remaining]-SLEEP_PERIOD,0.0)

			

			if((!global_sleep_struct_arr[id][user_phase])){
				
				if(floatround(global_sleep_struct_arr[id][user_heal_pct]*100.0)>0){
							new hp_to_heal
											= floatround(
				(  float(sh_get_max_hp(id)) - entity_get_float(id, EV_FL_health))  * global_sleep_struct_arr[id][user_heal_pct])

							sh_add_hp(id,hp_to_heal)
				}
				
				if(global_sleep_struct_arr[id][sleep_time_remaining]<=0.0){

					global_sleep_struct_arr[id][user_phase] = true
					global_sleep_struct_arr[id][sleep_time_remaining] = global_sleep_struct_arr[id][user_initial_time]*0.5

					if(global_sleep_struct_arr[id][is_fever_dream]){
						
						sh_hallucinate_user(id,global_sleep_struct_arr[id][user_attacker],global_sleep_struct_arr[id][sleep_time_remaining]*3.0,
															global_sleep_struct_arr[id][user_heal_pct],
															global_sleep_struct_arr[id][hero_id])
					}
				}
			}
		}
		else {
			
			set_pev(id, pev_flags, pev(id, pev_flags) & ~FL_FROZEN);
			unsleep_user(id)
			
			if(!global_sleep_struct_arr[id][is_fever_dream]&&(floatround(global_sleep_struct_arr[id][user_heal_pct]*100.0)>0)){

				sh_unhallucinate_user(id)

			}
			if (!ExecuteForward(on_sleep_end_fwd, _,
									id,
										global_sleep_struct_arr[id][user_attacker],
										global_sleep_struct_arr[id][user_initial_time],
										global_sleep_struct_arr[id][user_heal_pct],
										global_sleep_struct_arr[id][is_fever_dream],
										global_sleep_struct_arr[id][hero_id])){

				server_print("Sh on sleep end forward execute error.");
			}
		}
	
	}
	

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + SLEEP_PERIOD)
	return PLUGIN_CONTINUE


}
weapon_change_routine(id){

	if(!sh_is_active()) return 

	
	if(sh_get_id_bit(id, SH_IS_SLEEPING)){

		if(user_has_weapon(id,CSW_KNIFE)){
			sh_switch_weapon(id, CSW_KNIFE)
		}
		
	}

}
//https://forums.alliedmods.net/showthread.php?t=258006
public Ham_PlayerPreThink(id)
{

	if(!sh_get_id_bitmask_direct(SH_IS_SLEEPING)){
		
		return FMRES_IGNORED

	}

	if(!sh_is_active()) return HAM_IGNORED

	if(!is_user_alive(id)){
		return HAM_IGNORED
	}

	if(!sh_get_id_bit(id,SH_IS_SLEEPING)){
		return HAM_IGNORED
	}
	
	entity_set_vector( id, EV_VEC_angles, global_sleep_struct_arr[id][keep_angles] )
	entity_set_vector( id, EV_VEC_v_angle, global_sleep_struct_arr[id][keep_angles] )
	entity_set_int( id, EV_INT_fixangle, 1 )
	return HAM_IGNORED
}

public fm_UpdateClientDataPost(player, sendWeapons, cd)
{
	if(!sh_is_active()) return FMRES_IGNORED
	
	if(!is_user_alive(player)){
		
		return FMRES_IGNORED
	}
	if(!sh_get_id_bit(player,SH_IS_SLEEPING)){
		return FMRES_IGNORED
	}
	new pEntity = get_pdata_cbase(player, m_pActiveItem, XO_PLAYER)
	if(pev_valid(pEntity)==PDATA_SAFE){
		set_cd(cd, CD_flNextAttack, get_gametime()+1.0)
		return FMRES_HANDLED
	}
	return FMRES_IGNORED
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	
	unsleep_user(id)
	
}
public CmdStart(id, uc_handle)
{
	
	if(!sh_get_id_bitmask_direct(SH_IS_SLEEPING)){
		
		return FMRES_IGNORED

	}
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if (!is_user_alive(id)) return FMRES_IGNORED;

	if ( sh_get_id_bit(id,SH_IS_SLEEPING)) {
		set_uc(uc_handle, UC_Buttons, 0);
		set_pev(id, pev_flags, pev(id, pev_flags) | FL_FROZEN);
		return FMRES_SUPERCEDE
	}
	
	return FMRES_IGNORED;
}
public plugin_natives(){


	register_native("sh_sleep_user","_sh_sleep_user");
	register_native("sh_unsleep_user","_sh_unsleep_user");
}
public _sh_sleep_user(iPlugin,iParams){

	static user;
	user=get_param(1)
	if ( !sh_is_active() ||!is_user_alive(user)){

		return
	}

	if(!sh_get_id_bit(user,SH_IS_SLEEPING)){
		static attacker,
			Float:the_time,
			Float:heal_pct,
			bool:fever_dream,
			heroID

		attacker=get_param(2)
		the_time = get_param_f(3)
		heal_pct = get_param_f(4)
		fever_dream = bool:get_param(5)
		heroID = get_param(6)
		
		static attacker_name[128]
		get_user_name(attacker,attacker_name,127)
		static user_name[128]
		get_user_name(user,user_name,127)
		if((user==attacker)){
			if(user&&CAN_SELF_SLEEP){

				
				if(!is_user_bot(user)){
					sh_chat_message(user,heroID,"%s has put you to sleep!!!",attacker_name)
				}
				if(!is_user_bot(attacker)){
					sh_chat_message(attacker,heroID,"You just put %s to sleep!!!",user_name)
				}
				sleep_user(user,attacker, the_time, heal_pct, fever_dream, heroID)
			}
		}
		else{
			if(!is_user_bot(user)){
				sh_chat_message(user,heroID,"%s has put you to sleep!!!",attacker_name)
			}
			
			if(!is_user_bot(attacker)){
				sh_chat_message(attacker,heroID,"You just put %s to sleep!!!",user_name)
			}
			sleep_user(user,attacker, the_time, heal_pct, fever_dream, heroID)
		}
	}



}
public plugin_precache(){

	engfunc(EngFunc_PrecacheSound, SLEEP_SFX)

}

public _sh_unsleep_user(iPlugin,iParams){

	new user=get_param(1)
	
	unsleep_user(user)




}

sleep_user(id,attacker, Float:the_time, Float:heal_hp_pct = 0.15, bool:fever_dream = false, heroID){
	if ( !sh_is_active() ||!is_user_alive(id)||!is_user_connected(attacker)) return


	entity_get_vector( id, EV_VEC_v_angle, global_sleep_struct_arr[id][keep_angles] )
	weapon_change_routine(id)
	emit_sound(id, CHAN_VOICE, SLEEP_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	global_sleep_struct_arr[id][user_attacker] = attacker
	global_sleep_struct_arr[id][hero_id] = heroID
	global_sleep_struct_arr[id][user_heal_pct] = heal_hp_pct
	global_sleep_struct_arr[id][is_fever_dream] = fever_dream
	

	global_sleep_struct_arr[id][user_phase] = false
	global_sleep_struct_arr[id][sleep_time_remaining] = the_time
	global_sleep_struct_arr[id][user_initial_time] = global_sleep_struct_arr[id][sleep_time_remaining]
	sh_assign_id_bit(id,SH_IS_SLEEPING,true)

	if (!ExecuteForward(on_sleep_start_fwd, _,
								id,
								attacker,
								the_time,
								heal_hp_pct,
								fever_dream,
								heroID)){

		server_print("Sh on sleep start forward execute error.");
	}


}
unsleep_user(id){
	if ( !sh_is_active() ||!is_user_connected(id)) return


	sh_assign_id_bit(id,SH_IS_SLEEPING,false)
	
}
public sh_client_death(id){
	
	
	unsleep_user(id)	
}