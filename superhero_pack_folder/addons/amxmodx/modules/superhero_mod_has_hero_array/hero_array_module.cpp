/*
(c) Copyright 2026, ThrashBrat
  */
#include <cstddef>
#include <cstring>
#include <stdint.h>
#include <cstdio>
#include "./metamod_stuff_and_other_includes/the_hero_array_include.h"
#include "./metamod_stuff_and_other_includes/amxxmodule.h"

/*
 * 
	this stuff rids me of annoying ass warnings in the compiler
	return_type function(AMX* amx, cell* params)
	{
		(void)amx;
		(void)params;
		....
		
	}
	to suppress unused parameter warnings

*/

HeroArrays the_hero_array;
//Hero properties

//The second parameter is the bit to retrieve
static cell AMX_NATIVE_CALL sh_get_hero_bit(AMX *amx,cell *params)
{	
	(void)amx;
	//for the love of everything that is holy
	//even if in the class header file
	//the last parameter is defined as a bool
	//do NOT cast this as a bool
	//Or the thing will not catch all the bits
	//and it will not work.
	//just be glad that these things do not get used
	//to drive or manage databases.
	//this is all volatile
	//because I set the last argument to a bool
	//you know what?
	//im gonna do one better
	//Im gonna define those parameters as state_cell_type_t
	//its better for everyone involved
	//i dont care
	return the_hero_array.get_hero_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

//the third parameter assigns the polarity of the bit
static cell AMX_NATIVE_CALL sh_assign_hero_bit(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.assign_hero_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2], (state_cell_type_t)params[3]);
	return 0;
}

//The second parameter is the bit to retrieve
static cell AMX_NATIVE_CALL sh_get_hero_damage_bit(AMX *amx,cell *params)
{	
	(void)amx;
	return the_hero_array.get_hero_damage_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

//the third parameter assigns the polarity of the bit
static cell AMX_NATIVE_CALL sh_assign_hero_damage_bit(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.assign_hero_damage_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2], (state_cell_type_t)params[3]);
	return 0;
}



//The second parameter is the bit to retrieve
static cell AMX_NATIVE_CALL sh_get_hero_damage_heal_mult(AMX *amx,cell *params)
{	
	(void)amx;
	return amx_ftoc(the_hero_array.get_hero_damage_heal_mult((state_cell_type_t)params[1], (state_cell_type_t)params[2]));
}

//the third parameter assigns the polarity of the bit
static cell AMX_NATIVE_CALL sh_assign_hero_damage_heal_mult(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.assign_hero_damage_heal_mult((state_cell_type_t)params[1], (state_cell_type_t)params[2], amx_ctof(params[3]));
	return 0;
}



