#define I_WANT_QUICK_CHECKS
#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_CUSTOM_WEAPONS
#define I_WANT_PDATA_ALIASES
#define I_WANT_MISC_FUNCS_3
#define I_WANT_BASIC_MACROS
#define I_WANT_PRECACHE_UTILITIES
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "./superheromod_help_files_includes/superheromod_help_files.inc"
#include "chikoi_inc/chikoi_inc.inc"
#include "ksun_inc/ksun_global.inc"
#include "bleed_knife_inc/sh_bknife_fx.inc"
#include "custom_grenades/custom_grenades.inc"
#include "tranq_gun_inc/sh_tranq_fx.inc"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt14.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"


// GLOBAL VARIABLES
#define gHeroName "ksun"

#define KSUN_WEAPON_ID CSW_GALIL
#define SCANNER_CLASSNAME "ksun_launcher_scanner"
#define LAUNCHER_SCAN_SFX "shmod/ksun/launcher/scanner_wash.wav"

#define SCAN_LOOP_PERIOD 0.2
#define SCAN_DIST_INC floatmul(floatsub(cvar_val(float, pcvar_ksun_track_max_radius),cvar_val(float, pcvar_ksun_track_min_radius)),floatdiv(SCAN_LOOP_PERIOD,cvar_val(float, pcvar_ksun_track_traverse_time)))



#define KSUN_SPORE_MDL "models/shmod/predgun/preddisc.mdl"

enum ksun_reset_occasions{
	never_reset=0,
	reset_on_death=1,
	reset_on_new_round=2,
	always_reset=3
	
	
}

#define MIN_KSUN_PAYCUT 0.01
#define MAX_KSUN_PAYCUT 0.6

#define KSUN_WPN_MODEL_V "models/shmod/ksun/ksun_rifle/v_r5rifle.mdl"
#define KSUN_WPN_MODEL_P "models/shmod/ksun/ksun_rifle/p_r5rifle.mdl"

#define KSUN_PLAYER_MODEL "models/player/ksun/ksun.mdl"





#define SEARCH_MSG "loading targets!"


#define BUSY_MSG "Some launched spores still busy!"



#define LAUNCHER_CLASSNAME "ksun_launcher"


#define LAUNCHER_DEAD_HP 1000.0

#define LAUNCHER_SIZE 15.0

#define LAUNCHER_THINK_PERIOD 0.25


#define PHASE_IDLE 0
#define PHASE_DEPLOY 1
#define PHASE_HOLD 2
#define PHASE_SEND 3
#define PHASE_DONE 4

#define SPORE_READY_SFX "shmod/ksun/launcher/spore_notification.wav"

#define SHOOT_LOOP_PERIOD 0.2

#define DEPLOY_LOOP_PERIOD 0.2


#define UNITS_ABOVE 80


#define SPORE_PREPARE_SFX "shmod/ksun/launcher/eject_prepare.wav"

#define SPORE_TRAVEL_SFX "roach/rch_smash.wav"




#define SPORE_THINK_PERIOD 0.2

#define KSUN_HEAL_GLOW_TIME 0.2

#define SPORE_CLASSNAME "ksun_spore"

#define SPORE_SIZE 10.0
#define SPORE_RADIUS (5.0)

#define WALL_BUMP_LENGTH ((CENTER_CUBE_VEX_DISTANCE(SPORE_RADIUS)))

#define SPORE_SEND_SFX "shmod/ksun/launcher/eject_send.wav"

#define SPORE_DEAD_HP 1000.0




new pcvar_ksun_spore_damage,
		pcvar_ksun_spore_speed,
		pcvar_ksun_heal_coeff,
		pcvar_particle_follow_time,
		pcvar_ksun_spore_track_detect_distance,
		pcvar_ksun_spore_base_health;

new pcvar_cooldown
new pcvar_ksun_kill_type_broadness_level
new pcvar_ksun_spores_per_kill
new pcvar_ksun_spore_m4_mult
new pcvar_ksun_dmg_paycut
new pcvar_num_sleep_nades
new pcvar_ksun_max_victims
new pcvar_ksun_when_reset_spores;

new gMaxSporesUsable[SH_MAXSLOTS+1]
new gWeaponPlayerKilledPlayerWith[SH_MAXSLOTS+1][SH_MAXSLOTS+1]

