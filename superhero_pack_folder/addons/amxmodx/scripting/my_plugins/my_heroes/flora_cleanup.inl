
destroy_field(field_id,make_sound=0,planting=0, bool:start_of_round= false, bool:drastic_removal=false){

	if(is_valid_ent(field_id)){

		if(entity_get_int(field_id, EV_INT_flags)&FL_KILLME){

			return
		}
		static owner;
		owner = entity_get_edict(field_id,EV_ENT_owner)
		
		if(make_sound){
		
			emit_sound(field_id, CHAN_AUTO, FIELD_DESTROYED, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		
		}
		
		suck_in_fx(field_id,0)
		emit_sound(field_id, CHAN_ITEM, FIELD_HUM, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		emit_sound(field_id, CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		if(is_user_connected(owner)){
			if(sh_get_user_has_hero(owner,gHeroID)){
				static prev_num_active_here;
				prev_num_active_here = sh_get_id_custom_weapon_ammo_ammount(owner, SH_FLORA_FIELDS_ACTIVE_NUM);
				if(!planting){

					sh_dec_id_custom_weapon_ammo_ammount(owner, SH_FLORA_FIELDS_ACTIVE_NUM);

				}
				if(is_user_alive(owner)&&!start_of_round){
					if(Get_BitVar(g_curr_flora_noclip_mask,owner)){
						static bool:flora_has_to_die;
						flora_has_to_die = (prev_num_active_here<=1)
							
						
						
						static Float:user_origin[3]
						entity_get_vector(owner,EV_VEC_origin,user_origin)
						if(!sh_hull_vacant(owner,user_origin,HULL_HUMAN)){
							/*
							
							wake me up inside
							(Cant wake up)
							Wake me up insi--
							(Saaave meeee)
							Call my name
							and saaaaave me
							frooom
							the
							daaaark



							You gotta kill this player fr
							Otherwise they [will] get stuck.
							And it ranges from annoying
							to "Youre 100% gonna die anyway"
							So lets slay them

							We have to remove godmode tho

							So the flag is set to 1 in the parameters

							...


							ooor
							we can just [not] take her noclip away
							if she has fields left...
							this will always result in her dying with no fields

							she is kind of slow

							so lets urge her on, anyway

							She is smart
							but she is slow
							We respect all kinds of minds, here.
							Its an ND friendly institution

							*/
							if(flora_has_to_die){
								Assign_BitVar(g_curr_flora_noclip_mask, owner, false_for_macro)
								sh_chat_message(owner, gHeroID, "You forgot, sweetie...")
							}
							sh_chat_message(owner, gHeroID, flora_has_to_die?"You had one field left. Im sorry, Flora":"Hey, please go back to a field. You'll suffocate")
							flora_damage_code_reduction(owner,1.0/(float(prev_num_active_here)),flora_has_to_die)
						}
					}
				}
				if(field_id==g_flora_curr_inside[owner]){
			
					g_flora_curr_inside[owner]=-1;
				}
				if(field_id==g_flora_prev_inside[owner]){
			
					g_flora_prev_inside[owner]=-1;
				}
		
			}
		}
		drastic_removal?remove_entity(field_id):remove_entity_safe(field_id)
	}
	
}

clear_user_fields(id,bool:newRound= false){
	

	if(!is_user_connected(id)) return
	new grenada = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME, id);
	while(grenada) {
		
		destroy_field(grenada,1,_, newRound,true)

		grenada = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME, id);
	}
	if(is_user_connected(id)){
		emit_sound(id, CHAN_VOICE, FIELD_HEAL, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		emit_sound(id, CHAN_AUTO, FIELD_TELEPORT, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
	}
	
}


reset_flora_user(id, bool:newRound= false){


	Assign_BitVar(cut_her_some_slack_start_of_round_mask, id, newRound)
	clear_user_fields(id, newRound)
	uncharge_user(id)
	g_flora_field_cooldown[id]=0.0;
	sh_set_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM);
	g_flora_curr_charging[id]=-1
	g_flora_curr_inside[id]=-1
	g_flora_prev_inside[id]=-1
	sh_set_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELD_AMMO,cvar_val(num,pcvar_flora_field_start_ammount))
	unoclip_flora(id)
	
	
}