#if defined sh_aux_funcs_misc
  #endinput
#endif
#define sh_aux_funcs_misc


#define ALPHA_PCT_CALC_FROM_RENDER_MODE_AND_AMT(%1,%2) (((%1==kRenderTransAlpha)||(%1==kRenderTransColor))?floatround(100.0*(1.0-(%2/255.0))):0)


stock g_msgBarTime

/*

only exec in plugin_init() forward!
the var which will be initialized is
the "g_msgBarTime" variable.
The entire code of this function is:

stock g_msgBarTime

stock init_progress_bar_msg_var(){

	g_msgBarTime = get_user_msgid("BarTime")
}

It is located in the sh_aux_funcs_misc.inc header

This is meant to setup the "progressBar" stock

Its entire code is just:

stock progressBar(id, seconds)
{
	message_begin(MSG_ONE, g_msgBarTime, {0,0,0}, id)
	write_byte(seconds)
	write_byte(0)
	message_end()
}


*/
//----------------------------------------------------------------------------------------------
stock progressBar(id, seconds)
{
	message_begin(MSG_ONE, g_msgBarTime, {0,0,0}, id)
	write_byte(seconds)
	write_byte(0)
	message_end()
}
stock init_progress_bar_msg_var(){

	g_msgBarTime = get_user_msgid("BarTime")
}

stock Eject_Shell(id, Shell_ModelIndex, Float:Time) // By Dias
{
	static Ent; Ent = get_pdata_cbase(id, m_pActiveItem, XO_PLAYER)
	ent_check(Ent,)

	set_pdata_int(Ent, m_iShellId, Shell_ModelIndex, XO_WEAPON)
	set_pdata_float(id, m_flEjectBrass, get_gametime() + Time, XO_PLAYER)
}
stock native_playanim(id,anim)
{	
	if(!is_user_alive(id)){
		return
	}
	set_pev(id, pev_weaponanim, anim)
	message_begin(MSG_ONE, SVC_WEAPONANIM, {0, 0, 0}, id)
	write_byte(anim)
	write_byte(pev(id, pev_body))
	message_end()
}

#if defined _engine_included
/**
only use this at plugin_init forward!!!
*/
stock register_entity_as_wall_touchable(const entity_name[], const func_name[]){
	
	static tmp_array_for_touched_entities[50];

	for( new entity_type_ids_for_arrays:i = enum_zero; i < entity_type_ids_for_arrays:(sizeof szWallEntities); i++ ){
		ecnlt_get_name(szWallEntities[ i ],tmp_array_for_touched_entities,charsmax(tmp_array_for_touched_entities))
		register_touch( entity_name, tmp_array_for_touched_entities, func_name );
	}
}
/**
this one maps an entity to multiple others
in a parameter sized array
to a SINGLE FUNCTION!
*/
stock register_custom_touchable(const entity_name[], const func_name[], const entity_type_ids_for_arrays:tg_entities[], tg_entities_length){
	static tmp_array_for_touched_entities[50];

	for( new entity_type_ids_for_arrays:i=enum_zero; i < entity_type_ids_for_arrays:tg_entities_length; i++ ){
		ecnlt_get_name(tg_entities[ i ],tmp_array_for_touched_entities,charsmax(tmp_array_for_touched_entities))

		register_touch( entity_name, tmp_array_for_touched_entities, func_name);
	}
}
#endif

stock sh_get_player_cloak_pct(id){

	static Float:real_alpha = 0.0,  render_mode = 0
	real_alpha = 0.0
	render_mode = 0

	real_alpha=entity_get_float(id, EV_FL_renderamt)
	render_mode=entity_get_int(id, EV_INT_rendermode)

	return ALPHA_PCT_CALC_FROM_RENDER_MODE_AND_AMT(render_mode,real_alpha)

}
stock ground_z(iOrigin[3], ent, skip = 0, iRecursion = 0) {

	iOrigin[2] += generate_int(5, 80);

	if (!pev_valid(ent)) {
		return iOrigin[2];
	}

	new Float:fOrigin[3];
	IVecFVec(iOrigin, fOrigin);
	set_pev(ent, pev_origin, fOrigin);
	engfunc(EngFunc_DropToFloor, ent);

	if (!skip && !engfunc(EngFunc_EntIsOnFloor, ent)) {
		if (iRecursion >= ANTI_LAGG) {
			skip = 1;
		}

		return ground_z(iOrigin, ent, skip, ++iRecursion);
	}

	pev(ent, pev_origin, fOrigin);

	return floatround(fOrigin[2]);
}

