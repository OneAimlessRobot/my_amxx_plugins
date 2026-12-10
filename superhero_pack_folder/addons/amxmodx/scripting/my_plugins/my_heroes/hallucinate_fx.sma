#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MISC_FUNCS_3
#define I_WANT_CUSTOM_COLORS
#define I_WANT_PDATA_ALIASES
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_MATH_VECTORS
#define I_WANT_MATH_FUNCS
#define I_WANT_PRECACHE_UTILITIES
#define I_WANT_INIT_UTILITIES
#define I_WANT_XS_FUNCS
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "../my_include/superheromod.inc"
#include "hallucinate_fx_inc/hallucinate_fx.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"

#define CAN_SELF_HALLUCINATE 1

#define SPAM_SUBLOOP_MAX_TIMES 6

#define RENDER_CHANGE_COUNTER 1
#define PREDICT_CHANGE_COUNTER 1
#define PLUGIN "Superhero hallucinate fx"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"

#define DOLL_CLASSNAME "sh_hallucination_doll"

#define SPAM_LINGER 1.0

#define HALLUCINATIONS_TIMER_PERIOD 0.25
#define HALLUCINATION_DOLL_LIFE 5.0


#define CUP_POURING_REGEN_CONST 24
#define SOUND_TICK_CONST 10


#define FRAME_PERIOD(%1) (get_gametime()-global_hallucination_structs_arr[(%1)][user_last_think_time] )
new num_spam_sentences = 0
new spam_sentences[][]={

    "...",
    ""

}


#define NOISE "shmod/grief_drive/grief_drive_cycle3.wav"



new const DEBUG = 1

enum fade_phase{

	phase_regen = 0,
	phase_fade


}
enum hallucinate_struct{

	user_attacker,
	hero_id,
	Float:time_remaining,
	Float:user_initial_time,
	Float:user_degen_pct,
	user_curr_sequence,
	sh_custom_color:user_curr_draw_color_for_dummies,
	next_render_change_counter,
	next_predict_regenerate_counter,
	Float:user_render_color[3],
	Float:user_last_think_time,
	spam_sentence_ids[SPAM_SUBLOOP_MAX_TIMES],
	client_position_available_bitmask[SH_MAXSLOTS+1],
	fade_phase:client_fade_phase,
	client_fade_tick_counter,
	client_sound_tick_counter,
	sh_custom_color:spam_sentence_colors[SPAM_SUBLOOP_MAX_TIMES]




}

new generic_dmg_source_drain = -1

new pcvar_zoom,
	pcvar_exclude_bots

new global_hallucination_structs_arr[SH_MAXSLOTS+1][hallucinate_struct]

new	Float:client_position_prediction_offsets[SH_MAXSLOTS+1][SH_MAXSLOTS+1][3]
new	Float:client_velocity_prediction_multipliers[SH_MAXSLOTS+1][SH_MAXSLOTS+1]
new	Float:client_velocity_prediction_offsets[SH_MAXSLOTS+1][SH_MAXSLOTS+1][3]

new	client_sequence_prediction_offsets[SH_MAXSLOTS+1][SH_MAXSLOTS+1]

new sleep_hallucination_timer_timerstruct[init_timer_entity_struct] 
			
			= {"sleep_hallucinations_timer","sleep_hallucinations_timer_task",HALLUCINATIONS_TIMER_PERIOD,-1,-1}