//hero ownership
static cell AMX_NATIVE_CALL sh_get_user_has_hero(AMX *amx,cell *params)
{
	(void)amx;
	return the_hero_array.get_id_has_hero((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

static cell AMX_NATIVE_CALL sh_set_user_has_hero(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_id_has_hero((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);
	return 0;
}
//hero ownership
static cell AMX_NATIVE_CALL sh_get_hero_ownership_bitmask_direct(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.get_hero_ownership_bitmask_direct((state_cell_type_t)params[1]);
}

static cell AMX_NATIVE_CALL sh_set_hero_ownership_bitmask_direct(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_hero_ownership_bitmask_direct((state_cell_type_t) params[1], (state_cell_type_t)params[2]);
	return 0;
}

//hero cooldown
static cell AMX_NATIVE_CALL sh_get_id_hero_cooldown_bit(AMX *amx,cell *params)
{
	(void)amx;
	return the_hero_array.get_id_hero_cooldown_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

static cell AMX_NATIVE_CALL sh_set_id_hero_cooldown_bit(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_id_hero_cooldown_bit((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);
	return 0;
}


static cell AMX_NATIVE_CALL sh_set_one_hero_cooldown_bits(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_one_hero_cooldown_bits((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
	return 0;
}
static cell AMX_NATIVE_CALL sh_set_one_client_cooldown_bit_for_all_heroes(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_one_client_cooldown_bit_for_all_heroes((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
	return 0;
}



//hero projectile weapon bits
static cell AMX_NATIVE_CALL sh_get_hero_projectile_weapon_bit(AMX *amx,cell *params)
{
	(void)amx;
	return the_hero_array.get_hero_projectile_weapon_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

static cell AMX_NATIVE_CALL sh_assign_hero_projectile_weapon_bit(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.assign_hero_projectile_weapon_bit((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);
	return 0;
}


//The second parameter is the bit to retrieve
static cell AMX_NATIVE_CALL sh_get_id_bit(AMX *amx,cell *params)
{
	(void)amx;
	return the_hero_array.get_id_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

//the third parameter assigns the polarity of the bit
static cell AMX_NATIVE_CALL sh_assign_id_bit(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.assign_id_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2], (state_cell_type_t)params[3]);
	return 0;
}


//client bits
static cell AMX_NATIVE_CALL sh_get_custom_weapon_ownership_bitmask_direct(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.get_custom_weapon_ownership_bitmask_direct((state_cell_type_t)params[1]);
}

static cell AMX_NATIVE_CALL sh_set_custom_weapon_ownership_bitmask_direct(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_custom_weapon_ownership_bitmask_direct((state_cell_type_t) params[1], (state_cell_type_t)params[2]);
	return 0;
}

//client custom weapons
static cell AMX_NATIVE_CALL sh_get_id_bitmask_direct(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.get_id_bitmask_direct((state_cell_type_t)params[1]);
}

static cell AMX_NATIVE_CALL sh_set_id_bitmask_direct(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_id_bitmask_direct((state_cell_type_t) params[1], (state_cell_type_t)params[2]);
	return 0;
}



//client custom weapon possession
//The second parameter is the bit to retrieve
static cell AMX_NATIVE_CALL sh_get_id_custom_weapon_bit(AMX *amx,cell *params)
{
	(void)amx;
	return the_hero_array.get_id_custom_weapon_bit((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

//the third parameter assigns the polarity of the bit
static cell AMX_NATIVE_CALL sh_assign_id_custom_weapon_bit(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.assign_id_custom_weapon_bit((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);
	return 0;
}


//client custom weapon ammo
//first parameter is always player id
//second parameter is always custom weapon id
//third paramater is "to how many" (for set)
//or "by how much" (in inc and dec)
static cell AMX_NATIVE_CALL sh_get_id_custom_weapon_ammo_ammount(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.get_id_custom_weapon_ammo_ammount((state_cell_type_t)params[1], (state_cell_type_t)params[2]);
}

static cell AMX_NATIVE_CALL sh_set_id_custom_weapon_ammo_ammount(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.set_id_custom_weapon_ammo_ammount((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);

}
static cell AMX_NATIVE_CALL sh_dec_id_custom_weapon_ammo_ammount(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.dec_id_custom_weapon_ammo_ammount((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);

}

static cell AMX_NATIVE_CALL sh_inc_id_custom_weapon_ammo_ammount(AMX *amx,cell *params)
{
	(void)amx;
	return (cell)the_hero_array.inc_id_custom_weapon_ammo_ammount((state_cell_type_t)params[1],(state_cell_type_t) params[2], (state_cell_type_t)params[3]);
}

static cell AMX_NATIVE_CALL sh_zero_out_custom_weapon_ammo_ammounts(AMX *amx,cell *params)
{
	(void)amx;
	(void)params;
	the_hero_array.zero_out_custom_weapon_ammo_ammounts();
	return 0;
}

//client custom weapon next attacks
//first parameter is always player id
//second parameter is always custom weapon id
//third paramater is "when should it be?"


static cell AMX_NATIVE_CALL sh_get_id_custom_weapon_next_attack(AMX *amx,cell *params)
{
	(void)amx;
	return amx_ftoc(the_hero_array.get_id_custom_weapon_next_attack((state_cell_type_t)params[1], (state_cell_type_t)params[2]));
}

static cell AMX_NATIVE_CALL sh_set_id_custom_weapon_next_attack(AMX *amx,cell *params)
{
	(void)amx;
	return amx_ftoc(the_hero_array.set_id_custom_weapon_next_attack((state_cell_type_t)params[1],(state_cell_type_t) params[2], amx_ctof(params[3])));

}

static cell AMX_NATIVE_CALL sh_zero_out_custom_weapon_next_attack_times(AMX *amx,cell *params)
{
	(void)amx;
	(void)params;
	the_hero_array.zero_out_custom_weapon_next_attack_times();
	return 0;
}

//set all ammo counts on a weapon.
//we take weapon_id (params[1])
//and ammo ammount (params[2])

static cell AMX_NATIVE_CALL sh_set_all_custom_weapon_ammo_ammounts(AMX *amx,cell *params)
{
	(void)amx;
	the_hero_array.set_all_custom_weapon_ammo_ammounts((state_cell_type_t) params[1], (state_cell_type_t)params[2]);
	return 0;
}



//lib initialization

/*

	first parameter is num of heroes,

	second parameter is number of hero properties

	third parameter is number of client states

	fourth parameter is number of superhero damages to init

*/

static cell AMX_NATIVE_CALL sh_init_hero_array_lib(AMX *amx,cell *params)
{	
	(void)amx;
	the_hero_array.zero_it_out();
	
	the_hero_array.init_hero_array_sizes((state_cell_type_t)params[1],
											(state_cell_type_t)params[2],
											(state_cell_type_t)params[3],
											(state_cell_type_t)params[4],
											(state_cell_type_t)params[5]);
	return 0;
}

static cell AMX_NATIVE_CALL sh_zero_out_cooldown_memory(AMX *amx,cell *params)
{	
	(void)amx;
	(void)params;
	the_hero_array.zero_out_id_hero_cooldown_masks();
	return 0;
}


//lib limits

static cell AMX_NATIVE_CALL sh_max_hero_props(AMX *amx,cell *params)
{	
	(void)amx;
	(void)params;
	return (cell)the_hero_array.get_max_hero_props();
	
}
static cell AMX_NATIVE_CALL sh_max_hero_damages(AMX *amx,cell *params)
{	
	(void)amx;
	(void)params;
	return (cell)the_hero_array.get_max_hero_damage_flags();
	
}
static cell AMX_NATIVE_CALL sh_max_client_states(AMX *amx,cell *params)
{	
	(void)amx;
	(void)params;
	return (cell)the_hero_array.get_max_client_states();
	
}
static cell AMX_NATIVE_CALL sh_maxhero_capacity(AMX *amx,cell *params)
{	
	(void)amx;
	(void)params;
	return (cell)the_hero_array.get_max_heroes();
	
}
static cell AMX_NATIVE_CALL sh_max_custom_weapon_ids(AMX *amx,cell *params)
{	
	(void)amx;
	(void)params;
	return (cell)the_hero_array.get_max_hero_custom_weapons();
	
}

	
AMX_NATIVE_INFO sh_array_exports[] = 
{
	{ "sh_max_hero_props", sh_max_hero_props },
	{ "sh_assign_hero_bit", sh_assign_hero_bit },
	{ "sh_get_hero_bit", sh_get_hero_bit },
	
	{ "sh_max_hero_damages", sh_max_hero_damages },
	{ "sh_assign_hero_damage_bit", sh_assign_hero_damage_bit },
	{ "sh_get_hero_damage_bit", sh_get_hero_damage_bit },
	{ "sh_assign_hero_damage_heal_mult", sh_assign_hero_damage_heal_mult },
	{ "sh_get_hero_damage_heal_mult", sh_get_hero_damage_heal_mult },
	
	{ "sh_maxhero_capacity", sh_maxhero_capacity },

	
	
	{ "sh_assign_id_bit", sh_assign_id_bit },
	{ "sh_get_id_bit", sh_get_id_bit },

	{ "sh_max_client_states", sh_max_client_states },
	
	{ "sh_set_user_has_hero", sh_set_user_has_hero },
	{ "sh_get_user_has_hero", sh_get_user_has_hero },
	
	{ "sh_set_id_hero_cooldown_bit", sh_set_id_hero_cooldown_bit },
	{ "sh_get_id_hero_cooldown_bit", sh_get_id_hero_cooldown_bit },
	
	
	{"sh_set_one_hero_cooldown_bits", sh_set_one_hero_cooldown_bits },
	
	{"sh_set_one_client_cooldown_bit_for_all_heroes", sh_set_one_client_cooldown_bit_for_all_heroes },
	
	{ "sh_zero_out_cooldown_memory", sh_zero_out_cooldown_memory },
	
	
	
	{ "sh_get_hero_projectile_weapon_bit", sh_get_hero_projectile_weapon_bit },
	{ "sh_assign_hero_projectile_weapon_bit", sh_assign_hero_projectile_weapon_bit },
	
	{ "sh_init_hero_array_lib", sh_init_hero_array_lib },
	
	
	{ "sh_get_id_custom_weapon_ammo_ammount", sh_get_id_custom_weapon_ammo_ammount },
	{ "sh_set_id_custom_weapon_ammo_ammount", sh_set_id_custom_weapon_ammo_ammount },
	{ "sh_set_all_custom_weapon_ammo_ammounts", sh_set_all_custom_weapon_ammo_ammounts },
	{ "sh_dec_id_custom_weapon_ammo_ammount", sh_dec_id_custom_weapon_ammo_ammount },
	{ "sh_inc_id_custom_weapon_ammo_ammount", sh_inc_id_custom_weapon_ammo_ammount },
	{ "sh_zero_out_custom_weapon_ammo_ammounts", sh_zero_out_custom_weapon_ammo_ammounts },
	
	
	
	{ "sh_get_id_custom_weapon_next_attack", sh_get_id_custom_weapon_next_attack },
	{ "sh_set_id_custom_weapon_next_attack", sh_set_id_custom_weapon_next_attack },
	{ "sh_zero_out_custom_weapon_next_attack_times", sh_zero_out_custom_weapon_next_attack_times },
	
	
	
	{ "sh_assign_id_custom_weapon_bit", sh_assign_id_custom_weapon_bit },
	{ "sh_get_id_custom_weapon_bit", sh_get_id_custom_weapon_bit },
	
	{"sh_get_hero_ownership_bitmask_direct", sh_get_hero_ownership_bitmask_direct},
	{"sh_set_hero_ownership_bitmask_direct", sh_set_hero_ownership_bitmask_direct},
	
	{"sh_get_id_bitmask_direct", sh_get_id_bitmask_direct},
	{"sh_set_id_bitmask_direct", sh_set_id_bitmask_direct},
	
	{"sh_get_custom_weapon_ownership_bitmask_direct", sh_get_custom_weapon_ownership_bitmask_direct},
	{"sh_set_custom_weapon_ownership_bitmask_direct", sh_set_custom_weapon_ownership_bitmask_direct},
	
	
	{ "sh_max_custom_weapon_ids", sh_max_custom_weapon_ids },
	
	
	{ NULL, NULL }
};

void OnAmxxAttach()
{	
	MF_AddNatives(sh_array_exports);
}
