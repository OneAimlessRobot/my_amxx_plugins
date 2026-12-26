#define I_WANT_CONSTANTS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_MISC_FUNCS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_PDATA_ALIASES
#include <amxmisc>
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "shock_fx_inc/shock_fx.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"


#define PLUGIN "SH_AuxFun13: DMG gating"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt13.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt18.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"
#include "../my_include/auxiliar_stuff.inc"

#define THE_BITSUM_TO_EXCLUDE ( single_wpn_bs( CSW_KNIFE ) | single_wpn_bs (CSW_C4 ) )
#define ETHEREALS_CAN_USE_WPN(%1) (wpn_id_in_bs( (%1) , THE_BITSUM_TO_EXCLUDE ))


#define DEFAULT_ELEMENTAL_PROBE_ENDEAVOUR_HP_CVAR_NAME "sh_elemental_probe_endeavour_hp"


#define sh_elemental_probe_hero_heal_pct_default_name "sh_elemental_probe_hero_heal_pct_default"

#define DEFAULT_ETHEREAL_GRAVITY_CVAR_NAME "sh_ethereal_heroes_gravity"


#define DEFAULT_DEMONIC_PREPACKAGE_ARMOR_AMOUNT "sh_demonic_hero_prepackage_ap"


#define DEFAULT_DEMONIC_PREPACKAGE_HEALTH_AMOUNT "sh_demonic_hero_prepackage_hp"

#define DEFAULT_DEMONIC_PREPACKAGE_SPEED_AMOUNT "sh_demonic_hero_prepackage_speed"

#define DEFAULT_DEMONIC_PREPACKAGE_RESI_AMOUNT "sh_demonic_hero_prepackage_dmg_resi_pct"

#define DEFAULT_DEMONIC_PREPACKAGE_REGEN_AMOUNT "sh_demonic_hero_prepackage_dmg_regen_persec_pct"



stock REMOVE_WEAPONS_TASKID = -1

stock DEMONIC_HEALING_TASKID = -1

static 	default_elemental_probe_endeavour_hp = -1,
		default_elemental_probe_cvar_ptr = -1,
		default_demonic_hero_prepackage_ap = -1,
		default_demonic_hero_prepackage_hp = -1,
		default_demonic_hero_prepackage_speed = -1,
		default_demonic_hero_prepackage_resi = -1,
		default_demonic_hero_prepackage_regen = -1,
		default_elemental_probe_hero_heal_pct_default = -1

new dmg_source_name_short_haramball_trigger_dmg_source[SAFE_BUFFER_SIZE+1]="health_cut"
new dmg_source_name_log_haramball_trigger_dmg_source[SAFE_BUFFER_SIZE+1]="health_cut"
new custom_dmg_id_health_cut


