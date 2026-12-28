#if defined sh_aux_funcs_misc_pt4
  #endinput
#endif
#define sh_aux_funcs_misc_pt4

/*

	if the current punch angle length is lower than that number,
	
	the function will apply the resulting vector right away
	
	if said number is also >= 0.0 !


*/
stock get_player_punch_angle(id,
								Float:recoil_to_give,
								Float:new_punch_angle_vec[3],
								Float:prev_punch_angle_vec[3] = {0.0,0.0,0.0},
								Float:length_threshold_for_setting = -1.0,
								bool:debug_value = false){

	
	static Float:tmp_inc[3],
		Float:tmp_out[3],
		Float:tmp_here[3],
		bool:will_set
	
	will_set = false;

	bzero_float(tmp_inc);

	bzero_float(tmp_out);

	entity_get_vector(id, EV_VEC_punchangle, tmp_here)

	static Float:length_here;

	length_here = vector_length_var(tmp_here)
	
	will_set = (length_threshold_for_setting>=0.0)&&(length_here<=length_threshold_for_setting)

	if(debug_value){

		server_print("punch angle retrieval function!^nThis is the initial punch angle vector:^n")
		print_vector(tmp_here)

		server_print("The length of the initial punch anglee vector: %0.7f^nOur threshold constant for setting: %0.7f^nWill we set? %s^n",
					length_here,
					length_threshold_for_setting,
					will_set?"Yes!":"No...")
					

	}

	generate_float_vector(tmp_inc,0.0,
							recoil_to_give,
							90,
							0,
							1,
							3)

	

	linear_comb_vectors(tmp_inc, prev_punch_angle_vec, tmp_out)
	
	linear_comb_vectors(tmp_inc,tmp_out,new_punch_angle_vec,0.0)
	
	linear_comb_vectors(tmp_inc,tmp_here,prev_punch_angle_vec,0.0)

	
	
	if(will_set){
	
		entity_set_vector(id, EV_VEC_punchangle, tmp_out)
	
	}
	if(debug_value){

		server_print("End of punch angle retrieval function!^nThis is the final punch angle vector:^n")
		print_vector(new_punch_angle_vec)
		server_print("This is the previous punch angle vector:^n")
		print_vector(prev_punch_angle_vec)
		
		if(will_set){
		
			server_print("The value that went to the player (We did set):^n")
			print_vector(tmp_out)
		}
					

	}


}
/*

Get_BitVar(silencer_mode_mask,id)?DART_PISTOL_RECOIL_STACK:DART_PISTOL_RECOIL_STACK_UNSIL

*/
stock modulate_player_recoil(id,
								Float:dst_vector[3],
								Float:recoil_boost = 1.0,
								Float:recoil_max = -1.0,
								bool:debug_value = false){

	static Float:Push[3],
		bool:will_ignore

	will_ignore = false;

	pev(id, pev_punchangle, Push)

	static Float:length_here;

	length_here = vector_length_var(Push)

	will_ignore = (recoil_max>=0.0)&&(length_here>recoil_max)

	if(debug_value){

		server_print("punch angle stack function!^nThis is the initial punch angle vector:^n")
		print_vector(Push)

		server_print("The length of the initial punch anglee vector: %0.7f^nThe max recoil length that allows setting: %0.7f^nWill we ignore? %s^n",
					length_here,
					recoil_max,
					will_ignore?"Yes!":"No...")
					

	}

	if(!will_ignore){

		sub_3d_vectors(Push, dst_vector, Push)

		multiply_3d_vector_by_scalar(Push,
			(recoil_max>recoil_boost)
					?
			clamp_macro(recoil_boost,0.0,recoil_max/length_here)
					:
				recoil_boost,
				Push)
		
		add_3d_vectors(Push, dst_vector, Push)
		set_pev(id, pev_punchangle, Push)

	}
}