public plugin_init(){

register_plugin(PLUGIN, VERSION, AUTHOR);
pcvar_zoom = create_cvar("sh_hallucination_zoom", "130")
pcvar_exclude_bots = create_cvar("sh_hallucination_no_bots", "0")


init_monitor_entity_based_global_struct(sleep_hallucination_timer_timerstruct)

register_forward(FM_AddToFullPack, "fm_Add_To_Full_Pack_pre",0)
register_forward(FM_AddToFullPack, "fm_Add_To_Full_Pack_post",1)


register_forward(FM_EmitSound, "fw_EmitSound");
register_think(DOLL_CLASSNAME,"sh_hallucination_doll_think")

init_fov_message()

}
public fm_Add_To_Full_Pack_pre(es_handle, e, ent, sick_id, flags, player, pSet)
{

	if(!sh_is_active()){

		return FMRES_IGNORED;

	}
	if(sh_is_freezetime()){
		
		return FMRES_IGNORED;
	
	}

	if(!is_user_alive(sick_id)){

		return FMRES_IGNORED;
	}

	if(!is_valid_ent(ent)){

		return FMRES_IGNORED;

	}
	if(pev_valid(ent)!=2){

		return FMRES_IGNORED;

	}
	
	static owner_id;
	
	static here_sz_classname[128]

	entity_get_string(ent,EV_SZ_classname,here_sz_classname, charsmax(here_sz_classname))

	if(equal(here_sz_classname,DOLL_CLASSNAME)){

		owner_id = entity_get_edict(ent, EV_ENT_owner)

		if(!sh_get_id_bit(sick_id, SH_USER_IS_HALLUCINATING)||(owner_id!=sick_id)){

			return FMRES_SUPERCEDE
		}
	}
	return FMRES_IGNORED;

}
public fm_Add_To_Full_Pack_post(es_handle, e, ent, sick_id, flags, player, pSet)
{

	if(!get_orig_retval() ){

		return FMRES_IGNORED;

	}
	if(!sh_is_active()){

		return FMRES_IGNORED;

	}
	if(sh_is_freezetime()){
		
		return FMRES_IGNORED;
	
	}

	if(!is_user_alive(sick_id)){

		global_hallucination_structs_arr[sick_id][user_last_think_time] = get_gametime()
		return FMRES_IGNORED;
	}
	if(!is_valid_ent(ent)){

		global_hallucination_structs_arr[sick_id][user_last_think_time] = get_gametime()
		return FMRES_IGNORED;

	}
	if(pev_valid(ent)!=2){

		global_hallucination_structs_arr[sick_id][user_last_think_time] = get_gametime()
		return FMRES_IGNORED;

	}
	

	if(global_hallucination_structs_arr[sick_id][client_position_available_bitmask]==0){

		global_hallucination_structs_arr[sick_id][user_last_think_time] = get_gametime()
		return FMRES_IGNORED;

	}
	static owner_id;

	static here_sz_classname[128]

	entity_get_string(ent,EV_SZ_classname,here_sz_classname, charsmax(here_sz_classname))

	if(equal(here_sz_classname,DOLL_CLASSNAME)){

		owner_id = entity_get_edict(ent, EV_ENT_owner)

		if(sh_get_id_bit(sick_id, SH_USER_IS_HALLUCINATING)&&(owner_id==sick_id)){

			
			static Float:the_ratio = 0.0;

			the_ratio = ((global_hallucination_structs_arr[sick_id][client_fade_phase]==phase_fade) 
											
											?
			
							(float(global_hallucination_structs_arr[sick_id][client_fade_tick_counter])
											/
										float(CUP_POURING_REGEN_CONST))

											:
			
							(1.0 - (float(global_hallucination_structs_arr[sick_id][client_fade_tick_counter]))
											/
										float(CUP_POURING_REGEN_CONST)))

			
			set_es(es_handle,ES_RenderAmt, floatround(255.0*the_ratio))
			set_es(es_handle,ES_RenderMode,kRenderTransColor )
			set_es(es_handle, ES_Solid, SOLID_SLIDEBOX)
			set_es(es_handle,ES_RenderFx, kRenderFxNone)
			
			//set_es(es_handle, ES_RenderColor, LineColors[global_hallucination_structs_arr[sick_id][user_curr_draw_color_for_dummies]] );


			set_es(es_handle, ES_Sequence, global_hallucination_structs_arr[sick_id][user_curr_sequence] );
		}


	}
	else if(is_user_connected(ent)
							&&
				sh_get_id_bit(sick_id, SH_USER_IS_HALLUCINATING)
							&&
				ExecuteHam(Ham_FVisible,sick_id,ent)){
		
		static Float:origin_here[3],
				Float:velocity_here[3],
				Float:tmp[3]


		get_es(es_handle,ES_Velocity, velocity_here)
		
		multiply_3d_vector_by_scalar(velocity_here,client_velocity_prediction_multipliers[sick_id][ent],velocity_here)
		
		multiply_3d_vector_by_scalar(client_velocity_prediction_offsets[sick_id][ent],FRAME_PERIOD(sick_id),tmp)
		add_3d_vectors(velocity_here,tmp,velocity_here)
		
		set_es(es_handle,ES_Velocity, velocity_here)
		

		get_es(es_handle,ES_Origin, origin_here)

		add_3d_vectors(origin_here,client_position_prediction_offsets[sick_id][ent],origin_here)
		
		add_3d_vectors(origin_here,velocity_here,origin_here)

		set_es(es_handle,ES_Origin, origin_here)

		
		if(Get_BitVar(global_hallucination_structs_arr[sick_id][client_position_available_bitmask],ent)){


			set_es(es_handle,ES_Sequence,global_hallucination_structs_arr[sick_id][user_curr_sequence] )
			static Float:the_ratio = 0.0;

			the_ratio = ((global_hallucination_structs_arr[sick_id][client_fade_phase]==phase_fade) 
											
											?
			
							(float(global_hallucination_structs_arr[sick_id][client_fade_tick_counter])
											/
										float(CUP_POURING_REGEN_CONST))

											:
			
							(1.0 - (float(global_hallucination_structs_arr[sick_id][client_fade_tick_counter]))
											/
										float(CUP_POURING_REGEN_CONST)))

			
			set_es(es_handle,ES_RenderAmt, floatround(255.0*the_ratio))
			set_es(es_handle,ES_RenderMode,kRenderTransColor )
			set_es(es_handle,ES_RenderFx, kRenderFxNone)
		}
	}

	global_hallucination_structs_arr[sick_id][user_last_think_time] = get_gametime()

	return FMRES_IGNORED

}

