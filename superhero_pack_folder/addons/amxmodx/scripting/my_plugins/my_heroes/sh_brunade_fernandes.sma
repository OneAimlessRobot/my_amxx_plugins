#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_QUICK_CHECKS
#define I_WANT_PDATA_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_PRECACHE_UTILITIES
#include "../my_include/superheromod.inc"
#include "colt_inc/sh_ethereal.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "../my_include/my_author_header.inc"
#include "custom_grenades/custom_grenades.inc"

new pcvar_num_nades,
	pcvar_drain_absorb_index,
	pcvar_blunt_force_trauma_absorb_index

// GLOBAL VARIABLES

#define gHeroName "Brunade Fernandes"

//----------------------------------------------------------------------------------------------
public plugin_init()
{
	// Plugin Info
	register_plugin("SUPERHERO Brunande Fernandes!", "1.0", AUTHOR)
	


	create_cvar("brunade_level", "5")
	pcvar_num_nades = create_cvar("brunade_num_nades", "40",_,_,true,1.0,true,90.0)
	pcvar_drain_absorb_index = create_cvar("brunade_drain_absorb_index", "0.1",_,_,true,0.01,true,0.99)
	pcvar_blunt_force_trauma_absorb_index = create_cvar("brunade_blunt_force_trauma_absorb_index", "0.3",_,_,true,0.01,true,0.99)


	gHeroID=shCreateHero(gHeroName, "The midfielder that could", "Well, you know what to do", false, "brunade_level")
	
	

	sh_assign_hero_bit(gHeroID,SH_ANNOYING_HERO, true)

	sh_assign_hero_bit(gHeroID,SH_DWEEB,true)

	

}
//----------------------------------------------------------------------------------------------
brunade_weapons(id)
{
	if ( sh_is_active() && is_user_alive(id)&& sh_get_user_has_hero(id,gHeroID) ) {
		give_custom_grenades(id,GREN_CONC,cvar_val(num, pcvar_num_nades))
		give_player_a_lancirano(id, GREN_CONC, -1,false)
	}
}
//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return

	if(sh_get_user_has_hero(id, gHeroID)){
		
		brunade_weapons(id)
	}
	
	
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{	
	if(is_user_alive(id) && sh_is_active()){
		if ( sh_get_user_has_hero(id,gHeroID) ) {
			
			brunade_weapons(id)
		}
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
	
	if ( !sh_is_active() || !is_user_alive(victim)){
	
		return DMG_FWD_PASS
	}

	if(sh_get_user_has_hero(victim,gHeroID) ){
		switch(new_dmg_type){
			
			case SH_NEW_DMG_DRAIN,SH_NEW_DMG_BLUNT_FORCE_TRAUMA:{
				
				damage = floatround(float(damage)*(1.0-
							((new_dmg_type==SH_NEW_DMG_DRAIN)
							
										?
										
							cvar_val(float,pcvar_drain_absorb_index)
							
										:

							cvar_val(float,pcvar_blunt_force_trauma_absorb_index))))

				values_should_change = true

				return DMG_FWD_PASS

			}
		}
	}
	return DMG_FWD_PASS
}
