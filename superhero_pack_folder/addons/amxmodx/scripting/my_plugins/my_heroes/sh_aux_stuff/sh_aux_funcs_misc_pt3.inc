#if defined sh_aux_funcs_misc_pt3
  #endinput
#endif
#define sh_aux_funcs_misc_pt3

stock MsgSetFOV = -1

stock init_fov_message(){

	if(MsgSetFOV <= 0){

		MsgSetFOV = get_user_msgid("SetFOV")
	
	}

}
stock send_fov_message(id,fov_to_set = 90){


	if(MsgSetFOV > 0){

		message_begin(MSG_ONE_UNRELIABLE, MsgSetFOV, {0,0,0}, id)
		write_byte(fov_to_set)
		message_end()
		
	}

}
stock remove_entity_safe(ent_id){

	if(is_valid_ent(ent_id)){
		entity_set_int(ent_id, EV_INT_flags, entity_get_int(ent_id, EV_INT_flags) | FL_KILLME)
		entity_set_float(ent_id, EV_FL_nextthink, get_gametime())
	}
}
#define ent_about_to_die(%1) (is_valid_ent(%1)&&(entity_get_int((%1),EV_INT_flags)&FL_KILLME))

stock get_entity_head_coordinates(ent_id,Float:the_coords[3]){

	if((pev_valid(ent_id)!=2)

				||

		(!is_valid_ent(ent_id))

				){

		return 
	}

	static Float:ent_id_origin[3],
			Float:ent_id_view_ofs[3]

	bzero_float(the_coords)

	entity_get_vector(ent_id,EV_VEC_origin,ent_id_origin)
	entity_get_vector(ent_id, EV_VEC_view_ofs, ent_id_view_ofs)


	add_3d_vectors(ent_id_origin, ent_id_view_ofs, the_coords)



}

stock bool:entity_is_of_classname(ent_id, const classname_compare[]){

	if(pev_valid(ent_id)!=2){

		return false
	}

	if(!is_valid_ent(ent_id)){

		return false
	}
	static classname_here[128]


	entity_get_string(ent_id,EV_SZ_classname,classname_here,charsmax(classname_here))

	return bool:equal(classname_here,classname_compare)




}


stock print_bitmask_onto_string(bitmask,string[256]){

	bzero(string)
	static curr_cell=0;
	curr_cell = 0

	curr_cell+=formatex(string[curr_cell],charsmax(string)-curr_cell,"0b")
	for(new i=0;i<32;i++){

		curr_cell+=formatex(string[curr_cell],charsmax(string)-curr_cell,
						"%c",Get_BitVar(bitmask,i)?'1':'0')


	}
	curr_cell+=formatex(string[curr_cell],charsmax(string)-curr_cell, "^n")

}