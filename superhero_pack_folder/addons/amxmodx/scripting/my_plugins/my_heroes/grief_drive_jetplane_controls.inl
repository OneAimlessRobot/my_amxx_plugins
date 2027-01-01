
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

	static button,
			weapon

	button = get_uc(uc_handle, UC_Buttons);
	weapon = get_user_weapon(id);
	
	if((weapon==CSW_KNIFE)){
		if(button & IN_ATTACK2)
		{
			button &= ~IN_ATTACK2;
			set_uc(uc_handle, UC_Buttons, button);
			if( !(is_user_alive(id))||!has_bomb[id]) return FMRES_IGNORED
			if(!get_user_jet_bombs(id))
			{
				client_print(id, print_center, "You are out of bombs!")
				return FMRES_IGNORED
			}
			make_bomb(id)
			
		}
		if(law[id]>0){
			if(button & IN_ALT1)
			{
				button &= ~IN_ALT1;
				set_uc(uc_handle, UC_Buttons, button);
				//retrieve law loaded
				if(!entity_get_int(law[id],EV_INT_iuser1)) return FMRES_IGNORED
				if(!get_user_jet_rockets(id))
				{
					client_print(id, print_center, "You are out of rockets!")
					return FMRES_IGNORED
				}
				make_rocket(id)
				
			}
		}
		else{
			
			client_print(id, print_center, "LAW is unnavailable. Please try again later.")
			
		}
		
		if(user_mg[id]>0){
			if(button & IN_ATTACK)
			{
				button &= ~IN_ATTACK;
				set_uc(uc_handle, UC_Buttons, button);
				//retrieve gatling loaded
				if(!entity_get_int(user_mg[id],EV_INT_iuser1)) return FMRES_IGNORED
				if(!get_user_jet_shells(id))
				{
					client_print(id, print_center, "You are out of shells")
					return FMRES_IGNORED
				}
				launch_shell(id)
				
			}
		}
		else{
			
			client_print(id, print_center, "MG is unnavailable. Please try again later.")
			
		}
		if(button & IN_USE)
		{
			button &= ~IN_USE;
			set_uc(uc_handle, UC_Buttons, button);
			if(!scan_loaded[id]) return FMRES_IGNORED
			if(!get_user_jet_scans(id))
			{
				client_print(id, print_center, "You are out of scans!")
				return FMRES_IGNORED
			}
			scan_loaded[id]=false
			launch_scan(id)
			set_user_jet_scans(id,get_user_jet_scans(id)-1)
			set_task(RADIO_SCAN_PERIOD,"scan_reload",id+RADIO_RELOAD_TASKID)
			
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

	
	teleport_entity_ahead(g_jetplane[id],
									15.0,
									Float:{0.0,0.0,1.0})

	return PLUGIN_HANDLED
}