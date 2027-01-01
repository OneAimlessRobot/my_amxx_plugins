#if defined sh_aux_math_funcs_pt1
  #endinput
#endif
#define sh_aux_math_funcs_pt1


stock sv_gravity_pcvar = -1,
	Float:dummy_vector[3]

stock init_gravity_pcvar(){

	
	if(sv_gravity_pcvar <=0){
	
		sv_gravity_pcvar=create_cvar("sv_gravity","800")
	
	}
}

#if !defined MYMATH_FLEQ_TOLERANCE
	#define MYMATH_FLEQ_TOLERANCE 0.000005
#endif


#define MYMATH_FLEQ(%1,%2) (((%1) <= ((%2) + MYMATH_FLEQ_TOLERANCE)) && ((%1) >= ((%2) - MYMATH_FLEQ_TOLERANCE)))


stock put_object_on_wall_from_aimer(aimer_id,ent_id, const Float:imput_mins[3], const Float:input_maxs[3], Float:in_and_out_vec[3]={0.0,0.0,0.0},
							bool:use_custom_direction_vec = false,
							Float:custom_direction_vector[3] = {0.1,0.0,0.0},
							Float:max_dist_if_custom = 9999.0,
							ignore_monsters_flag_sum = 0){


	static Float:vOrigin[3]
	pev(aimer_id, pev_origin, vOrigin)

	static Float:vTraceDirection[3], Float:vTraceEnd[3]
	

	if(use_custom_direction_vec){

		vector_norm(custom_direction_vector,custom_direction_vector);
		multiply_3d_vector_by_scalar(custom_direction_vector, max_dist_if_custom,vTraceDirection)

	}
	else{
		
		my_velocity_by_aim(aimer_id, 9999.0, vTraceDirection,dummy_vector);

	}
	vTraceEnd[0] = vTraceDirection[0] + vOrigin[0]
	vTraceEnd[1] = vTraceDirection[1] + vOrigin[1]
	vTraceEnd[2] = vTraceDirection[2] + vOrigin[2]

	static  tr = 0;
	tr = create_tr2()
	if(tr<=0){

		return;
	}

	engfunc(EngFunc_TraceLine, vOrigin, vTraceEnd, ignore_monsters_flag_sum, aimer_id, tr)
	get_tr2(tr, TR_vecEndPos, in_and_out_vec)

	free_tr2(tr)

	static Float:fGaps[6], Float:fVec1[3],
		Float:fCurrentGap

	fGaps[0] = -imput_mins[0]
	fGaps[1] = input_maxs[0]
	fGaps[2] = -imput_mins[1]
	fGaps[3] = input_maxs[1]
	fGaps[4] = -imput_mins[2]
	fGaps[5] = input_maxs[2]

	sub_3d_vectors(in_and_out_vec, Float:{0.0, 0.0, 9999.9}, fVec1)
	engfunc(EngFunc_TraceLine, in_and_out_vec, fVec1, DONT_IGNORE_MONSTERS, ent_id, 0)
	get_tr2(0, TR_vecEndPos,in_and_out_vec)

	for ( new i = 0; i < 6; i ++ )
	{
		multiply_3d_vector_by_scalar(fDirections[i], 9999.9, fVec1)
		add_3d_vectors(fVec1, in_and_out_vec, fVec1)
		engfunc(EngFunc_TraceLine, in_and_out_vec, fVec1, DONT_IGNORE_MONSTERS, ent_id, 0)
		get_tr2(0, TR_vecEndPos, fVec1)
		fCurrentGap = vector_distance_3d(in_and_out_vec, fVec1)

		if ( fCurrentGap < fGaps[i] )
		{
			get_tr2(0, TR_vecPlaneNormal, fVec1)
			multiply_3d_vector_by_scalar(fVec1, fGaps[i] - fCurrentGap, fVec1)
			add_3d_vectors(in_and_out_vec, fVec1, in_and_out_vec)
		}
	}

	engfunc(EngFunc_SetOrigin, ent_id, in_and_out_vec)
	entity_set_vector(ent_id,EV_VEC_vuser2,in_and_out_vec)
}
stock multiply_3d_vector_by_scalar(Float:in_vec[],Float:scalar,Float:out_vec[],vec_size=3){
	
	for(new i=0;i<vec_size;i++){
		out_vec[i]=in_vec[i]*scalar
			
	}

}
stock add_3d_vectors(Float:a_vec[],Float:b_vec[],Float:out_vec[], vec_size = 3) {
	
	for(new i=0;i<vec_size;i++){
		out_vec[i]=a_vec[i]+b_vec[i]
			
	}

}
stock sub_3d_vectors(Float:a_vec[],Float:b_vec[],Float:out_vec[], vec_size = 3) {
	
	for(new i=0;i<vec_size;i++){
		out_vec[i]=a_vec[i]-b_vec[i]
			
	}

}
stock mirror_3d_vec(Float:in_vec[],Float:out_vec[], vec_size = 3) {
	
	for(new i=0;i<vec_size;i++){
		out_vec[i]=-in_vec[i]
			
	}

}

