

public nades_primary_attack(ent_id){

	if(pev_valid(ent_id)!=2){

		return FMRES_IGNORED
	}
	
	static owner;

	owner =  get_pdata_cbase(ent_id, m_pPlayer, XO_WEAPON)

	if(!is_user_alive(owner)){

		return FMRES_IGNORED
	}

	static bool:user_is_bot = false,
			bool:user_has_custom_nades_on = false

	user_is_bot = false;

	user_has_custom_nades_on = false;

	user_has_custom_nades_on = user_has_any_custom_nades(owner)


	if(!user_has_custom_nades_on){

		
		return HAM_IGNORED

	}

	if(!GRENADE_TYPE_IS_VALID(curr_user_grenade[owner])){

		return FMRES_IGNORED

	}
	user_is_bot = bool:is_user_bot(owner)

	return (EVERY_USER_IS_BOT||user_is_bot)?(!PLAYER_GRENADE_IS_READY(owner,curr_user_grenade[owner])||(custom_grenade_cooldown[owner]>0.0)?HAM_SUPERCEDE:HAM_IGNORED):HAM_IGNORED


}
reset_user_grenade_type_cooldown(id, sh_grenade_type:gren_type, bool:is_lancirano=false){
	if(GRENADE_TYPE_IS_VALID(gren_type)){
		grenade_curr_cooldown[id][gren_type]  = sh_grenade_structs_arr[gren_type][grenade_total_cooldown]*(is_lancirano?
																					
																					cvar_val(float, pcvar_lancirano_cooldown_time_mult)
																										:
																										1.0) 
	}
}
reset_grenade_cooldowns(id){

	if(client_is_within_range(id)){

		for(new sh_grenade_type:i = enum_one; i<sh_grenade_type; i++){
			reset_user_grenade_type_cooldown(id,i)
		}
		custom_grenade_cooldown[id] = CUSTOM_GRENADE_COOLDOWN_TIME
	}

}
set_user_lancirano_on_grenade(id, sh_grenade_type:gren_type, value, bool:inc){

	if(client_is_within_range(id)){
	
		user_lancirano_nades_count[id][gren_type] = (
													(value<=0)&&!inc?

													curr_grenade_ammo[id][gren_type]
															:
							clamp_macro(user_lancirano_nades_count[id][gren_type]+(inc?(value):0),0,curr_grenade_ammo[id][gren_type])

													)

	
	}



}
put_lancirano_model_on_user(id){


	if(USER_IS_LANCIRANO_ON_CURRENT_NADE(id)){

		entity_set_string(id, EV_SZ_viewmodel, LANCIRANO_V_MODEL)
		entity_set_string(id, EV_SZ_weaponmodel,  LANCIRANO_P_MODEL)
		return
	}
	entity_set_string(id, EV_SZ_viewmodel, sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_v_modelname])
	entity_set_string(id, EV_SZ_weaponmodel, sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_p_modelname])

}
reset_user_custom_grenades(id){
	if(!sh_is_active()) return
	if(!client_is_within_range(id)) return


	arrayset(curr_grenade_ammo[id],0,sh_grenade_type)
	arrayset(user_lancirano_nades_count[id],0,sh_grenade_type)
	
	
	reset_grenade_cooldowns(id)

	curr_user_grenade[id]=enum_zero
	prev_user_grenade[id]=enum_zero



	if(!is_user_connected(id)) return
	
	for(new sh_grenade_type:i=enum_one;i<sh_grenade_type;i++){
		
		strip_weapon_for_my_grenade_heroes(id,_,
					sh_grenade_structs_arr[i][sh_grenade_weapon_classid],true)	
	
	}


	uncharge_user_primitive(id)
}