stock experimental_get_user_weapon_ent_with_id(id, &wpn_classid=-1){


	static weapon_ent
	weapon_ent = get_pdata_cbase(id, m_pActiveItem, XO_PLAYER)
	
	if(pev_valid(weapon_ent)==2){
		
		wpn_classid = get_pdata_int(weapon_ent, m_iId, XO_WEAPON)
		return weapon_ent 
	}

	return -1;


}
stock experimental_get_user_weapon_id_with_ent(id, &wpn_entity=-1){


	wpn_entity = get_pdata_cbase(id, m_pActiveItem, XO_PLAYER)
	
	if(pev_valid(wpn_entity)==2){

		return get_pdata_int(wpn_entity, m_iId, XO_WEAPON)
	}

	return -1;


}

stock randomize_vector_with_coeff(Float:coeff,Float:vec_to_randomize[3]){
	
	
	static Float:normal_speed[3],
		Float:norm_speed_random[3],
		Float:speed,
		Float:norm_random_speed;
	
	speed = vector_length_3d(vec_to_randomize)

	multiply_3d_vector_by_scalar(vec_to_randomize,1.0/speed,normal_speed);

	static Float:rnd_floatx,
		Float:rnd_floaty,
		Float:rnd_floatz

	rnd_floatx=generate_float(-coeff,coeff)
	rnd_floaty=generate_float(-coeff,coeff)
	rnd_floatz=generate_float(-coeff,coeff)

	norm_speed_random[0]=normal_speed[0]+rnd_floatx
	norm_speed_random[1]=normal_speed[1]+rnd_floaty
	norm_speed_random[2]=normal_speed[2]+rnd_floatz

	norm_random_speed=vector_length_3d(norm_speed_random);
	multiply_3d_vector_by_scalar(norm_speed_random,speed/norm_random_speed,norm_speed_random);
	multiply_3d_vector_by_scalar(norm_speed_random,1.0,vec_to_randomize);
	
}
stock Float:get_user_curr_speed_ratio(id){


	static Float:curr_maxspeed,
			my_weapon_ids:wpn_id,
			Float:curr_user_movespeed_vec[3],
			Float:curr_user_movespeed_val,
			Float:speed_ratio_calculated_here = 1.0

	speed_ratio_calculated_here = 1.0

	entity_get_vector(id,EV_VEC_velocity,curr_user_movespeed_vec)

	curr_user_movespeed_val = vector_length_var(curr_user_movespeed_vec)

	wpn_id = my_weapon_ids:get_user_weapon(id)

	curr_maxspeed = max_macro(max_macro(wlt_get_def_movespeed(wpn_id),sh_get_user_sh_maxspeed(id, _:wpn_id)),get_user_maxspeed(id))

	speed_ratio_calculated_here = clamp_macro(curr_user_movespeed_val/curr_maxspeed,0.01,0.99)

	return speed_ratio_calculated_here
}
stock randomize_vector_using_player_speed(id,Float:vec_to_randomize[3], Float:coeff_to_use){



	static Float:coeff_to_multiply_with,
			Float:coeff_to_multiply_with_extra
	
	coeff_to_multiply_with = get_user_curr_speed_ratio(id)*coeff_to_use

	randomize_vector_with_coeff(coeff_to_multiply_with,vec_to_randomize)

}

/*


	if the current weapon id equipped isnt what is given as a parameter, it does nothing to the vector!

	if (next_attack_cooldown - get_gametime()) > 0.0, the vector will get some spread!

	this value will be divided by attack_period

	and that will decide how much spread to give.
	the higher the fraction the less spread if inv is true



*/

