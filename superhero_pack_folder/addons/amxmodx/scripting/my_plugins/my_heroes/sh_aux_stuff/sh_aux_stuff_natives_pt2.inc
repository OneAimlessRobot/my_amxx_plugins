#if defined sh_aux_fx_funcs_natives_pt2
  #endinput
#endif
#define sh_aux_fx_funcs_natives_pt2




native precache_native_fx_pt2()
native prepare_shero_aux_lib_pt2()

native fx_invisible(id)

native fx_blood(origin[3],origin2[3],my_hitpoint_enum:HitPlace,bool:alien=false)

native blood_spray(Float:vicOrigin[3], scale)

native strip_weapon_for_my_grenade_heroes(id,const message[]="You ran out",classid=CSW_DEAGLE,bool:optional_bool=true)


native fx_bleed(origin[3],bool:alien=false)


native fx_blood_small(origin[3],num)


native fx_blood_large(origin[3],num)

native fx_gib_explode(origin[3],origin2[3])

native fx_extra_blood(origin[3])

native fx_headshot(origin[3])

native anime_kill_fx(Float:origin[3])

enum gore_fwd_return_type{
    
    gore_fwd_pass=0,
    gore_fwd_block

}

forward sh_gore_effect_pre(&gored_id, Float:vic_origin[3],Float:origin[3]);

/*

  forward executed by this native before actual effects.
  
  block any on a user by simply returning "gore_fwd_block".

  its my code I do what I want

*/

native gross_kill_gibs_fx(id, Float:vic_origin[3],Float:origin[3])

native draw_view_cone(player_id, Float:fov_to_contain, Float:distance_limit)


stock bleed_fx_for_projectile_funcs(affected_id,Float:origin[3],bool:headshot, bool:debug_value=false){
	
	static pcvar_val_for_allowing_blood_and_such = -1

	if(pcvar_val_for_allowing_blood_and_such<=0){

		pcvar_val_for_allowing_blood_and_such = get_cvar_pointer("sh_allow_gross_blood_spurts")
	}



	static CsArmorType:armor_type,
		armor_ammount = 0;

	armor_ammount = 0
	
	armor_type = CS_ARMOR_NONE

	armor_ammount = cs_get_user_armor(affected_id,armor_type)

	static bool:will_produce_blood_fx = false;


	will_produce_blood_fx = (cvar_val(num, pcvar_val_for_allowing_blood_and_such)>0)

	if(debug_value){


		server_print("were we requested a headshot? %s^nWhat is the type of armor of our target? %s^nHow much armor do they have? %d^nDo we allow blood effects? %s^n",
																headshot?"Yes!":"No...",
																armor_type_names[armor_type],
																armor_ammount,
																will_produce_blood_fx?"Yes!":"No...")


	}
	if(armor_ammount<=0){

		emit_sound(affected_id, CHAN_VOICE, (will_produce_blood_fx&&headshot)?"player/headshot1.wav":"player/bhit_flesh-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			
		
		if(will_produce_blood_fx){

			blood_spray(origin, headshot?5:2)
		}
		return

	}
	switch(armor_type){
		
		case CS_ARMOR_NONE:{
			
			
			emit_sound(affected_id, CHAN_VOICE, (will_produce_blood_fx&&headshot)?"player/headshot1.wav":"player/bhit_flesh-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
				
			
			if(will_produce_blood_fx){

				blood_spray(origin, headshot?5:2)
			}

			
		}
		case CS_ARMOR_KEVLAR:{
			
			
			emit_sound(affected_id, CHAN_VOICE, (headshot&&will_produce_blood_fx)?"player/headshot1.wav":"player/bhit_kevlar-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			
			if((headshot&&will_produce_blood_fx)){

				
				blood_spray(origin, 2)
			
			}
			else{
				
				make_sparks(origin);
			}
		}
		case CS_ARMOR_VESTHELM:{
			emit_sound(affected_id, CHAN_VOICE,headshot?"player/bhit_helmet-1.wav":"player/bhit_kevlar-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			make_sparks(origin);
		}
	}
}