spawn_random_doll(sick_id){

	if(!is_user_alive(sick_id)){

		return -1
	}

	static ent_id;
	
	ent_id = create_entity("info_target")

	if(!is_valid_ent(ent_id)){

		return -1
	}

	entity_set_string(ent_id, EV_SZ_classname, DOLL_CLASSNAME)

	static bool:which_team =false;

	which_team = bool:generate_bool()

	entity_set_model(ent_id,which_team?(model_filename_arrays_t[team_model_index_t:generate_int(0,(sizeof model_filename_arrays_t)-1,10)])
												:
												model_filename_arrays_ct[team_model_index_ct:generate_int(0, (sizeof model_filename_arrays_ct)-1,10)])


	entity_set_edict(ent_id, EV_ENT_owner, sick_id)
	
	entity_set_int(ent_id,EV_INT_solid, SOLID_NOT)

	static Float:here_mins[3],
			Float:here_maxs[3]


	entity_get_vector(sick_id,EV_VEC_mins,here_mins)
	entity_get_vector(sick_id,EV_VEC_maxs,here_maxs)


	multiply_3d_vector_by_scalar(here_mins, 1.0, here_mins)
	multiply_3d_vector_by_scalar(here_maxs, 1.0, here_maxs)


	entity_set_vector(ent_id,EV_VEC_mins,here_mins)
	entity_set_vector(ent_id,EV_VEC_maxs,here_maxs)

	static Float:view_angles_degrees[3],
		Float:carthesian_vector_to_use[3]

	pev(sick_id, pev_v_angle, view_angles_degrees)

	view_angles_degrees[0] += (float(generate_int(-80,80,50)))
	view_angles_degrees[1] += (float(generate_int(-80,80,50)))

	carthesian_vector_to_use[0] = floatcos(view_angles_degrees[1], degrees) * 1.0
	carthesian_vector_to_use[1] = floatsin(view_angles_degrees[1], degrees) * 1.0
	carthesian_vector_to_use[2] = floatcos(view_angles_degrees[0]+90.0, degrees) * 1.0


	
	entity_set_int(ent_id, EV_INT_rendermode, kRenderTransColor);
	entity_set_int(ent_id, EV_INT_renderfx, kRenderFxFadeFast);
	

	//entity_set_vector(ent_id, EV_VEC_rendercolor, global_hallucination_structs_arr[sick_id][user_render_color]);

	entity_set_int(ent_id, EV_INT_sequence,
				global_hallucination_structs_arr[sick_id][user_curr_sequence])

	put_object_on_wall_from_aimer(sick_id,ent_id,here_mins, here_maxs,_,true,carthesian_vector_to_use,
	
							float(generate_int(140,1000, 100)),
							IGNORE_MONSTERS)



	entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + HALLUCINATION_DOLL_LIFE)

	return ent_id

}