public plugin_init(){


	register_plugin(PLUGIN, VERSION, AUTHOR);

	default_elemental_probe_hero_heal_pct_default = create_cvar(sh_elemental_probe_hero_heal_pct_default_name, "0.1", _,"Healing from elemental probe heroes",true, 0.1,true, 0.99)

	default_elemental_probe_endeavour_hp = create_cvar(DEFAULT_ELEMENTAL_PROBE_ENDEAVOUR_HP_CVAR_NAME, "1.0", _,"Default endeavour hp for elemental probe heroes",true, 1.0,true, 5.0)

	default_elemental_probe_cvar_ptr = create_cvar(DEFAULT_ETHEREAL_GRAVITY_CVAR_NAME, "0.1", _,"Default gravity for registered ethereal heroes",true, 0.1,true, 0.5)

	default_demonic_hero_prepackage_ap = create_cvar(DEFAULT_DEMONIC_PREPACKAGE_ARMOR_AMOUNT, "400.0", _,"Default registered armor points for demonic heroes",true, 250.0,true, 800.0)

	default_demonic_hero_prepackage_hp = create_cvar(DEFAULT_DEMONIC_PREPACKAGE_HEALTH_AMOUNT, "400.0", _,"Default registered health points for demonic heroes",true, 250.0,true, 800.0)

	default_demonic_hero_prepackage_speed = create_cvar(DEFAULT_DEMONIC_PREPACKAGE_SPEED_AMOUNT, "600.0", _,"Default speed for registered demonic heroes",true, 300.0,true, 900.0)

	default_demonic_hero_prepackage_resi = create_cvar(DEFAULT_DEMONIC_PREPACKAGE_RESI_AMOUNT, "0.33", _,"Default damage resi pct for registered demonic heroes",true, 0.1,true, 0.80)

	default_demonic_hero_prepackage_regen = create_cvar(DEFAULT_DEMONIC_PREPACKAGE_REGEN_AMOUNT, "0.2", _,"Default hp regen pct per second for registered demonic heroes",true, 0.05,true, 0.7)

	custom_dmg_id_health_cut=sh_log_custom_damage_source(-1,
					dmg_source_name_short_haramball_trigger_dmg_source,
					dmg_source_name_log_haramball_trigger_dmg_source,0)

	RegisterHam(Ham_TakeDamage,"player","ham_sh_damage_gating",_, true)
	RegisterHam(Ham_TakeDamage, "player", "Player_TakeDamage_Post", 1,true)
	RegisterHam( Ham_Touch, "armoury_entity", "fw_HamPlayerTouchPre", _,true);
	RegisterHam( Ham_Touch, "weaponbox", "fw_HamPlayerTouchPre" ,_,true);
	register_forward(FM_CmdStart,"fw_Ethereal_unnarmed")
	register_forward(FM_UpdateClientData, "fm_UpdateClientDataPost", 1)

	REMOVE_WEAPONS_TASKID = allocate_typed_task_id(player_task)
	DEMONIC_HEALING_TASKID = allocate_typed_task_id(generic_task)


	set_task(1.0,"demonic_healing",DEMONIC_HEALING_TASKID,_,_,"b")

}
public demonic_healing(task_id){


	if (! sh_is_active()) return
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new k = 0; k < pnum; k++) {
		
		id = the_players[k]
		if(sh_get_player_has_hero_prop(id,SH_DEMONIC_HERO) ){

			new hp_to_heal= floatround((  float(sh_get_max_hp(id)) - entity_get_float(id, EV_FL_health))  * cvar_val(float, default_demonic_hero_prepackage_regen))
			sh_add_hp(id,hp_to_heal)
			


		}
	}
}
public sh_hero_init(id, heroID, sh_init_mode:mode){

	if(mode == SH_HERO_DROP ){
		return
	}
	if(sh_get_hero_bit(heroID,SH_ETHEREAL_HERO)){


		if(task_exists(id + REMOVE_WEAPONS_TASKID)){
			remove_task(id + REMOVE_WEAPONS_TASKID)
		}
		new array[1];
		array[0] = true
		strip_all_player_weapons(array,id + REMOVE_WEAPONS_TASKID)
	}



}
public plugin_cfg(){


	server_print("%s innited!^n",PLUGIN)
	
}
public plugin_natives(){



	register_native("sh_register_elemental_probe_hero","_sh_register_elemental_probe_hero")

	register_native("sh_register_hero_with_demonic_prepackage","_sh_register_hero_with_demonic_prepackage")

}

