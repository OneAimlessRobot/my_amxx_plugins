#if defined fast_sh_array_module_aux_inc
  #endinput
#endif
#define fast_sh_array_module_aux_inc


/* Hero array module
*
* (c) Copyright 2026 ThrashBrat
*
* This file is provided as is (no warranties).
*/





enum hero_property_flags_id {
	
	SH_BLEED_POWERS = 0,
	SH_EXPLOSION_POWERS,
	SH_SLEEP_POWERS,
	SH_CORE_HERO,
	SH_INVISIBILITY_HERO,
	SH_HEALING_HERO,
	SH_SMALL_HERO,
	SH_DREAM_EATER_HERO,
	SH_ANNOYING_HERO,
	SH_HEALTH_CAP_HERO,
	SH_BOT_RESTRICTED,
	SH_ANTI_FALL_DAMAGE_HERO,
	SH_ANTI_GRENADES_HERO,
	SH_HITBOX_MANIP_HERO,
	SH_RESPAWN_HERO,
	SH_M249_HERO,
	SH_TR45H_HERO,
	SH_UNHEALABLE_HERO,
	SH_PARASITE_HERO_I_HATE_THEM,
	SH_FIRE_RETARDANT_HERO,
	SH_RADIO_DETECTOR_HERO,
	SH_ETHEREAL_HERO,
	SH_ELEMENTAL_PROBE_HERO,
	SH_DEMONIC_HERO,
	SH_PASSIVE_INVISIBILITY_HERO,
	SH_LIGHTNING_ROD_HERO,
	SH_IS_ELDER,
	SH_NEURODIVERGENT_HERO,
	SH_DISGUSTING_FREAK,
	SH_PLANT_HERO,
	SH_SHIELD_RESTRICT_HERO,
	SH_DWEEB
};


//up to 64 states can be added in the current version of the library
enum player_state_flags_id {
	
	SH_IS_COOLDOWN = 0,
	SH_IS_SLEEPING,
	SH_IS_CHAFFED,
	SH_IS_BURNING,
	SH_IS_DISRUPT,
	SH_IS_SHOCKED,
	SH_IS_CO2,
	SH_IS_FROZEN,
	SH_IS_WET,
	SH_IS_BLEEDING,
	SH_IS_PSYCHOSIS,
	SH_IS_REBORN,
	SH_IS_FIRE_HEADSHOT_HELMET,
	SH_IS_TR45H_GUN_EQUIPPED,
	SH_IS_CHARGING_HEAVY_ATTACK,
	SH_NO_POWER_USAGE_ALLOWED,
	SH_CONTROLLING_VEHICLE,
	SH_USING_HOOK_ATTACK,
	SH_USER_IS_FLYING,
	SH_ZENITSU_CHARGE_IS_ON,
	SH_ZENITSU_HAS_STRUCK,
	SH_ZENITSU_HAS_BEEN_SLEEP_TRIGGERED,
	SH_ELECTROBOOM_TESLA_COIL_RUNNING,
	SH_JETPACK_RUNNING,
	SH_USING_ROPE,
	SH_KSUN_IN_ULTIMATE,
	SH_REIKA_IS_STORING_ENERGY,
	SH_REIKA_IS_LATCHED_ON,
	SH_USER_IS_KNIFE_LOCKED,
	SH_USER_HAS_GREAPER_SWINGS_REMAINING,
	SH_TELIKO_HOOK_IS_ON,
	SH_LARISSA_HOOK_IS_ON,
	SH_USER_IS_HALLUCINATING
};


