#if defined sh_aux_natives_pt3
  #endinput
#endif
#define sh_aux_natives_pt3

#define DEFAULT_EXPLOSION_SFX_MASK explosion_sfx_show_shockwave| \
											explosion_sfx_show_fireball| \
											explosion_sfx_show_smoke| \
											explosion_sfx_show_burn_decal 

#define DEFAULT_EXPLOSION_SFX_WITH_CUSTOM_GENERIC_SOUND explosion_sfx_show_shockwave| \
											explosion_sfx_show_fireball| \
											explosion_sfx_show_smoke| \
											explosion_sfx_show_burn_decal 

/////////////////////
//Thantik's he-conc functions
stock get_velocity_from_origin( ent, Float:fOrigin[3], Float:fSpeed, Float:fVelocity[3] )
{
	static Float:fEntOrigin[3],
			Float:fDistance[3],
			Float:fTime;
	entity_get_vector( ent, EV_VEC_origin, fEntOrigin );

	// Velocity = Distance / Time

	fDistance[0] = fEntOrigin[0] - fOrigin[0];
	fDistance[1] = fEntOrigin[1] - fOrigin[1];
	fDistance[2] = fEntOrigin[2] - fOrigin[2];


	fTime = ( max_macro(1.0,vector_distance( fEntOrigin,fOrigin )) / max_macro(1.0,fSpeed) );
	fVelocity[0] = fDistance[0] / fTime;
	fVelocity[1] = fDistance[1] / fTime;
	fVelocity[2] = fDistance[2] / fTime;

	return is_float_vector_speed_valid(fVelocity)
}


// Sets velocity of an entity (ent) away from origin with speed (speed)

stock set_velocity_from_origin( ent, Float:fOrigin[3], Float:fSpeed )
{
	static Float:fVelocity[3];
	if(get_velocity_from_origin( ent, fOrigin, fSpeed, fVelocity )){

		set_pev( ent, pev_velocity, fVelocity );



	}

	return ( 1 );
}


/**

Explosion sfx masks!

*/

enum explosion_sfx_flags (<<= 1){
	explosion_sfx_show_nothing = 0,
	explosion_sfx_show_shockwave = 1,
	explosion_sfx_show_fireball,
	explosion_sfx_show_smoke,
	explosion_sfx_show_burn_decal,
	explosion_sfx_show_custom_sound

}

native explode_fx( vec1[3] ,radius, sh_custom_color:fx_color=WHITE,alpha=255,
            explosion_sfx_flags:sfx_mask=(explosion_sfx_show_shockwave|
                                            explosion_sfx_show_fireball|
                                            explosion_sfx_show_smoke|
                                            explosion_sfx_show_burn_decal))
/** 

Explosion sfx masks!


enum explosion_sfx_flags (<<= 1){
	explosion_sfx_show_nothing = 0,
	explosion_sfx_show_shockwave = 1,
	explosion_sfx_show_fireball,
	explosion_sfx_show_smoke,
	explosion_sfx_show_burn_decal,
	explosion_sfx_show_custom_sound

}


it returns the total number of entities that were affected

*/
native explosion(hero_id,ent_id,Float:explosion_radius,
					Float:peak_power,
					Float:punch_angle_multiplier = 1.0,
					Float:optional_force=-1.0,
					ignore_owner=1,
					set_stun=0,
					Float:damage_frac_ignore_owner=-1.0,
					explosion_sfx_flags:sfx_mask=(DEFAULT_EXPLOSION_SFX_MASK),
					sh_custom_color:color_const=WHITE,
					const custom_sound_sample[128]=GENERIC_EXPLOSION_SFX,
					custom_weapon_id=-1,
					sh_thrash_brat_dmg_type:dmg_type_to_use= SH_NEW_DMG_FRAG_BLAST,
					gore_on_kill_threshold = -1,
					bool:ignore_between_walls = false,
					field_for_owner = EV_ENT_owner);


native explosion_with_origin(hero_id,explosion_author_id, Float:origin[3],Float:explosion_radius,
					Float:peak_power,
					Float:punch_angle_multiplier = 1.0,
					Float:optional_force=-1.0,
					ignore_owner=1,
					set_stun=0,
					Float:damage_frac_ignore_owner=-1.0,
					explosion_sfx_flags:sfx_mask=(DEFAULT_EXPLOSION_SFX_MASK),
					sh_custom_color:color_const=WHITE,
					custom_weapon_id=-1,
					sh_thrash_brat_dmg_type:dmg_type_to_use= SH_NEW_DMG_FRAG_BLAST,
					gore_on_kill_threshold = -1);


native explosion_custom_entity(ent_id,Float:explosion_radius,
					Float:peak_power,
					ent_classname[]="player",
					Float:optional_force=-1.0,
					explosion_sfx_flags:sfx_mask=(DEFAULT_EXPLOSION_SFX_MASK),

					sh_custom_color:color_const=WHITE,
					const custom_sound_sample[128]=GENERIC_EXPLOSION_SFX,
					bool:ignore_between_walls = false,
					field_for_owner = EV_ENT_owner);




native explosion_custom_entity_with_origin(explosion_owner_id,Float:origin[3],Float:explosion_radius,
					Float:peak_power,
					ent_classname[]="player",
					Float:optional_force=-1.0,
					explosion_sfx_flags:sfx_mask=(DEFAULT_EXPLOSION_SFX_MASK),

					sh_custom_color:color_const=WHITE);
/*

Explosion sfx masks!


enum explosion_sfx_flags (<<= 1){
	explosion_sfx_show_nothing = 0,
	explosion_sfx_show_shockwave = 1,
	explosion_sfx_show_fireball,
	explosion_sfx_show_smoke,
	explosion_sfx_show_burn_decal,
	explosion_sfx_show_custom_sound

}


*/
/**
Explosion sfx masks!


enum explosion_sfx_flags (<<= 1){
	explosion_sfx_show_nothing = 0,
	explosion_sfx_show_shockwave = 1,
	explosion_sfx_show_fireball,
	explosion_sfx_show_smoke,
  explosion_sfx_show_burn_decal,
	explosion_sfx_show_custom_sound

}

*/
native tank_impact_shot_fx(ent_id, Float:origin[3],radius=18, brightness=200, Float:rel_height= 0.0, bool:show_burndecal = true, bool:show_custom_sound=false, const custom_sound_sample[128] = EXPLOSION_TANK_SHOT_SOUND)

