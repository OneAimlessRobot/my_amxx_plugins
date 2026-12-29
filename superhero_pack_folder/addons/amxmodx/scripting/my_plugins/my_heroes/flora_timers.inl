
public flora_checks(entity_id){



	if(!is_valid_ent(entity_id)){
		
		return PLUGIN_CONTINUE
	
	}


	if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
		return PLUGIN_CONTINUE

	}

	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
		return PLUGIN_CONTINUE
	}

	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]
		

		if(!sh_get_user_has_hero(id,gHeroID)) continue
		

		
		if(g_flora_field_cooldown[id]>0.0){
		
			g_flora_field_cooldown[id] =  max_macro(0.0, g_flora_field_cooldown[id]  - FLORA_CHARGE_PERIOD)
		
		}
		
		floatround(cvar_val(float,pcvar_field_cooldown))

		
		g_prev_flora_button[id]=g_curr_flora_button[id]
		static button;
		button = entity_get_int(id,EV_INT_button);
		g_curr_flora_button[id]=button;

		Assign_BitVar(g_prev_flora_noclip_mask,id,Get_BitVar(g_curr_flora_noclip_mask,id));
		

		static is_on_the_ground,
			bool:is_crouched
		
		
		is_on_the_ground = (entity_get_int( id, EV_INT_flags ) & FL_ONGROUND  )

		is_crouched = bool:(g_curr_flora_button[id] & IN_DUCK )
		
		if((!is_on_the_ground&&!Get_BitVar(g_curr_flora_noclip_mask,id))){
			g_flora_sheltered_value[id]=enum_zero;
			apply_cloak(id)
			continue
		}
		
		g_flora_prev_sheltered_value[id]=g_flora_sheltered_value[id]
		
		static field_id,
			flora_sheltered_values:flora_sheltered_value;
		
		flora_sheltered_value = is_flora_user_in_owned_field(id,field_id,is_crouched)
		
		g_flora_sheltered_value[id]=flora_sheltered_value;
		

		static bool:did_we_get_stuck;
		
		did_we_get_stuck = false
		
		if(Get_BitVar(g_curr_flora_noclip_mask,id)){
			static Float:player_origin[3]
			
			static the_ent_we_got_stuck_on;
			
			the_ent_we_got_stuck_on = 0
			
			entity_get_vector(id,EV_VEC_origin,player_origin)
			
			/*

			she doesnt like free air. free air == stuck for her

			also lets cut her some slack if the round just started

			*/
			did_we_get_stuck=sh_hull_vacant(id,player_origin,HULL_HUMAN,the_ent_we_got_stuck_on)
			if(did_we_get_stuck){
				unoclip_flora(id)
				if(Get_BitVar(cut_her_some_slack_start_of_round_mask,id)||(g_flora_sheltered_value[id]>OUTSIDE)){
					
					if((g_flora_sheltered_value[id]<=OUTSIDE)){
					
						//the slack has been cut
					
						Assign_BitVar(cut_her_some_slack_start_of_round_mask,id, false_for_macro)
					
						sh_chat_message(id, gHeroID, "We cut you some slack due to being at round start")
					
					}
				}
				else if((g_flora_sheltered_value[id]<=OUTSIDE)){
					sh_chat_message(id, gHeroID, "You got stuck on furniture. You shall get punished.")
					
					static Float:max_distance,
						Float:the_distance=999999.0,
						field_id_nearest
					
					max_distance = cvar_val(float,pcvar_flora_teleport_reach_max_distance),
					
					the_distance = 999999.0,
					
					field_id_nearest = find_next_nearest_flora_field(id,_,the_distance);

					if(is_valid_ent(field_id_nearest)){
						the_distance = entity_range(field_id_nearest,id)
					}
					else{
						the_distance= max_distance
						
					}
					static Float:distance_ratio;
					
					distance_ratio = clamp_macro((the_distance/max_distance),0.01,cvar_val(float, pcvar_bad_resurface_dmg_penalty_max_hp_ratio))

					flora_damage_code_reduction(id,distance_ratio)
					apply_cloak(id)
					continue
				}
			}
			else if(user_has_weapon(id, CSW_KNIFE)&&(get_user_weapon(id)!=CSW_KNIFE)){
				sh_switch_weapon(id,CSW_KNIFE)
			}
		}
		
		if(g_flora_curr_inside[id]!=field_id){
			if(Get_BitVar(g_curr_flora_noclip_mask,id)){


			}
			g_flora_curr_dmg_mult[id]= ((g_flora_sheltered_value[id]>enum_zero?1.0:0.0))
							*floatpower(
							cvar_val(float,pcvar_flora_field_heal_mult),
							float(_:((Get_BitVar(g_curr_flora_noclip_mask,id)?DUNGEON_DWELLER:g_flora_sheltered_value[id])-enum_one)))
							

			g_flora_prev_inside[id]=g_flora_curr_inside[id]
			g_flora_curr_inside[id]=g_flora_sheltered_value[id]<=OUTSIDE?-1:field_id
		}

		g_flora_dmg_color[id]=flora_damage_colors[g_flora_sheltered_value[id]]
		
		
		/*
		
		if she isnt sheltered, only noclip controls invisibility
		
		*/
		
		if((g_flora_sheltered_value[id]<SHELTERED)){
			apply_cloak(id)
			continue
		}
		
		
		/*

		if (all this crap), make her noclip
		forcing her to uncrouch first
		as to maintain maxspeed

		*/

		if((g_curr_flora_button[id] & IN_RELOAD)&&
			(get_user_weapon(id)==CSW_KNIFE)&&
			!Get_BitVar(g_prev_flora_noclip_mask,id)&&
			!did_we_get_stuck&&
			is_crouched){
			

			static flags;
			flags = entity_get_int(id,EV_INT_flags)
			flags&= (~FL_DUCKING)
			entity_set_int(id,EV_INT_flags,flags)

			emit_sound(id,CHAN_BODY, FIELD_DIG_SOUND, VOL_NORM, ATTN_NONE, 0, 70)
			
			noclip_flora(id)

		}
		/*

		If she is not inside of a core,
		continue

		*/

		if((g_flora_sheltered_value[id]<DUNGEON_DWELLER)){

			apply_cloak(id)
			continue
		}
		/*
		
		we are inside of a core AND we had a positive crouch press?
		Teleport!
		
		*/

		if(!(g_prev_flora_button[id] & IN_DUCK)&&is_crouched){
			
			apply_teleport(id,field_id)
		}

		/*

		You reached your destination

		*/

		apply_cloak(id)

			
	}
	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
	return PLUGIN_CONTINUE
}