enum sh_thrash_brat_dmg_type{
	SH_NEW_DMG_NONE=0,
	SH_NEW_DMG_ENERGY_BLAST,
	SH_NEW_DMG_DRAIN,
	SH_NEW_DMG_SUPER_BULLET,
	SH_NEW_DMG_BLEED,
	SH_NEW_DMG_DRUG_POISON,
	SH_NEW_DMG_SQUASHED,
	SH_NEW_DMG_SHOCK,
	SH_NEW_DMG_FRAG_BLAST,
	SH_NEW_DMG_IVE_STUDIED_THE_BLADE,
	SH_NEW_DMG_DARK_ARTS,
	SH_NEW_DMG_FIRE,
	SH_NEW_DMG_RADIATION_POISON,
	SH_NEW_DMG_BLUNT_FORCE_TRAUMA,
	SH_NEW_DMG_FREEZE,
	SH_NEW_DMG_SUPER_MELEE,
	SH_NEW_DMG_SUFFOCATION,
	SH_NEW_DMG_CLEANSE,
	SH_NEW_DMG_TR45H_GUN,
	SH_NEW_DMG_ENERGY_BLADE,
	SH_NEW_DMG_WATER_BLAST,
	SH_NEW_DMG_HEALTH_SET

};

#define CUSTOM_DMG_TYPE_IS_PHYSICAL(%1) (((%1) == SH_NEW_DMG_SUPER_BULLET) \
													||  \
										((%1) == SH_NEW_DMG_BLUNT_FORCE_TRAUMA) \
													||  \
										((%1) == SH_NEW_DMG_IVE_STUDIED_THE_BLADE) \
												||  \
										((%1) == SH_NEW_DMG_SUPER_MELEE) \
												||  \
										((%1) == SH_NEW_DMG_FRAG_BLAST) \
												||  \
										((%1) == SH_NEW_DMG_TR45H_GUN))

#define CUSTOM_DMG_TYPE_IS_SPECIAL(%1) ( ((%1)> SH_NEW_DMG_NONE) && \
										(!(CUSTOM_DMG_TYPE_IS_PHYSICAL(%1))))


#define CUSTOM_DMG_TYPE_IS_ELECTROSTATIC(%1) ( ((%1)> SH_NEW_DMG_NONE) && \
												(((%1) == SH_NEW_DMG_ENERGY_BLADE) \
														||  \
												((%1) == SH_NEW_DMG_ENERGY_BLAST) \
														||  \
												((%1) == SH_NEW_DMG_SHOCK)))


#define CUSTOM_DMG_TYPE_IS_DBZ(%1) ( ((%1)> SH_NEW_DMG_NONE) && \
												(((%1) == SH_NEW_DMG_ENERGY_BLADE) \
														||  \
												((%1) == SH_NEW_DMG_ENERGY_BLAST)))
enum sh_custom_weapon_ids{

	SH_ETHEREAL_RIFLE=0,
	SH_SHARD_CANNON,
	SH_ASSAULT_RIFLE,
	SH_HUNTING_RIFLE,
	SH_DOUBLE_BARREL_SHOTGUN,
	SH_QUAD_BARREL_SHOTGUN,
	SH_TRANQ_DART_GUN,
	SH_RIVETER,
	SH_L96A1,
	SH_PILLGATLING,
	SH_LARALEL_HARPOON_SPEAR,
	SH_GIRLB_GLOB_LAUNCHER,
	SH_ROBERTO_CARLOS_SOCCER_BALL_KICK,
	SH_SAPPER_MINE,
	SH_YAKUI_ROCKET_MUNITION,
	SH_ESTER_NEUROBLAST_CHARGES,
	SH_TELIKO_SLITTER_HOOKS,
	SH_LARISSA_GUTTING_HOOKS,
	SH_GRIM_REAPER_SCYTHE_SWINGS,
	SH_SQUALL_GUN_BLADE_AMMO,
	SH_FLORA_FIELD_AMMO,
	SH_FLORA_FIELDS_ACTIVE_NUM,
	SH_YAKUI_PILLGATLING_FX_NUM



};

enum fx_id{
	FX_ID_NONE=0,
	KILL,
	GLOW,
	POISON,
	STUN,
	RADIOACTIVE,
	MORPHINE,
	WEED,
	COCAINE,
	BLIND,
	METYLPHENIDATE,
	BATH,
	LSD
}

#define FX_ID_IS_APPLIABLE(%1) (((%1)>KILL) && (%1)<fx_id)