stock Float:dot_product( Float:input_a[], Float:input_b[], vec_size = 3) {
	
	static Float:result;
	result = 0.0;
	for (new i = 0; i < vec_size; i++) {
		
		result += input_a[i] * input_b[i];
		
	}
	return result;
	
}
stock bool:vectors_are_equal(const Float:vec1[], const Float:vec2[], vec_size = 3) {

	static bool:result;
	result = true;
	for (new i = 0; i < vec_size; i++) {
		
		result = result && (vec1[i] == vec2[i]) 
		
	}
	return result;
}

stock vector_copy_var( Float:input[], Float:output[], vec_size = 3) {
	
	for (new i = 0; i < vec_size; i++) {
		
		output[i] = input[i];
		
	}
	
}
stock cellwise_scalar_add( Float:input_a[], Float:scalar, Float:output[], vec_size = 3) {
	
	for (new i = 0; i < vec_size; i++) {
		
		output[i] = input_a[i] + scalar;
		
	}
	
}
stock cellwise_product( Float:input_a[], Float:input_b[], Float:output[], vec_size = 3) {
	
	for (new i = 0; i < vec_size; i++) {
		
		output[i] = input_a[i] * input_b[i];
		
	}
	
}
stock cellwise_scalar_power( Float:input[], Float:exponent, Float:output[], vec_size = 3) {
	
	for (new i = 0; i < vec_size; i++) {
		
		output[i] = floatpower(input[i],expoent);
		
	}
	
}
/*

	it will multiply input_a[] by a scalar
	and then insert the sum of that with input_b[] into the output

	leaving it alone at 1.0 just creates a normal vector sum between raw a and and raw b 

*/
stock linear_comb_vectors( Float:input_a[], Float:input_b[], Float:output[], Float:scalar_val = 1.0, vec_size = 3) {
	
	for (new i = 0; i < vec_size; i++) {
		
		output[i] = (input_a[i]*scalar_val) + input_b[i];
		
	}
	
}

stock Float:angle_between_vectors_radians(Float:input_a[3], Float:input_b[3], vec_size = 3) {
	
	
	static Float:dot_product_between_vecs,
		Float:vector_len_product,
		Float:before_last,
		Float:angle_between_input_a_and_input_b

	dot_product_between_vecs = dot_product(input_a, input_b, vec_size);
	vector_len_product = vector_length_3d(input_a) * vector_length_3d(input_b);
	before_last = (dot_product_between_vecs / (vector_len_product));
	before_last = clamp_macro(before_last, -1.0, 1.0);
	angle_between_input_a_and_input_b = floatacos(before_last,anglemode:radian);
	
	return angle_between_input_a_and_input_b;
	
}