public sh_round_end(){


	remove_entity_name(DOLL_CLASSNAME)


}
public sh_round_new(){


	remove_entity_name(DOLL_CLASSNAME)


}

public plugin_cfg(){

	generic_dmg_source_drain = get_weapon_id_for_generic_dmg_source(SH_NEW_DMG_DRAIN)
}
public sh_hallucination_doll_think(ent_id){

	if(!is_valid_ent(ent_id)){

		return PLUGIN_CONTINUE
	}


	remove_entity_safe(ent_id)

	return PLUGIN_CONTINUE

	


}
public sleep_hallucinations_timer_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + HALLUCINATIONS_TIMER_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + HALLUCINATIONS_TIMER_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]

		if(!sh_get_id_bit(id, SH_USER_IS_HALLUCINATING)){

			continue
		
		}

		if (!is_user_alive(id)){

			sh_assign_id_bit(id, SH_USER_IS_HALLUCINATING, false)
			continue
		}

		if((global_hallucination_structs_arr[id][time_remaining]>0.0)){
			global_hallucination_structs_arr[id][time_remaining] =

					max_macro(global_hallucination_structs_arr[id][time_remaining]-HALLUCINATIONS_TIMER_PERIOD,0.0)

			

			if(floatround(global_hallucination_structs_arr[id][user_degen_pct]*100.0) > 0){
				sh_extra_damage(id,global_hallucination_structs_arr[id][user_attacker],floatround(
									float(get_user_health(id))*
									global_hallucination_structs_arr[id][user_degen_pct]),
								_,
								SH_DMG_NORM,
								_,_,_,
								SH_NEW_DMG_DRAIN,
								generic_dmg_source_drain)
				

			}

			if((cvar_val(num,pcvar_exclude_bots)<=0)||!is_user_bot(id)){


				/*

				static sh_custom_color:curr_color = enum_zero,
						sentence_id = 0
				for(new i = 0; i< SPAM_SUBLOOP_MAX_TIMES; i++){

					curr_color = global_hallucination_structs_arr[id][spam_sentence_colors][i]
					sentence_id = global_hallucination_structs_arr[id][spam_sentence_ids][i]

					set_dhudmessage(LineColors[curr_color][0],LineColors[curr_color][1],LineColors[curr_color][2],generate_float(0.1,0.99),generate_float(0.1,0.99),
									1,SPAM_LINGER,SPAM_LINGER,0.1,SPAM_LINGER)

					show_dhudmessage(id, "%s",spam_sentences[sentence_id])

				}*/
				if(global_hallucination_structs_arr[id][next_render_change_counter]<=0){
					

					if(DEBUG){

						sh_chat_message(id,_,"Render change!")
						sh_chat_message(id,_,"Prev sequence is: %d",global_hallucination_structs_arr[id][user_curr_sequence])
						sh_chat_message(id,_,"Prev Color Vector is: %d",global_hallucination_structs_arr[id][user_curr_sequence])
						print_vector(global_hallucination_structs_arr[id][user_render_color],id)
					}

					//global_hallucination_structs_arr[id][user_curr_draw_color_for_dummies] = sh_custom_color:generate_int(_:enum_zero,_:sh_custom_color-1,23)
				
					//IVecFVec(LineColors[global_hallucination_structs_arr[id][user_curr_draw_color_for_dummies]],
										//			global_hallucination_structs_arr[id][user_render_color])



					global_hallucination_structs_arr[id][user_curr_sequence] = generate_int(0,NUM_SEQUENCES_VANILLA_PLAYER_MODELS-1,20)

					global_hallucination_structs_arr[id][next_render_change_counter] = RENDER_CHANGE_COUNTER
				
					


					if(DEBUG){

						sh_chat_message(id,_,"Curr sequence is: %d",global_hallucination_structs_arr[id][user_curr_sequence])
						sh_chat_message(id,_,"Curr Color Vector is: %d",global_hallucination_structs_arr[id][user_curr_sequence])
						print_vector(global_hallucination_structs_arr[id][user_render_color],id)
					}


				}

				if(global_hallucination_structs_arr[id][next_predict_regenerate_counter]<=0){
					
					static player_array_here[SH_MAXSLOTS], num_players_here,l
					get_players(player_array_here,num_players_here,"ah")


					if(DEBUG){

						sh_chat_message(id,_,"Prediction vector change!")
					}

					for(new k=0;k<num_players_here;k++){

						l = player_array_here[k]


						UnSet_BitVar(global_hallucination_structs_arr[id][client_position_available_bitmask],l)

						if(pev_valid(l)!=2){

							continue
						}

						if(!is_valid_ent(l)){

							continue

						}

						if(!ExecuteHam(Ham_FVisible,id,l)){
							
							continue

						}
						for(new m = 0; m< 3; m++){

							client_position_prediction_offsets[id][l][m] = float(generate_int(-80,80,60))
							client_velocity_prediction_offsets[id][l][m] = float(generate_int(-600,600,60))
								

						}

						client_velocity_prediction_multipliers[id][l] = float(generate_int(-100,100,60))*0.025

						client_sequence_prediction_offsets[id][l] = generate_int(0,NUM_SEQUENCES_VANILLA_PLAYER_MODELS-1,20)
						
						Set_BitVar(global_hallucination_structs_arr[id][client_position_available_bitmask],l)

						

					}

					global_hallucination_structs_arr[id][next_predict_regenerate_counter] = PREDICT_CHANGE_COUNTER
				}
				
				global_hallucination_structs_arr[id][next_predict_regenerate_counter]-= ((global_hallucination_structs_arr[id][next_predict_regenerate_counter]>0) ? 1:0)
				
				global_hallucination_structs_arr[id][next_render_change_counter]-= ((global_hallucination_structs_arr[id][next_render_change_counter]>0) ? 1:0)
				

				spawn_random_doll(id)
				
				if(global_hallucination_structs_arr[id][client_fade_tick_counter]>0){

				
					global_hallucination_structs_arr[id][client_fade_tick_counter]--
				
				}
				else{

					global_hallucination_structs_arr[id][client_fade_phase] =
					
									((global_hallucination_structs_arr[id][client_fade_phase]+enum_one)%(any:2))
					
					global_hallucination_structs_arr[id][client_fade_tick_counter] = CUP_POURING_REGEN_CONST

				}
				if(global_hallucination_structs_arr[id][client_sound_tick_counter]>0){

					global_hallucination_structs_arr[id][client_sound_tick_counter]--
				}
				else{

					
					global_hallucination_structs_arr[id][client_sound_tick_counter] = SOUND_TICK_CONST
					engfunc(EngFunc_EmitSound, id,CHAN_VOICE,NOISE,VOL_NORM,ATTN_NORM, 0, PITCH_NORM);

				}
				 
			}
		}
		else{

			unhallucinate_user(id)
		}


	
	}
	

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + HALLUCINATIONS_TIMER_PERIOD)
	return PLUGIN_CONTINUE


}
//----------------------------------------------------------------------------------------------
public fw_EmitSound(id, channel, const sample[], Float:volume, Float:attn, flags, pitch)
{
	if ( !is_user_alive(id) ||(channel!=CHAN_VOICE)|| !sh_is_active() || !sh_get_id_bit(id, SH_USER_IS_HALLUCINATING) ){
		return FMRES_IGNORED;
	}
	if(!equal(sample,NOISE)){
		
		

		return FMRES_SUPERCEDE
	}
	
	return FMRES_IGNORED;
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	
	unhallucinate_user(id)
	
}
public plugin_natives(){


	register_native("sh_hallucinate_user","_sh_hallucinate_user");
	register_native("sh_unhallucinate_user","_sh_unhallucinate_user");

}
public _sh_hallucinate_user(iPlugin,iParams){

	static user;
	user=get_param(1)
	if ( !sh_is_active() ||!is_user_alive(user)){

		return
	}

	if(!sh_get_id_bit(user,SH_USER_IS_HALLUCINATING)){
		static attacker,
			Float:the_time,
			Float:degen_hp_pct,
			heroID

		attacker=get_param(2)
		the_time = get_param_f(3)
		degen_hp_pct = get_param_f(4)
		heroID = get_param(5)
		
		if((user==attacker)){
			if(user&&CAN_SELF_HALLUCINATE){

				hallucinate_user(user,attacker, the_time, degen_hp_pct, heroID)
			}
		}
		else{
			
			hallucinate_user(user,attacker, the_time, degen_hp_pct, heroID)
		}
	}



}
public plugin_precache(){

	num_spam_sentences = count_null_terminated_string_array(spam_sentences,
															"Hallucinate murmur",
															"Sentence",
															DEBUG)
	precache_player_models(DEBUG>0)

	engfunc(EngFunc_PrecacheSound,NOISE)

}

