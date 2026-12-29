
new const SUBMERSION_DEBUG = 0

public remove_freeze_fields_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(field_ent)){

		return
	}
	//oh my days...
	if(pev_valid(field_ent)!=2){

		return

	}
	static submersion_score;
	submersion_score = entity_submersion_score(field_ent, CONTENTS_WATER)
	if(submersion_score>0){

		static Float:the_submersion_damage;

		the_submersion_damage = float(submersion_score)*30.0

		if(SUBMERSION_DEBUG>0){

			server_print("This water vulnerable field had a submersion score of %d and will receive %0.7f damage!^n",
									submersion_score,
									the_submersion_damage)
		}

		ExecuteHamB(Ham_TakeDamage, field_ent, field_ent, 0, the_submersion_damage, 0);

		return

	}
	static Float:the_effect_radius

	the_effect_radius = entity_get_float(field_ent, EV_FL_fuser2)

	make_fire(field_ent,the_effect_radius/2.0,(1|2))

	static entlist[33];
	new numfound = find_sphere_class(field_ent,EFFECT_FIELD_CLASSNAME,
					the_effect_radius,
					entlist,
					charsmax(entlist));

	static Float:floated_size;


	floated_size = float(entity_get_int(field_ent, EV_INT_iuser3))

	static num_affected = 0;

	num_affected = 0

	for( new i= 0;(i< numfound);i++){

		new eid = entlist[i];

		//oh my days...
		if(pev_valid(field_ent)!=2){

			return

		}

		if( !is_valid_ent(eid) ) continue
		
		if(!ExecuteHam( Ham_FVisible,field_ent,eid)){
			
			continue

		}


		static sh_grenade_type:the_gren_type_looped = enum_zero;
		
		the_gren_type_looped = sh_grenade_type:entity_get_int(eid,EV_INT_iuser1)

		if(the_gren_type_looped == GREN_FREEZE){
			
			static eid_owner
				
			eid_owner = entity_get_edict(eid,EV_ENT_owner)

			if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
								&&
				sh_clients_are_same_team(eid_owner,owner_ent)){
					
				continue

			}
			num_affected++
			ExecuteHamB(Ham_TakeDamage, eid, field_ent, eid_owner, floated_size*30.0, 0);
			continue
		}

	}


	if(num_affected>0){

		emit_sound(field_ent,CHAN_BODY, GENERIC_FIRE_EXTINGUISH_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
	}


	explosion_custom_entity(field_ent,the_effect_radius,floated_size*30.0,FLORA_FIELD_CLASSNAME,_,explosion_sfx_show_nothing,_,_,true)

	explosion_custom_entity(field_ent,the_effect_radius,floated_size*30.0,"func_breakable",_,explosion_sfx_show_nothing)

}


public remove_fire_grenade_field_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){


	if(!is_valid_ent(field_ent)){

		return
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(field_ent, EV_FL_fuser2)


	static Float:floated_size;

	floated_size = float(entity_get_int(field_ent, EV_INT_iuser3))

	static entlist[33];
	new numfound = find_sphere_class(field_ent,EFFECT_FIELD_CLASSNAME,
					the_effect_radius,
					entlist,
					charsmax(entlist));
	
	static num_affected;
	
	num_affected = 0

	for( new i= 0;(i< numfound);i++){

		new eid = entlist[i];
		if( !is_valid_ent(eid) ) continue
		
		//oh my days...
		if(pev_valid(field_ent)!=2){

			return

		}
		if(!ExecuteHam( Ham_FVisible,field_ent,eid)){
			
			continue

		}


		static sh_grenade_type:the_gren_type_looped = enum_zero

		

		the_gren_type_looped = sh_grenade_type:entity_get_int(eid,EV_INT_iuser1)

		if((the_gren_type_looped == GREN_MOLLY)){
			static eid_owner
				
			eid_owner = entity_get_edict(eid,EV_ENT_owner)

			if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
								&&
				sh_clients_are_same_team(eid_owner,owner_ent)){
					
				continue

			}

			
			
			num_affected++
			ExecuteHamB(Ham_TakeDamage, eid, field_ent, eid_owner, floated_size*30.0, 0);
			continue
		}

	}

	if(num_affected>0){

		emit_sound(field_ent,CHAN_BODY, GENERIC_FIRE_EXTINGUISH_SOUND,
									VOL_NORM,
									ATTN_NORM,
									0,
									PITCH_NORM)
	}


	static entlist_2[33];
	new numfound_2 = find_sphere_class(field_ent,FLORA_FIELD_CLASSNAME,
					the_effect_radius,
					entlist_2,
					charsmax(entlist_2));
	
	static num_healed;

	num_healed = 0

	for( new j= 0;(j< numfound_2);j++){

		new eid_2 = entlist_2[j];


		if( !is_valid_ent(eid_2) ) continue
		
		//oh my days...
		if(pev_valid(field_ent)!=2){

			return

		}
		if(!ExecuteHam( Ham_FVisible,field_ent,eid_2)){
			
			continue

		}
		static eid_owner
				
		eid_owner = entity_get_edict(eid_2,EV_ENT_owner)

		if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
							&&
			sh_clients_are_same_team(eid_owner,owner_ent)){
				
			continue

		}
		ExecuteHamB(Ham_TakeHealth, eid_2, floated_size*30.0, 0);
		num_healed++
	}


	if(num_healed>0){

		emit_sound(field_ent,CHAN_BODY, GENERIC_HEALTH_PICKUP_SOUND,
									VOL_NORM,
									ATTN_NORM,
									0,
									PITCH_NORM)
	}

}



