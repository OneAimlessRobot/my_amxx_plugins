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

stock set_user_fov(id){


stock MsgSetFOV

}