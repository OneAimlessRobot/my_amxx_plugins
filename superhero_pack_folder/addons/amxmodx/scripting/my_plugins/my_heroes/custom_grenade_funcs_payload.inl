
random_fx_gren_effect_func(grenade_ent, Float:the_origin_of_expolosion[3],bool:make_sound=true){

	if ( !is_valid_ent(grenade_ent) || (pev_valid(grenade_ent)<=0) ) return



	new owner=pev(grenade_ent, pev_owner);

	if(!is_user_connected(owner)){
		remove_entity_safe(grenade_ent)
		return
	}

	static sh_custom_color:the_color,
			fx_id:fx_num;

	fx_num =  grenade_flags_and_fields[grenade_ent][grenade_fx]


	the_color = FX_COLOR_OFFSET(fx_num)

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(grenade_ent, EV_FL_fuser2)

	the_origin_of_expolosion[2] = the_origin_of_expolosion[2]+30.0
	make_shockwave(the_origin_of_expolosion,
				the_effect_radius*0.5,
				LineColors[the_color],1,20,20,1)

	if(make_sound&&strlen(sh_grenade_structs_arr[GREN_RANDOM_FX][sh_grenade_break_sound])>0){

		emit_sound(grenade_ent, CHAN_WEAPON,
						sh_grenade_structs_arr[GREN_RANDOM_FX][sh_grenade_break_sound],
						VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
}
default_neutral_effect_func(grenade_ent,sh_grenade_type:gren_type, Float:the_origin_of_expolosion[3],bool:make_sound=true){

	if ( !is_valid_ent(grenade_ent) ) return

	new owner=pev(grenade_ent, pev_owner);

	if(!is_user_connected(owner)){
		remove_entity_safe(grenade_ent)
		return
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(grenade_ent, EV_FL_fuser2)


	the_origin_of_expolosion[2] = the_origin_of_expolosion[2]+30.0
	make_shockwave(the_origin_of_expolosion,
				the_effect_radius*0.5,
				LineColors[sh_grenade_structs_arr[gren_type][grenade_color_num]],1,20,20,1)

	if(make_sound&&(strlen(sh_grenade_structs_arr[gren_type][sh_grenade_break_sound])>0)){

		emit_sound(grenade_ent, CHAN_WEAPON,
						sh_grenade_structs_arr[gren_type][sh_grenade_break_sound],
						VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
}

gren_trail_fx(ent_id,sh_grenade_type:gren_type){

	static sh_custom_color:color_const,
			fx_id:fx_num

	color_const = sh_grenade_structs_arr[gren_type][grenade_color_num]
	fx_num = FX_ID_NONE

	switch(gren_type){

		case GREN_NONE:{

			return
		
		}
		case GREN_RANDOM_FX:{

			/*
			
				this strategy has very, very, very short legs...
				
				but it will work for now.

				I will need a gigantic entity array eventually,
				
				like I have with penguin and gambit, though...

			*/

			fx_num = sh_gen_effect()
			color_const = FX_COLOR_OFFSET(fx_num)
			
			grenade_flags_and_fields[ent_id][grenade_fx] = fx_num



		}
		default:{

		}
	}
	glow(ent_id, LineColors[color_const][0],LineColors[color_const][1],LineColors[color_const][2],150, true)
	trail(ent_id,color_const,10,5)
	
}
bool:gren_effect_neutral(grenade_ent, sh_grenade_type:gren_type, Float:the_origin_of_expolosion[3], bool:make_sound=true){

	switch(gren_type){

		case GREN_NONE:{
			return false
		}
		case GREN_RANDOM_FX:{

			random_fx_gren_effect_func(grenade_ent,the_origin_of_expolosion,make_sound)
			return true

		}
		case GREN_CONC:{
			
			static Float:the_effect_radius;

			the_effect_radius = entity_get_float(grenade_ent, EV_FL_fuser2)


			tank_impact_shot_fx(grenade_ent,the_origin_of_expolosion,
						floatround(0.04*the_effect_radius),
						255,
						0.04*the_effect_radius)

			explosion(-1,grenade_ent,the_effect_radius,100.0,5.0,2000.0,0,1,_,explosion_sfx_show_nothing,
								_,_,_,_,_,true)

			explosion_custom_entity(grenade_ent,the_effect_radius,100.0,"func_breakable",_,explosion_sfx_show_nothing)

			return false
		}
		default:{

			default_neutral_effect_func(grenade_ent,gren_type,the_origin_of_expolosion,make_sound)
			return true
		}
	}
	return false
}
gren_effect_user(grenade_ent,tg,attacker,sh_grenade_type:gren_type, size_here = 1){

	switch(gren_type){

		case GREN_SLEEP:{

			sh_sleep_user(tg,attacker, _,_,true,-1)
		
		}
		case GREN_CHAFF:{

			sh_chaff_user(tg)
		}
		case GREN_MOLLY:{
			
			sh_molly_user(tg,attacker,BURN_TIME*float(size_here),
								BURN_DAMAGE*float(size_here))
		}
		case GREN_CO2:{
			
			sh_co2_user(tg,attacker)
			
		}
		case GREN_SHOCK:{
			sh_shock_user(tg,attacker,3.0,_,_,250.0)
		}
		case GREN_FREEZE:{
			
			sh_freeze_user(tg,attacker,_,130.0)
		}
		case GREN_DISRUPT:{
			
			sh_disrupt_user(tg,attacker, _,-1)
		}
		case GREN_SHRAPNEL:{
			
			sh_bleed_user(tg,attacker,BLEED_MINI,-1,0)
		}
		case GREN_MARKER:{
			
			track_user(tg,attacker,1,0.1,2.0,20.0,
					sh_grenade_structs_arr[gren_type][grenade_color_num],true,1.0)
		}
		case GREN_WET:{
			
			sh_wet_user(tg,attacker,90.0);
		}
		case GREN_RANDOM_FX:{
			sh_effect_user_direct(tg, attacker,10.0*float(size_here),-1,grenade_flags_and_fields[grenade_ent][grenade_fx])
		}
		case GREN_HAZE:{
			
			sh_reset_player_stat_boosts(tg,attacker)

		
		}
		case GREN_TEST:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,1,false)
		}
		case GREN_TEST2:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_DEFENSE_MULT,1,true)
		}
		case GREN_TEST3:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,6,false)
		}
		case GREN_TEST4:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,5,false)
		}
		case GREN_TEST5:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,4,false)
		}
		case GREN_TEST6:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,3,false)
		}
		case GREN_LSD:{
		
			sh_hallucinate_user(tg,attacker,300.0,0.0,-1)
		}

	}
	
}


grenade_apply_radius_effect(entity_id,owner_entity,sh_grenade_type:the_gren_type,size_here = 1){

	if(!is_valid_ent(entity_id)){

		return
	}
	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(entity_id, EV_FL_fuser2)

	static entlist[33];
	new numfound = find_sphere_class(entity_id,"player",
					the_effect_radius,
					entlist,
					charsmax(entlist));

	for( new i= 0;(i< numfound);i++){

		new pid = entlist[i];
		if( !is_user_alive(pid) ) continue


		//oh my days...
		if(pev_valid(entity_id)!=2){

			return

		}

		if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
							&&
			sh_clients_are_same_team(owner_entity,pid)){
				
			continue

		}
		if(!ExecuteHam( Ham_FVisible,entity_id,pid)){
			
			continue

		}
		gren_effect_user(entity_id,pid,owner_entity,the_gren_type,size_here)
	}
}