stock player_touching_entity_of_some_classname(id,the_entity_classname_to_search[],Float:touch_distance=50.0)
{
	
	if (!is_user_alive(id)||!sh_is_active()) return 0
	new entlist[1];
	new num_found = find_sphere_class(id,the_entity_classname_to_search, touch_distance ,entlist, 1);
	
	if(!num_found){
		
		return 0
	}
	
	return entlist[0]
}

stock Float:calculate_nuanced_projectile_damage(bull_et,
				Float:bullet_launch_pos[3],
				Float:base_damage,
				Float:falloff_distance,
				Float:peak_projectile_speed,
				&Float:distance = 0.0,
				&Float:falloff_coeff = 0.0){

	static Float:velocity[3],
		Float:hitter_origin[3],
		Float:speed_coeff,
		Float:speed,
		Float:normal_damage,
		Float:damage
				
	entity_get_vector(bull_et,EV_VEC_origin,hitter_origin)
	entity_get_vector(bull_et,EV_VEC_velocity,velocity);
	speed_coeff=(speed/peak_projectile_speed)
	speed=vector_length(velocity);
	distance=vector_distance(hitter_origin,bullet_launch_pos);
	falloff_coeff= min_macro(1.0,distance/falloff_distance);
	normal_damage=base_damage-(35.0*falloff_coeff);
	damage=normal_damage*speed_coeff;

	return damage
}

stock my_hitpoint_enum:get_projectile_hit_hitpoint(hitting_entity,
				hit_entity,
				Float:velocity[3],
				bool:fake_headshots_allowed,
				&entity_hit = 0,
				debug_value = 0){

	static my_hitpoint_enum:the_hitpoint = MY_HIT_GENERIC;
	the_hitpoint = MY_HIT_GENERIC

	static tr_handle = 0;

	static Float:trace_vector_direction[3],
	 	Float:view_ofs[3],
		Float:trace_vector_end[3],
		Float:hitter_origin[3],
		Float:vic_origin[3],
		Float:vic_view_offs[3];

	
	

	entity_get_vector(hitting_entity,EV_VEC_origin,hitter_origin)

	pev(hitting_entity, pev_view_ofs, view_ofs);
	
	add_3d_vectors(hitter_origin,view_ofs,hitter_origin)

	tr_handle = create_tr2()

	if(tr_handle<=0){

		if(debug_value){

			server_print("Trace handle failed to be created!")
		}
		
		return the_hitpoint;

	}
	if(debug_value){

		server_print("Received velocity^n")
		print_vector(velocity)

	}
	vector_norm(velocity, velocity)
	
	if(debug_value){

		server_print("Normed velocity^n")
		print_vector(velocity)

	}
	multiply_3d_vector_by_scalar(velocity,
					9999.0,
					trace_vector_direction)
	
	if(debug_value){

		server_print("Direction vector calculated^n")
		print_vector(trace_vector_direction)

	}
	add_3d_vectors(hitter_origin,trace_vector_direction,trace_vector_end)
	
	engfunc(EngFunc_TraceLine,
		hitter_origin,
		trace_vector_end,
		0,
		hitting_entity,
		tr_handle
	)
	the_hitpoint =	my_hitpoint_enum:get_tr2(tr_handle, TR_iHitgroup)
	
	entity_hit = get_tr2(tr_handle, TR_pHit)
	
	free_tr2(tr_handle)

	if(debug_value){

		server_print("Entity hit: %d^nHitpoint obtained: %s^n",entity_hit,hitpoint_names[the_hitpoint])
		

	}
	if((the_hitpoint == MY_HIT_GENERIC)&&is_valid_ent(hit_entity)&&fake_headshots_allowed){


		entity_get_vector(hit_entity,EV_VEC_origin,vic_origin)

		pev(hit_entity, pev_view_ofs, vic_view_offs);
		
		add_3d_vectors(vic_origin,vic_view_offs,vic_origin)


		if(hitter_origin[2]>=vic_origin[2]){

			the_hitpoint=MY_HIT_HEAD

			if(debug_value){

				server_print("Special hit logic triggered here! This MUST return a headshot now^n")
				

			}
		}


	}
	return the_hitpoint;
}
stock orient_entity_with_move_vector(ent, entity_field_for_storing_movedir_vector_on = -1, Float:speed_threshold_for_storage = 50.0, debug_value = 0, id = 0){


	static Float:fl_NewAngle[3],Float:fl_Velocity[3]
	
	entity_get_vector(ent,EV_VEC_velocity,fl_Velocity)
	if(debug_value){

		print_vector(fl_Velocity, id)
	}
	if((entity_field_for_storing_movedir_vector_on>0)&&(vector_length(fl_Velocity)>speed_threshold_for_storage)){
		entity_set_vector(ent, entity_field_for_storing_movedir_vector_on, fl_Velocity)
	}
	vector_to_angle(fl_Velocity, fl_NewAngle)
	entity_set_vector(ent, EV_VEC_angles, fl_NewAngle)
	entity_set_vector(ent, EV_VEC_v_angle, fl_NewAngle)

}
/*

	it returns a custom length carthesian vector

	of the direction the entity was looking at


*/
stock get_entity_directed_view_vector(ent, Float:the_result_vector[3], debug_value = 0, id = 0){


	static Float:fl_NewAngle[3],Float:fl_Velocity[3]
	
	entity_get_vector(ent,EV_VEC_movedir,fl_Velocity)
	if(debug_value){

		print_vector(fl_Velocity, id)
	}
	vector_to_angle(fl_Velocity, fl_NewAngle)
	entity_set_vector(ent, EV_VEC_angles, fl_NewAngle)
	entity_set_vector(ent, EV_VEC_v_angle, fl_NewAngle)

}

