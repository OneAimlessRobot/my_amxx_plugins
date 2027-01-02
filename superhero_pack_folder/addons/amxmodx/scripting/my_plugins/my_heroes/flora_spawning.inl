new const MERGE_DEBUG = 0
form_field(id)
{
	if(!sh_is_active()||sh_is_freezetime()) return
	
	if(!is_user_alive(id)) return

	if(!sh_get_user_has_hero(id,gHeroID)) return
	
	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELD_AMMO)<=0){
		
		client_print(id,print_center,"You ran out of fields")
		return
		
	}
	if(g_flora_field_cooldown[id]>0.0){
		
		sh_chat_message(id,gHeroID,"Field not loaded")
		return
	}

	
	static Float:Origin[3],  Ent
	
	entity_get_vector(id, EV_VEC_origin , Origin)
	
	Ent = create_entity("func_breakable")
	
	if(pev_valid(Ent)!=2){
		
		sh_chat_message(id,gHeroID,"Field failure!");
		return
	}
	
	
	entity_set_string(  Ent, EV_SZ_classname, FLORA_FIELD_CLASSNAME );
	entity_set_int(  Ent , EV_INT_solid, SOLID_NOT);
	engfunc(EngFunc_SetModel,  Ent , FLORA_FIELD_MODEL );
	entity_set_float( Ent, EV_FL_takedamage, DAMAGE_NO)

	

	static Float:new_core_hp,
		Float:new_core_max_hp

	new_core_hp = FIELD_STARTING_HP +FIELD_HEALTH_EXTRA_BUFF

	new_core_max_hp = (FIELD_STARTING_HP*2.0) +FIELD_HEALTH_EXTRA_BUFF

	entity_set_float(Ent, EV_FL_health, new_core_hp)
	entity_set_float(Ent, EV_FL_max_health, new_core_max_hp)

	static Float:fl_vecminsx[3],
			Float:fl_vecmaxsx[3]
	for (new i=0;i<2;i++){
		fl_vecminsx[i]=-1.0*FLORA_FIELD_STARTING_BBOX_SIZE
		fl_vecmaxsx[i]=1.0*FLORA_FIELD_STARTING_BBOX_SIZE
	
	}
	fl_vecminsx[2] = 0.0
	fl_vecmaxsx[2] = 2.0*FLORA_FIELD_STARTING_BBOX_SIZE
	if(!ham_is_here){
		the_damage_ham_hook=RegisterHam(Ham_TakeDamage,"func_breakable","Field_got_hurt_sfx",_,true)
		ham_is_here=1;
	}
	if(!ham_is_on){
		EnableHamForward(the_damage_ham_hook)
		ham_is_on=1;
	}
	if(!health_ham_is_here){
		the_health_ham_hook=RegisterHam(Ham_TakeHealth,"func_breakable","Field_gothealth_sfx",_,true)
		health_ham_is_here=1;
	}
	if(!health_ham_is_on){
		EnableHamForward(the_health_ham_hook)
		health_ham_is_on=1;
	}

	
	
	
	entity_set_edict(Ent, EV_ENT_owner, id)
	entity_set_float(Ent,EV_FL_fuser1,0.0)
	entity_set_origin( Ent,Origin);
	g_flora_curr_charging[id]=Ent;
	
	entity_set_int(Ent, EV_INT_movetype, MOVETYPE_TOSS)
	entity_set_int(Ent,EV_INT_rendermode,kRenderTransAlpha)
	entity_set_int(Ent,EV_INT_renderfx,kRenderFxGlowShell)
	
	
	engfunc(EngFunc_SetSize,Ent, fl_vecminsx,fl_vecmaxsx)
	
	glow(Ent,LineColors[ORANGE][0],LineColors[ORANGE][1],LineColors[ORANGE][2],100,1)
	//set deployed status
	entity_set_int(Ent,EV_INT_iuser1,0)
	//set field size
	entity_set_int(Ent,EV_INT_iuser2,0)
	//who will this fool merge with? Nobody for now...
	entity_set_edict(Ent, EV_ENT_euser1,0)


	progressBar(id, floatround(cvar_val(float,pcvar_flora_charge_time)))


	emit_sound(Ent, CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	entity_set_float(Ent,EV_FL_nextthink,floatadd(get_gametime(),FLORA_CHARGE_PERIOD))
}


