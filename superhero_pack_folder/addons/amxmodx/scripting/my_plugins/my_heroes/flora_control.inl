
public flora_noclip_control(id, uc_handle)
{	
	
	if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){

		return FMRES_IGNORED

	}

	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)||
			!Get_BitVar(g_curr_flora_noclip_mask,id)||
			sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)||sh_get_id_bit(id,SH_USER_IS_FLYING)){

			return FMRES_IGNORED;
	}
	
	static buttons;
	buttons = get_uc(uc_handle, UC_Buttons)

	if(buttons & IN_DUCK){

		buttons &= (~IN_DUCK)
		set_uc(uc_handle,UC_Buttons,buttons)
		return FMRES_SUPERCEDE

	}
	return FMRES_IGNORED;

}
//this assumes lots of shit
noclip_flora(id){
	if(!Get_BitVar(g_prev_flora_noclip_mask,id)){

		emit_sound(id,CHAN_BODY, FIELD_DIG_SOUND, VOL_NORM, ATTN_NONE, 0, 110)

	}
	Assign_BitVar(g_curr_flora_noclip_mask,id, true_for_macro)
	entity_set_int(id,EV_INT_movetype,MOVETYPE_NOCLIP)
}

unoclip_flora(id){

	Assign_BitVar(g_curr_flora_noclip_mask,id, false_for_macro)
	entity_set_int(id,EV_INT_movetype,MOVETYPE_WALK)
}
public apply_teleport(id,field_inside) {
	
	if(pev_valid(field_inside)!=2){
		
		return
	
	}
	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
		
		return

	}
	static Float:fOrigin[ 3 ],Float:other_field_origin[3]
	entity_get_vector( id, EV_VEC_origin, fOrigin );
	

	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM)>1){
		new field_id=find_next_nearest_flora_field(id,field_inside,999999.0)
		if(is_valid_ent(field_id)){


			entity_get_vector( field_id, EV_VEC_origin, other_field_origin );

			other_field_origin[2] += 50.0
			if(!sh_hull_vacant(id,other_field_origin,HULL_HUMAN)){
				
				sh_chat_message(id, gHeroID, "You will get stuck. Dont do it")
				return
			}
			entity_set_origin(  id,  other_field_origin );
			emit_sound(id, CHAN_AUTO, FIELD_TELEPORT, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			static entlist[33];
			
			static Float:normal_radius_here

			normal_radius_here = entity_get_float(field_id, EV_FL_fuser3)

			new numfound = find_sphere_class(field_id,"player", normal_radius_here ,entlist, 32);

			for( new i= 0;(i< numfound);i++){
			
				new pid = entlist[i];

				if(pid==id){

					continue
				}

				if(!is_user_alive(pid)){

					continue

				}
				//oh my days...
				if(pev_valid(field_id)!=2){

					return

				}
				if(!ExecuteHam( Ham_FVisible,field_id,pid)){
					
					continue

				}
				if(sh_clients_are_same_team(id,pid)){

					sh_chat_message(pid, gHeroID,"Flora asks: ^"Hey! Do you like bugs?^"")
					break;
				}

			}
		}
		else{
			sh_chat_message(id,gHeroID,"Teleporting was not possible (too far)")
			
			
		}
	}
	return
}

apply_cloak(id){

	new Float:alpha_to_use=get_player_alpha(id)

	new alpha_value_to_use=floatround(float(255)*alpha_to_use)
	if(((g_flora_sheltered_value[id]>=SHELTERED)&&((g_curr_flora_button[id] & IN_DUCK )))||Get_BitVar(g_curr_flora_noclip_mask,id)){

		set_render_with_color_const(id,INVIS,1,alpha_value_to_use,_,0,_,FLORA_MONITOR_THINK_PERIOD,0,_,_,PRIO_RENDER_INVISIBILITY,gHeroID)
	
	}
}
uncharge_user(id){
	
	if(pev_valid(g_flora_curr_charging[id])==2){
		
		emit_sound(g_flora_curr_charging[id], CHAN_ITEM, NULL_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		emit_sound(g_flora_curr_charging[id], CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		destroy_field(g_flora_curr_charging[id],0,1)
	
		progressBar(id,0)

		g_flora_curr_charging[id]=-1;
	}
	
	
	
}
