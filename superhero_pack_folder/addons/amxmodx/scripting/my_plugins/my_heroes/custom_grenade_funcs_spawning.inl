
stock ham_is_here=0
stock ham_is_on=0
stock HamHook:the_damage_ham_hook;

new const DMG_DEBUG = 1
public grenade_field_got_hurt_sfx(this, idinflictor, idattacker, Float:damage, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)<=0){
		return HAM_IGNORED
	
	}
	
	if(pev_valid(idattacker)<=0){
		return HAM_IGNORED
	
	}
	if(!is_user_connected(idattacker)){
		return HAM_IGNORED
	
	}
	if(pev_valid(idinflictor)<=0){
		return HAM_IGNORED
	
	}
	if(DMG_DEBUG){
		
		server_print("Did we damage a field?^n")

	}
	if(!entity_is_of_classname(this, EFFECT_FIELD_CLASSNAME)){

		return HAM_IGNORED
	}

	emit_sound(this,
				CHAN_WEAPON,
				GENERIC_PAIN_SOUND,
				VOL_NORM,
				ATTN_NORM,
				0,
				generate_int(PITCH_LOW,PITCH_HIGH,40))

	static Float:origin[3]

	entity_get_vector(this, EV_VEC_origin,origin)
	

	if(DMG_DEBUG){
		
		server_print("The field with id %d has received %0.7f damage!^n",this ,damage)

	}
	make_sparks(origin)
	
	return HAM_IGNORED;
}

/*

	we assume field two is already fully initialized!

	field one is the "new guy" and will be destroyed!

*/
form_merged_fields(id, field_one, field_two){

	static bool:will_print;

	will_print = bool:is_user_connected(id)

	if(pev_valid(field_one)!=2){
		
		if(DEBUG&&will_print){
			sh_chat_message(id,_,"Donor pdata unsafe! not merging")
		}
		return
	
	}
	
	if(pev_valid(field_two)!=2){
		
				
		if(DEBUG&&will_print){
			sh_chat_message(id,_,"Host pdata unsafe! not merging")
		}
		return
	
	}
	
	if(!is_valid_ent(field_one)){

				
		if(DEBUG&&will_print){
			sh_chat_message(id,_,"Donor invalid! not merging")
		}
		return
	}

	if(!is_valid_ent(field_two)){

				
		if(DEBUG&&will_print){
			sh_chat_message(id,_,"Host invalid! not merging")
		}
		return
	}

	if(ent_about_to_die(field_one)){


				
		if(DEBUG&&will_print){
			sh_chat_message(id,_,"Donor about to die! not merging")
		}
		return
	}
	if(ent_about_to_die(field_two)){


		if(DEBUG&&will_print){
			sh_chat_message(id,_,"Host about to die! not merging")
		}
		return
	}

	static Float:origin_one[3],
			Float:origin_two[3],
			Float:ground_midpoint[3],
			Float:field_one_time,
			Float:field_one_radius,

			Float:field_two_time,
			Float:field_two_radius,

			field_one_size,
			field_two_size,

			Float:field_one_health,
			Float:field_two_health,

			Float:field_one_max_health,
			Float:field_two_max_health


	field_one_time = entity_get_float(field_one,EV_FL_fuser1)

	field_one_radius = entity_get_float(field_one, EV_FL_fuser2)

	field_two_time = entity_get_float(field_two,EV_FL_fuser1)

	field_two_radius = entity_get_float(field_two, EV_FL_fuser2)

	field_one_size = entity_get_int(field_one,EV_INT_iuser3)

	field_two_size = entity_get_int(field_two,EV_INT_iuser3)

	


	field_one_health = entity_get_float(field_one,EV_FL_health) - GRENADE_FIELD_HEALTH_BUFF

	field_two_health = entity_get_float(field_two,EV_FL_health) - GRENADE_FIELD_HEALTH_BUFF

	field_one_max_health = entity_get_float(field_one,EV_FL_max_health) - GRENADE_FIELD_HEALTH_BUFF

	field_two_max_health = entity_get_float(field_two,EV_FL_max_health) - GRENADE_FIELD_HEALTH_BUFF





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


	entity_set_size(field_two, fl_vecminsx_final,fl_vecmaxsx_final)

	entity_get_vector(field_one, EV_VEC_origin, origin_one)
	entity_get_vector(field_two, EV_VEC_origin, origin_two)

	add_3d_vectors(origin_two,origin_one,ground_midpoint)

	multiply_3d_vector_by_scalar(ground_midpoint,0.5,ground_midpoint)
	
	static Float:new_time,
			Float:new_radius,
			Float:new_core_hp,
			Float:new_core_max_hp


	new_core_hp = (square_cube_law_inc(field_one_health,field_two_health) * GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT) + GRENADE_FIELD_HEALTH_BUFF

	new_core_max_hp = (square_cube_law_inc(field_one_max_health,field_two_max_health) * GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT) + GRENADE_FIELD_HEALTH_BUFF

	new_radius = square_cube_law_inc(field_one_radius,field_two_radius) * GRENADE_FIELD_RADIUS_MERGE_EXTRA_MULT

	new_time = square_cube_law_inc(field_one_time,field_two_time) * GRENADE_FIELD_DURATION_MERGE_EXTRA_MULT

	entity_set_float(field_two, EV_FL_health, new_core_hp)
	entity_set_float(field_two, EV_FL_max_health, new_core_max_hp)
	
	entity_set_float(field_two, EV_FL_fuser1, new_time)

	entity_set_float(field_two, EV_FL_fuser2, new_radius)



	entity_set_int(field_two,EV_INT_iuser3,field_two_size+field_one_size)
	
	entity_set_int(field_two,EV_INT_iuser4,(field_two_size+field_one_size) >= GRENADE_MAX_FIELD_SIZE)
	
	
	if(DEBUG&&will_print){

		sh_chat_message(id,_,"Donor size is: %d", field_one_size)
		sh_chat_message(id,_,"Host size is: %d", field_two_size)

	}
	entity_set_origin(field_two, ground_midpoint)
	
	if(will_print){
	
		sh_chat_message(id,_,"This field is close to another one of the same type! A bigger one will be formed between them.")
	
	}




}