stock my_set_user_origin(index, const Float:origin[3]){
	new Float:mins[3], Float:maxs[3];
	pev(index, pev_mins, mins);
	pev(index, pev_maxs, maxs);
	engfunc(EngFunc_SetSize, index, mins, maxs)

	return engfunc(EngFunc_SetOrigin, index, origin)
}

stock my_cs_user_spawn(index) {
	set_pev(index, pev_deadflag, DEAD_RESPAWNABLE);
	dllfunc(DLLFunc_Spawn, index);
	set_pev(index, pev_iuser1, 0);

	return 1;
}


/*

	the first parameter is the affected user.
	
	(the function is only relevant when said user is alive!)

	the second parameter is the speed to set

	the third parameter decides whether or not we should ignore it
	if the user is currently stunned or charging a heavy attack (def. false)

	the last parameter should be false if the intention is to slow the user down and true otherwise
	(def. true)

*/


stock set_user_maxspeed_controlled(id, Float:the_speed_to_set, bool:penetrate_flags=false, bool:want_max_or_min=true){

	if(!is_user_alive(id)){
		
		return;
		
	}
	if((sh_get_stun(id)||sh_get_id_bit(id, SH_IS_CHARGING_HEAVY_ATTACK))&&!penetrate_flags){

		return

	}
	new Float:curr_maxspeed= get_user_maxspeed(id);

	new Float:the_true_speed_to_set= (want_max_or_min?
								max_macro(curr_maxspeed,the_speed_to_set)
												:
								min_macro(curr_maxspeed,the_speed_to_set)
								)
	
	set_user_maxspeed(id,the_true_speed_to_set);

}
stock print_entity_info(id, ent){

	if(!is_user_connected(id)){

		return
	}


	if(!is_valid_ent(ent)){

		client_print(id, print_chat, "That entity with id %d is an invalid entity!^n",ent)
		return
	}

	static Float:health=0.0,
			szClassname[128]
	

	entity_get_string(ent, EV_SZ_classname,szClassname,(sizeof szClassname) -2)
	
	pev(ent, pev_health, health)

	client_print(id, print_chat, "That entity with id %d...^n - is a(n) ^"%s^"^nThese are its properties:^n- Has %0.5f health points",ent,szClassname,health)


}
stock my_user_kill(index, flag = 0) {
	if (flag) {
		new Float:frags;
		pev(index, pev_frags, frags);
		set_pev(index, pev_frags, ++frags);
	}

	dllfunc(DLLFunc_ClientKill, index);

	return 1;
}
//https://huggingface.co/datasets/RichieBurundi/Amxxprogramer/blob/main/EngFunc_TraceLine%20Explanation.txt
stock bool:is_wall_between_points(Float:start[3], Float:end[3], Float:hit_end[3], &Float:stored_frac,ignore_ent)
{
	// Create the trace handle! It is best to create it!
	static ptr;
	ptr = create_tr2()


	if(ptr <= 0){

		return false
	}
	// --- 1. Trace HULL (volume check) ---
	engfunc(EngFunc_TraceHull,
		start,
		end,
		IGNORE_GLASS | IGNORE_MONSTERS | IGNORE_MISSILE,
		HULL_HUMAN,
		ignore_ent,
		ptr
	)

	get_tr2(ptr, TR_flFraction, stored_frac)
	get_tr2(ptr,TR_EndPos,hit_end)
	// If hull hit → definitely blocked
	if (stored_frac < 0.90)
	{
		free_tr2(ptr)
		return true
	}

	// --- 2. Trace LINE (thin geometry / edges / corners) ---
	engfunc(EngFunc_TraceLine,
		start,
		end,
		IGNORE_GLASS | IGNORE_MONSTERS | IGNORE_MISSILE,
		ignore_ent,
		ptr
	)


	get_tr2(ptr, TR_flFraction, stored_frac)
	get_tr2(ptr,TR_EndPos,hit_end)

	free_tr2(ptr)

	if (stored_frac < 0.90)
	{
		return true
	}

	return false
}

