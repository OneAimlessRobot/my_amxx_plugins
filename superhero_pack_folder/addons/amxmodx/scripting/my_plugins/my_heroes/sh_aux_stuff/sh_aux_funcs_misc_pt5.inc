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


stock gather_entity_bottom_top_and_middle_points(ent_id,Float:origin[3],Float:top_points[4][3],Float:bottom_points[4][3]){

	if(!is_valid_ent(ent_id)){


		return


	}

	static Float:minsx[3],
				Float:maxsx[3]



	entity_get_vector(ent_id,EV_VEC_mins,minsx)
	entity_get_vector(ent_id,EV_VEC_maxs,maxsx)

	entity_get_vector(ent_id, EV_VEC_origin, origin);


	for(new i = 0;i<sizeof top_points;i++){

		top_points[i][2] = origin[2]+maxsx[2]
		bottom_points[i][2] = origin[2]+minsx[2]


	}

	top_points[0][0] = origin[0] + maxsx[0]
	top_points[0][1] = origin[1] + maxsx[1]

	top_points[1][0] = origin[0] + maxsx[0]
	top_points[1][1] = origin[1] + minsx[1]

	top_points[2][0] = origin[0] + minsx[0]
	top_points[2][1] = origin[1] + maxsx[1]

	top_points[3][0] = origin[0] + minsx[0]
	top_points[3][1] = origin[1] + minsx[1]



	bottom_points[0][0] = origin[0] + maxsx[0]
	bottom_points[0][1] = origin[1] + maxsx[1]

	bottom_points[1][0] = origin[0] + maxsx[0]
	bottom_points[1][1] = origin[1] + minsx[1]

	bottom_points[2][0] = origin[0] + minsx[0]
	bottom_points[2][1] = origin[1] + maxsx[1]

	bottom_points[3][0] = origin[0] + minsx[0]
	bottom_points[3][1] = origin[1] + minsx[1]


}

/**

	#define CONTENTS_EMPTY                  -1
	#define CONTENTS_SOLID                  -2
	#define CONTENTS_WATER                  -3
	#define CONTENTS_SLIME                  -4
	#define CONTENTS_LAVA                   -5
	#define CONTENTS_SKY                    -6
	#define CONTENTS_ORIGIN                 -7          // Removed at csg time
	#define CONTENTS_CLIP                   -8          // Changed to contents_solid
	#define CONTENTS_CURRENT_0              -9
	#define CONTENTS_CURRENT_90             -10
	#define CONTENTS_CURRENT_180            -11
	#define CONTENTS_CURRENT_270            -12
	#define CONTENTS_CURRENT_UP             -13
	#define CONTENTS_CURRENT_DOWN           -14
	#define CONTENTS_TRANSLUCENT            -15
	#define CONTENTS_LADDER                 -16
	#define CONTENT_FLYFIELD                -17
	#define CONTENT_GRAVITY_FLYFIELD        -18
	#define CONTENT_FOG                     -19

**/

stock entity_submersion_score(ent, fluid_constant = -1)
{
	if(!is_valid_ent(ent)){


		return 0


	}
	static Float:origin[3],
			Float:top_points[4][3],
			Float:bottom_points[4][3]

	gather_entity_bottom_top_and_middle_points(ent,origin,top_points,bottom_points)
	static result,
			contents;

	result = 0
	static bool:is_valid_fluid_here;

	is_valid_fluid_here = is_valid_fluid(fluid_constant)
	for(new i=0;i<4;i++){
		

		contents = engfunc(EngFunc_PointContents, top_points[i]);
		result += ((!is_valid_fluid_here)?(contents == CONTENTS_WATER || contents == CONTENTS_SLIME || contents == CONTENTS_LAVA):(contents == fluid_constant))?1:0





	}
	for(new i=0;i<4;i++){
		

		contents = engfunc(EngFunc_PointContents, bottom_points[i]);
		result += ((!is_valid_fluid_here)?(contents == CONTENTS_WATER || contents == CONTENTS_SLIME || contents == CONTENTS_LAVA):(contents == fluid_constant))?1:0





	}
	contents = engfunc(EngFunc_PointContents, origin);
	result += ((!is_valid_fluid_here)?(contents == CONTENTS_WATER || contents == CONTENTS_SLIME || contents == CONTENTS_LAVA):(contents == fluid_constant))?1:0


	return result;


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


