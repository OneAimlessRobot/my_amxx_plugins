
public WeaponCMD(id, uc_handle)
{


	if(!g_jetplane_deployed_mask){ //no one uses the jet here. thats what this means

		return FMRES_IGNORED
	
	}
	
	
	if(!sh_get_id_bitmask_direct(SH_CONTROLLING_VEHICLE)){

		return FMRES_IGNORED
	}
	
	if(!has_map_ent_class(JETPLANE_FUSELAGE_CLASSNAME)){

		return FMRES_IGNORED
		
	}


	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(id)){
			
		return FMRES_IGNORED
	}
	if(!Get_BitVar(g_jetplane_deployed_mask, id)){
		return FMRES_IGNORED
	}
	if(sh_get_stun(id)) return FMRES_IGNORED

	static bool:fire_laws_here,
			bool:fire_mgs_here,
			bool:fire_scanner_here,
			bool:drop_the_bombshell_here

	fire_laws_here = false
	fire_mgs_here = false
	fire_scanner_here = false
	drop_the_bombshell_here = false

	static button,
			weapon

	button = get_uc(uc_handle, UC_Buttons);

	if(button & IN_ALT1)
	{
		button &= ~IN_ALT1;
		set_uc(uc_handle, UC_Buttons, button);
		fire_laws_here = true

	}

	if(button & IN_ATTACK)
	{
		button &= ~IN_ATTACK;
		set_uc(uc_handle, UC_Buttons, button);
		fire_mgs_here = true

	}

	if(button & IN_USE)
	{
		button &= ~IN_USE;
		set_uc(uc_handle, UC_Buttons, button);
		fire_scanner_here = true
	
	}
	if(button & IN_ATTACK2)
	{
		button &= ~IN_ATTACK2;
		set_uc(uc_handle, UC_Buttons, button);
		drop_the_bombshell_here = true
	
	}

	weapon = get_user_weapon(id);
	
	if((weapon==CSW_KNIFE)){

		if(drop_the_bombshell_here)
		{
			drop_bomb(id)
		}
		if(fire_laws_here)
		{
			fire_laws(id)
		}
		if(fire_mgs_here)
		{
			fire_mgs(id)
		}
		if(fire_scanner_here)
		{
			fire_scanner(id)
		}
	}
	return FMRES_IGNORED;
}



/*



enum jetplane_control_bits(<<=1){

	jetplane_throttle = 0,
	jetplane_airbrakes = 1,
	jetplane_left_flap,
	jetplane_right_flap,
	jetplane_up_flap,
	jetplane_down_flap,
	jetplane_left_roll_flap,
	jetplane_right_roll_flap
	jetplane_is_flying,
	jetplane_engine_is_on

}


*/
public OnCmdStart(id,uc_handle)
{


	if(!g_jetplane_deployed_mask){ //no one uses the jet here. thats what this means

		return FMRES_IGNORED
	
	}
	

	if(!sh_get_id_bitmask_direct(SH_CONTROLLING_VEHICLE)){

		return FMRES_IGNORED
	}
	
	if(!has_map_ent_class(JETPLANE_FUSELAGE_CLASSNAME)){

		return FMRES_IGNORED
		
	}

	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	
	if(!is_user_alive(id)){
			
		return FMRES_IGNORED
	}
	if(!Get_BitVar(g_jetplane_deployed_mask, id)){
		return FMRES_IGNORED
	}
	if(sh_get_stun(id)) return FMRES_IGNORED

	
	static button,
			old_button;
	button = get_uc(uc_handle, UC_Buttons);

	old_button= pev(id,pev_oldbuttons);
	if((button & IN_RELOAD)&&!(old_button & IN_RELOAD)){
			Assign_BitVar(g_jetplane_user_controls_mask[id],jetplane_engine_is_on,!Get_BitVar(g_jetplane_user_controls_mask[id],jetplane_engine_is_on))
	}
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_airbrakes, (button &  IN_DUCK));
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_up_flap ,(button & IN_FORWARD));
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_down_flap ,(button &  IN_BACK));
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_left_flap ,(button & IN_LEFT));
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_right_flap,(button &  IN_RIGHT));
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_left_roll_flap  ,(button & IN_MOVELEFT));
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_right_roll_flap  ,(button &  IN_MOVERIGHT));
	
	if((button & IN_FORWARD)){
		
		button&=~IN_FORWARD
	}
	if((button & IN_BACK)){
		
		button&=~IN_BACK
	}
	if((button & IN_DUCK)){
		
		button&=~IN_DUCK
	}
	if((button & IN_MOVELEFT)){
		
		button&=~IN_MOVELEFT
	}
	if((button & IN_MOVERIGHT)){
		
		button&=~IN_MOVERIGHT
	}
	if((button & IN_LEFT)){
		
		button&=~IN_LEFT
	}
	if((button & IN_RIGHT)){
		
		button&=~IN_RIGHT
	}

	if(Get_BitVar(g_jetplane_user_controls_mask[id],jetplane_is_flying)){
		
		Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_throttle, (button & IN_JUMP));
		if((button & IN_JUMP)){
			
			button&=~IN_JUMP
		}
	}
	return FMRES_SUPERCEDE
	
		
	
}