new pcvar_ksun_track_max_radius,
	pcvar_ksun_track_min_radius,
	pcvar_ksun_track_traverse_time;

new num_launched_spores[SH_MAXSLOTS+1]
new num_deployed_spores[SH_MAXSLOTS+1]
new g_player_num_victims[SH_MAXSLOTS+1]

new g_player_spores[SH_MAXSLOTS+1][SH_MAXSLOTS+2]
new g_player_targets[SH_MAXSLOTS+1][SH_MAXSLOTS+2]

new g_player_tracks_player[SH_MAXSLOTS+1][SH_MAXSLOTS+1]

new g_player_scanner[SH_MAXSLOTS+1]


new pcvar_ksun_hold_time,
	pcvar_ksun_launcher_base_health;



new g_launcher_phase[SH_MAXSLOTS+1]
new g_player_launcher[SH_MAXSLOTS+1]
new Float:g_launcher_timer[SH_MAXSLOTS+1]




new gHeroID_chikoi = -1

stock const OVERT_ABUSE_ENABLED=1
stock const COVERT_ABUSE_ENABLED=1

//cvar_val(float, pcvar_

new dmg_source_name_short_ksun_debt[SAFE_BUFFER_SIZE+1]="ksun_debt"
new dmg_source_name_log_ksun_debt[SAFE_BUFFER_SIZE+1]="ksun_debt"
new custom_dmg_id_ksun_debt

#define KSUN_ULTIMATE_LOOP_PERIOD 0.4
#define KSUN_ULTIMATE_LOOP_DEC 30


#define KSUN_HEAL_GLOW_TIME 0.2


new num_sounds = 0


new ksun_ultimate_sounds[][]={

	"shmod/ksun/ultimate/cynthoni_-_ANNIHILATION.wav",
	"shmod/ksun/ultimate/cynthoni_-_lvstlove.wav",
	""

}

stock curr_ultimate_sound[SH_MAXSLOTS+1]

new pcvar_ksun_supply_capacity;
new pcvar_ksun_health_to_supply_ratio
new pcvar_ksun_dmg_absorption_index

new pcvar_ksun_ultimate_fire_rate_mult
new pcvar_ksun_ultimate_reload_rate_mult
new pcvar_ksun_dmg_mult_super_weapon


new g_played_sound_mask = 0
//sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)
//sh_assign_id_bit(id, SH_KSUN_IN_ULTIMATE, true)

new dmg_source_name_short_r5[SAFE_BUFFER_SIZE+1]="r5_rifle"
new dmg_source_name_log_r5[SAFE_BUFFER_SIZE+1]="r5_rifle"
new custom_dmg_id_r5


new g_player_supply_amount[SH_MAXSLOTS+1]


stock KSUN_ULTIMATE_TASKID

new const DEBUG = 0


