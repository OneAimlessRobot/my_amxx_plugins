
public grenade_charge_timer_timerstruct_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_CHARGE_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_CHARGE_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]



			
		new my_weapon_ids:wpn_id=my_weapon_ids:get_user_weapon(id)
		if((wpn_id==sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_weapon_classid])&&
					Get_BitVar(sh_grenade_armed_mask,id)){
			
			static bool:user_is_lancirano_here = false;
			
			user_is_lancirano_here = bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id);
			
			curr_grenade_charge[id][curr_charge_time] =
	min_macro(sh_grenade_structs_arr[curr_user_grenade[id]][max_charge_time], floatadd(curr_grenade_charge[id][curr_charge_time],GLOBAL_CHARGE_PERIOD*(user_is_lancirano_here?(cvar_val(float, pcvar_lancirano_charge_speed_mult)):1.0)))

			if(((100.0*(curr_grenade_charge[id][curr_charge_time]/sh_grenade_structs_arr[curr_user_grenade[id]][max_charge_time])))==100.0){
				
				launch_custom_grenade(id,curr_user_grenade[id])
				continue
			}

			
		}
	}

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_CHARGE_PERIOD)
	return PLUGIN_CONTINUE


}


public grenade_cooldown_timer_timerstruct_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_COOLDOWN_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_COOLDOWN_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]

		for(new sh_grenade_type:i = enum_one; i< sh_grenade_type;i++){
		
			if(grenade_curr_cooldown[id][i] >0.0){
				
				if(user_has_grenade_on(id)&&(i == curr_user_grenade[id])){
					client_print(id,print_center,"Cooldown on %s: %0.3f^n",sh_grenade_structs_arr[i][sh_grenade_name],grenade_curr_cooldown[id][i])
				}

				static bool:user_is_lancirano_here = false;
				
				user_is_lancirano_here = bool:USER_IS_LANCIRANO_ON_THIS_NADE(id,i);

				grenade_curr_cooldown[id][i]  =
				
								max_macro(0.0, grenade_curr_cooldown[id][i] - GLOBAL_COOLDOWN_PERIOD*(user_is_lancirano_here?(cvar_val(float, pcvar_lancirano_charge_speed_mult)):1.0))
				
				
			}

		}

		if(custom_grenade_cooldown[id] > 0.0){

			custom_grenade_cooldown[id] =
							max_macro(0.0, custom_grenade_cooldown[id] - GLOBAL_COOLDOWN_PERIOD)
		}
	
	}
	

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_COOLDOWN_PERIOD)
	return PLUGIN_CONTINUE


}