public _sh_unhallucinate_user(iPlugin,iParams){

	new user=get_param(1)
	
	unhallucinate_user(user)




}

hallucinate_user(id,attacker, Float:the_time, Float:degen_hp_pct = 0.15, heroID){
	if ( !sh_is_active() ||!is_user_alive(id)||!is_user_alive(attacker)) return

	global_hallucination_structs_arr[id][user_initial_time] = the_time

	global_hallucination_structs_arr[id][user_attacker] = attacker
	global_hallucination_structs_arr[id][hero_id] = heroID
	global_hallucination_structs_arr[id][user_degen_pct] = degen_hp_pct

	global_hallucination_structs_arr[id][next_render_change_counter] = 0
	global_hallucination_structs_arr[id][next_predict_regenerate_counter] = 0

	global_hallucination_structs_arr[id][client_fade_phase] = enum_zero
	global_hallucination_structs_arr[id][client_fade_tick_counter] = CUP_POURING_REGEN_CONST
	global_hallucination_structs_arr[id][client_sound_tick_counter] = SOUND_TICK_CONST
	global_hallucination_structs_arr[id][user_last_think_time] = get_gametime()

	



	for(new i = 0; i< SPAM_SUBLOOP_MAX_TIMES ; i++){

		global_hallucination_structs_arr[id][spam_sentence_ids][i] = generate_int(0,num_spam_sentences-1,23)
		global_hallucination_structs_arr[id][spam_sentence_colors][i] = sh_custom_color:generate_int(_:enum_zero,_:sh_custom_color-1,23)


	}

	send_fov_message(id,cvar_val(num, pcvar_zoom))

	global_hallucination_structs_arr[id][time_remaining] = the_time


	sh_assign_id_bit(id,SH_USER_IS_HALLUCINATING,true)




}
unhallucinate_user(id){
	if ( !sh_is_active() ||!is_user_connected(id)) return


	if(sh_get_id_bit(id,SH_USER_IS_HALLUCINATING)){


		emit_sound(id,CHAN_VOICE,NOISE,VOL_NORM,ATTN_NORM,SND_STOP,PITCH_NORM)
		
		send_fov_message(id)

		sh_assign_id_bit(id,SH_USER_IS_HALLUCINATING,false)
	}
}
public sh_client_death(id){
	
	
	unhallucinate_user(id)	
}