#include "ksun_spore_launcher.inl"
#include "ksun_scanner.inl"
#include "ksun_particle.inl"
#include "ksun_ultimate_module.inl"
//----------------------------------------------------------------------------------------------
public plugin_init()
{
	// Plugin Info
	register_plugin("SUPERHERO ksun","1.1",AUTHOR)
	
	create_cvar("ksun_level", "12" )
	pcvar_cooldown = create_cvar("ksun_cooldown", "10.0" )
	pcvar_ksun_dmg_paycut = create_cvar("ksun_dmg_paycut", "0.05" )
	set_pcvar_bounds(pcvar_ksun_dmg_paycut,CvarBound_Lower,true,MIN_KSUN_PAYCUT)
	set_pcvar_bounds(pcvar_ksun_dmg_paycut,CvarBound_Upper,true,MAX_KSUN_PAYCUT)
	pcvar_num_sleep_nades = create_cvar("ksun_num_of_sleep_nades","6")
	pcvar_ksun_kill_type_broadness_level = create_cvar("ksun_kill_type_broadness_level","0")
	pcvar_ksun_spores_per_kill = create_cvar("ksun_spores_per_kill","0")
	pcvar_ksun_spore_m4_mult = create_cvar("ksun_spore_m4_mult","0")
	pcvar_ksun_when_reset_spores = create_cvar("ksun_when_reset_spores","0")
	pcvar_ksun_max_victims = create_cvar("ksun_max_victims", "4" )
 
	
	
	// FIRE THE EVENT TO CREATE THIS SUPERHERO!
	gHeroID=shCreateHero(gHeroName, "Spore Launcher", "Launch spores that follow enemies!", true, "ksun_level")
	sh_register_superheromod_model(gHeroID,
								KSUN_PLAYER_MODEL,
								KSUN_PLAYER_MODEL,
								"ksun",
								"ksun: '...'",
								"ksun: '...'")
	
	sh_register_hero_healthcap(gHeroID, 210.0)


	sh_register_superheromod_weapon_model(gHeroID,KSUN_WEAPON_ID,KSUN_WPN_MODEL_V,KSUN_WPN_MODEL_P)



	sh_assign_hero_bit(gHeroID, SH_DREAM_EATER_HERO, true)
	
	
	sh_assign_hero_bit(gHeroID, SH_SMALL_HERO,true);


	sh_assign_hero_bit(gHeroID, SH_HITBOX_MANIP_HERO, true)

	sh_assign_hero_bit(gHeroID, SH_PARASITE_HERO_I_HATE_THEM, true)
	

	sh_assign_hero_damage_bit(gHeroID,SH_NEW_DMG_DRAIN,true)
	sh_assign_hero_damage_heal_mult(gHeroID,SH_NEW_DMG_DRAIN,0.4)

	superheromod_help_link_hero(gHeroID, 3)
	
	custom_dmg_id_ksun_debt=
		sh_log_custom_damage_source(gHeroID,dmg_source_name_short_ksun_debt,
								dmg_source_name_log_ksun_debt,0)

	RegisterHam(Ham_TakeDamage, "player", "ksun_damage_debt",1,true)
	RegisterHam(Ham_TraceAttack,"player","ksun_physical_body",_,true)

	particle_init()
	scanner_init()
	launcher_init()
	ultimate_init()

	set_task(1.0,"ksun_step_silent",_,_,_,"b")
}
public plugin_natives(){
	
	
	
	register_native("spores_ksun_hero_id","_spores_ksun_hero_id")
	
	
	
}
public plugin_cfg(){

	gHeroID_chikoi = chikoi_get_hero_id()

	particle_cfg()
	ultimate_cfg()
}
stock covert_spike_damage(id, &bool:spored_someone = false){
	static the_players[SH_MAXSLOTS], pnum, payer	
	get_players(the_players, pnum, "ah")
	for (new k = 0; k < pnum; k++) {
		
		payer = the_players[k]
		
		if(sh_clients_are_same_team(payer,id) || (payer==id)) continue
		
		static Float:ksun_health
		
		ksun_health = entity_get_float(id,EV_FL_health)
		new max_hp_to_check = sh_get_max_hp(id)

		if(sh_get_player_has_hero_prop(id,SH_HEALTH_CAP_HERO)&&
						floatround(ksun_health)>=(max_hp_to_check)){
				
				continue
		
		}
			
		new Float:times_spiked_by_me=float(g_times_player_spiked_by_player[payer][id])
		if((times_spiked_by_me>0.0)){
			spored_someone= true
			static Float:dmg_to_drain,
					Float:tmp_it_pct,
					Float:remaining,
					Float:tg_health

			tmp_it_pct=cvar_val(float,pcvar_ksun_dmg_paycut)
			tg_health=entity_get_float(payer,EV_FL_health)
			remaining = floatmul(tg_health, floatpower(1.0 - tmp_it_pct, times_spiked_by_me))
			dmg_to_drain = tg_health - remaining
			new actual_dmg_done = 0
			spored_someone = ksun_heal(id,dmg_to_drain, actual_dmg_done)

			if(spored_someone){
				sh_extra_damage(payer,id,actual_dmg_done,
						_,_,_,_,_,_,
						SH_NEW_DMG_DRAIN,
						custom_dmg_id_ksun_debt)
			}
		}
	}
}