public Player_TakeDamage_Post(id, idinflictor, idattacker, Float:damage, damagebits)
{
	if ( !sh_is_active() || !is_user_alive(id)){
		return
	}
	if(sh_get_player_has_hero_prop(id, SH_DEMONIC_HERO)){
		set_pdata_float(id, fPainShock, 1.0, 5)
	}
} 
public bool:_sh_register_elemental_probe_hero(iPlugins, iParams){

	new heroID = get_param(1)


	if(( heroID < 0 )||(heroID >= SH_MAXHEROS)){
		return false
	}

	new Float:health_cap = get_param_f(2)

	new gravity_pcvar_given_here = get_param(3)

	if(health_cap >= 1.0){

		sh_register_hero_healthcap(heroID, health_cap)

	}

	new Float:the_hero_heal_mult = get_param_f(4)

	the_hero_heal_mult = ((the_hero_heal_mult<=0.0)?cvar_val(float, default_elemental_probe_hero_heal_pct_default):the_hero_heal_mult)


	sh_set_hero_grav(heroID, (gravity_pcvar_given_here <= 0) ? default_elemental_probe_cvar_ptr : gravity_pcvar_given_here)

	sh_assign_hero_bit(heroID, SH_UNHEALABLE_HERO, true)

	sh_assign_hero_bit(heroID, SH_ETHEREAL_HERO, true)

	sh_assign_hero_bit(heroID, SH_ELEMENTAL_PROBE_HERO, true)

	for(new sh_thrash_brat_dmg_type:i = enum_zero;i<sh_thrash_brat_dmg_type;i++){

		if(CUSTOM_DMG_TYPE_IS_ELECTROSTATIC(i)){
			sh_make_hero_ignore_unhealable_hero_flag_for_dmg_source(heroID,i,true)
			sh_assign_hero_damage_bit(heroID,i,true)
			sh_assign_hero_damage_heal_mult(heroID,i,the_hero_heal_mult)
		}

	}
	return true

}

public bool:_sh_register_hero_with_demonic_prepackage(iPlugins, iParams){

	new heroID = get_param(1)


	if(( heroID < 0 )||(heroID >= SH_MAXHEROS)){
		return false
	}

	new ap_pcvar_given_here = get_param(2)

	new hp_pcvar_given_here = get_param(3)

	new speed_pcvar_given_here = get_param(4)

	sh_set_hero_hpap(heroID, (hp_pcvar_given_here <= 0) ? default_demonic_hero_prepackage_hp : hp_pcvar_given_here,
								(ap_pcvar_given_here <= 0) ? default_demonic_hero_prepackage_ap : ap_pcvar_given_here)

	sh_set_hero_speed(heroID, (speed_pcvar_given_here <= 0) ? default_demonic_hero_prepackage_speed : speed_pcvar_given_here)

	sh_assign_hero_bit(heroID, SH_DEMONIC_HERO, true)

	return true

}

public fm_UpdateClientDataPost(player, sendWeapons, cd)
{
	
	if(!is_user_alive(player)){
		return FMRES_IGNORED
	}

	if(!sh_get_player_has_hero_prop(player,SH_ETHEREAL_HERO)){

		return FMRES_IGNORED
	}
	new weapon = get_user_weapon(player);
	if(ETHEREALS_CAN_USE_WPN(weapon)){
		return FMRES_IGNORED
	}
	set_cd(cd, CD_flNextAttack, get_gametime()+1.0)
		
	return FMRES_HANDLED

}


//----------------------------------------------------------------------------------------------
public ham_sh_damage_gating(this, inflictor, attacker, Float:damage, damagebits)
{
	if(!sh_is_active()||sh_is_freezetime() ||!is_user_alive(this)) return HAM_IGNORED
	if ( damagebits & DMG_FALL && sh_get_player_has_hero_prop(this,SH_ANTI_FALL_DAMAGE_HERO) ){
		SetHamParamFloat(4,0.0)
		return HAM_SUPERCEDE
	}
	if(!is_valid_ent(inflictor)){

		return HAM_IGNORED
	}
	static inflictor_classname[64];

	entity_get_string(inflictor,EV_SZ_classname,inflictor_classname,63)
	static bool:it_was_a_grenade; it_was_a_grenade = bool:equal(inflictor_classname,"grenade")
	if( it_was_a_grenade &&
				sh_get_player_has_hero_prop(this,SH_ANTI_GRENADES_HERO) ){
		
		SetHamParamFloat(4,0.0)
		
		return HAM_SUPERCEDE
	}

	static user_hp = 100,
		user_iHealthcap = 100,
		Float:user_healthcap = 100.0;

	user_hp = get_user_health(this);

	user_healthcap = sh_get_player_healthcap(this)

	user_iHealthcap = floatround(user_healthcap)



	//ethereal players can ONLY be damaged by a very sparse selection of SH_NEW_DMG types
	//AND hand grenades, unless they have the ANTI_GRENADES_HERO property active

	if(sh_get_player_has_hero_prop(this,SH_ETHEREAL_HERO)){

		if(!it_was_a_grenade){


			SetHamParamFloat(4,0.0)
			
			return HAM_SUPERCEDE
		
		}
		
		if(sh_get_player_has_hero_prop(this,SH_ELEMENTAL_PROBE_HERO)&&(user_hp >= user_iHealthcap) && ( damage > user_healthcap) ){
			
			haramball_shield_react_primitive(this, attacker, damage, user_healthcap)

			SetHamParamFloat(4,0.0)
			
			return HAM_SUPERCEDE
		}

	}

	if(sh_get_player_has_hero_prop(this,SH_DEMONIC_HERO)){

		SetHamParamFloat(4, damage - ( damage * cvar_val(float, default_demonic_hero_prepackage_resi) ) )
		
		return HAM_HANDLED
	}

	return HAM_IGNORED
}