// Original author: NST
stock bool: can_see_fm( iEntity1, iEntity2 ) {
	if( !iEntity1 || !iEntity2 )
		return false;

	if ( is_valid_ent( iEntity1 ) && is_valid_ent( iEntity1 ) ) {
		new iFlags = entity_get_int( iEntity1, EV_INT_flags );
		
		if( iFlags & EF_NODRAW || iFlags & FL_NOTARGET )
			return false;

		new Float: fLookerOrigin[ 3 ];
		new Float: fTargetBaseOrigin[ 3 ];
		new Float: fTargetOrigin[ 3 ];
		new Float: fTemporary[ 3 ];

		pev( iEntity1, pev_origin, fLookerOrigin );
		pev( iEntity1, pev_view_ofs, fTemporary );
		
		fLookerOrigin[ 0 ] += fTemporary[ 0 ];
		fLookerOrigin[ 1 ] += fTemporary[ 1 ];
		fLookerOrigin[ 2 ] += fTemporary[ 2 ];

		pev( iEntity2, pev_origin, fTargetBaseOrigin );
		pev( iEntity2, pev_view_ofs, fTemporary );
		fTargetOrigin[ 0 ] = fTargetBaseOrigin[ 0 ] + fTemporary[ 0 ];
		fTargetOrigin[ 1 ] = fTargetBaseOrigin[ 1 ] + fTemporary[ 1 ];
		fTargetOrigin[ 2 ] = fTargetBaseOrigin[ 2 ] + fTemporary[ 2 ];

		engfunc( EngFunc_TraceLine, fLookerOrigin, fTargetOrigin, 0, iEntity1, 0 );
		if( get_tr2( 0, TraceResult:TR_InOpen ) && get_tr2( 0, TraceResult:TR_InWater ) )
			return false;
		else {
			new Float: fFraction;
			get_tr2( 0, TraceResult: TR_flFraction, fFraction );
			if( fFraction == 1.0 || ( get_tr2( 0, TraceResult: TR_pHit ) == iEntity2 ) )
				return true;
			else {
				fTargetOrigin[ 0 ] = fTargetBaseOrigin[ 0 ];
				fTargetOrigin[ 1 ] = fTargetBaseOrigin[ 1 ];
				fTargetOrigin[ 2 ] = fTargetBaseOrigin[ 2 ];
				
				engfunc( EngFunc_TraceLine, fLookerOrigin, fTargetOrigin, 0, iEntity1, 0 );
				get_tr2( 0, TraceResult: TR_flFraction, fFraction );
				if( fFraction == 1.0 || ( get_tr2( 0, TraceResult:TR_pHit ) == iEntity2 ) )
					return true;
				else {
					fTargetOrigin[ 0 ] = fTargetBaseOrigin[ 0 ];
					fTargetOrigin[ 1 ] = fTargetBaseOrigin[ 1 ];
					fTargetOrigin[ 2 ] = fTargetBaseOrigin[ 2 ] - 17.0;
					
					engfunc( EngFunc_TraceLine, fLookerOrigin, fTargetOrigin, 0, iEntity1, 0 );
					get_tr2( 0, TraceResult: TR_flFraction, fFraction );
					if( fFraction == 1.0 || ( get_tr2( 0, TraceResult: TR_pHit ) == iEntity2 ) )
						return true;
				}
			}
		}
	}
	
	return false;
}


