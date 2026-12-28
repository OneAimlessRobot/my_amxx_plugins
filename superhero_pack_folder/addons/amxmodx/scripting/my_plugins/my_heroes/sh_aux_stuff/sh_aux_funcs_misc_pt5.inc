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




stock bool:is_entity_in_water(ent)
{
	if(!is_valid_ent(ent)){


		return false


	}
    static Float:origin[3],
				Float:minsx[3],
				Float:maxsx[3]
	
	entity_get_vector(ent,EV_VEC_minsx)
    pev(ent, pev_origin, origin);

    new contents = engfunc(EngFunc_PointContents, origin);
    return (contents == CONTENTS_WATER || contents == CONTENTS_SLIME || contents == CONTENTS_LAVA);
}
/*

	emit sound for everyone except player
	warning: It uses get_players and is very performace heavy!

*/
stock emit_sound_everyone_except(id,channel,
							const sound_sample[],
							Float:volume=VOL_NORM,
							Float:attn=ATTN_NORM,
							flags = 0,
							pitch=PITCH_NORM,
							bool:DEBUG = false){	

	static the_players[SH_MAXSLOTS], pnum, pid		
	get_players(the_players, pnum, "h")

	for (new i = 0; i < pnum; i++) {
		
		pid = the_players[i]

		if(pid == id){
			if(DEBUG){
				server_print("Excluding id ^"%d^" from hearing sample ^"%s^"!^n",id, sound_sample);
			}
			continue;
		}

		rh_emit_sound2(id,pid,channel,sound_sample,volume,attn,flags,pitch);
	}
} 