Float:calculate_charge_ratio(id, sh_grenade_type:type){

	return (clamp_macro((curr_grenade_charge[id][curr_charge_time]/sh_grenade_structs_arr[type][max_charge_time]),0.1,0.99))

}
Float:calculate_lancirano_fuse(id, sh_grenade_type:type){

	return sh_grenade_structs_arr[type][min_charge_time] +

			(
			
			(sh_grenade_structs_arr[type][max_charge_time] - sh_grenade_structs_arr[type][min_charge_time] )


												*

			(1.0-calculate_charge_ratio(id, type))

			)

}
grenade_switch_notification(id){
	if(!is_user_bot(id)){
		client_print(id,print_center,"(%s -> %s)! (%d (%d) left)",
			sh_grenade_structs_arr[prev_user_grenade[id]][sh_grenade_name],
			sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_name],
			curr_grenade_ammo[id][curr_user_grenade[id]],
			user_lancirano_nades_count[id][curr_user_grenade[id]]);
	}
}
public event_curr_grenade(id){
	
	if(!sh_is_active()) return PLUGIN_CONTINUE;	
	
	new my_weapon_ids:wpn_id=my_weapon_ids:0
	static bool:user_has_grenade = false


	user_has_grenade=user_has_grenade_on(id, wpn_id)

	if(task_exists(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)){
		
		remove_task(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)
	
	}
	
	if(!user_has_grenade){
		
		if(Get_BitVar(sh_grenade_armed_mask,id)){
		
			uncharge_user_primitive(id)
		}
		return PLUGIN_CONTINUE
	
	}

	prev_user_grenade[id]=curr_user_grenade[id]

	if(wpn_id==sh_grenade_structs_arr[prev_user_grenade[id]][sh_grenade_weapon_classid]){

		curr_user_grenade[id]=prev_user_grenade[id]

		put_lancirano_model_on_user(id)
		uncharge_user_primitive(id, cs_grenade_deploy)

		return PLUGIN_CONTINUE
	}


	for(new sh_grenade_type:i=sh_grenade_type:1;i<sh_grenade_type;i++){

		if((wpn_id==sh_grenade_structs_arr[i][sh_grenade_weapon_classid])&&(curr_grenade_ammo[id][i]>0)){

				curr_user_grenade[id]=i

				put_lancirano_model_on_user(id)

				if(curr_user_grenade[id]!=prev_user_grenade[id]){
					
					grenade_switch_notification(id)
				}
				uncharge_user_primitive(id, cs_grenade_deploy)
				return PLUGIN_CONTINUE
		}
	}
	
	curr_user_grenade[id]=sh_grenade_type:0
	return PLUGIN_CONTINUE
}

bool:switch_grenade_logic(id,my_weapon_ids:wpn_id, cs_grenade_animation_sequences:play_anim = cs_grenade_deploy){
	
	static bool:changed_greande;
	
	changed_greande=false;

	static sh_grenade_type:curr;
			
	curr=((curr_user_grenade[id]+sh_grenade_type:1)%sh_grenade_type)
	
	for(new sh_grenade_type:it=enum_zero; it<sh_grenade_type; it++){
		
		
		if(wpn_id!=sh_grenade_structs_arr[curr][sh_grenade_weapon_classid]||
					(curr_grenade_ammo[id][curr]<=0)){
			
			curr= ((curr+sh_grenade_type:1)%sh_grenade_type)
			continue
		}
		changed_greande=true

		if(task_exists(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)){
			
			remove_task(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)
		
		}
		
		prev_user_grenade[id]=curr_user_grenade[id]
		curr_user_grenade[id]=curr

		put_lancirano_model_on_user(id)

		if(prev_user_grenade[id]>GREN_NONE){
			grenade_switch_notification(id)
		}
		uncharge_user_primitive(id,play_anim)
		break;
	}
	return changed_greande;
}
//execute inside cmd start only!!