//-----------------------------------------------------------------------------------------------
public ToggleNVG(id)
{

	if(!sh_get_id_bitmask_direct(SH_CONTROLLING_VEHICLE)){

		return PLUGIN_HANDLED
	}
	
	if(!has_map_ent_class(JETPLANE_FUSELAGE_CLASSNAME)){

		return PLUGIN_HANDLED
		
	}

	if(!Get_BitVar(g_jetplane_deployed_mask, id)){
		return PLUGIN_HANDLED
	}

	if ( !sh_is_active() ||  !is_user_alive(id) ){
	
		return PLUGIN_HANDLED
	
	}

	if(sh_get_stun(id)){
		
		return PLUGIN_HANDLED
	
	}

	
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_fov_viewer_on, !Get_BitVar(g_jetplane_user_controls_mask[id], jetplane_fov_viewer_on));


	return PLUGIN_HANDLED
}
//-----------------------------------------------------------------------------------------------
public stealth_trigger(id)
{

	if(!sh_get_id_bitmask_direct(SH_CONTROLLING_VEHICLE)){

		return PLUGIN_HANDLED
	}
	
	if(!has_map_ent_class(JETPLANE_FUSELAGE_CLASSNAME)){

		return PLUGIN_HANDLED
		
	}

	if(!Get_BitVar(g_jetplane_deployed_mask, id)){
		return PLUGIN_HANDLED
	}

	if ( !sh_is_active() ||  !is_user_alive(id) ){
	
		return PLUGIN_HANDLED
	
	}

	if(sh_get_stun(id)){
		
		return PLUGIN_HANDLED
	
	}

	
	Assign_BitVar(g_jetplane_user_controls_mask[id], jetplane_stealth_camo_on, !Get_BitVar(g_jetplane_user_controls_mask[id], jetplane_stealth_camo_on));
	if(!Get_BitVar(g_jetplane_user_controls_mask[id], jetplane_stealth_camo_on)){
		set_pev(g_jetplane[id], pev_renderamt, 255.0)
	}


	return PLUGIN_HANDLED
}
//-----------------------------------------------------------------------------------------------
public kickstand_trigger(id)
{

	if(!sh_get_id_bitmask_direct(SH_CONTROLLING_VEHICLE)){

		return PLUGIN_HANDLED
	}
	
	if(!has_map_ent_class(JETPLANE_FUSELAGE_CLASSNAME)){

		return PLUGIN_HANDLED
		
	}

	if(!Get_BitVar(g_jetplane_deployed_mask, id)){
		return PLUGIN_HANDLED
	}

	if ( !sh_is_active() ||  !is_user_alive(id) ){
	
		return PLUGIN_HANDLED
	
	}

	if(sh_get_stun(id)){
		
		return PLUGIN_HANDLED
	
	}

	
	if((entity_get_int(g_jetplane[id],EV_INT_flags)&FL_ONGROUND)&&!Get_BitVar(g_jetplane_user_controls_mask[id],jetplane_is_flying)){
		teleport_entity_ahead(g_jetplane[id],
										15.0,
										Float:{0.0,0.0,1.0})
	}
	return PLUGIN_HANDLED
}