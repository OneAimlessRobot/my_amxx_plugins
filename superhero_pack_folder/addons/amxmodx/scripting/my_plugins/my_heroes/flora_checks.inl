
/*

this function assumes shite

*/
flora_damage_code_reduction(id,Float:the_suffocation_health_fraction=1.0, remove_god=false){

	if(!is_user_alive(id)){
		return
	}
	if(my_get_user_godmode(id)&&!remove_god){
		return
	}
	static Float:the_hp,
		Float:damage_to_take;
	
	the_hp = entity_get_float(id,EV_FL_health)

	damage_to_take = (the_hp*the_suffocation_health_fraction)

	sh_screen_shake(id, 6.0,4.0,30.0)
	
	sh_screen_fade(id, 0.5,4.0,100,0,0,200)

	sh_set_stun(id,4.0,130.0)

	user_slap(id,0,1)


	/*
	
	
	breaking myself into piieeceees

	This is my last resooort

	suffocation
	
	no breeeathiiinng
	
	*/

	set_damage_icon(id, dmg_icon_sfx_show, DMG_ICON_DROWN,LineColors[FX_STUN],4.0)
	
	if(remove_god){

		my_set_user_godmode(id)
		
	}
	sh_extra_damage(id,id,floatround(damage_to_take),
		_,_,_,_,_,_,
		remove_god?SH_NEW_DMG_HEALTH_SET:SH_NEW_DMG_SUFFOCATION,
		generic_suffocation_wpn_id)
}
find_next_nearest_flora_field(player_id,field_to_exclude=-1,Float:distance, bool:filter_visibility = false){
	
	if ( !is_user_alive(player_id)||!sh_get_user_has_hero(player_id,gHeroID) ){
		
	
			return -1
	
	}
	static Float:distance_to_contain,
		bool:field_passed_is_valid,
		Float:mini_distance_to_use

	field_passed_is_valid = bool:is_valid_ent(field_to_exclude)


	static Float:distance_ratio;
	
	distance_ratio = field_passed_is_valid?FLORA_FIELD_MERGE_SIZE_RATIO:2.0;

	mini_distance_to_use = (field_passed_is_valid?(entity_get_float(field_to_exclude, EV_FL_fuser3)):cvar_val(float,pcvar_field_radius))
	
	distance_to_contain = min_macro(cvar_val(float,pcvar_flora_teleport_reach_max_distance),max_macro(distance,mini_distance_to_use*distance_ratio))
	
	
	static Float:best_distance;
	
	best_distance =9999999.0
	
	new field_id = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME,player_id)
	
	new best_id=-1

	while(field_id) {
		new new_field_id= find_ent_by_owner(field_id, FLORA_FIELD_CLASSNAME,player_id)
		
		if(field_passed_is_valid){
			
			if(field_to_exclude==field_id){
				field_id=new_field_id
				
				continue
			}
			
		}
		static ent_to_see,
			Float:distance_between,
			bool:can_see_each_other

		ent_to_see = field_passed_is_valid?field_to_exclude:player_id

		can_see_each_other = true

		if(filter_visibility){
			if((pev_valid(ent_to_see)!=2)||(pev_valid(field_id)!=2)){
				
				return -1
			}
			can_see_each_other = bool:(ExecuteHam(Ham_FVisible,ent_to_see,field_id))
		}

		distance_between = entity_range(field_passed_is_valid?field_to_exclude:player_id,field_id)
		
		if((distance_between<distance_to_contain)&&(distance_between<best_distance)&&can_see_each_other){
			
				best_distance=distance_between
				best_id=field_id
			
		}
		field_id=new_field_id
	}
	
	return best_id
	
}
flora_sheltered_values:is_flora_user_in_owned_field(player_id,&field_id=-1, bool:user_is_crouched = false){
	
	new grenada = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME,player_id)
	while(grenada) {
		if(entity_get_int(grenada,EV_INT_iuser1)){
			
			static Float:distance,
					Float:normal_radius_here,
					Float:core_radius_here

			normal_radius_here = entity_get_float(grenada, EV_FL_fuser3)
			
			core_radius_here = entity_get_float(grenada, EV_FL_fuser4)

			distance=entity_range(grenada,player_id)
			

			if((distance < normal_radius_here)){
				
				field_id = grenada;

				if((distance < core_radius_here)&&user_is_crouched){
				
					return DUNGEON_DWELLER
				
				}
				
				return SHELTERED
			
			}
		}
		grenada = find_ent_by_owner(grenada, FLORA_FIELD_CLASSNAME,player_id)
	}
	field_id=-1
	return OUTSIDE
	
}


Float:get_player_alpha(id){
	
	new Float:alphaMult=1.0;
	new player_lvl,lvl_diff;
	if(is_user_alive(id)){
		if(sh_get_user_has_hero(id,gHeroID)){
			player_lvl=sh_get_user_lvl(id)
			lvl_diff=player_lvl-gHeroLevel
			alphaMult=max_macro(cvar_val(float, pcvar_flora_invis_alpha_min),cvar_val(float, pcvar_flora_invis_alpha_max)-(float(lvl_diff)*cvar_val(float, pcvar_flora_invis_alpha_dec_per_lvl)))
		}
	}
	return alphaMult
	

}