public field_deploy_task(id,field_id){
	
	if(pev_valid(field_id)!=2){
		
		return
	
	}
	
	static Float:origin[3]

	entity_set_int(field_id,EV_INT_solid, SOLID_BBOX)
	entity_set_vector(field_id,EV_VEC_velocity,null_vector)
	entity_set_int(field_id,EV_INT_movetype, MOVETYPE_TOSS)
	entity_set_float( field_id, EV_FL_takedamage, DAMAGE_AIM)
	
	static curr_num;
	
	curr_num = sh_dec_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELD_AMMO)

	sh_inc_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM);
	
	g_flora_curr_charging[id]=-1

	client_print(id,print_center,"You have %d fields left!",curr_num)
	progressBar(id,0)
	g_flora_field_cooldown[id]=cvar_val(float,pcvar_field_cooldown)
	

	//set field size
	entity_set_int(field_id,EV_INT_iuser2,1)

	//field not maxxed out yet
	entity_set_int(field_id,EV_INT_iuser3,0)


	entity_set_float(field_id, EV_FL_framerate, BASE_FRAMERATE)

	entity_set_int(field_id, EV_INT_sequence, 0)
	

	entity_get_vector(field_id,EV_VEC_origin,origin)
	origin[2]+=10.0
	entity_set_origin( field_id, origin)
	



	static Float:new_time,
			Float:new_radius,
			Float:new_core_radius

	static material[128]
	
	num_to_str(_:MAT_FLESH,material,charsmax(material))
	DispatchKeyValue( field_id, "material", material );

	new_radius = cvar_val(float, pcvar_field_radius)

	new_core_radius = cvar_val(float, pcvar_field_core_radius)
	
	new_time = cvar_val(float,pcvar_flora_field_time)

	entity_set_float(field_id,EV_FL_fuser2,new_time +FIELD_ACTIVE_TIME_BUFFER)

	entity_set_float(field_id, EV_FL_fuser3, new_radius)
	entity_set_float(field_id, EV_FL_fuser4, new_core_radius)

	
	sh_chat_message(id,gHeroID,"Hey, Flora. Note it down. This field will last %0.2f seconds. Can your remember that for mommie, sweetie?",

																	new_time)



	emit_sound(field_id, CHAN_ITEM, FIELD_HUM, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	entity_set_float(field_id,EV_FL_nextthink,floatadd(get_gametime(),FLORA_THINK_PERIOD))

	
}