bool:handle_grenade_change_button(id,wpn_id, button){
	
	static bool:changed_greande;
	
	changed_greande=false;
	
	if(button & IN_ALT1){

		if(!Get_BitVar(grenade_change_button_pressed_mask,id)){
			Set_BitVar(grenade_change_button_pressed_mask,id)

			changed_greande = switch_grenade_logic(id, my_weapon_ids:wpn_id)

		}
	}
	else{

		UnSet_BitVar(grenade_change_button_pressed_mask,id)
	}
	return changed_greande
}
recalculate_custom_nades(id,ent,my_weapon_ids:wpn_id){
	if(ent){

		new total_classid_nades=0
		for(new sh_grenade_type:i=sh_grenade_type:1;i<sh_grenade_type;i++){

			if((wpn_id==sh_grenade_structs_arr[i][sh_grenade_weapon_classid])&&
								(curr_grenade_ammo[id][i]>0)){
					total_classid_nades+=curr_grenade_ammo[id][i]
			}
		}

		cs_set_user_bpammo(id,wpn_id,min(total_classid_nades,
						cs_get_user_bpammo(id,wpn_id)))
		if(total_classid_nades<=0){
			strip_weapon_for_my_grenade_heroes(id,_,wpn_id,true)
		}

	}
}
//----------------------------------------------------------------------------------------------
public CmdStart(id, uc_handle)
{
	
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if (!is_user_alive(id)) return FMRES_IGNORED;

	if(sh_get_id_bit(id, SH_IS_SLEEPING)){
	
		uncharge_user_primitive(id)
		return FMRES_IGNORED
	
	}
	if(sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)){
	
		uncharge_user_primitive(id)
		return FMRES_IGNORED
	
	}
	static sh_grenade_type:gren_type,
		my_weapon_ids:wpn_id;
	
	gren_type = curr_user_grenade[id]
	wpn_id = my_weapon_ids:-1
	
	if(!user_has_grenade_on(id,wpn_id)||(gren_type<=GREN_NONE)){

		return FMRES_IGNORED
	}

	static ent;
	
	ent = experimental_get_user_weapon_ent_with_id(id)

	static button,prev_button; 
	button = get_uc(uc_handle, UC_Buttons)
	
	prev_button = entity_get_int(id, EV_INT_oldbuttons)

	if(BOT_PLAYER_IS_GRENADE_READY(id)){

		if((button & IN_ATTACK)&&(!(prev_button & IN_ATTACK))){

			button &= ~IN_ATTACK
			set_uc(uc_handle, UC_Buttons, button)
			if(!Get_BitVar(bot_grenade_change_button_pressed_mask,id)){

				Assign_BitVar(bot_grenade_change_button_pressed_mask,id,true_for_macro)
				
				static sh_grenade_type:curr;
						
				curr=((curr_user_grenade[id]+sh_grenade_type:1)%sh_grenade_type)

				for(new sh_grenade_type:it=enum_zero; it<sh_grenade_type; it++){
					
					
					if(wpn_id!=sh_grenade_structs_arr[curr][sh_grenade_weapon_classid]||
								(curr_grenade_ammo[id][curr]<=0) || !sh_grenade_structs_arr[curr][bot_allowed] 
								|| !PLAYER_GRENADE_IS_READY(id,curr)){
						
						curr= ((curr+sh_grenade_type:1)%sh_grenade_type)
						continue
					}
					prev_user_grenade[id]=curr_user_grenade[id]
					curr_user_grenade[id]=curr
					curr_grenade_charge[id][curr_charge_time] = (sh_grenade_structs_arr[gren_type][min_charge_time] +
									
									(generate_float(0.5,0.80,60) *
								
								(sh_grenade_structs_arr[gren_type][max_charge_time]
									
									- 
								
								sh_grenade_structs_arr[gren_type][min_charge_time]))
					)

					launch_custom_grenade(id,curr)
					recalculate_custom_nades(id,ent,wpn_id)
					return FMRES_SUPERCEDE
				}
			}
		}
		else{

			UnSet_BitVar(bot_grenade_change_button_pressed_mask,id)
		}
		return FMRES_SUPERCEDE

	}
	
	static bool:changed_custom_grenade,bool:attk2_pressed,bool:is_same_grenade;
	changed_custom_grenade=handle_grenade_change_button(id,wpn_id,button)
	is_same_grenade=(!changed_custom_grenade)
	

	if(!is_same_grenade) return FMRES_IGNORED


	attk2_pressed= bool:(button & IN_ATTACK2)

	if(attk2_pressed&&(prev_button & IN_ATTACK2)&&PLAYER_GRENADE_IS_READY(id,gren_type))
	{
		//no need to consume attack2. cs doesnt use it with grenades!

		if( !(is_user_alive(id))){
			 return FMRES_IGNORED
		}
		
		if(!Get_BitVar(sh_grenade_armed_mask,id)){
			
			charge_user_primitive(id,gren_type)
			return FMRES_IGNORED
		}
	}
	else if(Get_BitVar(sh_grenade_armed_mask,id)){
		if((curr_grenade_charge[id][curr_charge_time]>=sh_grenade_structs_arr[gren_type][min_charge_time])){
			launch_custom_grenade(id,gren_type)
			
		}
		else{

			uncharge_user_primitive(id,cs_grenade_idle)
			return FMRES_IGNORED
		}
	}
	//we are only here because a grenade was thrown
	recalculate_custom_nades(id,ent,wpn_id)
	return FMRES_IGNORED;
}

uncharge_user_primitive(id, cs_grenade_animation_sequences:played_anim = enum_minus_one){

	if(!client_is_within_range(id)){

		return
	}
	if(Get_BitVar(sh_grenade_armed_mask,id)){
		progressBar(id, 0)

		UnSet_BitVar(sh_grenade_armed_mask,id)

	}

	if((played_anim>enum_minus_one)&&(played_anim<cs_grenade_animation_sequences)){

		switch_grenade_animation_on_player(id,
										played_anim)
	
	}
}
charge_user_primitive(id, sh_grenade_type:gren_type){

	if(!client_is_within_range(id)){

		return
	}
	
	static bool:user_is_lancirano_here = false;
	
	user_is_lancirano_here = bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id);

	if(user_is_lancirano_here){
		
		emit_sound(id,CHAN_WEAPON,LANCIRANO_COCK_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
	
	}
	curr_grenade_charge[id][curr_charge_time]=0.0;
	Set_BitVar(sh_grenade_armed_mask,id)

	progressBar(id,
			floatround(sh_grenade_structs_arr[gren_type][max_charge_time]*(user_is_lancirano_here?
													(1.0/cvar_val(float, pcvar_lancirano_charge_speed_mult))
																		:
																	 1.0)))

	switch_grenade_animation_on_player(id,cs_grenade_pullpin)
	

}