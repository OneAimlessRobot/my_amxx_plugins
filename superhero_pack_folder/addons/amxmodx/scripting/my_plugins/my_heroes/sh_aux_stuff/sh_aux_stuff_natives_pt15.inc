#if defined sh_aux_natives_pt15
  #endinput
#endif
#define sh_aux_natives_pt15



/*

	parms
	owner: id
	launch_speed: floatround(SPEAR_SPEED*(curr_charge[id]/max_charge_time))
	think_period: SPEAR_SHOOT_PERIOD
	entity_family: "info_target"
	classname: SPEAR_CLASSNAME
	model_filename: SPEAR_W_MODEL
	solid_type: SOLID_BBOX
	move_type: MOVETYPE_BOUNCE
	gravity: entity_set_float(Ent,EV_FL_gravity, MARIA_PROJECTILE_GRAVITY_MULT*0.1)
	effects: EF_MUZZLEFLASH
	post_launch_callback_plugin_id: 
	post_launch_callback_id:

	callback is of format: (noreturn)func_name(entity_returned, owner_id, Float:Velocity[3], &bool:modified_speed_flag = false){

	modify the velocity vector to modify velocity RIGHT AFTER launch!

	if you want to modify the speed parameters, set the flag to true!

	it isnt called on failure!

	buffs will be assumed to have size 128!


	return: entity_id on success, -1 on failure

launch_projectile_native(id,   1
					Float:launch_speed,  2
					Float:think_period,  3
					const new_classname[128],  4
					const model_filename[128],   5
					const entity_family[128] = "info_target",  6
					Float:box_mins[3] = {-1.0,-1.0,-1.0},  7
					Float:box_maxs[3] = {1.0,1.0,1.0},   8
					Float:launch_height_offset = 0.0,   9
					solid_type = SOLID_BBOX,  10
					move_type = MOVETYPE_BOUNCE,  11
					effects = EF_MUZZLEFLASH,   12
					Float:gravity = 1.0,    13
					post_launch_callback_plugin_id = -1,  14
					post_launch_callback_id = -1     15)   


*/

enum weapon_recoil_struct{

	Float:first_shot_inaccuracy_coeff,
	Float:init_recoil_coeff,
	Float:recoil_stack_coeff


}
native launch_projectile_native(id,vel_ent_id,origin_ent_id,
						Float:launch_speed,
						Float:think_period=-1.0,
						const new_classname[128],
						const model_filename[128],
						const entity_family[128] = "info_target",
						Float:box_mins[3] = {-1.0,-1.0,-1.0},
						Float:box_maxs[3] = {1.0,1.0,1.0}, 
						Float:launch_height_offset = -1.0,
						Float:launch_advance = -1.0,
						bool:stack_player_move_velocity=false,
						solid_type = SOLID_BBOX,
						move_type = MOVETYPE_BOUNCE,
						effects = EF_MUZZLEFLASH,
						Float:gravity = 1.0,
						post_launch_callback_plugin_id = -1,
						post_launch_callback_id = -1)


native bool:sh_get_player_has_hero_projectile_weapon(player_id, my_weapon_ids:the_weapon_id)
/*

  weapon gating macro: the first parameter is who is attacking, the second parameter is the weapon id
  It is assumed that we know that the person has the weapon!
  the third parameter and fourth parameters is what to do in case we have the projectile weapon because of one of our heroes
  if %3 is continue or break, %4 should not be used
*/
native orient_entity_with_move_vector(ent,
			entity_field_for_storing_movedir_vector_on = -1,
			Float:speed_threshold_for_storage = 50.0,
			debug_value = 0,
			id = 0)

native Float:calculate_nuanced_projectile_damage(bull_et,
				Float:bullet_launch_pos[3],
				Float:base_damage,
				Float:falloff_distance,
				Float:peak_projectile_speed,
				&Float:distance = 0.0,
				&Float:falloff_coeff = 0.0)

native my_hitpoint_enum:get_projectile_hit_hitpoint(hitting_entity,
				hit_entity,
				Float:velocity[3],
				bool:fake_headshots_allowed,
				&entity_hit = 0,
				debug_value = 0,
				Float:stored_origin[3] = {0.0,0.0,0.0})



native bleed_fx_for_projectile_funcs(affected_id,Float:origin[3],bool:headshot,
											bool:debug_value=false,
											scale_for_headshots=5,
											scale_for_bodyhits=2,
											my_hitpoint_enum:hitpoint_val_for_debugging = MY_HIT_GENERIC)


native teleport_entity_ahead(the_entity_id,
									Float:by_how_much,
									Float:direction_vector[3])
									
#define weapon_gating_macro_code_snippet(%1,%2,%3,%4) if(sh_get_player_has_hero_projectile_weapon(%1,my_weapon_ids:%2)) %3 %4