stock my_get_aim_origin(index, Float:origin[3]) {
	
	static Float:start[3], Float:view_ofs[3];
	
	pev(index, pev_origin, start);
	
	pev(index, pev_view_ofs, view_ofs);
	
	xs_vec_add(start, view_ofs, start);

	static Float:dest[3];
	
	pev(index, pev_v_angle, dest);
	
	engfunc(EngFunc_MakeVectors, dest);
	
	global_get(glb_v_forward, dest);
	
	xs_vec_mul_scalar(dest, 9999.0, dest);
	
	xs_vec_add(start, dest, dest);

	static tr;
	tr = create_tr2()
	if(tr<=0){

		return 0;
	}
	
	engfunc(EngFunc_TraceLine, start, dest, 0, index, tr);
	
	get_tr2(tr, TR_vecEndPos, origin);
	
	free_tr2(tr)

	return 1;
}
#define my_remove_entity_safe(%1) engfunc(EngFunc_RemoveEntity, %1)

stock bool:my_is_ent_visible(index, entity, ignoremonsters = 0, debug_val = 0) {
	static Float:start[3], Float:dest[3];
	pev(index, pev_origin, start);
	pev(index, pev_view_ofs, dest);
	xs_vec_add(start, dest, start);

	pev(entity, pev_origin, dest);
	static tr;
	tr = create_tr2()
	if(tr<=0){

		return false
	}
	engfunc(EngFunc_TraceLine, start, dest, ignoremonsters, index, tr);

	static Float:fraction;
	get_tr2(tr, TR_flFraction, fraction);
	
	static the_hit_entity;
	
	the_hit_entity = get_tr2(tr, TR_pHit)

	free_tr2(tr)

	if(debug_val){

		server_print("Obtained fraction: %0.2f^nIndex entity: %d^nOther entity: %d^nThe hit entity: %d^n",
																		fraction,
																		index,
																		entity,
																		the_hit_entity)
	}
	if (fraction == 1.0 || (the_hit_entity == entity))
		return true;

	return false;
}
stock bool:my_is_ent_visible_mkII(index, entity, ignoremonsters = 0, debug_val = 0) {
	static Float:start[3], Float:dest[3],
			Float:direction_vector[3],
			Float:dest_for_this_crap[3],
			Float:length_of_direction = 0.0

	entity_get_vector(index, EV_VEC_origin, start);

	entity_get_vector(entity, EV_VEC_origin, dest);

	sub_3d_vectors(dest,start,direction_vector)


	length_of_direction = vector_length(direction_vector)

	if(length_of_direction<=0.0){

		length_of_direction = 1.0

	}

	multiply_3d_vector_by_scalar(direction_vector,(1/length_of_direction)*999.0,direction_vector)
	

	add_3d_vectors(start,direction_vector,dest_for_this_crap)
	static tr;
	tr = create_tr2()
	if(tr<=0){

		return false
	}
	engfunc(EngFunc_TraceLine, start, dest_for_this_crap, ignoremonsters, index, tr);

	static Float:fraction;
	get_tr2(tr, TR_flFraction, fraction);
	
	static the_hit_entity;
	
	the_hit_entity = get_tr2(tr, TR_pHit)

	free_tr2(tr)

	if(debug_val){

		server_print("Entity visibility mkII: Obtained fraction: %0.2f^nIndex entity: %d^nOther entity: %d^nThe hit entity: %d^n",
																		fraction,
																		index,
																		entity,
																		the_hit_entity)

	}
	if ((fraction == 1.0) || (the_hit_entity == entity)){
		return true;
	}

	return false;
}
stock do_fast_shot(Ent, my_weapon_ids:weapon_id,Float:speed=1.0, bool:do_scnd_attck_also= false, bool:has_projectile_weapon = false){
	
	static secret_code = -1;
	secret_code= get_weapon_secret_code(Ent)
	if(!has_projectile_weapon&&(secret_code<0)){

		ExecuteHam(Ham_Weapon_PrimaryAttack,Ent)
	}
	static Float:Delay,Float:M_Delay

	Delay =floatdiv(wlt_get_def_prim_atk_delay(weapon_id) ,speed)

	if (Delay > 0.0)
	{
		set_pdata_float( Ent, m_flNextPrimaryAttack, Delay, XO_WEAPON)
	}
	if(do_scnd_attck_also){
		M_Delay =floatdiv(wlt_get_def_scnd_atk_delay(weapon_id)  ,speed)

		if (M_Delay > 0.0)
		{
			set_pdata_float( Ent, m_flNextSecondaryAttack, M_Delay, XO_WEAPON)
		}
	}
	
	return HAM_SUPERCEDE
}

