#define I_WANT_CONSTANTS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_MISC_FUNCS
#define I_WANT_MISC_FUNCS_3
#define I_WANT_MATH_FUNCS
#define I_WANT_PDATA_ALIASES
#define I_WANT_ENTITY_VECTORS
#define I_WANT_RESOURCE_ALIASES
#include <amxmisc>
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"


const Float:dummy_val_speed = 0.1;
const Float:think_period_dummy_val = 0.0005

		
#define PLUGIN "SH_AuxFun15: proj. wpn gating"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"
#include "../my_include/auxiliar_stuff.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt15.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"


static sh_player_hero_projectile_weapon_tracker[SH_MAXSLOTS+1];

new const DEBUG = 0

public plugin_init(){


	register_plugin(PLUGIN, VERSION, AUTHOR);

	
	register_concmd(player_projectile_weapons_print,player_projectile_weapons_print,ADMIN_IMMUNITY,"param 1: playername")

	register_concmd(hero_projectile_weapons_print,hero_projectile_weapons_print,ADMIN_IMMUNITY,"param 1: hero name")

	register_ham_hook_multiple(Ham_TraceAttack,full_entity_array_for_trace_attack,sizeof(full_entity_array_for_trace_attack),
						"Ham_TraceAttackProjectileWeapon",_,true)

	register_forward(FM_UpdateClientData, "fm_UpdateClientDataPostProjectileWeapons", 1)

}

public fm_UpdateClientDataPostProjectileWeapons(player, sendWeapons, cd)
{
	if(!is_user_alive(player)){
		
		return FMRES_IGNORED
	}
	if(!Get_BitVar(sh_player_hero_projectile_weapon_tracker[player], _:get_user_weapon(player))){
		return FMRES_IGNORED
	}
	if(pev_valid(get_pdata_cbase(player, m_pActiveItem,XO_PLAYER))==PDATA_SAFE){
		set_cd(cd, CD_flNextAttack, get_gametime()+1.0)
		return FMRES_HANDLED
	}
	return FMRES_IGNORED
}

public Ham_TraceAttackProjectileWeapon(id, idattacker, Float:damage, Float:direction[3], ptr, damagebits)
{
	if(damage<=0.0){
		return HAM_IGNORED
	}

	if(!is_user_connected(idattacker)){
		return HAM_IGNORED	
	}
	if(!Get_BitVar(sh_player_hero_projectile_weapon_tracker[idattacker], _:get_user_weapon(idattacker))){
		return HAM_IGNORED
	}

	damage= 0.0
	SetHamParamFloat(3,damage)
	
	return HAM_SUPERCEDE
	
}

public plugin_cfg(){


	server_print("%s innited!^n",PLUGIN)
	
}

stock print_player_hero_projectile_weapon_flags(id){
	static weapon_name_buff[50]
	server_print("The state of hero projectile weapon flags for this player is:^n^n")
	for(new my_weapon_ids:i=enum_zero;i<my_weapon_ids;i++){
		
		if(!is_weaponid_valid(_:i)){
			continue
		}
		if(Get_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:i)){
			wlt_get_def_name(i,weapon_name_buff,charsmax(weapon_name_buff))
																	
			server_print("%s^nHas been:^n - picked!",weapon_name_buff)
		}

	}

}

public sh_print_player_projectile_weapons(id,level,cid){

	if (!cmd_access(id,level,cid,1))
		return PLUGIN_HANDLED

	new arg[32]
	read_argv(1,arg,31)

	new player = cmd_target(id,arg,2)

	if (!player) return PLUGIN_HANDLED

	print_player_hero_projectile_weapon_flags(player)

	return PLUGIN_HANDLED
}
stock print_hero_projectile_weapon_flags(heroID){
	static weapon_name_buff[50]
	server_print("The projectile weapons flags for this hero are:^n^n")
	for(new my_weapon_ids:i=enum_zero;i<my_weapon_ids;i++){
		
		if(!is_weaponid_valid(_:i)){
			continue
		}
		if(sh_get_hero_projectile_weapon_bit(heroID,i)){
			wlt_get_def_name(i,weapon_name_buff,charsmax(weapon_name_buff))
																	
			server_print("- %s^n",weapon_name_buff)
		}

	}

}