/*

	we assume field two is already fully initialized!

	field one is the "new guy" and will be destroyed!

*/
form_merged_fields(id, field_one, field_two){

	if(!is_user_alive(id)){

				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Creator isnt alive! Nor merging")
		}
		return
	}

	if(pev_valid(field_one)!=2){
		
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Donor pdata unsafe! not merging")
		}
		return
	
	}
	
	if(pev_valid(field_two)!=2){
		
				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Host pdata unsafe! not merging")
		}
		return
	
	}
	
	if(!is_valid_ent(field_one)){

				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Donor invalid! not merging")
		}
		return
	}

	if(!is_valid_ent(field_two)){

				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Host invalid! not merging")
		}
		return
	}

	if(ent_about_to_die(field_one)){


				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Donor about to die! not merging")
		}
		return
	}
	if(ent_about_to_die(field_two)){


				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Host about to die! not merging")
		}
		return
	}

	static Float:origin_one[3],
			Float:origin_two[3],
			Float:ground_midpoint[3],
			Float:field_one_time,
			Float:field_one_radius,
			Float:field_one_core_radius,

			Float:field_two_time,
			Float:field_two_radius,
			Float:field_two_core_radius,

			field_one_size,
			field_two_size,

			Float:field_one_health,
			Float:field_two_health,

			Float:field_one_max_health,
			Float:field_two_max_health


	field_one_time = entity_get_float(field_one,EV_FL_fuser2)

	field_one_radius = entity_get_float(field_one, EV_FL_fuser3)

	field_one_core_radius = entity_get_float(field_one, EV_FL_fuser4)

	field_two_time = entity_get_float(field_two,EV_FL_fuser2)

	field_two_radius = entity_get_float(field_two, EV_FL_fuser3)

	field_two_core_radius = entity_get_float(field_two, EV_FL_fuser4)


	field_one_size = entity_get_int(field_one,EV_INT_iuser2)

	field_two_size = entity_get_int(field_two,EV_INT_iuser2)


	field_one_health = entity_get_float(field_one,EV_FL_health)-FIELD_HEALTH_EXTRA_BUFF

	field_two_health = entity_get_float(field_two,EV_FL_health)-FIELD_HEALTH_EXTRA_BUFF

	field_one_max_health = entity_get_float(field_one,EV_FL_max_health)-FIELD_HEALTH_EXTRA_BUFF

	field_two_max_health = entity_get_float(field_two,EV_FL_max_health)-FIELD_HEALTH_EXTRA_BUFF





	static Float:fl_vecminsx_one[3],
			Float:fl_vecmaxsx_one[3],
			Float:fl_vecminsx_two[3],
			Float:fl_vecmaxsx_two[3],
			Float:fl_vecminsx_final[3],
			Float:fl_vecmaxsx_final[3]


	entity_get_vector(field_one, EV_VEC_mins, fl_vecminsx_one)
	entity_get_vector(field_one, EV_VEC_maxs, fl_vecmaxsx_one)

	entity_get_vector(field_two, EV_VEC_mins, fl_vecminsx_two)
	entity_get_vector(field_two, EV_VEC_maxs, fl_vecmaxsx_two)


	add_3d_vectors(fl_vecminsx_one,fl_vecminsx_two,fl_vecminsx_final)
	add_3d_vectors(fl_vecmaxsx_one,fl_vecmaxsx_two,fl_vecmaxsx_final)



	entity_get_vector(field_one, EV_VEC_origin, origin_one)
	entity_get_vector(field_two, EV_VEC_origin, origin_two)

	add_3d_vectors(origin_two,origin_one,ground_midpoint)

	multiply_3d_vector_by_scalar(ground_midpoint,0.5,ground_midpoint)
	
	static Float:new_time,
			Float:new_radius,
			Float:new_core_radius,
			Float:new_core_hp,
			Float:new_core_max_hp



	new_core_hp = (square_cube_law_inc(field_one_health,field_two_health)*FLORA_FIELD_HEALTH_MERGE_EXTRA_MULT)+FIELD_HEALTH_EXTRA_BUFF


	new_core_max_hp = (square_cube_law_inc(field_one_max_health,field_two_max_health)*FLORA_FIELD_HEALTH_MERGE_EXTRA_MULT)+FIELD_HEALTH_EXTRA_BUFF

	new_radius = square_cube_law_inc(field_one_radius,field_two_radius)*FLORA_FIELD_RADIUS_MERGE_EXTRA_MULT

	new_core_radius = square_cube_law_inc(field_one_core_radius,field_two_core_radius)*FLORA_FIELD_RADIUS_MERGE_EXTRA_MULT
	
	new_time = square_cube_law_inc(field_one_time,field_two_time)*FLORA_FIELD_DURATION_MERGE_EXTRA_MULT

	entity_set_float(field_two,EV_FL_health, new_core_hp)
	entity_set_float(field_two, EV_FL_max_health, new_core_max_hp)
	
	entity_set_float(field_two,EV_FL_fuser2, new_time)

	entity_set_float(field_two, EV_FL_fuser3, new_radius)
	entity_set_float(field_two, EV_FL_fuser4, new_core_radius)

	entity_set_int(field_two, EV_INT_sequence, 0)



	sh_chat_message(id,gHeroID,"Hey, Flora. Note it down. This field will last %0.2f seconds. Can your remember that for mommie, sweetie?",

																	new_time)

	//is field maxxed out yet
	static bool:is_maxxed_out;

	is_maxxed_out = ((entity_get_int(field_two,EV_INT_iuser3))>0)

	entity_set_int(field_two,EV_INT_iuser2,field_two_size+field_one_size)
	
	entity_set_float(field_two,EV_FL_fuser1,cvar_val(float,pcvar_flora_charge_time))
	
	
	if(DEBUG){

		sh_chat_message(id,gHeroID,"Donor size is: %d", field_one_size)
		sh_chat_message(id,gHeroID,"Host size is: %d", field_two_size)

	}
	/*
	
		old size was 1. replace the model
	
	
	*/

	static final_size;
	final_size = field_two_size+field_one_size
	switch(final_size){
		case 0,1,2:{


			if(DEBUG){
				
				if(final_size!=2){
					sh_chat_message(id,gHeroID,"What?")
				}

			}
			
		}
		case 3,4:{


			engfunc(EngFunc_SetModel,  field_two , FLORA_FIELD_MODEL_LARGE );

			if(DEBUG){

				sh_chat_message(id,gHeroID,"We just set the model to the large one!")
				

			}

		}
		case 5,6:{


			engfunc(EngFunc_SetModel,  field_two , FLORA_FIELD_MODEL_LARGER );

			if(DEBUG){

				sh_chat_message(id,gHeroID,"We just set the model to the larger one!")
				

			}

		}
		default:{

			if(!is_maxxed_out){
				
				entity_set_int(field_two,EV_INT_iuser3,!is_maxxed_out)

				engfunc(EngFunc_SetModel,  field_two , FLORA_FIELD_MODEL_LARGEST );

				if(DEBUG){

					sh_chat_message(id,gHeroID,"We just set the model to the LARGEST one!")
					

				}
				sh_chat_message(id,gHeroID,"That one is huge, sweetie! I'm so proud of you.")
			}
		}
	}

	engfunc(EngFunc_SetSize,field_two, fl_vecminsx_final,fl_vecmaxsx_final)


	if(MERGE_DEBUG){

		server_print("This box will have this origin before getting dropped to ground:")

		print_vector(ground_midpoint,0)
		server_print("This box will have this mins box before getting dropped to ground:")
		print_vector(fl_vecminsx_final,0)
		server_print("This box will have this maxs box before getting dropped to ground:")
		print_vector(fl_vecmaxsx_final,0)



		server_print("Donor box had this origin:")

		print_vector(origin_one,0)
		server_print("Donor box had this mins box:")
		print_vector(fl_vecminsx_one,0)
		server_print("Donor box had this maxs box:")
		print_vector(fl_vecmaxsx_one,0)



		server_print("Host box had this origin:")

		print_vector(origin_two,0)
		server_print("Host box had this mins box:")
		print_vector(fl_vecminsx_two,0)
		server_print("Host box had this maxs box:")
		print_vector(fl_vecmaxsx_two,0)


		
	}
	static Float:framerate;

	framerate = max_macro(MIN_FRAMERATE,BASE_FRAMERATE/(float(final_size)))

	entity_set_float(field_two, EV_FL_framerate, framerate)
	entity_set_origin( field_two, ground_midpoint)
	engfunc(EngFunc_DropToFloor,field_two)

	sh_chat_message(id,gHeroID,"This spore is close to another one of yours! A bigger one will be formed between them.")
	sh_chat_message(id,gHeroID,"Did you hear what he said, Flora? You need to remember this. Promise?")





}