public produce_grenade_field_create_sound_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(field_ent)){

		return PLUGIN_CONTINUE
	}
	if(sh_grenade_structs_arr[the_gren_type][has_create_sound]){
		emit_sound(field_ent,CHAN_BODY, sh_grenade_structs_arr[the_gren_type][create_sound_filename],
												VOL_NORM,
												ATTN_NORM,
												0,
												PITCH_NORM)
	}
	return PLUGIN_CONTINUE
}
public cause_grenade_effect_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(field_ent)){

		return PLUGIN_CONTINUE
	}
	static field_size_here;

	field_size_here = entity_get_int(field_ent, EV_INT_iuser3)
	grenade_apply_radius_effect(field_ent,owner_ent,the_gren_type,field_size_here)
	return PLUGIN_CONTINUE
}



public custom_grenade_post_launch_callback(Ent, id, Float:Velocity[3], &bool:modified_speed_flag){


	if(!is_valid_ent(Ent)){

		return
	}
	if(!is_user_alive(id)){

		return
		
	}
	static sh_grenade_type:the_type

	the_type = curr_grenade_charge[id][the_grenade_type]

	reset_user_grenade_type_cooldown(id, the_type, bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id))

	custom_grenade_cooldown[id] = CUSTOM_GRENADE_COOLDOWN_TIME *(bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id)?
																						
																						cvar_val(float, pcvar_lancirano_cooldown_time_mult)
																											:
																											1.0) 
	/*

	set grenade type!

	Its iuser3!

	*/

	set_pev(Ent, pev_iuser3,_:the_type)

	new my_weapon_ids:the_wpn_gren_id = sh_grenade_structs_arr[the_type][sh_grenade_weapon_classid]

	static bool:was_user_lancirano,
			bool:did_user_stay_lancirano,
			bool:user_unlanciranoed;

	was_user_lancirano = USER_IS_LANCIRANO_ON_CURRENT_NADE(id);

	grenade_flags_and_fields[Ent][has_touched_a_player] = false
	grenade_flags_and_fields[Ent][bounces_left] = GRENADE_BOUNCE_MAX_TIMES
	grenade_flags_and_fields[Ent][was_lancirano] = was_user_lancirano
	grenade_flags_and_fields[Ent][lancirano_fuse] = calculate_lancirano_fuse(id,the_type)
	grenade_flags_and_fields[Ent][insta_player_decision] = sh_grenade_structs_arr[the_type][should_insta_on_player_touch]
	grenade_flags_and_fields[Ent][insta_world_decision] = sh_grenade_structs_arr[the_type][should_insta_on_world]

	emit_sound(id, CHAN_WEAPON, !was_user_lancirano?THROWABLE_LAUNCH_SFX:LANCIRANO_SOUND, VOL_NORM, ATTN_NORM, 0, was_user_lancirano
																																		?
																															calculate_ratioed_pitch(calculate_charge_ratio(id,the_type),35,180)
																																		:
																																	PITCH_NORM)

	gren_trail_fx(Ent,the_type)

	//set curr grenade touched wall -> 0 as a start
	//set prev grenade touched wall -> 0 as a start

	set_pev(Ent, pev_iuser1,0)
	set_pev(Ent, pev_iuser2,0)

	entity_set_float(Ent, EV_FL_fuser2, sh_grenade_structs_arr[the_type][blast_radius])
	curr_grenade_ammo[id][the_type]=max(0,curr_grenade_ammo[id][the_type]-1)

	if(was_user_lancirano){

		user_lancirano_nades_count[id][the_type]=max(0,user_lancirano_nades_count[id][the_type]-1)

	}

	did_user_stay_lancirano=bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id)

	user_unlanciranoed = (was_user_lancirano&&!did_user_stay_lancirano)

	new prev_vanilla_ammo=
		cs_get_user_bpammo(id,
		the_wpn_gren_id)


	cs_set_user_bpammo(id,the_wpn_gren_id,
		prev_vanilla_ammo-1)

	if(curr_grenade_ammo[id][the_type]<=0)
	{
		
		if(!is_user_bot(id)){
			client_print(id, print_center, "You are out of %s grenades.",
									sh_grenade_structs_arr[the_type][sh_grenade_name])
		}
		if(!switch_grenade_logic(id, the_wpn_gren_id)&&user_has_weapon(id, CSW_KNIFE)){

			sh_switch_weapon(id, CSW_KNIFE)
		}
		
	}
	else{
		if(!is_user_bot(id)){
			client_print(id, print_center, "You have %d %s grenades left.",
									get_custom_grenade_ammo(id,the_type),
									sh_grenade_structs_arr[the_type][sh_grenade_name])
		}

		if(task_exists(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)){
			
			remove_task(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)
		
		}
		
		//update the model only when necessary
		if(user_unlanciranoed){

			put_lancirano_model_on_user(id)
		}

		uncharge_user_primitive(id, user_unlanciranoed?(cs_grenade_deploy):cs_grenade_throw)

		static any:parm[1];
		parm[0] = cs_grenade_idle
		set_task(1.0,"play_animation_taskid",id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID,parm,sizeof(parm))


	}

}