#if !defined _reapi_included 
stock do_fast_reload(id,iEnt,my_weapon_ids:weapon_class_id,Float:speed=1.0){

	if( get_pdata_int(iEnt, m_fInReload, XO_WEAPON) )
	{
		new Float:fDelay = floatdiv(wlt_get_def_rld_delay(weapon_class_id), speed)
		set_pdata_float(id, m_flNextAttack, fDelay, XO_PLAYER)
	}
}
#else
stock do_fast_reload(id,iEnt,my_weapon_ids:weapon_class_id,Float:speed=1.0){

	if( get_pdata_int(iEnt, m_fInReload) )
	{
		new Float:fDelay = floatdiv(wlt_get_def_rld_delay(weapon_class_id), speed)
		set_member(id, m_flNextAttack, fDelay)
	}


}
#endif

/*
get weapon id entity of player
*/
stock get_weapon_ent_of_player(id,wpnid=0)
{	
	new weap = wpnid;
	if (!weap && !(weap = get_user_weapon(id)))
		return 0;
	
	static class[32];
	get_weaponname(weap, class, sizeof class - 1);

	return find_ent_by_owner(-1,class,id);
}
/**
hook several entities with given Ham enum in one go
*/
stock register_ham_hook_multiple(Ham:the_enum_to_hook,  const entity_type_ids_for_arrays:tg_entities[], tg_entities_length, const func_name[], is_it_post=0, bool:is_it_special_bot=true){
	
	static tmp_array_for_touched_entities[50];

	for( new entity_type_ids_for_arrays:i=enum_zero; i < entity_type_ids_for_arrays:tg_entities_length; i++ ){
		ecnlt_get_name(tg_entities[ i ],tmp_array_for_touched_entities,charsmax(tmp_array_for_touched_entities))
		RegisterHam(the_enum_to_hook, tmp_array_for_touched_entities, func_name, is_it_post, is_it_special_bot);
	}
}

/**
	
	include bool:
	- false: only include guns outside of the bitsum. 
	- true: only include guns on the bitsum

*/
stock register_ham_for_weapon_bitsum(Ham:ham_constant,weapon_bitsum,const function_name[],is_it_post=0, bool:is_it_special_bot=true, bool:include_mode=true){
	
	static array_for_fruity_name[50]
	new bit_sum_to_actually_do = include_mode ? (weapon_bitsum): (~(weapon_bitsum))
	for ( new my_weapon_ids:wpnId = MY_CSW_P228; wpnId < my_weapon_ids; wpnId++ )
	{	
		new bool:do_eht= bool:((bit_sum_to_actually_do & (enum_one<<wpnId)))
		if ( do_eht && is_weaponid_valid(_:wpnId))
		{	
			wlt_get_def_name(wpnId,array_for_fruity_name,charsmax(array_for_fruity_name))
			RegisterHam(ham_constant, array_for_fruity_name, function_name, is_it_post,is_it_special_bot) 
		}
	}
}
stock bool:is_entity_brush(ent_id){
	if(!is_valid_ent(ent_id)){

		return false
	}

	if(!ent_id){

		return true
	}
	static model_name[48]

	entity_get_string(ent_id, EV_SZ_model, model_name, charsmax(model_name))
	if( contain(model_name, "*") != -1 ) {
		return true
	}

	return false
}
public orient_user(id,Float:angles[3],Float:v_angle[3])
{
	
	if(!is_user_alive(id)){
		return
	}
	set_pev( id, pev_fixangle, 0 );
	set_pev( id, pev_v_angle,v_angle)
	set_pev( id, pev_angles,angles)
	set_pev( id, pev_fixangle, 1 );

}
stock Float:get_entity_velocity(ent){
	if(pev_valid(ent)!=2){

		return -1.0
	}

	new Float:velocity_vector[3]
	pev(ent,pev_velocity,velocity_vector)
	return vector_length(velocity_vector)


}
stock kill_all_entity_beams(ent_id){
	if(pev_valid(ent_id)==2){

		message_begin(MSG_BROADCAST, SVC_TEMPENTITY) //message begin
		write_byte(TE_KILLBEAM)
		write_short(ent_id) // entity
		message_end()
	}
}