bool:spawn_grenade_entity_field(owner_ent,Float:gren_origin[3], sh_grenade_type:the_gren_type){

	if(!sh_grenade_structs_arr[the_gren_type][create_effect_field]){

		return false

	}

	if((sh_grenade_structs_arr[the_gren_type][effect_field_duration] <
		sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_think_period]<=0.0)
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_duration]<=0.0)){


		return false


	}

	static field_ent = -1;

	field_ent = -1
	field_ent = create_entity("func_breakable")

	if(field_ent<=0){


		return false
	}

	entity_set_string(field_ent, EV_SZ_classname, EFFECT_FIELD_CLASSNAME)

	
	entity_set_edict(field_ent, EV_ENT_owner, owner_ent)

	entity_set_model(field_ent, SPHERE_MODEL)

	entity_set_int(field_ent, EV_INT_solid, SOLID_BBOX)


	entity_set_int(field_ent, EV_INT_effects, LAG_MINIMIZE_MODE?0:EF_BRIGHTLIGHT)

	glow(field_ent,LineColors[sh_grenade_structs_arr[the_gren_type][grenade_color_num]][0],
				LineColors[sh_grenade_structs_arr[the_gren_type][grenade_color_num]][1],
				LineColors[sh_grenade_structs_arr[the_gren_type][grenade_color_num]][2],255,1)
	
	entity_set_int(field_ent, EV_INT_movetype, MOVETYPE_TOSS)

	entity_set_float(field_ent, EV_FL_health, DEFAULT_FIELD_HP+GRENADE_FIELD_HEALTH_BUFF)
	entity_set_float(field_ent, EV_FL_max_health, DEFAULT_FIELD_HP+GRENADE_FIELD_HEALTH_BUFF)

	entity_set_float(field_ent, EV_FL_fuser2,  sh_grenade_structs_arr[the_gren_type][field_effect_radius])
	
	static Float:bbox_min[3],
			Float:bbox_max[3]
	
	bbox_min[0] = bbox_min[1] = -FIELD_BBOX_SIZE
	
	bbox_min[2] = -FIELD_BBOX_SIZE
	

	bbox_max[0] = bbox_max[1] = FIELD_BBOX_SIZE

	bbox_max[2] = FIELD_BBOX_SIZE

	entity_set_size(  field_ent, bbox_min, bbox_max );

	
	entity_set_float(field_ent, EV_FL_renderamt, 30.0)
	
	
	//newborn field has size 1!
	entity_set_int(field_ent,EV_INT_iuser3, 1)

	
	//newborn field isnt maxxed out
	entity_set_int(field_ent,EV_INT_iuser4, 0)
	
	entity_set_float(field_ent, EV_FL_gravity, 6.0)
	entity_set_int(field_ent,EV_INT_iuser1,the_gren_type)

	entity_set_float(field_ent, EV_FL_fuser1, sh_grenade_structs_arr[the_gren_type][effect_field_duration])
	
	gren_origin[2] += FIELD_BBOX_SIZE*1.0
	entity_set_origin(field_ent,gren_origin)



	drop_to_floor(field_ent);
	
	
	field_flags_and_fields[field_ent][will_merge_with_entity_id] = -1

	if(sh_grenade_structs_arr[the_gren_type][create_callback_id]>=0){

		callfunc_begin_i(sh_grenade_structs_arr[the_gren_type][create_callback_id])
		callfunc_push_int(field_ent)
		callfunc_push_int(owner_ent)
		callfunc_push_int(the_gren_type)
		callfunc_end()

	}

	if(!ham_is_here){
		the_damage_ham_hook=RegisterHam(Ham_TakeDamage,"func_breakable","grenade_field_got_hurt_sfx",_,true)
		ham_is_here=1;
	}
	if(!ham_is_on){
		EnableHamForward(the_damage_ham_hook)
		ham_is_on=1;
	}

	entity_set_float(field_ent, EV_FL_takedamage, DAMAGE_YES)

	static material[128]
	
	num_to_str(MAT_METAL,material,charsmax(material))
	DispatchKeyValue( field_ent, "material", material );

	

	entity_set_float(field_ent, EV_FL_nextthink, get_gametime() + sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
	
	
	return true
	
}


