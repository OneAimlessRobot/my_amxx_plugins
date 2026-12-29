#define I_WANT_CONSTANTS
#define I_WANT_BASIC_MACROS
#define I_WANT_MISC_FUNCS
#include "../my_include/superheromod.inc"
#include "../my_heroes/sh_aux_stuff/sh_aux_inc.inc"
#include "../my_include/my_author_header.inc"

// Slayer (GGXX) - founder of the Assassins guild, has an unblockable move :-"
/*
slayer_level 6     - level at which he's available
slayer_cooldown 40 - cooldown between god removals
slayer_chance 0.05 - chance of assassination
*/
#define gHeroName "Slayer"



new assassination_wpn_short_name[SAFE_BUFFER_SIZE+1]="assassination"
new assassination_wpn_log_name[SAFE_BUFFER_SIZE+1]="assassination"
new assassination_wpn_id = -1

new godmode_stripper_wpn_short_name[SAFE_BUFFER_SIZE+1]="godmode_stripper"
new godmode_stripper_wpn_log_name[SAFE_BUFFER_SIZE+1]="godmode_stripper"
new godmode_stripper_wpn_id = -1


public plugin_init()
{
	my_authored_register_func("SUPERHERO Slayer","1.0","Mydas",true,AUTHOR)
	create_cvar("slayer_level", "6" )
	gHeroID=shCreateHero(gHeroName, "God Removal/Assassinate", "Godmode removal; small chance of assassinating enemies with 1 bullet", false, "slayer_level" )


	assassination_wpn_id=sh_log_custom_damage_source(
						gHeroID,
						assassination_wpn_short_name,
						assassination_wpn_log_name,
						0)

	godmode_stripper_wpn_id=sh_log_custom_damage_source(
						gHeroID,
						godmode_stripper_wpn_short_name,
						godmode_stripper_wpn_log_name,
						0)

	set_task(0.1,"slayer_loop",_,_,_,"b")

	register_event("Damage", "slayer_damage", "b", "2!0")

	create_cvar("slayer_cooldown", "40.0" )
	create_cvar("slayer_chance", "0.05" )
}

//----------------------------------------------------------------------------------------------
public slayer_loop()
{


	if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){

		return

	}

	if(!sh_is_active()) return

	if(sh_is_freezetime()) return


	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {

		id = the_players[i]
		if (sh_get_user_has_hero(id,gHeroID)&&!sh_get_cooldown_flag(id))
		{
			static aid,abody
			get_user_aiming(id,aid,abody)
			if (aid && is_user_alive(aid) && my_get_user_godmode(aid)&&(get_user_team(id)!=get_user_team(aid))&&(aid != id) && !sh_get_id_bit(aid, SH_CONTROLLING_VEHICLE)) {
				my_set_user_godmode(aid,0)
				static name[128]
				static slayer_name[128]
				get_user_name(aid,name,127)
				get_user_name(id,slayer_name,127)
				sh_chat_message(id, gHeroID,"You removed %s's godmode!",name)
				sh_chat_message(aid, gHeroID,"%s removed your godmode!",slayer_name)
				sh_extra_damage(id, id, get_user_health(id)/2,_,_,_,_,_,_,SH_NEW_DMG_HEALTH_SET,godmode_stripper_wpn_id)
				sh_set_cooldown(id, get_cvar_float("slayer_cooldown"))
				sh_set_cooldown_flag(id)
			}
		}
	}
}
//---------------------------------------------------------------------------------------------- 
public slayer_damage(id)
{
    if (!sh_is_active() || !is_user_alive(id)) return PLUGIN_CONTINUE

    new weapon, bodypart, attacker = get_user_attacker(id, weapon, bodypart)

    if ( attacker <= 0 || attacker > SH_MAXSLOTS ||attacker == id ) return PLUGIN_CONTINUE

    if ( sh_get_user_has_hero(attacker,gHeroID)&& (weapon != CSW_HEGRENADE) && is_user_alive(attacker) && is_user_alive(id) && (id!=attacker) ) {
      new randNum = generate_int(0, 100)
      if (get_cvar_float("slayer_chance") * 100 >= randNum) {
		sh_extra_damage(attacker, attacker, get_user_health(attacker)/2,_,_,_,_,_,_,SH_NEW_DMG_HEALTH_SET,godmode_stripper_wpn_id)
		sh_extra_damage(id, attacker, get_user_health(id), my_hitpoint_enum:bodypart ,SH_DMG_KILL,_,_,_,_,SH_NEW_DMG_HEALTH_SET,assassination_wpn_id)		
      }
    }
    return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------