stock update_ammo(id, CSW_id, clip, bpammo, ammo_id)
{
	if(!is_user_alive(id))
		return
		
	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("CurWeapon"), _, id)
	write_byte(1)
	write_byte(CSW_id)
	write_byte(clip)
	message_end()
	
	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("AmmoX"), _, id)
	write_byte(ammo_id)
	write_byte(bpammo)
	message_end()
}
/**

GetPlayerFlags constants to be used (from get_players_ex())

enum GetPlayersFlags (<<= 1)
{
	GetPlayers_None = 0,           // No filter (Default)
	GetPlayers_ExcludeDead = 1,    // Do not include dead clients
	GetPlayers_ExcludeAlive,       // Do not include alive clients
	GetPlayers_ExcludeBots,        // Do not include bots
	GetPlayers_ExcludeHuman,       // Do not include human clients
	GetPlayers_MatchTeam,          // Match with team
	GetPlayers_MatchNameSubstring, // Match with part of name
	GetPlayers_CaseInsensitive,    // Match case insensitive
	GetPlayers_ExcludeHLTV,        // Do not include HLTV proxies
	GetPlayers_IncludeConnecting   // Include connecting clients
};


 */
stock pick_random_player(GetPlayersFlags:the_wanted_flags){

	/*This will always suffice.
	Aint nobody got time to change netcode
	And expand slots beyond 32*/

	static the_player_arr[MAX_PLAYERS],
		num_of_players,
		num_times_to_it

	get_players_ex(the_player_arr,num_of_players,the_wanted_flags)
	
	num_times_to_it = generate_int(0, num_of_players)
	
	static curr_n,curr_p
	for( curr_n =0 ; curr_n< num_times_to_it; curr_n++){
		
		curr_p = the_player_arr[curr_n]

	}

	return curr_p




}

stock PlaySound(id, const sound[])
{
	if(equal(sound[strlen(sound)-4], ".mp3")) client_cmd(id, "mp3 play ^"sound/%s^"", sound)
	else client_cmd(id, "spk ^"%s^"", sound)
}

stock get_weapon_attachment(id, Float:output[3], Float:fDis = 40.0)
{ 
	static Float:vfEnd[3], viEnd[3] 
	get_user_origin(id, viEnd, 3)  
	IVecFVec(viEnd, vfEnd) 
	
	static Float:fOrigin[3], Float:fAngle[3]
	
	pev(id, pev_origin, fOrigin) 
	pev(id, pev_view_ofs, fAngle)
	
	xs_vec_add(fOrigin, fAngle, fOrigin) 
	
	static Float:fAttack[3]
	
	xs_vec_sub(vfEnd, fOrigin, fAttack)
	xs_vec_sub(vfEnd, fOrigin, fAttack) 
	
	static Float:fRate
	
	fRate = fDis / vector_length(fAttack)
	xs_vec_mul_scalar(fAttack, fRate, fAttack)
	
	xs_vec_add(fOrigin, fAttack, output)
}

