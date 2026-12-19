#include "flora_preprocessor.inl"
#include "flora_global.inl"
#include "flora_natives.inl"
#include "flora_timers.inl"
#include "flora_think_and_touch.inl"
#include "flora_spawning.inl"
#include "flora_sh_forwards.inl"
#include "flora_checks.inl"
#include "flora_cleanup.inl"
#include "flora_control.inl"
#include "flora_ham.inl"




// GLOBAL VARIABLES
#define gHeroName "Flora"

//----------------------------------------------------------------------------------------------
public plugin_init()
{
	// Plugin Info
	register_plugin("SUPERHERO flora","1.1",AUTHOR)
	
	pcvar_gFloraHeroLvl = create_cvar("flora_level", "39" )
	pcvar_flora_field_max_active_ammount = create_cvar("flora_field_max_active_ammount", "10" )
	pcvar_fire_dmg_vuln = create_cvar("flora_fire_dmg_vuln", "3.0",_,_,true,1.2,true,5.0 )


	// FIRE THE EVENT TO CREATE THIS SUPERHERO!
	gHeroID=shCreateHero(gHeroName, "Sprawling Garden", "Create biohazard fields which weaken enemies!", true, "flora_level")
	
	
	
	sh_register_superheromod_model(gHeroID,
							FLORA_PLAYER_MODEL,
							FLORA_PLAYER_MODEL_T,
							"Flora",
							"",
							"")
							
	superheromod_help_link_hero(gHeroID, 2)

	sh_assign_hero_bit(gHeroID,SH_NEURODIVERGENT_HERO,true)

	sh_assign_hero_bit(gHeroID,SH_PLANT_HERO,true)
	
	pcvar_field_cooldown = create_cvar("flora_field_cooldown" ,"9.0" )
	pcvar_field_radius = create_cvar("flora_field_radius" ,"1000.0")
	pcvar_field_core_radius = create_cvar("flora_field_core_radius" ,"1000.0")
	
	pcvar_bad_resurface_dmg_penalty_max_hp_ratio =
					create_cvar("flora_bad_resurface_max_hp_penalty_ratio" ,"0.75")

	pcvar_flora_field_start_ammount = create_cvar("flora_field_start_ammount", "10" )
	pcvar_flora_field_time = create_cvar("flora_field_time" ,"30.0" )
	pcvar_flora_dmg_coeff = create_cvar("flora_dmg_coeff" ,"0.5" )
	pcvar_flora_field_heal_mult = create_cvar("flora_field_heal_mult" ,"0.5" )
	pcvar_flora_charge_time = create_cvar("flora_charge_time" ,"30.0" )
	pcvar_flora_stun_time = create_cvar("flora_stun_time" ,"30.0" )
	pcvar_flora_teleport_reach_max_distance = create_cvar("flora_teleport_reach_max_distance" ,"1000.0" )
	pcvar_flora_invis_alpha_max = create_cvar("flora_invis_alpha_max" ,"0.5" )
	pcvar_flora_invis_alpha_min = create_cvar("flora_invis_alpha_min" ,"0.1" )
	pcvar_flora_invis_alpha_dec_per_lvl = create_cvar("flora_invis_alpha_dec_per_lvl" ,"0.05" )
	pcvar_flora_base_stun_speed = create_cvar("flora_base_stun_speed","210.0")

	register_forward(FM_CmdStart, "flora_noclip_control")


	register_think(FLORA_FIELD_CLASSNAME, "field_think")
	
	init_monitor_entity_based_global(FLORA_MONITOR_THINKER_ENTITY_CLASSNAME, "flora_checks", FLORA_MONITOR_THINK_PERIOD,
											flora_monitor_proximity_thinker_entity,
											thinker_forward_id)


	init_progress_bar_msg_var()

}

public plugin_cfg(){

	gHeroLevel = cvar_val(num, pcvar_gFloraHeroLvl)
	field_drain_wpn_id=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_field_drain,
								dmg_source_name_log_field_drain,
								0)
	generic_suffocation_wpn_id = get_weapon_id_for_generic_dmg_source(SH_NEW_DMG_SUFFOCATION)
}



public plugin_precache(){



	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_T)
	
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGE)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGE_T)
	
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGER)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGER_T)
	
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGEST)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGEST_T)


	engfunc(EngFunc_PrecacheSound,GENERIC_PAIN_SOUND)



	engfunc(EngFunc_PrecacheSound,FIELD_JOIN_SFX)
	engfunc(EngFunc_PrecacheSound,FIELD_DEPLOYED)
	engfunc(EngFunc_PrecacheSound,FIELD_DESTROYED)
	engfunc(EngFunc_PrecacheSound,FIELD_HUM)
	engfunc(EngFunc_PrecacheSound,FIELD_TELEPORT)
	engfunc(EngFunc_PrecacheSound,FIELD_HEAL)
	engfunc(EngFunc_PrecacheSound,FIELD_CHARGING)
	engfunc(EngFunc_PrecacheSound,FIELD_DIG_SOUND)
	
	
}


