#define FX_COLOR_OFFSET(%1) (sh_custom_color-sh_custom_color:fx_id+sh_custom_color:_:%1)




#define get_id_fx_num(%1)  fx_id:sh_get_id_custom_weapon_ammo_ammount((%1),SH_YAKUI_PILLGATLING_FX_NUM)
#define set_id_fx_num(%1,%2)  sh_set_id_custom_weapon_ammo_ammount((%1),SH_YAKUI_PILLGATLING_FX_NUM,(%2))



//hero properties


/**

//The third parameter decides the polarity to set

enum hero_property_flags_id {
	
	SH_BLEED_POWERS = 0,
	SH_EXPLOSION_POWERS,
	SH_SLEEP_POWERS,
	SH_CORE_HERO,
	SH_INVISIBILITY_HERO,
	SH_HEALING_HERO,
	SH_SMALL_HERO,
	SH_DREAM_EATER_HERO,
	SH_ANNOYING_HERO,
	SH_HEALTH_CAP_HERO,
	SH_BOT_RESTRICTED,
	SH_ANTI_FALL_DAMAGE_HERO,
	SH_ANTI_GRENADES_HERO,
	SH_HITBOX_MANIP_HERO,
	SH_RESPAWN_HERO,
	SH_M249_HERO,
};

*/

native sh_assign_hero_bit(heroID, hero_property_flags_id:the_flag_id, bool:the_polarity)

/**

//retrieve the bit of a hero bitsum


enum hero_property_flags_id {
	
	SH_BLEED_POWERS = 0,
	SH_EXPLOSION_POWERS,
	SH_SLEEP_POWERS,
	SH_CORE_HERO,
	SH_INVISIBILITY_HERO,
	SH_HEALING_HERO,
	SH_SMALL_HERO,
	SH_DREAM_EATER_HERO,
	SH_ANNOYING_HERO,
	SH_HEALTH_CAP_HERO,
	SH_BOT_RESTRICTED,
	SH_ANTI_FALL_DAMAGE_HERO,
	SH_ANTI_GRENADES_HERO,
	SH_HITBOX_MANIP_HERO,
	SH_RESPAWN_HERO,
	SH_M249_HERO,
};

 */
native bool:sh_get_hero_bit(heroID, hero_property_flags_id:the_flag_id)


//superhero damages


/**

//The third parameter decides the polarity to set

enum sh_thrash_brat_dmg_type{
	SH_NEW_DMG_NONE=0,
	SH_NEW_DMG_ENERGY_BLAST,
	SH_NEW_DMG_DRAIN,
	SH_NEW_DMG_SUPER_BULLET,
	SH_NEW_DMG_BLEED,
	SH_NEW_DMG_DRUG_POISON,
	SH_NEW_DMG_SQUASHED,
	SH_NEW_DMG_SHOCK,
	SH_NEW_DMG_FRAG_BLAST,
	SH_NEW_DMG_IVE_STUDIED_THE_BLADE,
	SH_NEW_DMG_DARK_ARTS,
	SH_NEW_DMG_FIRE,
	SH_NEW_DMG_RADIATION_POISON,
	SH_NEW_DMG_BLUNT_FORCE_TRAUMA,
	SH_NEW_DMG_FREEZE,
	SH_NEW_DMG_SUPER_MELEE,
	SH_NEW_DMG_SUFFOCATION,
	SH_NEW_DMG_CLEANSE,
	SH_NEW_DMG_TR45H_GUN

}

*/

native sh_assign_hero_damage_bit(heroID, sh_thrash_brat_dmg_type:the_damage_id, bool:the_polarity)

