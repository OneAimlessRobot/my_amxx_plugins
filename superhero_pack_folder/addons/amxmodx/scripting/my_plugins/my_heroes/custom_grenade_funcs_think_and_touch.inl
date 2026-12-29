
new const GRENADE_FIELD_DEBUG = 0
public sh_grenade_think(id_grenade){

if ( !pev_valid(id_grenade) ) return

new owner=pev(id_grenade, pev_owner);

if(!is_user_connected(owner)){
	remove_entity_safe(id_grenade)
	return
}
static bool:prev_touched_wall,
		bool:curr_touched_wall,
		sh_grenade_type:the_type 

//get grenade type!
the_type = sh_grenade_type:pev(id_grenade, pev_iuser3)

if(the_type<=sh_grenade_type:0){


	remove_entity_safe(id_grenade)
	return

}

//get touched wall state of grenade


prev_touched_wall = bool:pev(id_grenade, pev_iuser2)
curr_touched_wall = bool:pev(id_grenade, pev_iuser1)
set_pev(id_grenade, pev_iuser2, _:curr_touched_wall)

if(!curr_touched_wall){

/*
if we havent touched a wall
keep waiting for the flag to be set by the touch hook
for the fuse to activate
*/

/*
also they follow air drag logic now. neat

*/
if(H_E_A_V_Y__DEBUG){

	static Float:velocity[3]
	entity_get_vector(id_grenade,EV_VEC_velocity, velocity)
	server_print("This grenade currently travels at %0.2f speed!",vector_length_var(velocity,3))

}
if(AIR_DRAG_FOR_NADES_ENABLED>0){

	projectile_air_drag_update_speed(id_grenade,
			GRENADE_PROJECTILE_DRAG_CONST,
			GRENADE_PROJECTILE_GRAVITY_MULT,
			GRENADE_PROJECTILE_PHYS_UPDATE_TIME)

}

if(grenade_flags_and_fields[id_grenade][was_lancirano]){
	orient_entity_with_move_vector(id_grenade)
}
set_pev(id_grenade, pev_nextthink,get_gametime() + GRENADE_REAL_THINK_TIME)
return


}
static bool:will_insta_if_wall = false,
		bool:will_insta_if_player = false,
		bool:will_insta = false



will_insta_if_wall = (
	
						(
							grenade_flags_and_fields[id_grenade][insta_world_decision]==insta_always)

												||
							(grenade_flags_and_fields[id_grenade][was_lancirano] 
												&&
												
								(grenade_flags_and_fields[id_grenade][insta_world_decision] == insta_if_lancirano))
						
						)


will_insta_if_player = (
	
						(
							grenade_flags_and_fields[id_grenade][insta_player_decision]==insta_always)

												||
							(grenade_flags_and_fields[id_grenade][was_lancirano] 
												&&
												
								(grenade_flags_and_fields[id_grenade][insta_player_decision] == insta_if_lancirano))
						
						)

will_insta = (grenade_flags_and_fields[id_grenade][has_touched_a_player]?
					will_insta_if_player
							:
					will_insta_if_wall)
			


if(!prev_touched_wall&&!will_insta){

	if(DEBUG){

		server_print("are we lancirano? %s^n",grenade_flags_and_fields[id_grenade][was_lancirano]?"yes!":"No...")

		if(grenade_flags_and_fields[id_grenade][was_lancirano]){

			
			server_print("We are. Our lancirano fuse is...? %0.7f^n",grenade_flags_and_fields[id_grenade][lancirano_fuse])


		}
	}
	set_pev(id_grenade, pev_nextthink,
		get_gametime()+ (grenade_flags_and_fields[id_grenade][was_lancirano]
		
														?
		
										grenade_flags_and_fields[id_grenade][lancirano_fuse]
														:
												
										sh_grenade_structs_arr[the_type][after_touch_fuse]))
	return

}
static Float:fl_vExplodeAt[3]
pev(id_grenade, pev_origin, fl_vExplodeAt)

big_gun_shot_decal(fl_vExplodeAt,
			floatround(sh_grenade_structs_arr[the_type][blast_radius]))


/*
lets us decide

on whether or not

to proceed with individual fx stuff

*/
new bool:result_neutral_fx= gren_effect_neutral(id_grenade,the_type,fl_vExplodeAt)

/*

if not we exit early!

*/

if(!result_neutral_fx){
	remove_entity_safe(id_grenade)
	return


}
if(grenade_type_should_spawn_field(the_type)){


	spawn_grenade_entity_field(owner,fl_vExplodeAt,the_type)
}
else{
	grenade_apply_radius_effect(id_grenade,owner,the_type)
}

remove_entity_safe(id_grenade)

}