public sh_print_hero_projectile_weapons(id,level,cid){

	static arg[MAX_HERO_NAME_LENGTH],
			hero_name_to_use[MAX_HERO_NAME_LENGTH]

	read_argv(1,arg,charsmax(arg))

	static arg_strlen;

	arg_strlen = strlen(arg)


	if(!arg_strlen){
		
		console_print(id, "Part of hero name is required!")

		return PLUGIN_HANDLED
	}

	static heroID;

	if((heroID = sh_match_string_with_hero_name(id,arg)) < 0){


		return PLUGIN_HANDLED


	}
	
	sh_get_hero_name_from_id(heroID,hero_name_to_use)
	
	console_print(id, "Hero name obtained: %s", hero_name_to_use)
	
	print_hero_projectile_weapon_flags(heroID)
	
	return PLUGIN_HANDLED

}
public init_fwd_ret_id:sh_hero_init_pre(id,heroID, sh_init_mode:mode){
	new init_fwd_ret_id:true_return_result = INIT_FWD_PASS
	static weapon_name_buff[50]
	
	if(!client_is_within_range(id)){

		return INIT_FWD_PASS
	}

	if(( heroID < 0 )||(heroID >= SH_MAXHEROS)){
		return INIT_FWD_PASS
	}
	if(mode!=SH_HERO_ADD){
		
		return INIT_FWD_PASS
	}
	for(new my_weapon_ids:i=enum_zero;i<my_weapon_ids;i++){

		if(!is_weaponid_valid(_:i)){
			continue
		}
		if(sh_get_hero_projectile_weapon_bit(heroID,i)){
			if(Get_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:i)){
			
				wlt_get_def_name(i,weapon_name_buff,charsmax(weapon_name_buff))

				sh_chat_message(id,-1,"You have picked heroes with ^"%s^" projectile weapon already!...",
							weapon_name_buff)
			
				true_return_result =  INIT_FWD_BLOCK
				break;
			}
		}
	}

	return true_return_result
}
public sh_hero_init(id,heroID, sh_init_mode:mode){
	
	if(!client_is_within_range(id)){

		return
	}

	if(( heroID < 0 )||(heroID >= SH_MAXHEROS)){
		return
	}
	for(new my_weapon_ids:i=enum_zero;i<my_weapon_ids;i++){

		if(!is_weaponid_valid(_:i)){
			continue
		}
		if(sh_get_hero_projectile_weapon_bit(heroID,i)){
			switch(mode){

				case SH_HERO_ADD:{

					if(!Get_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:i)){
						
						Assign_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:i, true_for_macro)
					

					}
				}
				case SH_HERO_DROP:{
					
					if(Get_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:i)){
						
						Assign_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:i, false_for_macro)
					

					}

				}

			}
			

		}

	}
}

public plugin_natives(){

	register_native("sh_get_player_has_hero_projectile_weapon","_sh_get_player_has_hero_projectile_weapon")
	register_native("launch_projectile_native", "_launch_projectile_native")
	register_native("get_projectile_hit_hitpoint","_get_projectile_hit_hitpoint")
	register_native("calculate_nuanced_projectile_damage","_calculate_nuanced_projectile_damage")
	register_native("orient_entity_with_move_vector","_orient_entity_with_move_vector")
	register_native("bleed_fx_for_projectile_funcs","_bleed_fx_for_projectile_funcs")
	register_native("teleport_entity_ahead","_teleport_entity_ahead")

}
public bool:_sh_get_player_has_hero_projectile_weapon(iPLugin,iParams){

	new id = get_param(1),
		my_weapon_ids:weapon_id = my_weapon_ids:get_param(2);
	
	return bool:Get_BitVar(sh_player_hero_projectile_weapon_tracker[id], _:weapon_id)
}