public fw_HamPlayerTouchPre( iEntity, iPlayer ) {
	if( !is_user_alive( iPlayer ) ){
		return HAM_IGNORED;
	}
	
	
	static szModel[ 23 ]
	entity_get_string( iEntity, EV_SZ_model, szModel, charsmax( szModel ) );
	

	//ethereal players cannot pick up weapons from the ground!

	if(containi( szModel, "w_backpack" ) != -1 || !sh_get_player_has_hero_prop(iPlayer,SH_ETHEREAL_HERO)){
		return HAM_IGNORED;
	}
	
	return HAM_SUPERCEDE;
}


public dmg_fwd_ret_id:sh_extra_damage_fwd_pre(&victim,
							&attacker,
							&damage,
							&my_hitpoint_enum:bodypart,
							&sh_damage_mode:dmgMode,
							&sh_extra_damage_flags:sh_extra_dmg_flags,
							const Float:dmgOrigin[3],
							&Float:punch_angle_multiplier,
							&dmg_type,
							const sh_thrash_brat_dmg_type:new_dmg_type,const custom_weapon_id,
							&bool:values_should_change){
	if(damage <= 0){
            
		return DMG_FWD_PASS
	}
	if ( !sh_is_active() || !is_user_alive(victim) || !is_user_connected(attacker)){ // note this down

		return DMG_FWD_PASS
	}


	new dmg_fwd_ret_id:the_return_value=DMG_FWD_PASS

	if(sh_get_player_has_hero_prop(victim,SH_ETHEREAL_HERO)){
		
		if(!CUSTOM_DMG_TYPE_IS_SPECIAL(new_dmg_type)){
			return DMG_FWD_BLOCK
		}

		switch(new_dmg_type){

			case SH_NEW_DMG_BLEED,
						SH_NEW_DMG_DRAIN:{

					the_return_value = ((victim==attacker) ? DMG_FWD_PASS:  DMG_FWD_BLOCK)

					if(the_return_value == DMG_FWD_BLOCK){

						return the_return_value
					}


			}
		}
	}


    
	if(sh_get_player_has_hero_prop(victim,SH_ELEMENTAL_PROBE_HERO)){

		new dmg_fwd_ret_id:the_return_value=DMG_FWD_PASS

		static user_hp = 100,
			user_iHealthcap = 100,
			Float:user_healthcap = 100.0;

		user_hp = get_user_health(victim);
		
		user_healthcap = sh_get_player_healthcap(victim)

		user_iHealthcap = floatround(user_healthcap)

		if((user_hp >= user_iHealthcap) && ( damage > user_iHealthcap) && (dmgMode!= SH_DMG_KILL)){
				
				haramball_shield_react_primitive(victim, attacker,float(damage),user_healthcap)

				the_return_value = DMG_FWD_BLOCK
				return the_return_value
		}

	}
	if(sh_get_player_has_hero_prop(victim,SH_DEMONIC_HERO)){

		switch(new_dmg_type){

			case SH_NEW_DMG_SUPER_BULLET,
						SH_NEW_DMG_SUPER_MELEE,
						SH_NEW_DMG_FRAG_BLAST:{
					
					new blocked_damage = floatround(float(damage) * cvar_val(float, default_demonic_hero_prepackage_resi))
					damage -= blocked_damage
					values_should_change = true
			}
		}
	}

	return the_return_value
}
public strip_all_player_weapons(array[1],taskid){

	new id =  taskid - REMOVE_WEAPONS_TASKID
	
	new bool:round_ended_or_spawn = bool:array[0]
	
	static the_weapons[32],
			wpn_num,
			wpn_item_id,
			bool:dropped_this_person_weapons

	
	dropped_this_person_weapons = false;

	get_user_weapons(id,the_weapons,wpn_num);


	for (new j = 0; j < wpn_num; j++) {
		
		wpn_item_id = the_weapons[j]
		
		if(!ETHEREALS_CAN_USE_WPN(wpn_item_id)){

			sh_drop_weapon(id,wpn_item_id,true)
			dropped_this_person_weapons = true;
		}

	}
	if(dropped_this_person_weapons){
		sh_chat_message(id,-1,"[SH Ethereal heroes] %s. ethereal heroes cannot use any firearms. They get destroyed", round_ended_or_spawn?"The round has ended":"You have just spawned")
	}
	
}
public sh_round_start(){
	static the_players[SH_MAXSLOTS],
			pnum,
			id
	
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]
		if(!is_user_alive(id)){
			continue
		}	
		//ethereal heroes do NOT get weapons
		if(!sh_get_player_has_hero_prop(id,SH_ETHEREAL_HERO)){

			continue;
		}

		if(task_exists(id + REMOVE_WEAPONS_TASKID)){
			remove_task(id + REMOVE_WEAPONS_TASKID)
		}
		new array[1];
		array[0] = true
		strip_all_player_weapons(array,id + REMOVE_WEAPONS_TASKID)
	}
}

