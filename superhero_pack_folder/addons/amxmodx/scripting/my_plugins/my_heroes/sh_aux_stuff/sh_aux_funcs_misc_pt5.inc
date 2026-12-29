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

	the prototype of the function where func_id_for_comparator
	is obtained from
	is declared this way:




	public comparator(player_id, &bool:comparison_result)

	there is no return value
	and the result is stored on the byref value on comparison result.
	it is encoded as a boolean/integer

	it is positive if the comparison is true
	false otherwise.


	an example is this:

	public comparator_function_example(id, &bool:stored_result){
	
		stored_result = bool:(get_user_weapon(id)==CSW_AWP);



	
	}

	it will return whether or not someone has an awp equipped.

	it is assumed the player is connected.


	full example with this:

	//global scope


	new func_id = -1;


	public plugin_init(){
	
		

		if(func_id<0){

		
			func_id = get_func_id("comparator_function_example")

			//it is a stock you dont need to worry about the input plugin
			The stock is always in the same plugin as the callback function
		
		}
	
	}

	public comparator_function_example(id, &bool:stored_result){
	
		stored_result = bool:(get_user_weapon(id)==CSW_AWP);



	
	}


	the sample sample will be played for everyone with the exception
	of those currently with an AWP deployed!


	public some_hook_or_some_func(id, sample[]){
	
		emit_sound_everyone_except(id, CHAN_AUTO, sample,
									_,_,_,_,_,func_id)
									
	
	}

	if the comparison yields true,
	the function does not play sound to that player

	if there is no callback given
	(it is -1)
	the given player id will be given 
	and the sound will be played for everyone except them

*/
stock emit_sound_everyone_except(id,channel,
							const sound_sample[],
							Float:volume=VOL_NORM,
							Float:attn=ATTN_NORM,
							flags = 0,
							pitch=PITCH_NORM,
							bool:DEBUG = false,
							func_id_for_comparator = -1){	

	static the_players[SH_MAXSLOTS], pnum, pid		
	get_players(the_players, pnum, "h")

	for (new i = 0; i < pnum; i++) {
		
		pid = the_players[i]

		if((func_id_for_comparator<0)){
			if(pid == id){
				if(DEBUG){
					server_print("Excluding id ^"%d^" from hearing sample ^"%s^"!^n",id, sound_sample);
				}
				continue;
			}
		}
		else{
			static bool:comparison_result = false;
			comparison_result = false
			callfunc_begin_i(func_id_for_comparator)
			callfunc_push_int(pid)
			callfunc_push_intrf(comparison_result)
			callfunc_end()

			if(comparison_result){
				
				if(DEBUG){
					server_print("Excluding id ^"%d^" from hearing sample ^"%s^"!^n",id, sound_sample);
				}
				continue
			}
		
		}
		rh_emit_sound2(id,pid,channel,sound_sample,volume,attn,flags,pitch);
	}
} 