look_for_field_to_merge_with(field_ent,sh_grenade_type:the_gren_type){


	if(!is_valid_ent(field_ent)){

		return -1
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(field_ent, EV_FL_fuser2)



	static entlist[33];
	new numfound = find_sphere_class(field_ent,EFFECT_FIELD_CLASSNAME,
					the_effect_radius,
					entlist,
					charsmax(entlist));
	
	for( new i= 0;(i< numfound);i++){

		new eid = entlist[i];
		if( !is_valid_ent(eid) ) continue
		
		//oh my days...
		if(pev_valid(field_ent)!=2){

			return -1

		}
		if(!ExecuteHam( Ham_FVisible,field_ent,eid)){
			
			continue

		}


		static sh_grenade_type:the_gren_type_looped = enum_zero;
		
		the_gren_type_looped = sh_grenade_type:entity_get_int(eid,EV_INT_iuser1)

		if((eid!=field_ent)&&(the_gren_type_looped == the_gren_type)){

			return eid
		}

	}

	return -1
}


launch_custom_grenade(id,sh_grenade_type:the_type)
{

if(!is_user_alive(id)){

	return
}


static func_id;
func_id = get_func_id("custom_grenade_post_launch_callback",PLUGIN_ID_HERE)

curr_grenade_charge[id][the_grenade_type] = the_type;

static the_model_name_here[128]

USER_IS_LANCIRANO_ON_CURRENT_NADE(id)
						?
		copy(the_model_name_here, charsmax(the_model_name_here), LANCIRANO_PILL_MODEL)

						:
		copy(the_model_name_here, charsmax(the_model_name_here), sh_grenade_structs_arr[the_type][sh_grenade_modelname])

		
launch_projectile_native(id,
	(USER_IS_LANCIRANO_ON_CURRENT_NADE(id)?cvar_val(float, pcvar_lancirano_speed_mult):1.0)*sh_grenade_structs_arr[the_type][sh_grenade_throw_speed]*
				(curr_grenade_charge[id][curr_charge_time]/sh_grenade_structs_arr[the_type][max_charge_time]),
	GRENADE_REAL_THINK_TIME,
	SH_CUSTOM_GRENADE_CLASSNAME,
	the_model_name_here,
	"info_target",
	Float:{-2.0,-2.0,-2.0},
	Float:{2.0,2.0,2.0},
	10.0,
	5.0,
	true,
	SOLID_BBOX,
	MOVETYPE_BOUNCE,
	LAG_MINIMIZE_MODE?0:EF_DIMLIGHT,
	1.0,
	PLUGIN_ID_HERE,
	func_id)


}