public sh_grenade_touch_things(pToucher, pTouched)
{
	
	
	if(!pev_valid(pToucher)) return PLUGIN_CONTINUE

	if(grenade_flags_and_fields[pToucher][bounces_left]<=0){
	
		 return PLUGIN_CONTINUE
	
	}

	if(pev_valid(pTouched)){

		if(is_user_alive(pTouched)){

			if(!grenade_flags_and_fields[pToucher][has_touched_a_player]){
				grenade_flags_and_fields[pToucher][has_touched_a_player] = true
			}
			else{
				return PLUGIN_CONTINUE
			}
	
		}
	}
	

	if(pev(pToucher, pev_iuser1)<=0){

		set_pev(pToucher, pev_iuser1,1)
	}
	static Float:velocity[3]
	pev(pToucher, pev_velocity ,velocity)
	if(vector_length_var(velocity,3)> 50.0){

		if(!is_user_alive(pTouched)){
			emit_sound(pToucher, CHAN_WEAPON, CUSTOM_GRENADE_BOUNCE_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		}

		velocity[0]*=0.33
		velocity[1]*=0.33
		velocity[2]*=0.33
		set_pev(pToucher, pev_velocity ,velocity)


	}
	
	if(grenade_flags_and_fields[pToucher][bounces_left]>0){
		grenade_flags_and_fields[pToucher][bounces_left]--
	}

	return PLUGIN_CONTINUE
}



public sh_effect_field_think(field_ent){

	if(!is_valid_ent(field_ent)){

		return PLUGIN_CONTINUE
	}

	static sh_grenade_type:the_gren_type = enum_zero;
	
	the_gren_type = sh_grenade_type:entity_get_int(field_ent,EV_INT_iuser1)

	if(!sh_grenade_structs_arr[the_gren_type][create_effect_field]){

		remove_entity_safe(field_ent)
		return PLUGIN_CONTINUE

	}

	if((sh_grenade_structs_arr[the_gren_type][effect_field_duration] <
		sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_think_period]<=0.0)
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_duration]<=0.0)){

		remove_entity_safe(field_ent)

		return PLUGIN_CONTINUE


	}
	static owner_ent = -1

	owner_ent = -1

	owner_ent = entity_get_edict(field_ent, EV_ENT_owner)

	if(!is_user_connected(owner_ent)){

		remove_entity_safe(field_ent)

		return PLUGIN_CONTINUE

	}

	static Float:remaining_time = 0.0,
		Float:current_health,
		Float:floated_size;

	remaining_time = 0.0

	floated_size = float(entity_get_int(field_ent, EV_INT_iuser3))

	
	remaining_time = entity_get_float(field_ent, EV_FL_fuser1)


	current_health 	= entity_get_float(field_ent, EV_FL_health)

	if((remaining_time<=0.0)||(current_health<=GRENADE_FIELD_HEALTH_BUFF)){


		suck_in_fx(field_ent,0)

		remove_entity_safe(field_ent)

		return PLUGIN_CONTINUE

	}

	if((pev(field_ent,pev_flags)&FL_INGROUND2)){
	
		static Float:origin_field[3]


		entity_get_vector(field_ent, EV_VEC_origin, origin_field)
		
		origin_field[2] -= (FIELD_BBOX_SIZE)

		new bool:result_neutral_fx= gren_effect_neutral(field_ent,the_gren_type,origin_field,false)

		if(!result_neutral_fx){
			

			remove_entity_safe(field_ent)

			return PLUGIN_CONTINUE

		}
		if(sh_grenade_structs_arr[the_gren_type][has_drone_sound]){

			emit_sound(field_ent, CHAN_BODY, sh_grenade_structs_arr[the_gren_type][drone_sound_filename],
												VOL_NORM,
												ATTN_NORM,
												0,
												PITCH_NORM)
			
		}
		grenade_apply_radius_effect(field_ent,
											owner_ent,
											the_gren_type,
											entity_get_int(field_ent, EV_INT_iuser3))
		
		if(sh_grenade_structs_arr[the_gren_type][think_callback_id]>=0){

			callfunc_begin_i(sh_grenade_structs_arr[the_gren_type][think_callback_id])
			callfunc_push_int(field_ent)
			callfunc_push_int(owner_ent)
			callfunc_push_int(the_gren_type)
			callfunc_end()

		}

		if(GRENADE_FIELD_DEBUG){
			draw_bbox(field_ent,0)
		}
		
		//is field maxxed out yet
		static bool:is_maxxed_out;

		is_maxxed_out = ((entity_get_int(field_ent,EV_INT_iuser4))>0)
		
		if(sh_grenade_structs_arr[the_gren_type][fields_are_mergeable]&&!is_maxxed_out){
			if(!is_valid_ent(field_flags_and_fields[field_ent][will_merge_with_entity_id])){

				static the_ent_we_could_merge_with;
				
				the_ent_we_could_merge_with = look_for_field_to_merge_with(field_ent,the_gren_type)
				
				field_flags_and_fields[field_ent][will_merge_with_entity_id] = 
						is_valid_ent(the_ent_we_could_merge_with)?(the_ent_we_could_merge_with):-1

			
			}
			else if(!ent_about_to_die(field_flags_and_fields[field_ent][will_merge_with_entity_id])){

				form_merged_fields(owner_ent,field_flags_and_fields[field_ent][will_merge_with_entity_id],field_ent)


				emit_sound(field_ent,CHAN_WEAPON,FIELD_JOIN_SFX, VOL_NORM,ATTN_NORM,0,PITCH_NORM)

				suck_in_fx(field_flags_and_fields[field_ent][will_merge_with_entity_id],0)

				remove_entity_safe(field_flags_and_fields[field_ent][will_merge_with_entity_id])


				field_flags_and_fields[field_ent][will_merge_with_entity_id] = -1
				

				entity_set_float(field_ent, EV_FL_fuser1, max_macro(0.0,remaining_time + (3.0*floated_size*sh_grenade_structs_arr[the_gren_type][effect_field_think_period])))


				entity_set_float(field_ent, EV_FL_nextthink, get_gametime() + (4.0*floated_size*sh_grenade_structs_arr[the_gren_type][effect_field_think_period]))

				return PLUGIN_CONTINUE
			}
		}

		
	}

	entity_set_float(field_ent, EV_FL_fuser1, max_macro(0.0,remaining_time - floated_size*sh_grenade_structs_arr[the_gren_type][effect_field_think_period]))


	entity_set_float(field_ent, EV_FL_nextthink, get_gametime() + floated_size*sh_grenade_structs_arr[the_gren_type][effect_field_think_period])

	return PLUGIN_CONTINUE
	
}