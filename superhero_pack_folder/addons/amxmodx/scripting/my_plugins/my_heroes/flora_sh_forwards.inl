





public sh_on_co2_start_fwd(id,attacker,Float:the_time){

	
	if ( !sh_is_active() || !is_user_alive(id)){
	
		return
	}

	if ( sh_get_user_has_hero(id,gHeroID) ) {
		static bool:user_is_wet,
				fx_id:user_curr_fx_id;

		user_curr_fx_id = fx_id:(get_id_fx_num(id))

		user_is_wet = sh_get_id_bit(id, SH_IS_WET)

		generic_heal(id,(sh_get_id_bit(id, SH_IS_WET)?2.0:1.0)*60.0,_,_,1,_,50,1,1)
		
		if(!FX_ID_IS_APPLIABLE(user_curr_fx_id)&&user_is_wet&&is_user_connected(attacker)){
			sh_effect_user_direct(id,attacker,20.0,-1,MORPHINE)
			sh_unwet_user(id)
		}
	}

}
public sh_on_wet_start_fwd(id,attacker,Float:the_time){

	
	if ( !sh_is_active() || !is_user_alive(id)){
	
		return
	}

	if ( sh_get_user_has_hero(id,gHeroID) ) {
	
		generic_heal(id,60.0,_,_,1,_,50,1,1)
	}

}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}
	if ( sh_get_user_has_hero(id,gHeroID) ) {
		reset_flora_user(id ,true)
	}
}
//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return

	reset_flora_user(id, true)
}

public client_disconnected(id){
	
	reset_flora_user(id)

}

//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID) ) return

switch(key)
{
	case SH_KEYDOWN: {
		flora_kd(id)
	}
	
	case SH_KEYUP: {
		
		flora_ku(id)
	}
}
}
//----------------------------------------------------------------------------------------------
public flora_kd(id)
{
	if ( !is_user_alive(id) ||!sh_get_user_has_hero(id,gHeroID) ) {
		return PLUGIN_CONTINUE
	}

	if((g_flora_field_cooldown[id]>0.0)){
		if(!is_user_bot(id)){
			sh_sound_deny(id)
			sh_chat_message(id, gHeroID, "Field deployment still in cooldown! Wait %0.2f more seconds!",g_flora_field_cooldown[id])
		
		}
		return PLUGIN_HANDLED
		
		
	}

	static curr_num;

	curr_num = sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM)
	
	if(curr_num>=cvar_val(num,pcvar_flora_field_max_active_ammount)){
		
		
		if(!is_user_bot(id)){
				sh_chat_message(id, gHeroID, "Already at %d fields out of %d (the max)",curr_num,
							cvar_val(num,pcvar_flora_field_max_active_ammount))
		}
		return PLUGIN_HANDLED
		
	}
	form_field(id)
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public flora_ku(id)
{
	
	if ( !is_user_alive(id) ||!sh_get_user_has_hero(id,gHeroID) ) {
		return PLUGIN_HANDLED
	}
	
	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM)<
			cvar_val(num,pcvar_flora_field_max_active_ammount)){
		
		uncharge_user(id)
		
		return PLUGIN_HANDLED
	}
	
	
	return PLUGIN_HANDLED
}


public dmg_fwd_ret_id:sh_extra_damage_fwd_pre(&victim,
							&attacker,
							&damage,
							&my_hitpoint_enum:bodypart,
							&sh_damage_mode:dmgMode,
							&sh_extra_damage_flags:sh_extra_dmg_flags,
							const Float:dmgOrigin[3],
							&Float:punch_angle_multiplier,
							&dmg_type,
							const sh_thrash_brat_dmg_type:new_dmg_type,const custom_weapon_id,
							&bool:values_should_change){
	
	if(damage <= 0){
            
		return DMG_FWD_PASS
	}
	
	
	if ( !sh_is_active() || !is_user_alive(victim)){
	
		return DMG_FWD_PASS
	}
	new dmg_fwd_ret_id:result= DMG_FWD_PASS
	if((new_dmg_type==SH_NEW_DMG_FIRE)){
		if(sh_get_user_has_hero(victim,gHeroID)&&!sh_get_id_bit(victim,SH_IS_WET) ){
			
			static Float:floated_damage = 1.0;

			floated_damage = float(damage)
			
			
			floated_damage *= (cvar_val(float, pcvar_fire_dmg_vuln))

			damage = floatround(floated_damage)

			
			values_should_change = true
		}
	}
	return result
}

public sh_client_death(id)
{
if(is_user_connected(id)){
	if(sh_get_user_has_hero(id,gHeroID) ){
		reset_flora_user(id)
	}
}
}


public sh_round_end(){
	
	cut_her_some_slack_start_of_round_mask = exhausted_bitsum

}
public sh_round_start(){
	
	cut_her_some_slack_start_of_round_mask = exhausted_bitsum

}
public sh_round_new(){
	
	cut_her_some_slack_start_of_round_mask = exhausted_bitsum

}