public sh_client_spawn(id,bool:newRound){

	if(newRound){

		return
	}
	if(!is_user_alive(id)){
		return
	}
	//ethereal heroes do NOT get weapons
	if(!sh_get_player_has_hero_prop(id,SH_ETHEREAL_HERO)){

		return;
	}
	if(task_exists(id + REMOVE_WEAPONS_TASKID)){
		remove_task(id + REMOVE_WEAPONS_TASKID)
	}
	new array[1];
	array[0] = false
	set_task(5.0, "strip_all_player_weapons",id + REMOVE_WEAPONS_TASKID,array,sizeof(array))

}
public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,REMOVE_WEAPONS_TASKID,SH_MAXSLOTS)
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,REMOVE_WEAPONS_TASKID,SH_MAXSLOTS)
	
}
public fw_Ethereal_unnarmed(id, uc_handle)
{
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if (!is_user_alive(id)){
		return FMRES_IGNORED
	}
	
	if(!sh_get_player_has_hero_prop(id,SH_ETHEREAL_HERO)){

		return FMRES_IGNORED
	}
	new bool:removed_attack = false;
	new button = get_uc(uc_handle, UC_Buttons);
	if(button & IN_ATTACK)
	{
		new weapon_id = get_user_weapon(id)
		if(!ETHEREALS_CAN_USE_WPN(weapon_id)){
			
			button &= ~IN_ATTACK;
			set_uc(uc_handle, UC_Buttons, button);
			removed_attack = true
		}
		
	}
	return (removed_attack?FMRES_SUPERCEDE:FMRES_IGNORED)
}
haramball_shield_react_primitive(id,attacker, Float:damage, Float:healthcap){


	new Float:damage_to_do = max_macro(0.0, (healthcap - cvar_val(float, default_elemental_probe_endeavour_hp)))

	sh_chat_message(id,-1,"[SH Elemental probe]: We blocked an instant kill! The damage received would have been: %0.2f",damage)


	if(!sh_get_id_bit(id,SH_CONTROLLING_VEHICLE)){

		if(!sh_get_id_bit(id,SH_IS_SHOCKED)){
			sh_shock_user(id,attacker,_,false,0.0)
		}
		my_set_user_godmode(id,0)
		sh_extra_damage(id, attacker, floatround(damage_to_do),
								_,_,_,_,_,_,
								SH_NEW_DMG_HEALTH_SET,
								custom_dmg_id_health_cut)
	}
}