stock randomize_vector_using_last_player_weapon_attack(id,Float:vec_to_randomize[3], Float:coeff_to_use,
																						Float:next_attack_cooldown,
																						Float:attack_period,
																						my_weapon_ids:weapon_id,
																						bool:inv = true,
																						bool:debug_value=false){



	static Float:coeff_to_multiply_with,
			Float:user_weapon_idle,
			Float:coeff_to_multiply_with_extra,
			entity,
			my_weapon_ids:here_weapon_id;
	


	entity = experimental_get_user_weapon_ent_with_id(id,_:here_weapon_id)
	
	if(!pev_valid(entity)){

		return
	}

	if(here_weapon_id != weapon_id){

		return
	}


	user_weapon_idle = (next_attack_cooldown - get_gametime())

	
	if(debug_value){

		server_print("Randomize velocity with weapon idle!! Initial vector:^n")
		print_vector(vec_to_randomize)

		server_print("Randomize velocity with weapon idle!!^nInitial weapon idle is: %0.7f^nReference attack period is: %0.7f^n",
																							user_weapon_idle,
																							attack_period)
																				

	}
	static Float:raw_fraction;

	raw_fraction = clamp_macro((user_weapon_idle/attack_period),0.001,1.0)


	coeff_to_multiply_with_extra = (
									inv?
									
									(1.0-raw_fraction)
													:
									raw_fraction
									)
									
	
	coeff_to_multiply_with = coeff_to_multiply_with_extra*coeff_to_use

	randomize_vector_with_coeff(coeff_to_multiply_with,vec_to_randomize)


	if(debug_value){

		server_print("Randomize velocity with weapon idle! Obtained constant for randomizing: %0.7f^n",
											coeff_to_multiply_with)
											
		server_print("Obtained punch attack period ratio: %0.7f^n",coeff_to_multiply_with_extra)

		server_print("Final speed vector:^n")
		
		print_vector(vec_to_randomize)

	}

}
stock randomize_vector_using_player_punch_angle(id,
												Float:vec_to_randomize[3],
												Float:coeff_to_use,
												Float:max_punch_angle,
												bool:inv = true,
												bool:debug_value = false,
												bool:use_custom_punchangle_vector=false,
												Float:custom_punchangle_vector[3] = {0.0,0.0,0.0}){
	
	if(debug_value){


		server_print("Randomize velocity with punch angle! Initial vector:^n")
		print_vector(vec_to_randomize)

	}


	static Float:coeff_to_multiply_with,
			Float:user_punch_angle[3],
			Float:user_punchangle_to_use[3],
			Float:user_curr_punch_angle_len,
			Float:coeff_to_multiply_with_extra
	
	coeff_to_multiply_with = 0.0
	
	entity_get_vector(id,EV_VEC_punchangle,user_punch_angle)

	

	add_3d_vectors(Float:{0.0,0.0,0.0},
								use_custom_punchangle_vector
											?
										custom_punchangle_vector
											:
										user_punch_angle
										,
										user_punchangle_to_use)
	
	if(debug_value){


		server_print("Our punch angle init!!!!!!:^n")
		print_vector(user_punchangle_to_use)

	}


	static Float:punch_angle_length_here;

	punch_angle_length_here = vector_length_3d(user_punchangle_to_use)


	if(debug_value){


		server_print("Punch angle length init here!!!!!: %0.7f^n",
											punch_angle_length_here)

	}


	user_curr_punch_angle_len = clamp_macro(punch_angle_length_here,0.01,max_punch_angle*0.99)
	
	coeff_to_multiply_with_extra = (
									inv?
									
									(1.0-(user_curr_punch_angle_len/max_punch_angle))
													:
									(user_curr_punch_angle_len/max_punch_angle)
									)
	
	coeff_to_multiply_with = coeff_to_multiply_with_extra*coeff_to_use

	randomize_vector_with_coeff(coeff_to_multiply_with,vec_to_randomize)

	if(debug_value){

		server_print("Randomize velocity with punch angle! Obtained constant for randomizing: %0.7f^n",
											coeff_to_multiply_with)
		
		server_print("Punch angle length here: %0.7f^n",
											user_curr_punch_angle_len)

		server_print("Obtained punch angle ratio: %0.7f^n",coeff_to_multiply_with_extra)

		server_print("Final speed vector:^n")
		
		print_vector(vec_to_randomize)

	}

}