stock Float:cross_product(Float:result[3], Float:input_a[3], Float:input_b[3]) {
	//[(a1 * b2 - a2 * b1), (a2 * b0 - a0 * b2), (a0 * b1 - a1 * b0)]
	
	result[0] = (input_a[1] * input_b[2]) - (input_a[2] * input_b[1]);
	result[1] = (input_a[2] * input_b[0]) - (input_a[0] * input_b[2]);
	result[2] = (input_a[0] * input_b[1]) - (input_a[1] * input_b[0]);
	
	new Float:length = VecLength(result);
	vector_norm(result, result);
	return length;
	
}
stock dir_vector_to_yaw_pitch_roll(Float:result[3], Float:input_a[3]) {
	
	vector_norm(input_a, input_a);
	result[0] = floatatan2((1.0 * input_a[1]), (1.0 * input_a[0]),degrees) * (180.0 / M_PI);
	result[1] = -1.0 * (1.0 * floatsin(input_a[2])) * (180.0 / M_PI);
	result[2] = 0.0;
}

stock Float:angle_convert(Float:angle, bool:false_for_degrees_to_radians_true_for_radians_to_degrees = true) {
	
	return (false_for_degrees_to_radians_true_for_radians_to_degrees ? (angle * (180.0 / M_PI)):(angle * (M_PI / 180.0)));
	
}

stock bool:check_in_fov(player_id, player_hit, Float:fov_to_check, Float:distance_to_check, Float:fov_to_store[1]={0.0}) {
	static Float:origin_a[3], 
	Float:origin_b[3],
	Float:aimorigin_a[3], 
	Float:aimorigin_b[3], 
	Float:vec_a[3], 
	Float:vec_b[3];
	
	entity_get_vector(player_id, EV_VEC_origin,origin_a)
	entity_get_vector(player_hit, EV_VEC_origin,origin_b)
	get_player_aim_vector_raw(player_id, vec_a);
	get_entity_direction_vector_raw(player_id, player_hit, vec_b);
	new Float:length_a = VecLength(vec_a);
	new Float:new_length_a = min_macro(distance_to_check, VecLength(vec_a));
	new Float:length_b = VecLength(vec_b);
	multiply_3d_vector_by_scalar(vec_a, new_length_a / length_a, vec_a);
	multiply_3d_vector_by_scalar(vec_b, new_length_a / length_b, vec_b);
	add_3d_vectors(origin_a, vec_a, aimorigin_a);
	add_3d_vectors(origin_a, vec_b, aimorigin_b);
	aimorigin_b[2] = aimorigin_a[2] = origin_a[2];
	new Float:radians_to_check = angle_convert(fov_to_check * 0.5, false);
	new Float:our_angle = angle_between_vectors_radians(vec_a, vec_b);
	fov_to_store[0] = angle_convert(our_angle, true);
	
	new bool:we_got_em = (our_angle < radians_to_check);
	return we_got_em;
}

stock get_entity_direction_vector_raw(player_id, aimed_at_entity, Float:raw_aim_dir[3]) {
	if (!is_user_alive(player_id) || !is_user_alive(aimed_at_entity)) {
		return;
	}
	static Float:tg_aim_vector_raw[3],
			Float:user_aim_vector_raw[3],
			Float:user_coords[3],
			Float:tg_coords[3];
	entity_get_vector(player_id, EV_VEC_origin, user_coords)
	entity_get_vector(aimed_at_entity, EV_VEC_origin,tg_coords)
	get_player_aim_vector_raw(player_id, user_aim_vector_raw);
	get_player_aim_vector_raw(aimed_at_entity, tg_aim_vector_raw);
	vector_norm(user_aim_vector_raw, user_aim_vector_raw);
	vector_norm(tg_aim_vector_raw, tg_aim_vector_raw);
	
	add_3d_vectors(tg_aim_vector_raw, tg_coords, tg_coords);
	sub_3d_vectors(tg_coords, user_coords, raw_aim_dir);
	
}

