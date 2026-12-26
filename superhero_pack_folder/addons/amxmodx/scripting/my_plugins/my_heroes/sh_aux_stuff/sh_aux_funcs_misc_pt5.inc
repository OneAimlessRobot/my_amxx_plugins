#if defined sh_aux_funcs_misc_pt5
  #endinput
#endif
#define sh_aux_funcs_misc_pt5

stock bool:is_user_armored_in_location(id, my_hitpoint_enum:the_hitpoint){

	
	if(!is_user_alive(id)){

		return false
	}

	static bool:headshot;
	headshot = (the_hitpoint == MY_HIT_HEAD)

	static CsArmorType:armor_type,
		armor_ammount = 0;

	armor_ammount = 0
	
	armor_type = CS_ARMOR_NONE

	armor_ammount = cs_get_user_armor(affected_id,armor_type)
	
	if(armor_ammount<=0){

		return false

	}
	switch(armor_type){
		
		case CS_ARMOR_NONE:{
			
			
			return false

			
		}
		case CS_ARMOR_KEVLAR:{
			
			return !headshot
		
		}
		case CS_ARMOR_VESTHELM:{
		
			return true
		
		}
	}
}