/**

//retrieve the bit of a hero bitsum


enum sh_thrash_brat_dmg_type{
	SH_NEW_DMG_NONE=0,
	SH_NEW_DMG_ENERGY_BLAST,
	SH_NEW_DMG_DRAIN,
	SH_NEW_DMG_SUPER_BULLET,
	SH_NEW_DMG_BLEED,
	SH_NEW_DMG_DRUG_POISON,
	SH_NEW_DMG_SQUASHED,
	SH_NEW_DMG_SHOCK,
	SH_NEW_DMG_FRAG_BLAST,
	SH_NEW_DMG_IVE_STUDIED_THE_BLADE,
	SH_NEW_DMG_DARK_ARTS,
	SH_NEW_DMG_FIRE,
	SH_NEW_DMG_RADIATION_POISON,
	SH_NEW_DMG_BLUNT_FORCE_TRAUMA,
	SH_NEW_DMG_FREEZE,
	SH_NEW_DMG_SUPER_MELEE,
	SH_NEW_DMG_SUFFOCATION,
	SH_NEW_DMG_CLEANSE,
	SH_NEW_DMG_TR45H_GUN

}

 */
native sh_get_hero_damage_bit(heroID, sh_thrash_brat_dmg_type:the_damage_id)


/*

	get the damage heal mult associated with this hero and damage type id

*/
native Float:sh_get_hero_damage_heal_mult(heroID, sh_thrash_brat_dmg_type:the_damage_id)

/*

	assign the damage heal mult associated with this hero and damage type id
	(The default value for any arbitrary hero is 1.0 The default value that this callback sets is also 1.0)
	(1.0 means that all damage done will be received.
	It can also be more that 1.0!)

*/
native sh_assign_hero_damage_heal_mult(heroID, sh_thrash_brat_dmg_type:the_damage_id, Float:the_mult_to_set = 1.0)

//Hero ownership
/*

bool
 
 
*/
native bool:sh_get_user_has_hero(id, the_hero_id)
/*

no return value
 
*/
native sh_set_user_has_hero(id, the_hero_id, bool:the_value_to_set)


//Hero cooldown
/*

bool
 
 
*/
native bool:sh_get_id_hero_cooldown_bit(hero_id, the_player_id)
/*

no return value
 
*/
native sh_set_id_hero_cooldown_bit(hero_id, the_player_id, bool:the_value_to_set)


/*
	when called,
	for the hero id given,
	every player's cooldown flag
	(for that hero id)
	will be set to some value!
	Recommended
	ONLY
	on map start
	and at most on round change
	NEVER on client spawn

*/
native sh_set_one_hero_cooldown_bits(hero_id, bool:the_value_to_set)



/*
	it does what it is told
	but it is horrid and slow
	not recommended.
	It clears the cooldown of one client
	for all of its heroes.
	Useful
	But the memory layout of the native makes it slow
	Not recommended

*/
native sh_set_one_client_cooldown_bit_for_all_heroes(the_player_id, bool:the_value_to_set)
/*

//retrieve the bit of a hero bitsum
enum player_state_flags_id {
	
	SH_IS_COOLDOWN = 52,
	SH_IS_SLEEPING,
	SH_IS_CHAFFED,
	SH_IS_BURNING,
	SH_IS_DISRUPT,
	SH_IS_SHOCKED,
	SH_IS_CO2,
	SH_IS_FROZEN,
	SH_IS_WET,
	SH_IS_BLEEDING,
	SH_IS_PSYCHOSIS,
	SH_IS_REBORN,
	SH_IS_FIRE_HEADSHOT_HELMET
};

*/

native bool:sh_get_id_bit(player_id, player_state_flags_id:the_flag_id)


/*

//The third parameter decides the polarity to set

enum player_state_flags_id {
	
	SH_IS_COOLDOWN = 52,
	SH_IS_SLEEPING,
	SH_IS_CHAFFED,
	SH_IS_BURNING,
	SH_IS_DISRUPT,
	SH_IS_SHOCKED,
	SH_IS_CO2,
	SH_IS_FROZEN,
	SH_IS_WET,
	SH_IS_BLEEDING,
	SH_IS_PSYCHOSIS,
	SH_IS_REBORN,
	SH_IS_FIRE_HEADSHOT_HELMET
};

*/

native sh_assign_id_bit(player_id, player_state_flags_id:the_flag_id, bool:the_polarity)



native bool:sh_get_hero_projectile_weapon_bit(the_hero_id, my_weapon_ids:the_weapon_id)