stock get_player_aim_vector_raw(player_id, Float:raw_aim_dir[3]) {
	if (!is_user_alive(player_id)) {
		return;
	}
	static Float:user_coords[3],
			Float:f_user_aimend[3];
	entity_get_vector(player_id, EV_VEC_origin,user_coords)
	my_get_aim_origin(player_id, f_user_aimend)
	sub_3d_vectors(f_user_aimend, user_coords, raw_aim_dir);
	
}
stock yaw_pitch_roll_vector_to_dir(Float:input_vector[3], Float:output_vector[3],Float:desired_speed=1.0){
	
	output_vector[0]=floatcos(input_vector[0])*floatcos(input_vector[1])
	output_vector[1]=floatsin(input_vector[0])*floatcos(input_vector[1])
	output_vector[2]=-1.0*floatsin(input_vector[0])
	vector_norm(output_vector,output_vector)
	multiply_3d_vector_by_scalar(output_vector,desired_speed,output_vector);
}

stock vector_norm(Float:vec_result[], Float:vec_in[],vec_size = 3) {
	
	new Float:len = vector_length_var(vec_in,vec_size);
	new Float:inv_len = 1.0 / len;
	multiply_3d_vector_by_scalar(vec_result, inv_len, vec_in,vec_size);
	
}
stock Float:vector_length_var(Float:vec_in[], vector_size=3) {

	static Float:result = 0.0

	result = 0.0
	for(new i=0;i<vector_size;i++){

		result += (vec_in[i]*vec_in[i])

	}

	result = floatsqroot(result)

	return result

}
stock vector_make2d(const Float:vec[3], Float:out[2])
{
	out[0] = vec[0];
	out[1] = vec[1];
}

stock print_vector(Float:vec_in[3], id=0) {
	
	if(id>=0){

			(is_user_connected(id))
						?
		console_print(id,"Vector_print: (%0.7f, %0.7f, %0.7f)^n",vec_in[0],vec_in[1],vec_in[2])
						:
		server_print("Vector_print: (%0.7f, %0.7f, %0.7f)^n",vec_in[0],vec_in[1],vec_in[2])
	
	}

}
stock print_vector2d(Float:vec_in[2], id=0) {
	
	if(id>=0){

			(is_user_connected(id))
						?
		console_print(id,"Vector_print: (%0.7f, %0.7f)^n",vec_in[0],vec_in[1])
						:
		server_print("Vector_print: (%0.7f, %0.7f)^n",vec_in[0],vec_in[1])
	
	}
	
}
stock Float:square_cube_law_inc(Float:minor_inc, Float:major_inc){


	return floatpower(minor_inc*minor_inc*minor_inc   +   major_inc*major_inc*major_inc,0.33333)
	

}
stock rotate_vector3(Float:vec_result[3], Float:vec_input[3], Float:angle_to_rotate_by_in_radians) {
	
	
	vec_result[0] = floatcos(angle_to_rotate_by_in_radians) * vec_input[0] - floatsin(angle_to_rotate_by_in_radians) * vec_input[1];
	vec_result[1] = floatsin(angle_to_rotate_by_in_radians) * vec_input[0] + floatcos(angle_to_rotate_by_in_radians) * vec_input[1];
	vec_result[2] = vec_input[2];
	
	
	
}
/*

	I define a vector as "speed valid"

	if NONE
	of its coordinates are NAN


 */