stock fake_smoke(id, trace_result, sprite_id)
{
	static Float:vecSrc[3], Float:vecEnd[3], TE_FLAG
	
	get_weapon_attachment(id, vecSrc)
	global_get(glb_v_forward, vecEnd)
    
	xs_vec_mul_scalar(vecEnd, 8192.0, vecEnd)
	xs_vec_add(vecSrc, vecEnd, vecEnd)

	get_tr2(trace_result, TR_vecEndPos, vecSrc)
	get_tr2(trace_result, TR_vecPlaneNormal, vecEnd)
    
	xs_vec_mul_scalar(vecEnd, 2.5, vecEnd)
	xs_vec_add(vecSrc, vecEnd, vecEnd)
    
	TE_FLAG |= TE_EXPLFLAG_NODLIGHTS
	TE_FLAG |= TE_EXPLFLAG_NOSOUND
	TE_FLAG |= TE_EXPLFLAG_NOPARTICLES
	
	engfunc(EngFunc_MessageBegin, MSG_PAS, SVC_TEMPENTITY, vecEnd, 0)
	write_byte(TE_EXPLOSION)
	engfunc(EngFunc_WriteCoord, vecEnd[0])
	engfunc(EngFunc_WriteCoord, vecEnd[1])
	engfunc(EngFunc_WriteCoord, vecEnd[2] - 10.0)
	write_short(sprite_id)
	write_byte(2)
	write_byte(50)
	write_byte(TE_FLAG)
	message_end()
}

stock make_bullet(id, Float:Origin[3])
{
	// Find target
	new decal = random_num(38, 42)
	const loop_time = 2
	
	static Body, Target
	get_user_aiming(id, Target, Body, 999999)
	
	if(is_user_connected(Target))
		return
	
	for(new i = 0; i < loop_time; i++)
	{
		// Put decal on "world" (a wall)
		message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
		write_byte(TE_WORLDDECAL)
		engfunc(EngFunc_WriteCoord, Origin[0])
		engfunc(EngFunc_WriteCoord, Origin[1])
		engfunc(EngFunc_WriteCoord, Origin[2])
		write_byte(decal)
		message_end()
		
		// Show sparcles
		message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
		write_byte(TE_GUNSHOTDECAL)
		engfunc(EngFunc_WriteCoord, Origin[0])
		engfunc(EngFunc_WriteCoord, Origin[1])
		engfunc(EngFunc_WriteCoord, Origin[2])
		write_short(id)
		write_byte(decal)
		message_end()
	}
}
/**

	message_begin(MSG_ONE_UNRELIABLE, g_Msg_WeaponList, .player = id)
	write_string(Get_BitVar(g_Had_Ethereal, id) ? "weapon_ethereal" : "weapon_m4a1")
	write_byte(4) // PrimaryAmmoID
	write_byte(90) // PrimaryAmmoMaxAmount
	write_byte(-1) // SecondaryAmmoID
	write_byte(-1) // SecondaryAmmoMaxAmount
	write_byte(0) // SlotID (0...N)
	write_byte(6) // NumberInSlot (1...N)
	write_byte(Get_BitVar(g_Had_Ethereal, id) ? CSW_ETHEREAL : CSW_M4A1) // WeaponID
	write_byte(0) // Flags
	message_end()
	
*/
/*
	execute in add to player (Ham_Item_AddToPlayer) post hooks!

	msgid should be a cached value of "get_user_msgid("WeaponList")" if set to a non negative value

*/
stock send_weapon_list_stock(player,
			const szName[],
			ammoid,
			maxammo,
			slot,
			position,
			id,
			flag = 0,
			destination= MSG_ONE,
			msgid=-1)
{
	message_begin(destination, msgid<0?get_user_msgid("WeaponList"):msgid, _, player)
	write_string(szName)
	write_byte(ammoid)
	write_byte(maxammo)
	write_byte(-1)
	write_byte(-1)
	write_byte(slot)
	write_byte(position)
	write_byte(id)
	write_byte(flag)
	message_end()
}


stock bool:my_get_user_godmode(index) {
	static Float:val;
	pev(index, pev_takedamage, val);

	return (val == DAMAGE_NO);
}

stock my_set_user_godmode(index, godmode = 0) {
	set_pev(index, pev_takedamage, godmode == 1 ? DAMAGE_NO : DAMAGE_AIM);

	return 1;
}
