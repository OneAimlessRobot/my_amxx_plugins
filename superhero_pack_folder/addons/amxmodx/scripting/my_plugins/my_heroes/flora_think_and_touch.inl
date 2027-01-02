new const FIELD_DEBUG = 1
public charge_iteration(owner,field_id){

	
	
	if(!is_user_alive(owner)||!sh_get_user_has_hero(owner,gHeroID)){
		uncharge_user(owner)
		return
	}
	
	if(pev_valid(field_id)!=2) {
		uncharge_user(owner)
		return
	}
	
	
	if(!(entity_get_int( owner, EV_INT_flags ) & FL_ONGROUND  )){
		
		sh_sound_deny(owner)
		sh_chat_message(owner, gHeroID, "Charging stopped. You cannot charge a field while airborne")
		uncharge_user(owner)
		return
		
	}
	static Float:vOrigin[3],
		Float:velocity[3]
	entity_get_vector(owner, EV_VEC_origin, vOrigin)
	
	vOrigin[2]-=10.0
	entity_set_origin( field_id, vOrigin)
	entity_get_vector(owner, EV_VEC_velocity, velocity)
	entity_set_vector(field_id, EV_VEC_velocity,  velocity)
	
	// switch to knife
	
	
	if(user_has_weapon(owner, CSW_KNIFE)&&(get_user_weapon(owner)!=CSW_KNIFE)){
		sh_switch_weapon(owner,CSW_KNIFE)
	}
	
	entity_set_float(field_id,EV_FL_fuser1,floatadd(entity_get_float(field_id,EV_FL_fuser1),FLORA_CHARGE_PERIOD))
	
	
	if(entity_get_float(field_id,EV_FL_fuser1)>cvar_val(float,pcvar_flora_charge_time)){
		//set deployed status

		emit_sound(field_id, CHAN_ITEM, NULL_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		emit_sound(field_id, CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		entity_set_int(field_id,EV_INT_iuser1,1)
		field_deploy_task(owner,field_id)
	}
	else{
		entity_set_float(field_id,EV_FL_nextthink,floatadd(get_gametime(),FLORA_CHARGE_PERIOD))
	}
	
	
	
	
}


//----------------------------------------------------------------------------------------------
public field_think(ent)
{
	if ( pev_valid(ent)!=2 ){
		
	
			return
	
	}
	static Float:gametime
	static Float:ent_pos[3]
	static entlist[33];
	gametime = get_gametime()
	static owner;
	owner = entity_get_edict(ent,EV_ENT_owner)

	if(!is_user_alive(owner)){

		return
	}
	//get deployed status
	static deployed;
	deployed = entity_get_int(ent,EV_INT_iuser1)
	if(!deployed){
		


		charge_iteration(owner,ent)

		return
	}
	
	if ((entity_get_float(ent,EV_FL_fuser2)<FIELD_ACTIVE_TIME_BUFFER)||(entity_get_float(ent,EV_FL_health)<=FIELD_HEALTH_EXTRA_BUFF)) {
		if(pev_valid(ent)==2){
			sh_chat_message(owner,gHeroID,"Field died!")
			
			destroy_field(ent,1)
		}
		return
	}
	else{
		
		if(FIELD_DEBUG){

			draw_bbox(ent,0)
		}
		static ent_to_merge,
			Float:field_size;

		field_size = max_macro(1.0,float(entity_get_int(ent,EV_INT_iuser2)))

		ent_to_merge = entity_get_edict(ent, EV_ENT_euser1)
		if(is_valid_ent(ent_to_merge)&&!ent_about_to_die(ent_to_merge)){
			
			//who will this fool merge with? Nobody for now...
			form_merged_fields(owner, ent_to_merge, ent)
			
			
			emit_sound(ent,CHAN_BODY,FIELD_JOIN_SFX,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

			destroy_field(ent_to_merge,1,0,true)


			entity_set_edict(ent, EV_ENT_euser1,0)


			entity_set_float(ent,EV_FL_nextthink,floatadd(gametime,FLORA_THINK_PERIOD*3.0))
			
			return
		}
		if(!is_valid_ent(ent_to_merge)){
			
			static test_edict;
			test_edict = find_next_nearest_flora_field(owner,ent,0.0, true)

			if(is_valid_ent(test_edict)){
				
				if(entity_get_int(test_edict,EV_INT_iuser1)&&!ent_about_to_die(test_edict)){
				

		
					
					entity_set_edict(ent, EV_ENT_euser1,test_edict)

					entity_set_float(ent,EV_FL_fuser2,floatsub(entity_get_float(ent,EV_FL_fuser2),FLORA_THINK_PERIOD))
					entity_set_float(ent,EV_FL_nextthink,floatadd(gametime,FLORA_THINK_PERIOD))
					
				
					return
				}
				
			}
		}
		static Float:normal_radius_here,
			Float:core_radius_here

		normal_radius_here = entity_get_float(ent, EV_FL_fuser3)
		
		core_radius_here = entity_get_float(ent, EV_FL_fuser4)
		
		entity_get_vector(ent, EV_VEC_origin, ent_pos)
		make_shockwave(ent_pos, normal_radius_here,{255, 255, 0},_,_,_,_,60)
		make_shockwave(ent_pos, core_radius_here, {255, 128, 0},_,_,_,_,60)

		static bool:is_crouched;
		
		is_crouched = bool:(g_curr_flora_button[owner] & IN_DUCK )
		
		if(is_crouched){

			static numfound;
			numfound = find_sphere_class(ent,"player", normal_radius_here,entlist, 32);

			for( new i= 0;(i< numfound);i++){
			
				static pid;
				pid = entlist[i];

				if(pid==owner){

					continue
				}

				if(!is_user_alive(pid)){
					if(is_user_connected(pid)){
						set_render_with_color_const(pid,INVIS,1,10,_,0,_,_,_,_,_,PRIO_RENDER_INVISIBILITY)
					}
					
					continue
				
				}
				//oh my days...
				if(pev_valid(ent)!=2){

					return

				}
					

				if(!ExecuteHam( Ham_FVisible,ent,pid)){
					
					continue

				}
				if(sh_clients_are_same_team(pid,owner)){

					continue
				}
				if(g_flora_sheltered_value[owner]>OUTSIDE){
					static Float:fdamage,
						Float:needs_health,
						actual_damage,
						Float:owner_health,
						Float:pid_health

					owner_health = entity_get_float(owner, EV_FL_health)

					pid_health = entity_get_float(pid, EV_FL_health)
					
					fdamage = min_macro(owner_health , floatmul(pid_health,min_macro(max_macro(0.0,cvar_val(float,pcvar_flora_dmg_coeff)*g_flora_curr_dmg_mult[owner]*floatpower(g_flora_curr_dmg_mult[owner],max_macro(1.0,0.66667*field_size))),0.99)))
					
					
					needs_health =float(sh_get_max_hp(owner))-owner_health
					
					actual_damage=floatround(max_macro(0.0+(g_flora_sheltered_value[owner]>SHELTERED?(field_size*2.0):0.0),min_macro(needs_health-1.0,fdamage)))
									
					static sh_extra_damage_result:result_here;
					
					result_here = sh_extra_damage(pid,owner,actual_damage,
									_,_,_,_,_,_,
									SH_NEW_DMG_DRAIN,
									field_drain_wpn_id)
					
					if(result_here>enum_zero){

						sh_set_stun(pid,cvar_val(float,pcvar_flora_stun_time),cvar_val(float,pcvar_flora_base_stun_speed))
						set_render_with_color_const(pid,g_flora_dmg_color[owner],1,255,90,1,_,
										cvar_val(float,pcvar_flora_stun_time),0,_,_,PRIO_RENDER_INFORMATIVE)
						set_damage_icon(pid,dmg_icon_sfx_flash,DMG_ICON_BIO,LineColors[g_flora_dmg_color[owner]],1.0)
						generic_heal(owner,float(_:result_here),_,g_flora_dmg_color[owner],FLORA_HEAL_GLOWING_ON,FLORA_HEAL_GLOW_TIME,100,1,1,FIELD_HEAL)
					
					}
				}
			}
		}
		entity_set_float(ent,EV_FL_nextthink,floatadd(gametime,FLORA_THINK_PERIOD))
		entity_set_float(ent,EV_FL_fuser2,floatsub(entity_get_float(ent,EV_FL_fuser2),FLORA_THINK_PERIOD))
	
	}
}