/*

	parms
	owner: id
	velocity_entity: vel_ent_id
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
					vel_ent_id,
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
public _launch_projectile_native(iPlugins, iParams){

	static ent_id,
			vel_ent_id,
			origin_ent_id,
			bool:ent_is_player,
			bool:vel_ent_is_alive,
			bool:vel_ent_is_player,
			bool:vel_ent_is_valid_player

	
	ent_id = get_param(1)

	vel_ent_id = get_param(2)

	origin_ent_id = get_param(3)

	if(!is_valid_ent(ent_id)){

		return -1
	}
	
	if(!is_valid_ent(origin_ent_id)){

		return -1
	}
	
	if(!is_valid_ent(vel_ent_id)){

		return -1
	}

	ent_is_player=((bool:is_user_connected(ent_id))&&(client_is_within_range(ent_id)))


	vel_ent_is_valid_player=((bool:is_user_connected(vel_ent_id))&&(client_is_within_range(vel_ent_id)))

	if(vel_ent_is_player){

		vel_ent_is_alive = (bool:is_user_alive(vel_ent_id))

		vel_ent_is_valid_player = (vel_ent_is_player&&vel_ent_is_alive);

	}

	static Float:launch_speed;
	
	launch_speed = get_param_f(4)
	
	
	launch_speed = max_macro(launch_speed,dummy_val_speed)


	static Float:think_period;
	
	think_period = get_param_f(5)


	think_period = max_macro(think_period,think_period_dummy_val)

	static new_classname[128],
			model_filename[128],
			entity_family[128],
			Float:box_mins[3],
			Float:box_maxs[3]
		
	
	get_string(6,new_classname,charsmax(new_classname))
	get_string(7,model_filename,charsmax(model_filename))
	get_string(8,entity_family,charsmax(entity_family))


	get_array_f(9,box_mins,sizeof(box_mins))
	get_array_f(10,box_maxs,sizeof(box_maxs))


	static Float:launch_height_offset,
		Float:launch_advance,
		bool:stack_player_move_velocity,
		solid_type,
		move_type,
		effects,
		Float:gravity,
		post_launch_callback_plugin_id,
		post_launch_callback_id


	launch_height_offset = get_param_f(11)
	launch_advance = get_param_f(12)
	stack_player_move_velocity = bool:get_param(13)
	solid_type = get_param(14)
	move_type = get_param(15)
	effects = get_param(16)
	gravity = get_param_f(17)
	post_launch_callback_plugin_id = get_param(18)
	post_launch_callback_id = get_param(19)



	if(DEBUG){


		server_print("Projectile owner id obtained: %d^n", ent_id)
		server_print("Projectile velocity reference entity id obtained: %d^n", vel_ent_id)
		server_print("Projectile origin reference entity id obtained: %d^n", origin_ent_id)
		server_print("Projectile launch speed obtained: %0.2f^n", launch_speed)
		server_print("Projectile think period obtained: %0.2f^n", think_period)
		server_print("Projectile classname to apply: %s^n", new_classname)
		server_print("Projectile entity family obtained: %s^n", entity_family)
		server_print("Projectile model filename obtained: %s^n", model_filename)
		server_print("Projectile mins vector obtained^n")
		print_vector(box_mins)
		server_print("Projectile maxs vector obtained^n")
		print_vector(box_maxs)
		server_print("^nWill we add the projectile launch height offset? %s^n",(launch_height_offset>0.0)?"Yes!":"No...")
		server_print("^nProjectile launch height offset obtained: %0.2f^n",launch_height_offset)
		server_print("^nWill we add the projectile launch advance offset? %s^n",(launch_advance>0.0)?"Yes!":"No...")
		server_print("^nProjectile launch advance offset obtained: %0.2f^n",launch_advance)
		server_print("^nWill we stack player velocity? %s^n",stack_player_move_velocity?"Yes!":"No...")
		server_print("^nProjectile solid type value obtained: %d^n",solid_type)
		server_print("^nProjectile move type value obtained: %d^n",move_type)
		server_print("^nProjectile effects value obtained: %d^n",effects)
		server_print("^nProjectile launch gravity obtained: %0.2f^n",gravity)
		server_print("Projectile plugin id obtained: %d^n", post_launch_callback_plugin_id)
		server_print("Projectile post launch callback id obtained: %d^n", post_launch_callback_id)


	}



	static Float:Origin[3], Float:Velocity[3], Float:vAngle[3], Ent, Float:launcher_ent_view_ofs[3], Float:the_launch_advance[3],Float:user_vel[3]

	
	entity_get_vector(origin_ent_id, EV_VEC_origin , Origin)
	entity_get_vector(origin_ent_id, EV_VEC_view_ofs, launcher_ent_view_ofs)
	entity_get_vector(vel_ent_id, ent_is_player?EV_VEC_v_angle:EV_VEC_angles, vAngle)


	Ent = create_entity(entity_family)

	if (!Ent){
		
		return -1
	
	}

	entity_set_string(Ent, EV_SZ_classname, new_classname)
	engfunc(EngFunc_SetModel,Ent, model_filename)

	if(launch_advance > 0.0){

		
		my_velocity_by_aim(origin_ent_id,launch_advance,the_launch_advance)

		add_3d_vectors(Origin,the_launch_advance,Origin)
		

	}
	if(!float_is_unusable(launch_height_offset)){
		add_3d_vectors(Origin,launcher_ent_view_ofs,Origin)

		Origin[2]+=launch_height_offset
	
	}
	entity_set_origin( Ent, Origin)

	vAngle[0]*=(vel_ent_is_valid_player?-1.0:1.0)

	entity_set_vector(Ent, EV_VEC_angles, vAngle)

	entity_set_int(Ent, EV_INT_effects, effects)
	entity_set_int(Ent, EV_INT_solid, solid_type)
	entity_set_int(Ent, EV_INT_movetype, move_type)
	entity_set_float(Ent, EV_FL_gravity, gravity)

	engfunc(EngFunc_SetSize,Ent, box_mins,box_maxs)


	entity_set_edict(Ent,EV_ENT_owner,ent_id)
	
	my_velocity_by_aim(vel_ent_id, launch_speed , Velocity)
	
	if(!float_is_unusable(stack_player_move_velocity)){

		entity_get_vector(vel_ent_id, EV_VEC_velocity, user_vel)

		add_3d_vectors(Velocity,user_vel,Velocity)
	
	}


	
	if((post_launch_callback_plugin_id>=0)&&(post_launch_callback_id>=0)){
		static Float:modded_speed[3],
			bool:modified_speed_flag = false;

		modified_speed_flag = false
		multiply_3d_vector_by_scalar(Velocity,1.0,modded_speed)

		if(DEBUG){

			server_print("Pre callback speed value of entity: %0.7f^nPre callback speed vector of entity:^n",
							vector_length_3d(modded_speed))
			print_vector(modded_speed)
		}
		
		callfunc_begin_i(post_launch_callback_id,post_launch_callback_plugin_id)
		callfunc_push_int(Ent)
		callfunc_push_int(ent_id)
		callfunc_push_array(_:modded_speed, sizeof modded_speed, true)
		callfunc_push_intrf(_:modified_speed_flag)
		callfunc_end()

		if(modified_speed_flag){
			if(DEBUG){
				server_print("The vector WAS modded by caller!^n")
				server_print("Post callback speed value of entity: %0.7f^nPost callback speed vector of entity:^n",
							vector_length_3d(modded_speed))
				server_print("Post callback speed vector of entity:^n")
				print_vector(modded_speed)
			}
			entity_set_vector(Ent, EV_VEC_velocity ,modded_speed)

		}
		else{
			
			if(DEBUG){
				server_print("The vector was not modded by caller!^n")
			}
			entity_set_vector(Ent, EV_VEC_velocity ,Velocity)


		}


	}
	else{

		entity_set_vector(Ent, EV_VEC_velocity ,Velocity)
	}
	orient_entity_with_move_vector_aux(Ent)

	(think_period>0.0)?entity_set_float( Ent, EV_FL_nextthink, floatadd(get_gametime( ) ,think_period)):0;

	return Ent

}




public _bleed_fx_for_projectile_funcs(iPlugins, iParams){

	
	

	static affected_id,
			Float:origin[3],
			bool:headshot,
			bool:debug_value=false,
			scale_for_headshots,
			scale_for_bodyhits,
			my_hitpoint_enum:the_hitpoint_here;


	debug_value = false


	affected_id = get_param(1)

	
	headshot = bool:get_param(3)


	(headshot)?
			get_entity_head_coordinates(affected_id,origin)
						:
				get_array_f(2,origin,3)

	debug_value = bool:get_param(4)
	scale_for_headshots = get_param(5)
	scale_for_bodyhits = get_param(6)
	
	the_hitpoint_here = my_hitpoint_enum:get_param(7)

	static pcvar_val_for_allowing_blood_and_such = -1

	if(pcvar_val_for_allowing_blood_and_such<=0){

		pcvar_val_for_allowing_blood_and_such = get_cvar_pointer("sh_allow_gross_blood_spurts")
	}


	static bool:alien;

	alien = sh_get_player_has_hero_prop(affected_id,SH_DISGUSTING_FREAK)


	static CsArmorType:armor_type,
		armor_ammount = 0;

	armor_ammount = 0
	
	armor_type = CS_ARMOR_NONE

	armor_ammount = cs_get_user_armor(affected_id,armor_type)

	static bool:will_produce_blood_fx = false;


	will_produce_blood_fx = (cvar_val(num, pcvar_val_for_allowing_blood_and_such)>0)

	if(debug_value){


		server_print("were we requested a headshot? %s^nWhat is the type of armor of our target? %s^nHow much armor do they have? %d^nWhat armor sound ought we to produce? %s^nDo we allow blood effects? %s^n",
																headshot?"Yes!":"No...",
																armor_type_names[armor_type],
																armor_ammount,
																headshot?"player/bhit_helmet-1.wav":"player/bhit_kevlar-1.wav",
																will_produce_blood_fx?"Yes!":"No...")

											
		server_print("What is the hitpoint name? %s^n",hitpoint_names[the_hitpoint_here])


	}
	if(armor_ammount<=0){

		emit_sound(affected_id, CHAN_VOICE, (will_produce_blood_fx&&headshot)?"player/headshot1.wav":"player/bhit_flesh-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			
		
		if(will_produce_blood_fx){

			blood_spray(origin, headshot?scale_for_headshots:scale_for_bodyhits,alien)
		}
		return

	}
	switch(armor_type){
		
		case CS_ARMOR_NONE:{
			
			
			emit_sound(affected_id, CHAN_VOICE, (will_produce_blood_fx&&headshot)?"player/headshot1.wav":"player/bhit_flesh-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
				
			
			if(will_produce_blood_fx){

				blood_spray(origin, headshot?scale_for_headshots:scale_for_bodyhits,alien)
			}

			
		}
		case CS_ARMOR_KEVLAR:{
			
			
			emit_sound(affected_id, CHAN_VOICE, (headshot&&will_produce_blood_fx)?"player/headshot1.wav":"player/bhit_kevlar-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			
			if((headshot&&will_produce_blood_fx)){

				
				blood_spray(origin, max_macro(1,scale_for_headshots/2),alien)
			
			}
		}
		case CS_ARMOR_VESTHELM:{
			emit_sound(affected_id, CHAN_VOICE,headshot?"player/bhit_helmet-1.wav":"player/bhit_kevlar-1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			if(headshot){
				make_sparks(origin);
			}
		}
	}
}
public Float:_calculate_nuanced_projectile_damage(iPlugins, iParams){


	static bull_et,
			Float:bullet_launch_pos[3],
			Float:base_damage,
			Float:falloff_distance,
			Float:peak_projectile_speed,
			Float:distance = 0.0,
			Float:falloff_coeff = 0.0
	
	bull_et = get_param(1)

	get_array_f(2,bullet_launch_pos,3)

	base_damage = get_param_f(3)

	falloff_distance = get_param_f(4)

	peak_projectile_speed = get_param_f(5)


	static Float:velocity[3],
		Float:hitter_origin[3],
		Float:speed_coeff,
		Float:speed,
		Float:normal_damage,
		Float:damage
				
	distance = 0.0
	falloff_coeff = 0.0
				
	entity_get_vector(bull_et,EV_VEC_origin,hitter_origin)
	entity_get_vector(bull_et,EV_VEC_velocity,velocity);
	speed= max_macro(1.0,vector_length_3d(velocity));
	speed_coeff= (speed/peak_projectile_speed)
	distance=vector_distance(hitter_origin,bullet_launch_pos);
	falloff_coeff= min_macro(1.0,distance/falloff_distance);
	normal_damage=base_damage- (base_damage*(0.35*falloff_coeff));
	damage=normal_damage*speed_coeff;

	set_param_byref(6,_:distance)
	set_param_byref(7,_:falloff_coeff)
	return damage
}

/*



public my_hitpoint_enum:_get_projectile_hit_hitpoint(hitting_entity,
				hit_entity,
				Float:velocity[3],
				bool:fake_headshots_allowed,
				&entity_hit = 0,
				debug_value = 0){


*/