native sh_assign_hero_projectile_weapon_bit(the_hero_id, my_weapon_ids:the_weapon_id, bool:the_polarity)



native bool:sh_get_id_custom_weapon_bit(player_id, sh_custom_weapon_ids:the_flag_id)


/*

//The third parameter decides the polarity to set

enum sh_custom_weapon_ids{

	SH_ETHEREAL_RIFLE=0,
	SH_SHARD_CANNON,
	SH_ASSAULT_RIFLE,
	SH_HUNTING_RIFLE,
	SH_DOUBLE_BARREL_SHOTGUN,
	SH_QUAD_BARREL_SHOTGUN,
	SH_TRANQ_DART_GUN,
	SH_RIVETER,
	SH_L96A1,
	SH_PILLGATLING,
	SH_LARALEL_HARPOON_SPEAR,
	SH_GIRLB_GLOB_LAUNCHER,
	SH_ROBERTO_CARLOS_SOCCER_BALL_KICK,
	SH_YAKUI_ROCKET_MUNITION


};

*/
/*

	note that the storage that these natives control is dumb.
	Ive given these specific names due to the purpose they had at the beginning.

	but you can use these floats and integers however you like

*/
native sh_assign_id_custom_weapon_bit(player_id, sh_custom_weapon_ids:the_weapon_id, bool:the_polarity);

native sh_get_id_custom_weapon_ammo_ammount(player_id, sh_custom_weapon_ids:the_weapon_id);
native sh_set_id_custom_weapon_ammo_ammount(player_id, sh_custom_weapon_ids:the_weapon_id, how_many = 0);
native sh_set_all_custom_weapon_ammo_ammounts(sh_custom_weapon_ids:the_weapon_id, how_many = 0);
native sh_dec_id_custom_weapon_ammo_ammount(player_id, sh_custom_weapon_ids:the_weapon_id, by_how_much = 1);
native sh_inc_id_custom_weapon_ammo_ammount(player_id, sh_custom_weapon_ids:the_weapon_id, by_how_much = 1);
native sh_zero_out_custom_weapon_ammo_ammounts();



native Float:sh_get_id_custom_weapon_next_attack(player_id, sh_custom_weapon_ids:the_weapon_id);
native Float:sh_set_id_custom_weapon_next_attack(player_id, sh_custom_weapon_ids:the_weapon_id, Float:next_attack);
native sh_zero_out_custom_weapon_next_attack_times();

//Init the lib
//leaving a parameter at zero automatically initializes it at the maximum value within the library
native sh_init_hero_array_lib(max_heros=0, max_hero_props=0, max_client_states=0, max_hero_damages=0, max_custom_weapons=0);

//returns the number of client states that are currently mappable by this instance of the library
native sh_max_client_states()

//returns the number of superhero damages that are currently mappable by this instance of the library
native sh_max_hero_damages()


//returns the number of hero properties that are currently mappable by this instance of the library
native sh_max_hero_props()

//returns the number of heroes that are currently mappable by this instance of the library
native sh_maxhero_capacity()

native sh_max_custom_weapon_ids()

//to be used by the superhero core
native sh_zero_out_cooldown_memory();




//Hero ownership
/*

bool
 
 
*/
native sh_get_hero_ownership_bitmask_direct(the_hero_id);
/*

no return value
 
*/
native sh_set_hero_ownership_bitmask_direct(the_hero_id, the_bitmask_to_set);


//Hero ownership
/*

bool
 
 
*/
native sh_get_id_bitmask_direct(player_state_flags_id:the_flag_id);
/*

no return value
 
*/
native sh_set_id_bitmask_direct(player_state_flags_id:the_flag_id, the_bitmask_to_set);



//custom weapon ownership
/*

bool
 
 
*/
native sh_get_custom_weapon_ownership_bitmask_direct(sh_custom_weapon_ids:the_flag_id);
/*

no return value
 
*/
native sh_set_custom_weapon_ownership_bitmask_direct(sh_custom_weapon_ids:the_flag_id, the_bitmask_to_set);