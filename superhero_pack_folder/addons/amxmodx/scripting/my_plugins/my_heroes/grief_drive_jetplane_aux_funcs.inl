
refresh_weapon_origin(jet_id,weapon_id, Float:offset_float=30.0){



	static Float:jetplane_orig[3],
			Float:displace_vec[3],
			Float:true_displace_vec[3],
			left_or_right
	
	left_or_right = entity_get_int(weapon_id, EV_INT_iuser2)

	entity_get_vector(jet_id, EV_VEC_origin, jetplane_orig)

	my_velocity_by_aim(jet_id,1000.0,displace_vec)
	
	vector_norm(displace_vec,displace_vec)

	if(left_or_right<2){
		
		rotate_vector3(true_displace_vec,displace_vec, (left_or_right?-1.0:1.0)*(M_PI/2.0))
	
	}
	else if(left_or_right<3){
		vector_copy_var(displace_vec,true_displace_vec)
	}
	else if(left_or_right<5){

		true_displace_vec[0]=0.0;
		true_displace_vec[1]=0.0;
		true_displace_vec[2]=(((left_or_right<4)?-1.0:1.0)*0.3)+0.5;
	}
	else{

		rotate_vector3(true_displace_vec,displace_vec, (((left_or_right==5)||(left_or_right==6))?-1.0:1.0)*(M_PI/2.0))
		multiply_3d_vector_by_scalar(true_displace_vec, (((left_or_right==5)||(left_or_right==7))?2.0:3.0),true_displace_vec)

		

	}
	multiply_3d_vector_by_scalar(true_displace_vec,((left_or_right!=2)?1.0:0.10)*offset_float,true_displace_vec)

	add_3d_vectors(jetplane_orig,true_displace_vec,jetplane_orig)

	entity_set_origin( weapon_id,jetplane_orig)

}


weapon_array_destroy(user_weapon_array[],size_of_array = 3){

	for(new i=0;i<size_of_array;i++){


		destroy_one_weapon(user_weapon_array,i)



	}
	
}
destroy_one_weapon(user_weapon_array[],which_one){

	
	if(is_valid_ent(user_weapon_array[which_one])){
		remove_entity_safe(user_weapon_array[which_one]);
		user_weapon_array[which_one]=-1
	}
}