stock bool:is_float_vector_speed_valid(const Float:vector_input[], vec_size = 3){

	static bool:result

	result = true;

	for(new i=0;i< vec_size;i++){

		result = ( result && ( !float_is_unusable(vector_input[i]) ) );

	}

	return result;


}
stock build_carthesian_vector_from_angles_vector(Float:angles_vector[3],Float:dst_carthesian_vector[3]){



	//slot 0 is forward
	//slot 1 is right
	//slot 2 is up

	static Float:vectors[3][3]
	
	xs_anglevectors(angles_vector,vectors[0],vectors[1],vectors[2])


	for(new i=0;i<3;i++){

		print_vector(vectors[0])
		dst_carthesian_vector[i]=vectors[0][i]

	}


}
stock projectile_air_drag_update_speed(pid,Float:drag_const,Float:gravity_mult,Float:phys_update_time){

	

	if (!is_valid_ent(pid))
	{
		return
	}
	static Float:speedz,Float:speedx,Float:speedy,
				Float:velocity[3],
				Float:velocity_copy[3],
				Float:delta_x,
				Float:delta_y,
				Float:delta_z,
				Float:velocity_num,
				Float:gravity_const
				
	
	
	entity_get_vector(pid,EV_VEC_velocity,velocity);
	multiply_3d_vector_by_scalar(velocity,1.0,velocity_copy);
	speedx=velocity[0]
	speedy=velocity[1]
	speedz=velocity[2]
	velocity_num=vector_length(velocity_copy)
	
	gravity_const=get_pcvar_float(sv_gravity_pcvar)*gravity_mult
	delta_z=((drag_const*velocity_num*speedz)/gravity_const)*phys_update_time;
	delta_x=((drag_const*velocity_num*speedx)/gravity_const)*phys_update_time;
	delta_y=((drag_const*velocity_num*speedy)/gravity_const)*phys_update_time;
	
	speedx-=delta_x
	speedy-=delta_y
	speedz-=delta_z
	velocity_copy[0]=speedx
	velocity_copy[1]=speedy
	velocity_copy[2]=speedz
	entity_set_vector(pid,EV_VEC_velocity,velocity_copy);

}
stock Float:player_air_drag_update_speed(id,Float:drag_const,Float:phys_update_time){

	

	if (!is_user_alive(id))
	{
		return 0.0
	}
	static Float:speedx,Float:speedy,
			Float:velocity[3],
			Float:velocity_copy[3],
			Float:velocity2d[2],
			Float:velocity_copy2d[2]
	
	
	entity_get_vector(id,EV_VEC_velocity,velocity);
	
	velocity2d[0] = velocity[0]
	velocity2d[1] = velocity[1]

	multiply_3d_vector_by_scalar(velocity2d,1.0,velocity_copy2d,2);
	speedx=velocity_copy2d[0]
	speedy=velocity_copy2d[1]

	new Float:velocity_num=vector_length_var(velocity_copy2d,2)

	new Float:delta_x=((drag_const*velocity_num*speedx))*phys_update_time;
	new Float:delta_y=((drag_const*velocity_num*speedy))*phys_update_time;
	
	speedx-=delta_x
	speedy-=delta_y
	velocity_copy[0]=speedx
	velocity_copy[1]=speedy
	entity_set_vector(id,EV_VEC_velocity,velocity_copy);

	static Float:drag_vector[2]

	drag_vector[0] = delta_x
	drag_vector[1] = delta_y

	return vector_length_var(drag_vector,2)

}

stock my_velocity_by_aim(iIndex, Float:fDistance, Float:fVelocity[3], Float:fViewAngle[3]={0.0,0.0,0.0},bool:fix_pitch=false, bool:debug_mode = false)
{

	if(!is_valid_ent(iIndex)){

		return 0

	}
	static bool:user_is_connected,
			enum_to_use,
			Float:horizontal;

	enum_to_use = ((user_is_connected=(bool:is_user_connected(iIndex)))?EV_VEC_v_angle:EV_VEC_angles)

	entity_get_vector(iIndex,enum_to_use,fViewAngle)

	horizontal = floatcos(fViewAngle[0], degrees) * fDistance
	fVelocity[1] = floatsin(fViewAngle[1],degrees) * horizontal
	fVelocity[0] = floatcos(fViewAngle[1],degrees) * horizontal
	fVelocity[2] = (fix_pitch?-1.0:1.0)*(user_is_connected?1.0:-1.0)*floatcos(fViewAngle[0]+90.0,degrees) * fDistance
	
	if(debug_mode){

		server_print("Angle vector of entity:^n")
		print_vector(fViewAngle)
		server_print("Calculated speed vector:^n")
		print_vector(fVelocity)
		server_print("Length of calculated speed vector:%0.7f^n",vector_length_3d(fVelocity))

	}
	
	return 1
}

stock make_random_unit_vec(Float:out_vec[],vec_size = 3){

	static int_ballast = 100;

	for(new i=0;i< vec_size;i++){
	
		out_vec[i] = float(generate_int(-int_ballast,int_ballast,100))
	
	}

	vector_norm(out_vec,out_vec,vec_size)


}