public my_hitpoint_enum:_get_projectile_hit_hitpoint(iPlugins, iParams){

	static hitting_entity,
				hit_entity,
				Float:velocity[3],
				bool:fake_headshots_allowed,
				entity_hit = 0,
				debug_value = 0,
				Float:stored_origin[3];

	entity_hit = 0

	debug_value = 0


	hitting_entity = get_param(1)

	hit_entity = get_param(2)

	get_array_f(3,velocity,3)

	fake_headshots_allowed = bool:get_param(4)
	
	//5 is reserved for setting the entity that was hit! by reference

	debug_value = get_param(6)

	static my_hitpoint_enum:the_hitpoint = MY_HIT_GENERIC;
	the_hitpoint = MY_HIT_GENERIC

	static tr_handle = 0;

	static Float:trace_vector_direction[3],
	 	Float:view_ofs[3],
		Float:trace_vector_end[3],
		Float:hitter_origin[3],
		Float:vic_origin[3],
		Float:vic_view_offs[3];

	
	

	entity_get_vector(hitting_entity,EV_VEC_origin,hitter_origin)

	pev(hitting_entity, pev_view_ofs, view_ofs);
	
	add_3d_vectors(hitter_origin,view_ofs,hitter_origin)

	tr_handle = create_tr2()

	if(tr_handle<=0){

		if(debug_value){

			server_print("Trace handle failed to be created!")
		}
		
		return the_hitpoint;

	}
	if(debug_value){

		server_print("Received velocity^n")
		print_vector(velocity)

	}
	vector_norm(velocity, velocity)
	
	if(debug_value){

		server_print("Normed velocity^n")
		print_vector(velocity)

	}
	multiply_3d_vector_by_scalar(velocity,
					9999.0,
					trace_vector_direction)
	
	if(debug_value){

		server_print("Direction vector calculated^n")
		print_vector(trace_vector_direction)

	}
	add_3d_vectors(hitter_origin,trace_vector_direction,trace_vector_end)
	
	engfunc(EngFunc_TraceLine,
		hitter_origin,
		trace_vector_end,
		0,
		hitting_entity,
		tr_handle
	)
	the_hitpoint =	my_hitpoint_enum:get_tr2(tr_handle, TR_iHitgroup)
	
	entity_hit = get_tr2(tr_handle, TR_pHit)

	get_tr2(tr_handle, TR_vecEndPos, stored_origin)
	
	free_tr2(tr_handle)

	if(debug_value){

		server_print("Entity hit: %d^nHitpoint obtained: %s^n",entity_hit,hitpoint_names[the_hitpoint])
		

	}
	if(debug_value){

		server_print("Hit pos: ^n")
		print_vector(stored_origin)

		server_print("projectile pos: ^n")
		print_vector(hitter_origin)
		

	}
	if((the_hitpoint == MY_HIT_GENERIC)&&is_valid_ent(hit_entity)&&fake_headshots_allowed){


		entity_get_vector(hit_entity,EV_VEC_origin,vic_origin)

		pev(hit_entity, pev_view_ofs, vic_view_offs);
		
		add_3d_vectors(vic_origin,vic_view_offs,vic_origin)


		if(hitter_origin[2]>=vic_origin[2]){

			the_hitpoint=MY_HIT_HEAD

			if(debug_value){

				server_print("Special hit logic triggered here! This MUST return a headshot now^n")
				

			}
		}


	}
	set_param_byref(5,entity_hit)
	set_array_f(7,stored_origin,sizeof stored_origin)

	return the_hitpoint;
}
public _orient_entity_with_move_vector(iPlugins, iParams){

	static ent,
			entity_field_for_storing_movedir_vector_on,
			Float:speed_threshold_for_storage,
			debug_value,
			id

	ent = get_param(1)
	entity_field_for_storing_movedir_vector_on = get_param(2)
	speed_threshold_for_storage = get_param_f(3)
	debug_value = get_param(4)
	id = get_param(5)

	orient_entity_with_move_vector_aux(ent, entity_field_for_storing_movedir_vector_on,
				speed_threshold_for_storage,
				debug_value,
				id)


}
orient_entity_with_move_vector_aux(ent, entity_field_for_storing_movedir_vector_on = -1, Float:speed_threshold_for_storage = 50.0, debug_value = 0, id = 0){




	static Float:fl_NewAngle[3],Float:fl_Velocity[3]
	
	entity_get_vector(ent,EV_VEC_velocity,fl_Velocity)
	if(debug_value){

		print_vector(fl_Velocity, id)
	}
	if((entity_field_for_storing_movedir_vector_on>0)&&(vector_length_3d(fl_Velocity)>speed_threshold_for_storage)){

		if(debug_value&&(id>=0)){

				(is_user_connected(id))
							?
			console_print(id,"In projectile orientator aux function, we WILL orientate!")
							:
			server_print("In projectile orientator aux function, we WILL orientate!")
		
		}
		entity_set_vector(ent, entity_field_for_storing_movedir_vector_on, fl_Velocity)
	}
	else if(debug_value&&(id>=0)){

			(is_user_connected(id))
						?
		console_print(id,"In projectile orientator aux function, we WILL NOT orientate!")
						:
		server_print("In projectile orientator aux function, we WILL NOT orientate!")
	
	}
	vector_to_angle(fl_Velocity, fl_NewAngle)
	entity_set_vector(ent, EV_VEC_angles, fl_NewAngle)

}
public _teleport_entity_ahead(iPlugins, iParams){



	static the_entity_id,
				Float:by_how_much,
				Float:direction_vector[3]


	the_entity_id = get_param(1)

	by_how_much = get_param_f(2)

	get_array_f(3, direction_vector,3)


	vector_norm(direction_vector,direction_vector)


	static Float:old_origin[3]

	entity_get_vector(the_entity_id,EV_VEC_origin,old_origin)


	multiply_3d_vector_by_scalar(direction_vector,by_how_much,direction_vector)


	add_3d_vectors(old_origin,direction_vector,old_origin)


	entity_set_origin( the_entity_id,old_origin)


}