stock overt_spike_damage(attacker,&Float:damage,is_in_ham_hook=1, &bool:spored_someone = false){
	
	new CsTeams:att_team=cs_get_user_team(attacker)
	
	static the_players[SH_MAXSLOTS], pnum, collector		
	get_players(the_players, pnum, "ah")
	for (new k = 0; k < pnum; k++) {
		
		collector = the_players[k]
		
		if(!sh_get_user_has_hero(collector,gHeroID)){

			continue
		}

		if(sh_get_id_bit(collector, SH_KSUN_IN_ULTIMATE)){
			continue
		}
		
		new CsTeams:collector_team=cs_get_user_team(collector)
		if(att_team==collector_team){
			
			continue
		}
		new times_spiked_by_them=g_times_player_spiked_player[collector][attacker]
		if((times_spiked_by_them>0)){
			new Float: pctDmgLost=cvar_val(float,pcvar_ksun_dmg_paycut)*float(times_spiked_by_them)
			new Float: dmgSnatched=1.0+(damage*pctDmgLost)
			new actual_dmg_done = 0
			spored_someone = ksun_heal(collector,dmgSnatched, actual_dmg_done)
			new Float:newDamage=damage- actual_dmg_done
			if(is_in_ham_hook){
				SetHamParamFloat(4, newDamage);
			}
			else{
				damage=newDamage
			}
		}


	}

}
public ksun_damage_debt(id, idinflictor, attacker, Float:damage, damagebits)
{
	if ( !sh_is_active() || !is_user_alive(id) || !is_user_alive(attacker)) return HAM_IGNORED
	

	if((damage<1.0)){
		
		return HAM_IGNORED

	}

	new bool:spored_someone_covert = false,
		bool:spored_someone_overt = false,
		bool:vic_has_hero = sh_get_user_has_hero(id,gHeroID),
		bool:att_has_hero = sh_get_user_has_hero(attacker,gHeroID),
		bool:vic_is_in_ultimate = sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE),
		bool:att_is_in_ultimate = sh_get_id_bit(attacker, SH_KSUN_IN_ULTIMATE)

	new weapon=get_user_weapon(attacker)
	
	if (idinflictor != attacker)
	{
		gWeaponPlayerKilledPlayerWith[attacker][id] = CSW_HEGRENADE;
	}
	else
	{
		gWeaponPlayerKilledPlayerWith[attacker][id] = weapon;
	}
	if(vic_has_hero &&COVERT_ABUSE_ENABLED && !vic_is_in_ultimate ){

		covert_spike_damage(id, spored_someone_covert)

	}

	if((attacker!=id)&&OVERT_ABUSE_ENABLED){
		overt_spike_damage(attacker,damage,1, spored_someone_overt)
	}
	if(spored_someone_overt||spored_someone_covert){

		emit_sound(id, CHAN_STATIC, SPORE_HEAL_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
	if(att_has_hero){
		if(weapon==KSUN_WEAPON_ID){
			if(sh_get_id_bit(id, SH_IS_SLEEPING) && !att_is_in_ultimate){
			
				ksun_heal(attacker,damage)
				new CsTeams:payer_team=cs_get_user_team(id)
				new CsTeams:att_team=cs_get_user_team(attacker)
				if(att_team!=payer_team){

					ksun_inc_player_supply_points(attacker,floatround(damage*0.5))
					if(vic_has_hero && (g_player_supply_amount[id]>0)){
						ksun_dec_player_supply_points(id,floatround(damage*0.5))
					}
				}
			}
		}
	
	}
	return HAM_IGNORED
}

public ksun_physical_body(id, attacker, Float:damage, Float:direction[3], tracehandle, damagebits){
	
	if(damage<=0.0){
		return HAM_IGNORED
	}

	if(!sh_is_active()) return HAM_IGNORED
	
	if(!is_user_alive(id)){

		return HAM_IGNORED;

	}
	if(!sh_get_user_has_hero(id,gHeroID) ){

		return HAM_IGNORED;

	}
	if(sh_get_user_has_hero(id,gHeroID_chikoi)){

		return HAM_IGNORED;

	}
	if(sh_clients_are_same_team(id,attacker)){

		return HAM_IGNORED
	}
	new hitgroup=get_tr2(tracehandle,TR_iHitgroup);
	switch(hitgroup){
		case HIT_CHEST:{
			set_tr2(tracehandle,TR_iHitgroup,HIT_HEAD);
			return HAM_HANDLED
		}
		case HIT_HEAD:{
			return HAM_SUPERCEDE
		}
	}
	return HAM_IGNORED;
}
public client_disconnected(id){
	
	spores_reset_user_primitive(id)
	ksun_unultimate_user(id,_,1)
	gMaxSporesUsable[id] = 0
	
	
}

public sh_round_end(){
	
	if(!sh_is_active()) return PLUGIN_CONTINUE
	for(new i=1;i< sh_maxplayers()+1;i++){
		if(!is_user_connected(i)){

			continue
		}
		if(!sh_get_user_has_hero(i,gHeroID) ){

			continue
		}
		arrayset(gWeaponPlayerKilledPlayerWith[i],0,SH_MAXSLOTS+1)
		
		ksun_unultimate_user(i,0,0)
	
	}
	
	if(any:cvar_val(num, pcvar_ksun_when_reset_spores)&reset_on_new_round){
		arrayset(gMaxSporesUsable,0,SH_MAXSLOTS+1)
	}
	return PLUGIN_CONTINUE
}

ksun_multi_inc_num_available_spores_primitive(id,value){

	gMaxSporesUsable[id]=((gMaxSporesUsable[id]+value)>=
							cvar_val(num, pcvar_ksun_max_victims))? 
								cvar_val(num, pcvar_ksun_max_victims):gMaxSporesUsable[id]+value

}

public _spores_ksun_hero_id(iPlugins, iParms){

	return gHeroID
}
ksun_weapons(id)
{

if ( sh_is_active() && is_user_alive(id) && sh_get_user_has_hero(id,gHeroID) ) {
	give_custom_grenades(id,GREN_SLEEP,cvar_val(num, pcvar_num_sleep_nades))
	sh_give_weapon(id, KSUN_WEAPON_ID)
}
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}
	spores_reset_user_primitive(id)
	if ( sh_get_user_has_hero(id,gHeroID) ) {
		ksun_weapons(id)
		sh_end_cooldown(id+SH_COOLDOWN_TASKID)
	}
	return
}
//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return

	if(sh_get_user_has_hero(id, gHeroID)){

		ksun_weapons(id)
		
	
	}
	else{
		sh_drop_weapon(id, KSUN_WEAPON_ID, true)
	}
	ksun_unultimate_user(id,_,1)
	spores_reset_user_primitive(id)
	gMaxSporesUsable[id] = 0
	clean_ksun_spores_from_players(1,0,id);
}

//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID) ) return

switch(key)
{
	case SH_KEYDOWN: {
		ksun_kd(id)
	}
}
}
//----------------------------------------------------------------------------------------------
public ksun_kd(id)
{
	
	if ( !is_user_alive(id) ) return PLUGIN_HANDLED
	
	if(!sh_get_user_has_hero(id,gHeroID) ) return PLUGIN_HANDLED
	
	if(sh_is_freezetime() ) return PLUGIN_HANDLED

	// Let them know they already used their ultimate if they have
	if ( sh_get_cooldown_flag(id)) {
		if(!is_user_bot(id)){
			sh_sound_deny(id)
		}
		return PLUGIN_HANDLED
	}
	else if((g_player_num_victims[id]>0)||sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)){
		
		if(!is_user_bot(id)){
			sh_sound_deny(id)
			if(!sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)){
				sh_chat_message(id,gHeroID,"Some launched spores still busy!");
			}
			else if((g_player_num_victims[id]<=0)){
				
				
				sh_chat_message(id,gHeroID,"Already in ultimate! Ignoring!");
					
				
			}
		}
		return PLUGIN_HANDLED
		
		
	}
	
	if(g_player_supply_amount[id]<cvar_val(num, pcvar_ksun_supply_capacity)){
		if(!gMaxSporesUsable[id]){
		
			
			if(!is_user_bot(id)){
				client_print(id,print_center,"%s",
					(cvar_val(num, pcvar_ksun_kill_type_broadness_level)<=1)?"[SH] ksun:^nKill someone with your M4A1 first":"[SH] ksun:^nKill someone first");
				sh_sound_deny(id)
			}
			return PLUGIN_HANDLED
		
		}
	
		if(!is_user_bot(id)){
			client_print(id,print_center,"%s",SEARCH_MSG)
		}
		spores_launch(id)
	}
	else{
		if(!is_user_bot(id)){
			static owner_name[128]
			get_user_name(id,owner_name,127)
			client_print(0,print_chat,"[SH](ksun): %s is glistening",owner_name)
		}
		spores_reset_user_primitive(id)
		ksun_player_engage_ultimate(id)
	}
	
	sh_set_cooldown(id, cvar_val(float, pcvar_cooldown))
	return PLUGIN_HANDLED
}



//----------------------------------------------------------------------------------------------
public ksun_step_silent(task_id)
{
	if (! sh_is_active()) return
	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new k = 0; k < pnum; k++) {
		
		id = the_players[k]
		if((entity_get_int(id,EV_INT_flags)& FL_ONGROUND)){
			if(sh_get_user_has_hero(id,gHeroID) ){
				new alive=0,dead=0
				sh_get_player_counts(id,1,alive,dead)
				if((alive<=0)) {
					entity_set_int(id, EV_INT_flTimeStepSound, 2000)
				}
			}
		}
	}
}
stock ksun_death_handler(id){
	if(!sh_is_active()) return
	
	if(is_user_connected(id)){
		if(sh_get_user_has_hero(id,gHeroID) ){
			ksun_unultimate_user(id,1,0)

			if(any:cvar_val(num, pcvar_ksun_when_reset_spores)&reset_on_death){
				
				gMaxSporesUsable[id] = 0

				spores_reset_user_primitive(id)
				
			}
			clean_ksun_spores_from_players(1,0,id);

		}
		
	}

}
public sh_client_death(id, killer){
	
	ksun_death_handler(id)
	if(is_user_alive(killer)&&is_user_connected(id)){
		if(sh_get_user_has_hero(killer,gHeroID) &&!sh_get_id_bit(killer, SH_KSUN_IN_ULTIMATE)){
			if(cvar_val(num, pcvar_ksun_kill_type_broadness_level)<=1){
				if(gWeaponPlayerKilledPlayerWith[killer][id]==KSUN_WEAPON_ID){

					ksun_multi_inc_num_available_spores_primitive(killer,cvar_val(num, pcvar_ksun_spores_per_kill))
				}
			}
			else if(gWeaponPlayerKilledPlayerWith[killer][id]==KSUN_WEAPON_ID){
					

					ksun_multi_inc_num_available_spores_primitive(killer,
											cvar_val(num, pcvar_ksun_spores_per_kill)*
											cvar_val(num, pcvar_ksun_spore_m4_mult))

			}
			else{
				ksun_multi_inc_num_available_spores_primitive(killer,cvar_val(num, pcvar_ksun_spores_per_kill))
			}
		}
		gWeaponPlayerKilledPlayerWith[killer][id]=0;
	}
	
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
	
	
	if ( !sh_is_active() || !is_user_alive(victim) || !is_user_alive(attacker)|| (damage < 1)){
	
		return DMG_FWD_PASS
	}


	if(sh_get_user_has_hero(victim,gHeroID)&&sh_get_id_bit(victim, SH_KSUN_IN_ULTIMATE)&&CUSTOM_DMG_TYPE_IS_SPECIAL(new_dmg_type)){

		new dmgSnatched= floatround( float(damage)* cvar_val(float, pcvar_ksun_dmg_absorption_index))
		
		damage -= dmgSnatched
		
		values_should_change = true

	}
	

	new bool:spored_someone_covert= false,
		bool:spored_someone_overt= false
	new bool:victim_has_hero=sh_get_user_has_hero(victim,gHeroID)
		
	new dmg_fwd_ret_id:return_result = DMG_FWD_PASS
	if(victim_has_hero&&COVERT_ABUSE_ENABLED){

	
		covert_spike_damage(victim,spored_someone_covert)

	}

	if((victim!=attacker)&&OVERT_ABUSE_ENABLED){
		new Float:flDamage=float(damage)
		overt_spike_damage(attacker,flDamage,0,spored_someone_overt)
		damage=floatround(flDamage)
		values_should_change = true
	}
	

	if(spored_someone_overt||spored_someone_covert){

		emit_sound(victim, CHAN_STATIC, SPORE_HEAL_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
	
	return return_result
}
public plugin_precache(){

	engfunc(EngFunc_PrecacheSound, SPORE_HEAL_SFX)

	scanner_precache()
	particle_precache()
	ultimate_precache()
	launcher_precache()

}