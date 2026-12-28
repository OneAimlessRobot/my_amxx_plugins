// XP Saving Method
// **Make sure only ONE is uncommented**
//#define SAVE_METHOD 1		//Saves XP to vault.ini (Note: Use also for non-save xp to avoid loading extra modules)
//#define SAVE_METHOD 2		//Saves XP to superhero nVault (default)
//#define SAVE_METHOD 3		//Saves XP to a MySQL database
#define SAVE_METHOD 3

//By default, plugins have 4KB of stack space.
//This gives the plugin a little more memory to work with (6144 or 24KB is sh default)
#pragma dynamic (6144)

//Sets the size of the memory table to hold data until the next save
#define gMemoryTableSize 64

//Amount of heroes at a time to display in the amx_help style console listing
#define HEROAMOUNT 40

//Lets includes detect if the core is loading them or a hero
#define SHCORE

#include "my_include/superheromod.inc"
#define I_WANT_CUSTOM_COLORS
#define I_WANT_BASIC_MACROS
#define I_WANT_PDATA_ALIASES
#include "my_heroes/sh_aux_stuff/sh_aux_consts.inc" 
#include "my_heroes/sh_aux_stuff/sh_aux_math_funcs_pt1.inc"
#include "my_include/auxiliar_stuff_weapons.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "my_include/my_author_header.inc"

new const SH_CORE_STR[] =  "SuperHero Core"

#define SH_DETAILED_DESCRIPTION_SIZE 128
#define SH_SHORT_DESCRIPTION_SIZE 50
#define SH_HERO_NAME_SIZE 25
// Parms Are: Hero, Power Description, Help Info, Needs A Bind?, Level Available At
enum enumHeros {
	
	hero[SH_HERO_NAME_SIZE],

	superpower[SH_SHORT_DESCRIPTION_SIZE],
	
	help[SH_DETAILED_DESCRIPTION_SIZE],
	
	requiresKeys,
	
	availableLevel
}

// The Big Array that holds all of the heroes, superpowers, help, and other important info
new gSuperHeros[SH_MAXHEROS][enumHeros]
new gSuperHeroCount = 0

new generic_weapon_id = -1
new generic_dmg_source_name[SAFE_BUFFER_SIZE+1]
new generic_dmg_source_log_name[SAFE_BUFFER_SIZE+1]


// Changed these from CVARS to straight numbers...
new gHeroMaxSpeed[SH_MAXHEROS]
new gHeroSpeedWeapons[SH_MAXHEROS][31] // array weapons of weapon's i.e. {4,30} Note:{0}=all
new gHeroMaxHealth[SH_MAXHEROS]
new gHeroMinGravity[SH_MAXHEROS]
new gHeroMaxArmor[SH_MAXHEROS]
new gHeroLevelCVAR[SH_MAXHEROS]
new gHeroMaxDamageMult[SH_MAXHEROS][31]

//CVARS to be loaded into variables
new bool:gAutoBalance
new bool:gLongTermXP = true
new bool:gObjectiveXP = true
new gCMDProj = 0

new gBotsEarnXP,gBotsMinLevel,gBotsMaxLevel
// Player Variables Used by Various Functions
// Player IDS are base 1 (i.e. 1-32 so we have to diminsion for 33)
new gPlayerPowers[SH_MAXSLOTS+1][SH_MAXLEVELS+1]      // List of all Powers - Slot 0 is the superpower count
new gPlayerBinds[SH_MAXSLOTS+1][SH_MAXBINDPOWERS+1]   // What superpowers are the bind keys bound
new gPlayerFlags[SH_MAXSLOTS+1]
new gPlayerMenuOffset[SH_MAXSLOTS+1]
new gPlayerMenuChoices[SH_MAXSLOTS+1][SH_MAXHEROS+1]  // This will be filled in with # of heroes available
new gMaxPowersLeft[SH_MAXSLOTS+1][SH_MAXLEVELS+1]
new gCurrentWeapon[SH_MAXSLOTS+1]
new gCurrentFOV[SH_MAXSLOTS+1]
new gPlayerStunTimer[SH_MAXSLOTS+1]
new Float:gPlayerStunSpeed[SH_MAXSLOTS+1]
new gPlayerGodTimer[SH_MAXSLOTS+1]
new gPlayerStartXP[SH_MAXSLOTS+1]
new gPlayerLevel[SH_MAXSLOTS+1]
new gPlayerXP[SH_MAXSLOTS+1]
new gXPLevel[SH_MAXLEVELS+1]
new gXPGiven[SH_MAXLEVELS+1]
new Float:gReloadTime[SH_MAXSLOTS+1]
new gInPowerDown[SH_MAXSLOTS+1][SH_MAXBINDPOWERS+1]
new gMaxHealth[SH_MAXSLOTS+1]
new gMaxArmor[SH_MAXSLOTS+1]
new gPlayerPutInServerMask = 0
new gNewRoundSpawnMask = 0
new gIsPowerBannedMask = 0
new gInMenuMask = 0
new gReadXPNextRoundMask = 0
new gFirstRoundMask = 0
new gShieldRestrictMask = 0
new gBlockMercyXpMask = 0
new gChangedHeroesMask = 0
new gHasAnubisMask = 0

new gXpBounsVIP

#define SH_MENU_SCROLL_SIZE 7
// Other miscellaneous global variables
new gHelpHudMsg[340]
new gmsgStatusText, gmsgScoreInfo, gmsgDeathMsg, gmsgDamage
new gmsgSayText, gmsgTeamInfo
new bool:gRoundFreeze
new bool:gRoundStarted
new bool:gBetweenRounds
new bool:gGiveMercyXP = true
new gNumLevels = 0
new gMaxPowers = 0
new gMenuID = 0
new gNumHostages = 0
new gXpBounsC4ID = -1

new gHelpHudSync, gHeroHudSync, gMsgSync1, gMsgSync2, gStatusMessageHudSyncMsg

new bool:gMapBlockWeapons[31]	//1-30 CSW_ constants
new bool:gXrtaDmgClientKill
new gServersMaxPlayers
new gXrtaDmgAttacker
new gXtraDmgCustomWpnID
new gXrtaDmgBodypart
//new bool:gIsCzero
new bool:gCZBotRegisterHam
new bool:gMonsterModRunning

//Memory Table Variables
new gMemoryTableCount = SH_MAXSLOTS
new gMemoryTableKeys[gMemoryTableSize][MAX_PLAYER_SAVE_KEY_LENGTH]				// Table for storing xp lines that need to be flushed to file...
new gMemoryTableNames[gMemoryTableSize][MAX_PLAYER_SAVE_KEY_LENGTH]				// Stores players name for a key
new gMemoryTableXP[gMemoryTableSize]					// How much XP does a player have?
new gMemoryTableFlags[gMemoryTableSize]					// User flags for other settings (see below)
new gMemoryTablePowers[gMemoryTableSize][SH_MAXLEVELS+1]		// 0=# of powers, 1=hero index, etc...

//Config Files
new gSHConfigDir[128], gBanFile[128], gSHConfig[128], gHelpMotd[1024]

//PCVARs
new sv_superheros, sh_adminaccess, sh_alivedrop, sh_autobalance, sh_objectivexp, sh_gore_enabled, sh_damage_minimum_gore_threshold

new sv_superhero_xp_ini_file_name

new sh_cmdprojector, sh_debug_messages, sh_endroundsave, sh_hsmult, sh_loadimmediate, sh_lvllimit
new sh_botsearnxp, sh_botsminlevel,sh_botsmaxlevel
new sh_maxbinds, sh_maxpowers, sh_menumode, sh_mercyxp, sh_mercyxpmode, sh_minlevel
new sh_savexp, sh_saveby, sh_xpsavedays, sh_minplrsbhxp, sh_reloadmode, sh_blockvip, sh_ffa
new mp_friendlyfire, sv_maxspeed, sv_lan, bot_quota
new sh_enable_custom_weapon_logging, sh_custom_weapon_log_dmg_threashold,sh_default_stun_speed_pcvar
new sh_anubisdmg_check, gAnubisHero[25]

//Forwards
new fwdReturn
new fwd_HeroInit, fwd_HeroInit_Pre, fwd_HeroKey, fwd_Spawn, fwd_Death, fwd_CreatedHeroPost

new fwd_RoundStart, fwd_RoundEnd, fwd_NewRound
new fwd_ShDamagePre
new fwd_ShDamagePost
new fwd_ShXpPost


/*

	to disable set it to zero or lower

*/
new const HUDSYNC_MODE = 1

new const DEBUG = 0


stock const HERO_PICK_DEBUG = 0

new const PT2_DEBUG = 0

/*

	Used only if in HUDSYNC_MODE!


*/

static const sh_custom_color:the_color_const_to_use_main = GREEN,
		sh_custom_color:the_color_const_to_use_fx = FX_NONE,
		Float:the_hud_sync_mode_fx_time = 0.0,
		Float:the_hud_sync_mode_xpos = 0.0125,
		Float:the_hud_sync_mode_ypos = 0.925,
		the_hud_sync_mode_fx_type = 0,
		the_hud_sync_mode_alpha = 255


static const Float:min_punch_angle = 7.5,
			Float:max_punch_angle = 70.0,
			Float:min_damage_for_punch_angle = 30.0,
			Float:max_damage_for_punch_angle = 700.0



//Level up sound
new const gSoundLevel[] = "plats/elevbell1.wav"

//Used to reset players team for colored text
new const gTeamName[4][] =  {
	"",
	"TERRORIST",
	"CT",
	"SPECTATOR"
}
#define MAIN_TIMER_PERIOD 2.0
//==============================================================================================
// XP Saving Method, do not modify this here, please see the top of the file.
#if SAVE_METHOD == 1
	#include "my_include/superherovault.inc"	//Saves XP to vault.ini
#endif

#if SAVE_METHOD == 2
	#include "my_include/superheronvault.inc"	//Saves XP to superhero nVault (default)
#endif

#if SAVE_METHOD == 3
	#include "my_include/superheromysql.inc"	//Saves XP to a MySQL database
#endif
//==============================================================================================
//----------------------------------------------------------------------------------------------
public plugin_init()
{	
	// Check to make sure this plugin isn't loaded already
	if ( is_plugin_loaded(SH_CORE_STR) > 0 ) {
		set_fail_state("You can only load the ^"SuperHero Core^" once, please check your plugins-shero.ini")
	}

	sh_init_hero_array_lib(SH_MAXHEROS)

	server_print("We currently support: %d client states in total!^n",sh_max_client_states())

	server_print("We currently support: %d hero properties in total!^n",sh_max_hero_props())

	// Plugin Info
	
	my_authored_register_func(SH_CORE_STR, SH_VERSION_STR,"JTP10181/{HOJ}Batman/vittu/AssKicR",true,AUTHOR)
	create_cvar("SuperHeroMod_Version", SH_VERSION_STR, FCVAR_SERVER|FCVAR_SPONLY)
	set_cvar_string("SuperHeroMod_Version", SH_VERSION_STR)	// Update incase new version loaded while still running

	debugMsg(0, 1, "plugin_init - Version: %s", SH_VERSION_STR)

	// Menus
	gMenuID = register_menuid("Select Super Power")
	new menukeys = MENU_KEY_1|MENU_KEY_2|MENU_KEY_3|MENU_KEY_4|MENU_KEY_5|MENU_KEY_6|MENU_KEY_7|MENU_KEY_8|MENU_KEY_9|MENU_KEY_0
	register_menucmd(gMenuID, menukeys, "selectedSuperPower")

	// CVARS
	// DO NOT EDIT THIS FILE TO CHANGE CVARS, USE THE SHCONFIG.CFG
	sv_superheros = create_cvar("sv_superheros", "1")
	sh_adminaccess = create_cvar("sh_adminaccess", "m")
	sh_alivedrop = create_cvar("sh_alivedrop", "0")
	sh_default_stun_speed_pcvar = create_cvar("sh_default_stun_speed","0.5")
	sh_autobalance = create_cvar("sh_autobalance", "0")
	sh_objectivexp = create_cvar("sh_objectivexp", "8")

	create_cvar("sh_allow_gross_blood_spurts","0")

	sv_superhero_xp_ini_file_name = create_cvar("sh_superhero_xp_ini_file_name", "superhero.ini")

	

	sh_cmdprojector = create_cvar("sh_cmdprojector", "1")
	sh_endroundsave = create_cvar("sh_endroundsave", "1")
	sh_hsmult = create_cvar("sh_hsmult", "1.0")
	sh_botsearnxp = create_cvar("sh_botsearnxp", "1")
	sh_gore_enabled = create_cvar("sh_damage_gore_enabled", "0")
	sh_damage_minimum_gore_threshold = create_cvar("sh_damage_minimum_gore_threshold", "1")
	
	sh_botsminlevel = create_cvar("sh_botsminlevel", "5")
	sh_botsmaxlevel = create_cvar("sh_botsmaxlevel", "10")
	sh_loadimmediate = create_cvar("sh_loadimmediate", "0")
	sh_lvllimit = create_cvar("sh_lvllimit", "1")
	sh_maxbinds = create_cvar("sh_maxbinds", "3")
	sh_enable_custom_weapon_logging = create_cvar("sh_enable_custom_weapon_logging", "0")
	sh_custom_weapon_log_dmg_threashold = create_cvar("sh_custom_weapon_log_dmg_threashold", "250.0")
	sh_maxpowers = create_cvar("sh_maxpowers", "20")
	sh_menumode = create_cvar("sh_menumode", "1")
	sh_mercyxp = create_cvar("sh_mercyxp", "0")
	sh_mercyxpmode = create_cvar("sh_mercyxpmode", "1")
	sh_minlevel = create_cvar("sh_minlevel", "0")
	sh_savexp = create_cvar("sh_savexp", "1")
	sh_saveby = create_cvar("sh_saveby", "1")
	sh_xpsavedays = create_cvar("sh_xpsavedays", "14")
	sh_reloadmode = create_cvar("sh_reloadmode", "1")
	sh_minplrsbhxp = create_cvar("sh_minplayersxp", "2")
	sh_blockvip = create_cvar("sh_blockvip", "abcdef")
	sh_ffa = create_cvar("sh_ffa", "0")
	sh_anubisdmg_check = create_cvar("anubis_showdamage", "1")

	// Server cvars checked by core
	mp_friendlyfire = get_cvar_pointer("mp_friendlyfire")
	sv_maxspeed = get_cvar_pointer("sv_maxspeed")
	sv_lan = get_cvar_pointer("sv_lan")
	bot_quota = get_cvar_pointer("bot_quota")	// For cz bots to register spawn hook


	fwd_HeroInit_Pre = CreateMultiForward("sh_hero_init_pre", ET_STOP, FP_CELL, FP_CELL, FP_CELL)	// id, heroID, mode
	fwd_HeroInit = CreateMultiForward("sh_hero_init", ET_IGNORE, FP_CELL, FP_CELL, FP_CELL)	// id, heroID, mode
	fwd_HeroKey = CreateMultiForward("sh_hero_key", ET_IGNORE, FP_CELL, FP_CELL, FP_CELL)	// id, heroID, key
	fwd_Spawn = CreateMultiForward("sh_client_spawn", ET_IGNORE, FP_CELL, FP_CELL)		// id, newSpawn
	fwd_Death = CreateMultiForward("sh_client_death", ET_IGNORE, FP_CELL, FP_CELL, FP_CELL, FP_CELL)	//killer, victim, wpnindex, hitplace, TK
	fwd_NewRound = CreateMultiForward("sh_round_new", ET_IGNORE)
	fwd_RoundStart = CreateMultiForward("sh_round_start", ET_IGNORE)
	fwd_RoundEnd = CreateMultiForward("sh_round_end", ET_IGNORE)
	
	
	fwd_ShDamagePre = CreateMultiForward("sh_extra_damage_fwd_pre",ET_STOP,FP_VAL_BYREF,FP_VAL_BYREF,FP_VAL_BYREF,FP_VAL_BYREF,FP_VAL_BYREF,FP_VAL_BYREF,FP_ARRAY,FP_VAL_BYREF,FP_VAL_BYREF,FP_CELL,FP_CELL,FP_VAL_BYREF)
	fwd_ShDamagePost = CreateMultiForward("sh_extra_damage_fwd_post",ET_IGNORE ,FP_CELL,FP_CELL,FP_CELL,FP_CELL,FP_CELL,FP_CELL,FP_ARRAY,FP_CELL,FP_CELL,FP_CELL,FP_CELL)
	fwd_ShXpPost = CreateMultiForward("sh_set_user_xp_fwd_post",ET_IGNORE ,FP_CELL,FP_CELL,FP_CELL)
	fwd_CreatedHeroPost = CreateMultiForward("sh_on_create_hero_post",ET_IGNORE, FP_CELL, FP_ARRAY)


	// Init saving method commands/cvars/variables
	saving_init()

	// Setup config file paths
	setupConfig()

	// Events to Capture
	register_event("CurWeapon", "event_CurWeapon", "be", "1=1")
	register_event("SetFOV", "event_SetFOV", "be")
	register_event("DeathMsg", "event_DeathMsg", "a")
	register_event("HLTV", "event_HLTV", "a", "1=0", "2=0")	// New Round
	register_logevent("round_Start", 2, "1=Round_Start")
	register_logevent("round_End", 2, "1=Round_End")
	register_logevent("round_Restart", 2, "1&Restart_Round_")
	register_logevent("bomb_HolderSpawned", 3, "2=Spawned_With_The_Bomb")
	register_logevent("host_Killed", 3, "2=Killed_A_Hostage")
	register_logevent("host_Rescued", 3, "2=Rescued_A_Hostage")
	register_logevent("host_AllRescued", 6, "3=All_Hostages_Rescued")
	register_logevent("vip_UserSpawned", 3, "2=Became_VIP")
	register_logevent("vip_UserEscape", 3, "2=Escaped_As_VIP")
	register_logevent("vip_Assassinated", 3, "2=Assassinated_The_VIP")
	register_logevent("vip_Escaped", 6, "3=VIP_Escaped")

	// Must use post or else is_user_alive will return false when dead player respawns
	// cz bots won't hook here must RegisterHamFromEntity
	RegisterHam(Ham_Spawn, "player", "ham_PlayerSpawn_Post", 1, true)
	RegisterHam(Ham_TakeDamage, "player", "ham_TakeDamage_Pre",_, true)

	// Events to catch shield buying
	// Old Style Menus
	register_menucmd(register_menuid("BuyItem", 1), MENU_KEY_8, "shieldbuy")
	// VGUI Menus
	register_menucmd(-34, MENU_KEY_9, "shieldbuy")
	// Steam console QuickBuys
	register_clcmd("shield", "shieldqbuy")
	// Steam Autobuying
	register_clcmd("cl_setautobuy", "fn_autobuy")
	register_clcmd("cl_autobuy", "fn_autobuy")
	register_clcmd("cl_setrebuy", "fn_autobuy")
	register_clcmd("cl_rebuy", "fn_autobuy")
	// Touch Forward
	register_forward(FM_Touch, "fm_Touch")

	// Player choosing a team (t, ct, auto, spec)
	register_menucmd(register_menuid("IG_Team_Select", 1), 511, "team_chosen")
	register_menucmd(register_menuid("Team_Select", 1), 511, "team_chosen")
	register_menucmd(register_menuid("Team_Select_Spect", 1), 511, "team_chosen")
	register_clcmd("jointeam", "team_chosen")

	// Client Commands
	register_clcmd("superpowermenu", "cl_superpowermenu", ADMIN_ALL, "superpowermenu")
	register_clcmd("clearpowers", "cl_clearpowers", ADMIN_ALL, "clearpowers")
	register_clcmd("say", "cl_say")
	register_clcmd("fullupdate", "cl_fullupdate")

	// Power Commands, using a loop so it adjusts with SH_MAXBINDPOWERS
	for (new x = 1; x <= SH_MAXBINDPOWERS; x++) {
		new powerDown[10], powerUp[10]
		formatex(powerDown, charsmax(powerDown), "+power%d", x)
		formatex(powerUp, charsmax(powerUp), "-power%d", x)

		register_clcmd(powerDown, "powerKeyDown")
		register_clcmd(powerUp, "powerKeyUp")
	}

	// Console commands for client or from server console
	register_concmd("playerlevels", "showLevelsCon", ADMIN_ALL, "<nick | @team | @ALL | #userid>")
	register_concmd("playerskills", "showSkillsCon", ADMIN_ALL, "<nick | @team | @ALL | #userid>")
	register_concmd("herolist", "showHeroListCon", ADMIN_ALL, "[search] [start] - Lists/Searches available heroes in console")

	// Hud Syncs for help and hero info, need 2 since help can be on at same time
	//xp_and_powers_hud_channel = CreateHudSyncObj()
	gHelpHudSync = CreateHudSyncObj()
	gHeroHudSync = CreateHudSyncObj()
	gMsgSync1 = CreateHudSyncObj()
	gMsgSync2 = CreateHudSyncObj()

	if(HUDSYNC_MODE){
		gStatusMessageHudSyncMsg = CreateHudSyncObj()
	}
	// Count number of hostages for sh_objectivexp
	// This should have a better method of counting, maybe check when keyvalue is set
	new ent = -1
	while( (ent = engfunc(EngFunc_FindEntityByString, ent, "classname", "hostage_entity")) > 0 ) {
		gNumHostages++
	}

	// Global Variables...
	gmsgStatusText = get_user_msgid("StatusText")
	gmsgScoreInfo = get_user_msgid("ScoreInfo")
	gmsgDeathMsg = get_user_msgid("DeathMsg")
	gmsgDamage = get_user_msgid("Damage")
	gmsgSayText = get_user_msgid("SayText")
	gmsgTeamInfo = get_user_msgid("TeamInfo")
	gServersMaxPlayers = get_maxplayers()

	// Set the game description
	register_forward(FM_GetGameDescription, "fm_GetGameDesc")
	

	// Block committed suicide hl log messages caused by extradamage
	register_forward(FM_AlertMessage, "fm_AlertMessage")

	register_message(gmsgDeathMsg, "msg_DeathMsg")

	// Block player names from overwriting StatusText sent by core
	register_message(gmsgStatusText, "msg_StatusText")

	// Fixes bug with HUD showing 0 health and reversing keys
	register_message(get_user_msgid("Health"), "msg_Health")

	// Load the config file here and again later
	// Initial load for core configs
	loadConfig()
}
//----------------------------------------------------------------------------------------------
public plugin_precache()
{
	// Default Sounds
	engfunc(EngFunc_PrecacheSound,"common/wpn_denyselect.wav")
	engfunc(EngFunc_PrecacheSound,gSoundLevel)

	engfunc(EngFunc_PrecacheSound,"player/pl_pain2.wav")

	// Create this cvar in precache incase a hero wants to create a debug msg during precache
	sh_debug_messages = create_cvar("sh_debug_messages", "0")
}
//----------------------------------------------------------------------------------------------
public plugin_natives()
{
	register_library(SH_CORE_STR)

	register_native("sh_create_hero", "_sh_create_hero")
	register_native("sh_set_hero_info", "_sh_set_hero_info")
	register_native("sh_match_string_with_hero_name", "_sh_match_string_with_hero_name")
	register_native("sh_set_hero_bind", "_sh_set_hero_bind")
	register_native("sh_set_hero_shield", "_sh_set_hero_shield")
	register_native("sh_set_hero_hpap", "_sh_set_hero_hpap")
	register_native("sh_set_hero_speed", "_sh_set_hero_speed")
	register_native("sh_set_hero_grav", "_sh_set_hero_grav")
	register_native("sh_set_hero_dmgmult", "_sh_set_hero_dmgmult")
	register_native("sh_get_max_ap", "_sh_get_max_ap")
	register_native("sh_get_max_hp", "_sh_get_max_hp")
	register_native("sh_get_num_lvls", "_sh_get_num_lvls")
	register_native("sh_get_lvl_xp", "_sh_get_lvl_xp")
	register_native("sh_get_user_lvl", "_sh_get_user_lvl")
	register_native("sh_set_user_lvl", "_sh_set_user_lvl")
	register_native("sh_get_user_xp", "_sh_get_user_xp")
	register_native("sh_strip_user_hero", "_sh_strip_user_hero")
	register_native("sh_set_user_xp", "_sh_set_user_xp")
	register_native("sh_add_kill_xp", "_sh_add_kill_xp")
	register_native("sh_get_hero_id", "_sh_get_hero_id")
	register_native("sh_get_hero_name_from_id", "_sh_get_hero_name_from_id")
	register_native("sh_hero_id_is_valid", "_sh_hero_id_is_valid")
	register_native("sh_get_num_registered_heroes", "_sh_get_num_registered_heroes")
	register_native("sh_get_player_save_key_on_db","_sh_get_player_save_key_on_db")
	register_native("sh_chat_message", "_sh_chat_message")
	register_native("sh_debug_message", "_sh_debug_message")
	register_native("sh_get_user_sh_maxspeed", "_sh_get_user_sh_maxspeed")
	register_native("sh_extra_damage", "_sh_extra_damage")
	register_native("sh_set_stun", "_sh_set_stun")
	register_native("sh_get_stun", "_sh_get_stun")
	register_native("sh_refresh_max_hp", "_sh_refresh_max_hp")
	register_native("sh_set_godmode", "_sh_set_godmode")
	register_native("sh_is_freezetime", "_sh_is_freezetime")
	register_native("sh_is_inround", "_sh_is_inround")
	register_native("sh_reload_ammo", "_sh_reload_ammo")
	register_native("sh_drop_weapon", "_sh_drop_weapon")
	register_native("sh_give_weapon", "_sh_give_weapon")
	register_native("sh_give_item", "_sh_give_item")
	register_native("sh_reset_max_speed", "_sh_reset_max_speed")
	register_native("sh_reset_min_gravity", "_sh_reset_min_gravity")
	register_native("sh_remove_user_power_without_menu", "_sh_remove_user_power_without_menu")
	register_native("sh_pick_hero_without_menu", "_sh_pick_hero_without_menu")
}

//----------------------------------------------------------------------------------------------
public fm_GetGameDesc()
{
	if ( !get_pcvar_num(sv_superheros) ) return FMRES_IGNORED

	new mod_name[9]
	get_modname(mod_name, charsmax(mod_name))
	if ( equal(mod_name, "cstrike") ) {
		forward_return(FMV_STRING, "CS - SuperHero Mod Extd by ThrashBrat")
	}
	else {
		//gIsCzero = true
		forward_return(FMV_STRING, "CZ - SuperHero Mod Extd by ThrashBrat")
	}

	return FMRES_SUPERCEDE
}
//----------------------------------------------------------------------------------------------
public plugin_cfg()
{
	// GIVES TIME FOR SERVER.CFG AND LISTENSERVER.CFG TO LOAD UP THEIR VARIABLES
	// AMX COMMANDS AND CONSOLE COMMAND

	debugMsg(0, 1, "Starting plugin_cfg() function")

	// Load the Config file, secondary load for heroes
	loadConfig()

	// Setup the Admin Commands
	new accessLevel[10]
	get_pcvar_string(sh_adminaccess, accessLevel, charsmax(accessLevel))
	new aLevel = read_flags(accessLevel)

	//This can all be set with cmdaccess.ini now, do we really need a sh_adminaccess cvar?
	register_concmd("amx_shsetlevel", "adminSetLevel", aLevel, "<name|^"steamid^"|#userid|@TEAM|@ALL> <level> - Sets SuperHero level on Players")
	register_concmd("amx_shsetxp", "adminSetXP", aLevel, "<name|^"steamid^"|#userid|@TEAM|@ALL> <xp> - Sets Players XP")
	register_concmd("amx_shaddxp", "adminSetXP", aLevel, "<name|^"steamid^"|#userid|@TEAM|@ALL> <xp> - Adds XP to Players")
	register_concmd("amx_shban", "adminBanXP", aLevel, "<name|^"steamid^"|#userid> - Bans a player from using Powers")
	register_concmd("amx_shunban", "adminUnbanXP", aLevel, "<name|^"steamid^"|#userid|^"ip^"> - Unbans a player from using Powers")
#if SAVE_METHOD != 2
	register_concmd("amx_shimmunexp", "adminImmuneXP", aLevel, "<name|^"steamid^"|#userid> <0=OFF|1=ON> - Sets/Unsets player immune from sh_savedays XP prune only")
#endif

	register_concmd("amx_shresetxp", "adminEraseXP", ADMIN_RCON, "- Erases ALL saved XP (may take some time with a large vault file)")

	// Check to see if we need to block weapon giving heroes
	giveWeaponConfig()

	// Setup XPGiven and XP
	readINI()

	// Check the CVARs
	cvarCheck()

	// Clean out old XP data
	cleanXP(false)

	// Setup the Help MOTD
	setupHelpMotd()

	// Init CMD_PROJECTOR
	buildHelpHud()

	// Tasks
	set_task(MAIN_TIMER_PERIOD, "loopMain", _, _, _, "b")
	set_task(3.0, "setHeroLevels")
	set_task(5.0, "setSvMaxspeed")
	set_task(5.0, "cvarCheck")

	if ( cvar_exists("monster_spawn") ) {
		gMonsterModRunning = true
	}
	generic_weapon_id = sh_get_generic_dmg_source_wpn_id()

	xmod_get_wpnname(generic_weapon_id,generic_dmg_source_name,SAFE_BUFFER_SIZE)
	xmod_get_wpnlogname(generic_weapon_id,generic_dmg_source_log_name,SAFE_BUFFER_SIZE)
}
//----------------------------------------------------------------------------------------------
setupConfig()
{
	// Set Up Config Files
	get_configsdir(gSHConfigDir, charsmax(gSHConfigDir))
	add(gSHConfigDir, charsmax(gSHConfigDir), "/shero", 6)

	// Attempt to create directory if it does not exist
	if ( !dir_exists(gSHConfigDir) ) {
		mkdir(gSHConfigDir)
	}

	formatex(gBanFile, charsmax(gBanFile), "%s/nopowers.cfg", gSHConfigDir)
	formatex(gSHConfig, charsmax(gSHConfig), "%s/shconfig.cfg", gSHConfigDir)
}
//----------------------------------------------------------------------------------------------
setupHelpMotd()
{
	formatex(gHelpMotd, charsmax(gHelpMotd), "%s/shmotd.txt", gSHConfigDir)

	if ( !file_exists(gHelpMotd) ) {
		//Create the file if it doesn't exist
		createHelpMotdFile(gHelpMotd)
	}
}
//----------------------------------------------------------------------------------------------
loadConfig()
{
	//Load SH Config File
	if ( file_exists(gSHConfig) ) {
		//Message Not run thru debug system since people are morons and think it's an error cause it says "DEBUG"
		static count
		++count
		log_amx("Exec: (%d) Loading shconfig.cfg (message should be seen twice)", count)

		server_cmd("exec %s", gSHConfig)

		//Force the server to flush the exec buffer
		server_exec()
	}
	else {
		debugMsg(0, 0, "**WARNING** SuperHero Config File not found, correct location: %s", gSHConfig)
	}
}
//----------------------------------------------------------------------------------------------
// This will set the sh_give_weapon blocks for the map
giveWeaponConfig()
{
	new wpnBlockFile[128]
	formatex(wpnBlockFile, charsmax(wpnBlockFile), "%s/shweapon.cfg", gSHConfigDir)

	if ( !file_exists(wpnBlockFile) ) {
		//Create the file if it doesn't exist
		createGiveWeaponConfig(wpnBlockFile)
		return
	}

	new blockWpnFile = fopen(wpnBlockFile, "rt")

	if ( !blockWpnFile ) {
		debugMsg(0, 0, "Failed to open shweapon.cfg, please verify file/folder permissions")
		return
	}

	new data[512], mapName[32], blockMapName[32]
	new blockWeapons[512], weapon[16], weaponName[32]
	new checkLength, x, weaponID

	get_mapname(mapName, charsmax(mapName))

	while(!feof(blockWpnFile)) {
		fgets(blockWpnFile, data, charsmax(data))
		trim(data)

		//Comments or blank skip it
		switch(data[0]) {
			case '^0', '^n', ';', '/', '\', '#': continue
		}

		argbreak(data, blockMapName, charsmax(blockMapName), blockWeapons, charsmax(blockWeapons))

		//all maps or check for something more specific?
		if ( blockMapName[0] != '*' ) {

			//How much of the map name do we check?
			checkLength = strlen(blockMapName)

			if ( blockMapName[checkLength-1] == '*' ) {
				--checkLength
			}
			else {
				//Largest length between the 2, do this because of above check
				checkLength = max(checkLength, strlen(mapName))
			}

			//Keep checking or did we find the map?
			if ( !equali(mapName, blockMapName, checkLength) )  continue
		}

		//If gotten this far a map has been found
		remove_quotes(blockWeapons)

		//Idiot check, make sure weapon names are lowercase before going further
		strtolower(blockWeapons)

		while ( blockWeapons[0] != '^0' ) {
			//trim any spaces left over especially from strtok
			trim(blockWeapons)
			strtok(blockWeapons, weapon, charsmax(weapon), blockWeapons, 415, ',', 1)

			if ( equal(weapon, "all") ) {
				//Set all 1-30 CSW_ constants
				for(x = 1; x < 31; x++) {
					gMapBlockWeapons[x] = gMapBlockWeapons[x] ? false : true
				}
			}
			else {
				//Set named weapon
				formatex(weaponName, charsmax(weaponName), "weapon_%s", weapon)
				weaponID = get_weaponid(weaponName)

				if ( !weaponID ) {
					debugMsg(0, 0, "Invalid block weapon name ^"%s^" for entry ^"%s^" check shweapon.cfg", weapon, blockMapName)
					continue
				}

				gMapBlockWeapons[weaponID] = gMapBlockWeapons[weaponID] ? false : true
			}
		}

		// Map found stop looking for more
		break;
	}
	fclose(blockWpnFile)
}
//----------------------------------------------------------------------------------------------
public cvarCheck()
{
	//Check variables for invalid settings
	new XPSaveDays = get_pcvar_num(sh_xpsavedays)
	if ( XPSaveDays > 365 ) set_pcvar_num(sh_xpsavedays, 365)
	else if ( XPSaveDays < 0 ) set_pcvar_num(sh_xpsavedays, 0)

	new minLevel = get_pcvar_num(sh_minlevel)
	if ( minLevel > gNumLevels ) set_pcvar_num(sh_minlevel, gNumLevels)
	else if ( minLevel < 0 ) set_pcvar_num(sh_minlevel, 0)

	if ( get_pcvar_num(sh_mercyxpmode) == 2 ) {
		new mercyXP = get_pcvar_num(sh_mercyxp)
		if ( mercyXP > gNumLevels ) set_pcvar_num(sh_mercyxp, gNumLevels)
		else if ( mercyXP < 0 ) set_pcvar_num(sh_mercyxp, 0)
	}

	//Load Global Variables from frequently used CVARS...
	gLongTermXP = get_pcvar_num(sh_savexp) ? true : false
	gMaxPowers = get_pcvar_num(sh_maxpowers)
	gObjectiveXP = (get_pcvar_num(sh_objectivexp) <= 0) ? false : true
	if ( !gLongTermXP ) gAutoBalance = get_pcvar_num(sh_autobalance) ? true : false
	gCMDProj = get_pcvar_num(sh_cmdprojector)
	gBotsEarnXP=get_pcvar_num(sh_botsearnxp)
	gBotsMinLevel=get_pcvar_num(sh_botsminlevel)
	gBotsMaxLevel=get_pcvar_num(sh_botsmaxlevel)
	gBotsMaxLevel=max(0,min(gBotsMaxLevel,gNumLevels))
	gBotsMinLevel=max(0,min(gBotsMinLevel,gNumLevels))
}
//----------------------------------------------------------------------------------------------
public loopMain()
{
	//Might be better to create an ent think loop
	if ( !get_pcvar_num(sv_superheros) ) return

	//Unstun Timer & GodMode Timer
	timerAll()

	//Show the CMD Projector
	showHelpHud()
}
//----------------------------------------------------------------------------------------------
public setHeroLevels()
{
	debugMsg(0, 1, "Reloading Levels for %d Heroes", gSuperHeroCount)

	for ( new x = 0; x < gSuperHeroCount && x <= SH_MAXHEROS; x++ ) {
		gSuperHeros[x][availableLevel] = get_pcvar_num(gHeroLevelCVAR[x])
	}
}
//----------------------------------------------------------------------------------------------
public setSvMaxspeed()
{
	new maxspeed = 320 // Server Default
	for ( new x = 0; x < gSuperHeroCount; x++ ) {
		if ( gHeroMaxSpeed[x] != 0 ) {
			maxspeed = max(maxspeed, get_pcvar_num(gHeroMaxSpeed[x]))
		}
	}

	// Only set if below required speed to avoid setting lower then server op may want
	if ( get_pcvar_num(sv_maxspeed) < maxspeed )
	{
		debugMsg(0, 1, "Setting server CVAR sv_maxspeed to: %d", maxspeed)
		set_pcvar_num(sv_maxspeed, maxspeed)
	}
}
//----------------------------------------------------------------------------------------------
public bool:_sh_is_inround()
{
	return gBetweenRounds ? false : true
}
//----------------------------------------------------------------------------------------------
public bool:_sh_is_freezetime()
{
	return gRoundStarted ? false : true
}
//----------------------------------------------------------------------------------------------
public _sh_get_num_lvls()
{
	return gNumLevels
}
//----------------------------------------------------------------------------------------------
public _sh_get_lvl_xp()
{
	new level = get_param(1)

	//stupid check - but checking prevents crashes
	if ( level < 0 || level > gNumLevels ) return -1

	return gXPLevel[level]
}
//----------------------------------------------------------------------------------------------
//native sh_get_user_lvl(id)
public _sh_get_user_lvl()
{
	new id = get_param(1)

	//stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers ) return -1

	//Check if data has loaded yet
	//if ( gReadXPNextRound[id] ) return -1

	return gPlayerLevel[id]
}
//----------------------------------------------------------------------------------------------
//sh_get_max_hp(id)
public _sh_get_max_hp()
{
	new id = get_param(1)

	//stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers ) return 0

	return gMaxHealth[id]
}
//----------------------------------------------------------------------------------------------
//sh_get_max_ap(id)
public _sh_get_max_ap()
{
	new id = get_param(1)

	//stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers ) return 0

	return gMaxArmor[id]
}
//----------------------------------------------------------------------------------------------
//native sh_set_user_lvl(id, setlevel)
public _sh_set_user_lvl()
{
	new id = get_param(1)

	//stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers ) return -1

	new setlevel = get_param(2)

	if ( setlevel < 0 || setlevel > gNumLevels ) return -1

	gPlayerXP[id] = gXPLevel[setlevel]

	return setlevel
}
//----------------------------------------------------------------------------------------------
//native sh_get_user_xp(id)
public _sh_get_user_xp()
{
	new id = get_param(1)

	//stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers ) return -1

	return gPlayerXP[id]
}
//----------------------------------------------------------------------------------------------
//native sh_set_user_xp(id, xp, bool:addtoxp = false)
public _sh_set_user_xp()
{
	new id = get_param(1)

	//stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers ) return -1

	new xp = get_param(2)

	
	// Add to XP or set a value
	if ( get_param(3) ) {
		
		localAddXP(id, xp)
	}
	else {
		//Set to xp, by finding what must be added to users current xp
		localAddXP(id, (xp - gPlayerXP[id]))
	}


	return 1
}
//----------------------------------------------------------------------------------------------
//native sh_chat_message(id, heroID = -1, const msg[], any:...)
public _sh_chat_message()
{
	new id = get_param(1)

	if ( id < 0 || id > gServersMaxPlayers ) return
	if ( is_user_bot(id) ) return

	// Chat max is 191(w/null) to pass into it, "[SH] " is 5 char min added to message
	new output[186]
	vdformat(output, charsmax(output), 3, 4)

	if ( output[0] == '^0' ) return

	chatMessage(id, get_param(2), output)
}
//----------------------------------------------------------------------------------------------
// Thanks to teame06's ColorChat method which this is based on
chatMessage(id, heroIndex = -1, const msg[], any:...)
{
	if ( id < 0 || id > gServersMaxPlayers ) return
	if ( is_user_bot(id) ) return

	// Make sure we have a valid index
	new msgType, index
	if ( !id ) {
		new i
		while ( i < gServersMaxPlayers ) {
			if ( Get_BitVar(gPlayerPutInServerMask, ++i) ) {
				index = i
				break
			}
		}

		if ( !index ) return

		msgType = MSG_BROADCAST
	}
	else {
		// Make sure this id is actually in the server
		if ( !Get_BitVar(gPlayerPutInServerMask, id) ) return

		msgType = MSG_ONE_UNRELIABLE
		index = id
	}

	// Now we build our message
	static message[191], heroName[27]
	new len
	message[0] = '^0'
	heroName[0] = '^0'

	// Set first bit
	message[0] = 0x03 //Team colored
	++len

	// Do we need to set a hero name to the message
	if ( -1 < heroIndex < gSuperHeroCount ) {
		// Set hero name in parentheses
		formatex(heroName, charsmax(heroName), "(%s)",  gSuperHeros[heroIndex][hero])
	}

	len += formatex(message[len], charsmax(message)-len, "[SH]%s^x01 ", (heroName[0] == '^0') ? "" : heroName)

	vformat(message[len], charsmax(message)-len, msg, 4)

	// Temporarily set teaminfo of player to send message from that player as if on the set team
	// index is in server at this point
	new indexTeam = _:cs_get_user_team(index)
	chatSetTeamInfo(index, msgType, gTeamName[3])

	// Send message
	message_begin(msgType, gmsgSayText, _, index)
	write_byte(index)
	write_string(message)
	message_end()

	// Reset player's teaminfo
	chatSetTeamInfo(index, msgType, gTeamName[indexTeam])
}
//----------------------------------------------------------------------------------------------
chatSetTeamInfo(id, type, const team[])
{
	message_begin(type, gmsgTeamInfo, _, id)
	write_byte(id)
	write_string(team)
	message_end()
}
//----------------------------------------------------------------------------------------------
//native sh_debug_message(id, level, const message[], any:...)
public _sh_debug_message()
{
	new level = get_param(2)

	if ( get_pcvar_num(sh_debug_messages) < level && level != 0 ) return

	new id = get_param(1)

	new output[512]
	vdformat(output, charsmax(output), 3, 4)

	if ( output[0] == '^0' ) return

	debugMsg(id, level, output)
}
//----------------------------------------------------------------------------------------------
debugMsg(id, level, const message[], any:...)
{
	if ( get_pcvar_num(sh_debug_messages) < level && level != 0 ) return

	static output[512]
	vformat(output, charsmax(output), message, 4)

	if ( output[0] == '^0' ){
		return
	}
	if ( 0 < id <= gServersMaxPlayers ) {
		static name[32], userid, authid[32], team[32]
		get_user_name(id, name,  charsmax(name))
		userid = get_user_userid(id)
		get_user_authid(id, authid,  charsmax(authid))
		get_user_team(id, team,  charsmax(team))
		if ( equal(team, "UNASSIGNED") ){
			copy(team, charsmax(team), "")
		}
		if ( userid > 0 ){
			formatex(output, charsmax(output), "^"%s<%d><%s><%s>^" %s", name, userid, authid, team, output)
		}
	}

	log_amx("DEBUG: %s", output)
}
//----------------------------------------------------------------------------------------------
//native sh_get_hero_id(const heroName[])
public _sh_get_hero_id()
{
	new pHero[25]
	get_string(1, pHero, charsmax(pHero))

	return getHeroID(pHero)
}
//----------------------------------------------------------------------------------------------
getHeroID(const heroName[])
{
	for ( new x = 0; x < gSuperHeroCount; x++ ) {
		if ( equali(heroName, gSuperHeros[x][hero]) ) {
			return x
		}
	}
	return -1
}
public bool:_sh_hero_id_is_valid(iPlugin,iParams){


	new hero_id=get_param(1)
	return sh_hero_is_valid_aux_func(hero_id)

}
bool:sh_hero_is_valid_aux_func(hero_id){

	
	return bool:((HERO_ID_IS_VALID_CUSTOM_RANGE(hero_id,gSuperHeroCount)))

}

public _sh_get_num_registered_heroes(iPlugins, iParams){


	return sh_get_num_registered_heroes_aux()
	
}
public sh_get_num_registered_heroes_aux(){


	return gSuperHeroCount
	
}
public bool:_sh_get_hero_name_from_id(iPlugin,iParams)
{
	new hero_id=get_param(1)
	new truncated_hero_name_buff[MAX_HERO_NAME_LENGTH]
	
	if(!sh_hero_is_valid_aux_func(hero_id)){

		return false
	}
	arrayset(truncated_hero_name_buff,0,MAX_HERO_NAME_LENGTH)
	copy(truncated_hero_name_buff,sizeof(gSuperHeros[][hero])-1,gSuperHeros[hero_id][hero])
	set_array(2,truncated_hero_name_buff,sizeof(truncated_hero_name_buff)-1)

	return true
}
//----------------------------------------------------------------------------------------------
//native sh_drop_weapon(id, weaponID, bool:remove = false)
public _sh_drop_weapon()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new id = get_param(1)

	if ( !is_user_alive(id) ) return

	//If VIPs are not allowed other weapons, protect them from losing what they have
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_WEAPONS ) return

	new weaponID = get_param(2)

	if ( !user_has_weapon(id, weaponID) ) return

	new my_weapon_slots:slot = wlt_get_def_slot(my_weapon_ids:weaponID)

	if ( slot == MY_SLOT_PRIMARY || slot == MY_SLOT_SECONDARY || slot == MY_SLOT_C4 ) {

		//Don't drop/remove the main c4
		if ( weaponID == CSW_C4 && pev_valid(gXpBounsC4ID) && id == pev(gXpBounsC4ID, pev_owner) ) return
	
		dropWeapon(id, weaponID, get_param(3) ? true : false)
	}
}
//---------------------------------------------------------------------------------------------
dropWeapon(id, weaponID, bool:remove)
{
	if ( !get_pcvar_num(sv_superheros) ) return
	if ( !is_user_alive(id) ) return
	// If VIPs are not allowed other weapons protect them from losing what they have
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_WEAPONS ) return
	if ( !user_has_weapon(id, weaponID) ) return

	new my_weapon_slots:slot = wlt_get_def_slot(my_weapon_ids:weaponID)

	if ( slot == MY_SLOT_PRIMARY || slot == MY_SLOT_SECONDARY || slot == MY_SLOT_C4 ) {

		//Don't drop/remove the main c4
		if ( weaponID == CSW_C4 && pev_valid(gXpBounsC4ID) && id == pev(gXpBounsC4ID, pev_owner) ) return

		static weaponName[32]

		get_weaponname(weaponID, weaponName, charsmax(weaponName))

		engclient_cmd(id, "drop", weaponName)

		if ( !remove ) return

		new Float:weaponVel[3]
		new weaponBox = -1

		while( (weaponBox = engfunc(EngFunc_FindEntityByString, weaponBox, "classname", "weaponbox")) > 0 ) {

			// Skip anything not owned by this client
			if ( pev_valid(weaponBox) && pev(weaponBox, pev_owner) == id ) {

				// If Velocities are all Zero its on the ground already and should stay there
				pev(weaponBox, pev_velocity, weaponVel)
				if ( weaponVel[0] == 0.0 && weaponVel[1] == 0.0 && weaponVel[2] == 0.0 ) continue

				// Forcing a think cleanly removes weaponbox and it's contents
				dllfunc(DLLFunc_Think, weaponBox)
			}
		}
	}
}
//---------------------------------------------------------------------------------------------
//native sh_give_weapon(id, weaponID, bool:switchTo = false)
public _sh_give_weapon()
{
	if ( !get_pcvar_num(sv_superheros) ) return 0

	new id = get_param(1)

	if ( !is_user_alive(id) ) return 0

	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_WEAPONS ) return 0

	new weaponID = get_param(2)

	if ( weaponID < CSW_P228 || weaponID > CSW_P90 )  return 0

	if ( gMapBlockWeapons[weaponID] )  return 0

	if ( !user_has_weapon(id, weaponID) ) {
		return giveWeapon(id, weaponID, get_param(3) ? true : false)
	}

	return 0
}
//---------------------------------------------------------------------------------------------
giveWeapon(id, weaponID, bool:switchTo)
{
	if ( !get_pcvar_num(sv_superheros) ) return 0
	if ( !is_user_alive(id) ) return 0
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_WEAPONS ) return 0
	if ( weaponID < CSW_P228 || weaponID > CSW_P90 )  return 0
	if ( gMapBlockWeapons[weaponID] )  return 0

	if ( !user_has_weapon(id, weaponID) ) {
		static weaponName[32]
		get_weaponname(weaponID, weaponName, charsmax(weaponName))

		new itemID = give_item(id, weaponName)

		// Switch to the given weapon?
		if ( switchTo ) engclient_cmd(id, weaponName)

		return itemID
	}

	return 0
}
//---------------------------------------------------------------------------------------------
//native sh_give_item(id, const itemName[], bool:switchTo = false)
public _sh_give_item()
{
	if ( !get_pcvar_num(sv_superheros) ) return 0

	new id = get_param(1)

	if ( !is_user_alive(id) ) return 0

	new itemName[32], itemID
	get_array(2, itemName, charsmax(itemName))

	if ( equal(itemName, "weapon", 6) )
	{
		if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_WEAPONS ) return 0

		new weaponID = get_weaponid(itemName)
		if (weaponID)
		{
			//It's a weapon see if it is blocked or user already has it
			if ( gMapBlockWeapons[weaponID] || user_has_weapon(id, weaponID) ) return 0
		}

		itemID = give_item(id, itemName)

		if ( get_param(3) ) engclient_cmd(id, itemName)
	}
	else {
		itemID = give_item(id, itemName)
	}

	return itemID
}
//---------------------------------------------------------------------------------------------
//native sh_create_hero(const heroName[], pcvarMinLevel)
public _sh_create_hero()
{
	//Heroes Name
	new pHero[25]
	get_string(1, pHero, charsmax(pHero))

	if ( equal(pHero, "Anubis") ) gAnubisHero = "Anubis"	

		// Add Hero to Big Array!
	if ( gSuperHeroCount >= SH_MAXHEROS ) {
		debugMsg(0, 1, "Hero ^"%s^" Is Being Rejected, Exceeded SH_MAXHEROS", pHero)
		return -1
	}

	new idx = gSuperHeroCount

	new pcvarMinLevel = get_param(2)
	new heroLevel = get_pcvar_num(pcvarMinLevel)

	debugMsg(0, 3, "Create Hero-> HeroID: %d - %s - %d", gSuperHeroCount, pHero, heroLevel)

	copy(gSuperHeros[idx][hero], 24, pHero)
	gHeroLevelCVAR[idx] = pcvarMinLevel
	gSuperHeros[idx][availableLevel] = heroLevel

	++gSuperHeroCount

	
	new prepared_array_pointer_thing = PrepareArray(pHero,25)
	if(!ExecuteForward(fwd_CreatedHeroPost, fwdReturn, idx, prepared_array_pointer_thing)){

		server_print("Hero init post forward execution error!!!")
		return idx
	}

	return idx
}
//----------------------------------------------------------------------------------------------
public _sh_set_hero_info()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	new pPower[SH_SHORT_DESCRIPTION_SIZE], pHelp[SH_DETAILED_DESCRIPTION_SIZE]
	get_string(2, pPower, charsmax(pPower))		//Short Power Description
	get_string(3, pHelp, charsmax(pHelp))		//Help Info

	debugMsg(0, 3, "Create Hero-> HeroID: %d - %s - %s", heroIndex, pPower, pHelp)

	copy(gSuperHeros[heroIndex][superpower], SH_SHORT_DESCRIPTION_SIZE-1, pPower)
	copy(gSuperHeros[heroIndex][help],  SH_DETAILED_DESCRIPTION_SIZE-1, pHelp)
}
//----------------------------------------------------------------------------------------------
public _sh_set_hero_bind()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	debugMsg(0, 3, "Create Hero-> HeroID: %d - Bindable: ^"TRUE^"", heroIndex)

	gSuperHeros[heroIndex][requiresKeys] = true
}

//----------------------------------------------------------------------------------------------
public _sh_set_hero_shield()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	new pRestricted = get_param(2)	//Shield Restricted?

	debugMsg(0, 3, "Create Hero-> HeroID: %d - Shield Restricted: %s", heroIndex, pRestricted ? "TRUE" : "FALSE")

	sh_assign_hero_bit(heroIndex,SH_SHIELD_RESTRICT_HERO,bool:pRestricted)
}
//----------------------------------------------------------------------------------------------
initHero(id, heroIndex, sh_init_mode:mode)
{
	// OK to pass this through when mod off... Let's heroes cleanup after themselves
	// init event is used to let hero know when a player has selected OR deselected a hero's power

	if ( equal(gAnubisHero, "Anubis") ){
		Assign_BitVar(gHasAnubisMask,id, mode);
	}
	sh_set_user_has_hero(id,heroIndex,bool:mode)

	// Reset Shield Restriction if needed for this hero
	static bool:is_restricted_here
	is_restricted_here = sh_get_hero_bit(heroIndex,SH_SHIELD_RESTRICT_HERO) 
	if ( is_restricted_here ) {
		//If this is called by an added hero they must be restricted
		if ( mode == SH_HERO_ADD ) {
			Assign_BitVar(gShieldRestrictMask,id, true_for_macro);
		}
		else {
			new heroIndex_inner, bool:restricted = false
			new powerCount = getPowerCount(id)
			for (new x = 1; x <= powerCount; x++ ) {
				heroIndex_inner = gPlayerPowers[id][x]
				// Test crash gaurd
				if ( heroIndex_inner < 0 || heroIndex_inner >= gSuperHeroCount ) continue

				if ( sh_get_hero_bit(heroIndex_inner,SH_SHIELD_RESTRICT_HERO) ) {
					restricted = true
					break
				}
			}
			Assign_BitVar(gShieldRestrictMask,id, restricted);
		}

		//If they are alive make sure they don't have a shield already
		if ( Get_BitVar(gShieldRestrictMask, id) && is_user_alive(id) ) {
			if ( cs_get_user_shield(id) ) {
				engclient_cmd(id, "drop", "weapon_shield")
			}
		}
	}

	// Reset Hero hp/ap/speed/grav if needed
	if ( mode == SH_HERO_DROP && is_user_alive(id) ) {
		

		if ( gHeroMaxArmor[heroIndex] != 0 ) {
			new newArmor = getMaxArmor(id)
			new CsArmorType:armorType
			if ( cs_get_user_armor(id, armorType) > newArmor ) {
				// Remove Armor for doing this
				cs_set_user_armor(id, newArmor, armorType)
			}
		}

		if ( gHeroMaxSpeed[heroIndex] != 0 ) {
			setSpeedPowers(id, true)
		}

		if ( gHeroMinGravity[heroIndex] != 0 ) {
			resetMinGravity(id)
		}
	}

	if(!ExecuteForward(fwd_HeroInit, fwdReturn, id, heroIndex, mode)){

		server_print("Hero init post forward execution error!!!")
		return
	}
	if ( is_user_alive(id) ) {
		//reset all values
		new newHealth = getMaxHealth(id)
		if ( (mode == SH_HERO_DROP) && (gHeroMaxHealth[heroIndex] != 0 ) ) {

			if ( get_user_health(id) > newHealth ) {
				// Assume some damage for doing this?
				// Don't want players picking Superman let's say then removing his power - and trying to keep the HPs
				// If they do that - feel free to lose some hps
				// Also - Superman starts with around 150 Person could take some damage (i.e. reduced to 110 )
				// but then clear powers and start at 100 - like 40 free hps for doing that, trying to avoid exploits
				set_user_health(id, newHealth - (newHealth / 4) )
			}
		}
	}

	Assign_BitVar(gChangedHeroesMask, id, true_for_macro);
}
//----------------------------------------------------------------------------------------------
//native sh_set_hero_hpap(heroID, pcvarHealth, pcvarArmor)
public _sh_set_hero_hpap()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	new pcvarMaxHealth = get_param(2)
	new pcvarMaxArmor = get_param(3)

	debugMsg(0, 3, "Set Max HP/AP -> HeroID: %d - %d - %d", heroIndex, pcvarMaxHealth ? get_pcvar_num(pcvarMaxHealth) : 0, pcvarMaxArmor ? get_pcvar_num(pcvarMaxArmor) : 0)

	// Avoid setting if 0 because backward compatibility method would overwrite value
	if ( pcvarMaxHealth != 0 ) gHeroMaxHealth[heroIndex] = pcvarMaxHealth // pCVAR expected!
	if ( pcvarMaxArmor != 0 ) gHeroMaxArmor[heroIndex] = pcvarMaxArmor // pCVAR expected!
}
//----------------------------------------------------------------------------------------------
//native sh_set_hero_speed(heroID, pcvarSpeed, const weapons[] = {0}, numofwpns = 1)
public _sh_set_hero_speed()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	new pcvarSpeed = get_param(2)
	new numWpns = get_param(4)

	new pWeapons[31]
	get_array(3, pWeapons, numWpns)

	//Avoid running this unless debug is high enough
	if ( get_pcvar_num(sh_debug_messages) > 2 ) {
		//Set up the weapon string for the debug message
		new weapons[32], number[3], x
		for ( x = 0; x < numWpns; x++ ) {
			formatex(number, charsmax(number), "%d", pWeapons[x])
			add(weapons, charsmax(weapons), number)
			if ( pWeapons[x+1] != '^0' ) {
				add(weapons, charsmax(weapons), ",")
			}
			else break
		}

		debugMsg(0, 3, "Set Max Speed -> HeroID: %d - Speed: %d - Weapon(s): %s", heroIndex, get_pcvar_num(pcvarSpeed), weapons)
	}

	gHeroMaxSpeed[heroIndex] = pcvarSpeed // pCVAR expected!
	copy(gHeroSpeedWeapons[heroIndex], charsmax(gHeroSpeedWeapons[]), pWeapons) // Array expected!
}
//----------------------------------------------------------------------------------------------
//native sh_set_hero_grav(heroID, pcvarGravity, const weapons[] = {0}, numofwpns = 1)
public _sh_set_hero_grav()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	new pcvarGravity = get_param(2)
	new numWpns = get_param(4)

	new pWeapons[40]
	get_array(3, pWeapons, numWpns)

	//Avoid running this unless debug is high enough
	if ( get_pcvar_num(sh_debug_messages) > 2 ) {
		//Set up the weapon string for the debug message
		new weapons[32], number[3], x
		for ( x = 0; x < numWpns; x++ ) {
			formatex(number, charsmax(number), "%d", pWeapons[x])
			add(weapons, charsmax(weapons), number)
			if ( pWeapons[x+1] != '^0' ) {
				add(weapons, charsmax(weapons), ",")
			}
			else break
		}

		debugMsg(0, 3, "Set Min Gravity -> HeroID: %d - Gravity: %.3f - Weapon(s): %s", heroIndex, get_pcvar_float(pcvarGravity), weapons)
	}

	gHeroMinGravity[heroIndex] = pcvarGravity // pCVAR expected!
	//copy(gHeroGravityWeapons[heroIndex], charsmax(gHeroGravityWeapons[]), pWeapons) // Array expected!
}
public Float:_sh_get_user_sh_maxspeed(iPlugins, iParams){

	new id = get_param(1),
		weapon = get_param(2)

	if(!is_user_connected(id)){

		return 0.0
	}
	if(!is_weaponid_valid(weapon)){

		return 0.0
	}

	return getMaxSpeed(id, weapon)




}

//----------------------------------------------------------------------------------------------
Float:getMaxSpeed(id, weapon)
{
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_SPEED ) return 227.0

	switch(weapon) {
		// If weapon is a zoomed sniper rifle set default speeds
		case  CSW_SCOUT, CSW_SG550, CSW_AWP, CSW_G3SG1: {
			if ( gCurrentFOV[id] <= 45 ) {
				return sh_get_weapon_speed(weapon,true)
			}
		}
	}

	static Float:returnSpeed, Float:heroSpeed, x, i
	static playerpowercount, heroIndex, heroWeapon, heroSpeedPointer
	returnSpeed = -1.0
	playerpowercount = getPowerCount(id)

	for ( x = 1; x <= playerpowercount; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			heroSpeedPointer = gHeroMaxSpeed[heroIndex]
			if ( !heroSpeedPointer ) continue
			heroSpeed = get_pcvar_float(heroSpeedPointer)
			if ( heroSpeed > 0.0 ) {
				for ( i = 0; i < 31; i++ ) {
					heroWeapon = gHeroSpeedWeapons[heroIndex][i]

					//Stop checking, end of list
					if ( i != 0 && heroWeapon == 0 ) break

					debugMsg(id, 5, "Looking for Speed Functions - %s, %d, %d", gSuperHeros[heroIndex][hero], heroWeapon, weapon)

					//if 0 or current weapon check max
					if ( heroWeapon == 0 || heroWeapon == weapon ) {
						returnSpeed = max_macro(returnSpeed, heroSpeed)
						break
					}
				}
			}
		}
	}

	return returnSpeed
}
//----------------------------------------------------------------------------------------------
getMaxHealth(id)
{
	static returnHealth, x
	returnHealth = 100

	if ( !(id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_HEALTH) ) {
		static heroIndex, playerpowercount, heroHealthPointer
		playerpowercount = getPowerCount(id)

		for ( x = 1; x <= playerpowercount; x++ ) {
			heroIndex = gPlayerPowers[id][x]
			// Test crash gaurd
			if ( -1 < heroIndex < gSuperHeroCount ) {
				heroHealthPointer = gHeroMaxHealth[heroIndex]
				if ( !heroHealthPointer ) continue
				returnHealth = max(returnHealth, get_pcvar_num(heroHealthPointer))
			}
		}
	}

	// Other plugins might use this, even maps
	if(sh_get_player_has_hero_prop(id,SH_HEALTH_CAP_HERO)){

		returnHealth = floatround( (min_macro(sh_get_player_healthcap(id),float(returnHealth))) )
	}

	set_pev(id, pev_max_health, returnHealth)

	return gMaxHealth[id] = returnHealth
}
//----------------------------------------------------------------------------------------------
public _sh_refresh_max_hp(iPlugins, iParms)
{
	new id = get_param(1)
	return getMaxHealth(id);
}
//----------------------------------------------------------------------------------------------
getMaxArmor(id)
{
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_ARMOR ) {
		return gMaxArmor[id] = 200
	}

	static heroIndex, returnArmor, x, playerpowercount, heroArmorPointer
	returnArmor = 0
	playerpowercount = getPowerCount(id)

	for ( x = 1; x <= playerpowercount; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			heroArmorPointer = gHeroMaxArmor[heroIndex]
			if ( !heroArmorPointer ) continue
			returnArmor = max(returnArmor, get_pcvar_num(heroArmorPointer))
		}
	}

	return gMaxArmor[id] = returnArmor
}
//----------------------------------------------------------------------------------------------
Float:getMinGravity(id)
{
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_GRAVITY ) return 1.0

	static Float:returnGravity, Float:heroMinGravity
	static x, heroIndex, playerpowercount, heroGravityPointer
	returnGravity = 1.0
	playerpowercount = getPowerCount(id)

	for ( x = 1; x <= playerpowercount; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			heroGravityPointer = gHeroMinGravity[heroIndex]
			if ( !heroGravityPointer ) continue
			heroMinGravity = get_pcvar_float(heroGravityPointer)
			if ( heroMinGravity > 0.0 ) {
				returnGravity = min_macro(returnGravity, heroMinGravity)
			}
		}
	}

	return returnGravity
}
//----------------------------------------------------------------------------------------------
getPowerCount(id)
{
	// I'll make this a function for now in case I want to change power mapping strategy
	// i.e. drop a power menu
	return max_macro(gPlayerPowers[id][0], 0)
}
//----------------------------------------------------------------------------------------------
getBindNumber(id, heroIndex)
{
	new MaxBinds = min(get_pcvar_num(sh_maxbinds), SH_MAXBINDPOWERS)
	for (new x = 1; x <= MaxBinds; x++) {
		if (gPlayerBinds[id][x] == heroIndex) return x
	}
	return 0
}

public bool:_sh_pick_hero_without_menu(iPlugins, iParams){
	
	new id = get_param(1)
	
	if(!is_user_connected(id)){
		return false
	}
	
	new heroID = get_param(2)
	
	if(heroID < 0 || heroID >= gSuperHeroCount){

		return false
	
	}
	
	return pickPowerWithoutMenu(id,heroID)


}

//----------------------------------------------------------------------------------------------
 clearPower(id, level)
{
	static heroIndex,
			playerpowercount,
			powers;


	heroIndex = gPlayerPowers[id][level]

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ){
		return
	}
	// Ok shift over any levels higher


	playerpowercount = getPowerCount(id)
	for ( new x = level; x <= playerpowercount && x <= SH_MAXLEVELS; x++ ) {
		if ( x != SH_MAXLEVELS ) gPlayerPowers[id][x] = gPlayerPowers[id][x + 1]
	}

	powers = gPlayerPowers[id][0]--
	if ( powers < 0 ) gPlayerPowers[id][0] = 0

	//Clear out powers higher than powercount
	for ( new x = powers + 1; x <= gNumLevels && x <= SH_MAXLEVELS; x++ ) {
		gPlayerPowers[id][x] = -1
	}
	new fwd_result=INIT_FWD_PASS
	if(!ExecuteForward(fwd_HeroInit_Pre, fwd_result, id, heroIndex, SH_HERO_DROP)){

		server_print("Hero init pre forward execution error!!!")
		return
	}
	// Disable this power
	initHero(id, heroIndex, SH_HERO_DROP)

	// Display Levels will have to rebind this heroes powers...
	gPlayerBinds[id][0] = 0
}
//----------------------------------------------------------------------------------------------
public bool:_sh_remove_user_power_without_menu(iPlugins, iParams)
{
	new id = get_param(1)
	
	if(!is_user_connected(id)){
		return false
	}
	
	new heroID = get_param(2)
	
	if(heroID < 0 || heroID >= gSuperHeroCount){

		return false
	
	}
	
	if( !sh_get_user_has_hero(id, heroID)) return false
	
	static playerpowercount,
			level;
	
	
	playerpowercount = max_macro(gPlayerPowers[id][0], 0)
	
	level = 1
	for ( new x = level; x <= playerpowercount && x <= SH_MAXLEVELS; x++ ) {
		if( gPlayerPowers[id][x] == heroID){
			
			level = x
			break;
		
		}
		
	}

	clearPower(id,level)

	return bool:Get_BitVar(gChangedHeroesMask, id);

}
bool:pickPowerWithoutMenu(id, heroID){

	// Don't show menu if mod off or they're not connected
	if ( !get_pcvar_num(sv_superheros) || !is_user_connected(id) || Get_BitVar(gReadXPNextRoundMask, id) ) return false;

	if ( heroID < 0 || heroID >= gSuperHeroCount) return false;

	if( sh_get_user_has_hero(id, heroID)) return false;

	if ( Get_BitVar(gIsPowerBannedMask, id)) {
		return false
	}

	static playerpowercount,
			playerLevel,
			heroLevel,
			MaxBinds;

	
	playerpowercount = getPowerCount(id)
	playerLevel = gPlayerLevel[id]

	if ( playerpowercount >= playerLevel || playerpowercount >= gMaxPowers ) return false

	// Now decrement the level powers that they've picked
	
	heroLevel = getHeroLevel(heroID)

	MaxBinds = min(get_pcvar_num(sh_maxbinds), SH_MAXBINDPOWERS)

	if (playerLevel < heroLevel
		|| gMaxPowersLeft[id][heroLevel] <= 0
		|| (gPlayerBinds[id][0] >= MaxBinds && gSuperHeros[heroID][requiresKeys])) {
		return false
	}

	new init_fwd_ret_id:fwd_result=INIT_FWD_PASS
	if(!ExecuteForward(fwd_HeroInit_Pre, fwd_result, id, heroID, SH_HERO_ADD)){

		server_print("Hero init pre forward execution error!!!")
		return false
	}
	if(fwd_result!=INIT_FWD_PASS){


		return false
	}
	
	/*
		
		In the menu version, we obtain the hero level value
		by looping through every power that the player has.
		Because we do not know how many heroes we have picked at any given time
		(In here, we are sure that it is equal to one)
		We need to go through every single power
		of the players list of powers,
		check against invalid heroes
		get its level and then run this loop.
		This is what guarantees that the system
		of being able to choose heroes of a same level
		in an ammount strictly inferior to lower levels
		and strightly higher to higher levels

	*/
	
	for ( new y = heroLevel; y >= 0; y-- ) { //we start to take care of hero chosing options from the level we are at

		if ( (--gMaxPowersLeft[id][y]) < 0 ){ //decrement and compare

			gMaxPowersLeft[id][y] = 0 //We cannot be inferior to zero
		}
		//we need to take care of levels above
		//by decrementing them once if we already ran out here

		if ( gMaxPowersLeft[id][y] <= 0 && y < SH_MAXLEVELS ) {

			if ( gMaxPowersLeft[id][y+1] != 0 ) { //check one step above. if there are heroes with more than zero,
													//set them to zero straight up
				for ( new z = y; z <= gNumLevels; z++ ) {
					gMaxPowersLeft[id][z] = 0
				}
			}
		}
	}
	
	gPlayerPowers[id][0] = playerpowercount + 1
	gPlayerPowers[id][playerpowercount + 1] = heroID

	initHero(id, heroID, SH_HERO_ADD)
	
	// copied portion thgat displays what they chose


	if(Get_BitVar(gChangedHeroesMask, id)){
		

		static message[2048]
		if ( !gSuperHeros[heroID][requiresKeys] ) {
			formatex(message, charsmax(message), "(AUTOMATIC POWER) %s: %s^n",
										gSuperHeros[heroID][superpower], gSuperHeros[heroID][help])
		}
		else {
			formatex(message, charsmax(message), "BIND KEY TO ^"+POWER%d^": %s^n%s^n", gPlayerBinds[id][0]+1, gSuperHeros[heroID][superpower], gSuperHeros[heroID][help])
		}

		// Show the Hero Picked
		set_hudmessage(100, 100, 0, -1.0, 0.2, 0, 1.0, 20.0, 0.1, 0.2, -1)
		ShowSyncHudMsg(id, gHeroHudSync, "%s", message)

		//important to update speed, health and armor
		set_task(0.6, "setPowers", id)	
	}
	return bool:Get_BitVar(gChangedHeroesMask, id);
}

//----------------------------------------------------------------------------------------------
menuSuperPowers(id, menuOffset)
{
	// Don't show menu if mod off or they're not connected
	if ( !get_pcvar_num(sv_superheros) || !is_user_connected(id) || Get_BitVar(gReadXPNextRoundMask, id) ) return PLUGIN_HANDLED;

	Assign_BitVar(gInMenuMask, id, false_for_macro);
	gPlayerMenuOffset[id] = 0

	static bool:isBot,
			playerpowercount,
			playerLevel,
			LvlLimit;
			

	isBot = is_user_bot(id) ? true : false

	if ( Get_BitVar(gIsPowerBannedMask, id)) {
		if ( !isBot ) client_print(id, print_center, "You are not allowed to have powers")
		return PLUGIN_HANDLED // Just don't show the gui menu
	}

	playerpowercount = getPowerCount(id)
	playerLevel = gPlayerLevel[id]

	// Don't show menu if they already have enough powers
	if ( playerpowercount >= playerLevel || playerpowercount >= gMaxPowers ) return PLUGIN_HANDLED

	// Figure out how many powers a person should be able to have
	// Example: At level 10 a person can pick a max of 1 lvl 10 hero
	//		and a max of 2 lvl 9 heroes, and a max of 3 lvl 8 heors, etc...
	LvlLimit = get_pcvar_num(sh_lvllimit)
	if ( LvlLimit == 0 ) LvlLimit = SH_MAXLEVELS

	for ( new x = 0; x <= gNumLevels; x++ ) {
		if ( playerLevel >= x ) {
			gMaxPowersLeft[id][x] = playerLevel - x + LvlLimit
		}
		else {
			gMaxPowersLeft[id][x] = 0
		}
	}

	// Now decrement the level powers that they've picked
	static heroIndex, heroLevel



	for ( new x = 1; x <= playerpowercount && x <= SH_MAXLEVELS; x++ ) {
		
		heroIndex = gPlayerPowers[id][x]

		if ( heroIndex < 0 || heroIndex >= gSuperHeroCount){
			
			continue
		
		}
		heroLevel = getHeroLevel(heroIndex)  // we obtain the hero level we will work on
		
		// Decrement all gMaxPowersLeft by 1 for the level hero they have and below
		
		for ( new y = heroLevel; y >= 0; y-- ) {
			
			if ( --gMaxPowersLeft[id][y] < 0 ){
				
			
				gMaxPowersLeft[id][y] = 0
			
			}
			//If none left on this level, there should be none left on any higher levels
			
			if ( gMaxPowersLeft[id][y] <= 0 && y < SH_MAXLEVELS ) {
				
				if ( gMaxPowersLeft[id][y+1] != 0 ) {

					for ( new z = y; z <= gNumLevels; z++ ) {
					
						gMaxPowersLeft[id][z] = 0
					
					}
				}
			}
		}
	}

	// OK BUILD A LIST OF HEROES THIS PERSON CAN PICK FROM
	gPlayerMenuChoices[id][0] = 0  // <- 0 choices so far

	static count, enabled,
			bool:thisEnabled,
			MaxBinds,
			menuMode,
			total,
			message[3000],
			temp[90],
			keys;

	count = enabled = 0

	MaxBinds = min(get_pcvar_num(sh_maxbinds), SH_MAXBINDPOWERS)
	menuMode = get_pcvar_num(sh_menumode)
	
	thisEnabled = false

	for ( new x = 0; x < gSuperHeroCount; x++ )  {
		heroIndex = x
		heroLevel = getHeroLevel(heroIndex)
		thisEnabled = false
		if ( playerLevel >= heroLevel ) {
			if (gMaxPowersLeft[id][heroLevel] > 0
											&&
											!(gPlayerBinds[id][0] >= MaxBinds && gSuperHeros[heroIndex][requiresKeys])) {
				thisEnabled = true
			}
			// Don't want to present this power if the player already has it!
			if ( !sh_get_user_has_hero(id, heroIndex) && (thisEnabled || (!isBot && menuMode > 0)) ) {
				gPlayerMenuChoices[id][0] = ++count
				gPlayerMenuChoices[id][count] = heroIndex
				if ( thisEnabled ) enabled++
			}
		}
	}

	// Choose and give a random power to a bot
	if ( isBot && count ) {
		// Select a random power
		heroIndex = gPlayerMenuChoices[id][generate_int(1, count,400)]
		static init_fwd_ret_id:fwd_result;
		fwd_result = INIT_FWD_PASS
		if(!ExecuteForward(fwd_HeroInit_Pre, fwd_result, id, heroIndex, SH_HERO_ADD)){

			server_print("Hero init pre forward execution error!!!")
			return PLUGIN_HANDLED
		}
		if(fwd_result!=INIT_FWD_PASS){


			return PLUGIN_HANDLED
		}
		// Bind Keys / Set Powers
		gPlayerPowers[id][0] = playerpowercount + 1
		gPlayerPowers[id][playerpowercount + 1] = heroIndex

		initHero(id, heroIndex, SH_HERO_ADD)
		
		//Don't show menu to bots and wait for next menu call before giving another power
		return PLUGIN_HANDLED
	}

	// show menu super power

	keys = 0

	//menuOffset Stuff
	if ( menuOffset < 1 || menuOffset > gPlayerMenuChoices[id][0] ){
		
		menuOffset = 1
	
	}
	gPlayerMenuOffset[id] = menuOffset


	total = min(gMaxPowers, playerLevel)
	formatex(message, 68, "\ySelect Super Power:%-16s\r(You've Selected %d/%d)^n^n", " ", playerpowercount, total)

	// OK Display the Menu
	for ( new x = menuOffset; x < menuOffset + SH_MENU_SCROLL_SIZE; x++ ) {
		// Only allow a selection from powers the player doesn't have
		if ( x > gPlayerMenuChoices[id][0] ) {
			add(message, charsmax(message), "^n")
			continue
		}
		heroIndex = gPlayerMenuChoices[id][x]
		heroLevel = getHeroLevel(heroIndex)
		if ( gMaxPowersLeft[id][heroLevel] <= 0
								|| (gPlayerBinds[id][0] >= MaxBinds && gSuperHeros[heroIndex][requiresKeys])) {
			add(message,charsmax(message),"\d")
		}
		else {
			add(message,charsmax(message),"\w")
		}
		keys |= (1<<x-menuOffset) // enable this option
		format(temp, charsmax(temp), "%s (%d%s)", gSuperHeros[heroIndex][hero], heroLevel,
								gSuperHeros[heroIndex][requiresKeys] ? "b" : "")
		format(temp, charsmax(temp), "%d. %-25s- %s^n", x - menuOffset + 1, temp,
								gSuperHeros[heroIndex][superpower])
		add(message, charsmax(message), temp)
	}
	if ( menuOffset > SH_MENU_SCROLL_SIZE) {
		// Can only Display 8 heroes at a time

		add(message, charsmax(message), "\w^n8. Previous Heroes")
		keys |= (1<<(SH_MENU_SCROLL_SIZE))
	}
	if ( gPlayerMenuChoices[id][0] - menuOffset >= (SH_MENU_SCROLL_SIZE) ) {


		add(message, charsmax(message), "\w^n9. More Heroes")
		keys |= (1<<(SH_MENU_SCROLL_SIZE+1)) 
	}
	else {
		add(message, charsmax(message), "^n")
	}

	// Cancel
	add(message, charsmax(message), "\w^n0. Cancel")
	keys |= MENU_KEY_0

	if ( (count > 0 && enabled > 0) || Get_BitVar(gInMenuMask, id)) {
		debugMsg(id, 8, "Displaying Menu - offset: %d - count: %d - enabled: %d", menuOffset, count, enabled)
		Assign_BitVar(gInMenuMask, id, true_for_macro);
		show_menu(id, keys, message)
		
	}

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public selectedSuperPower(id, key)
{
	if ( !Get_BitVar(gInMenuMask, id) || !get_pcvar_num(sv_superheros) ) return PLUGIN_HANDLED;

	Assign_BitVar(gInMenuMask, id, false_for_macro);

	if ( Get_BitVar(gIsPowerBannedMask, id)) {
		client_print(id, print_center, "You are not allowed to have powers")
		return PLUGIN_HANDLED
	}

	switch(key) {
		case (SH_MENU_SCROLL_SIZE): {
			menuSuperPowers(id, (gPlayerMenuOffset[id] - SH_MENU_SCROLL_SIZE))
			return PLUGIN_HANDLED
		}
		case (SH_MENU_SCROLL_SIZE+1): {
			// Next and Previous Super Hero Menus
			menuSuperPowers(id, (gPlayerMenuOffset[id] + SH_MENU_SCROLL_SIZE))
			return PLUGIN_HANDLED
		}
		case 9: {

			// Cancel
			gPlayerMenuOffset[id] = 0
			return PLUGIN_HANDLED
		}
	}

	// Hero was Picked!
	new playerpowercount = getPowerCount(id)
	if ( playerpowercount >= gNumLevels || playerpowercount >= gMaxPowers ) return PLUGIN_HANDLED

	new heroIndex = gPlayerMenuChoices[id][key + gPlayerMenuOffset[id]]

	// Just a crash check
	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return PLUGIN_HANDLED
	new init_fwd_ret_id:fwd_result=INIT_FWD_PASS
	if(!ExecuteForward(fwd_HeroInit_Pre, fwd_result, id, heroIndex, SH_HERO_ADD)){

		server_print("Hero init pre forward execution error!!!")
		return PLUGIN_HANDLED
	}
	if(fwd_result==INIT_FWD_PASS){

		new heroLevel = getHeroLevel(heroIndex)
		new MaxBinds = get_pcvar_num(sh_maxbinds)
		
		if ((gPlayerBinds[id][0] >= MaxBinds && gSuperHeros[heroIndex][requiresKeys])) {
			chatMessage(id, _, "You cannot choose more than %d heroes that require binds", MaxBinds)
			menuSuperPowers(id, gPlayerMenuOffset[id])
			return PLUGIN_HANDLED
		}
		else if ( gMaxPowersLeft[id][heroLevel] <= 0 ) {
			chatMessage(id, _, "You cannot pick any more heroes from that level")
			menuSuperPowers(id, gPlayerMenuOffset[id])
			return PLUGIN_HANDLED
		}

		static message[2048]
		if ( !gSuperHeros[heroIndex][requiresKeys] ) {
			formatex(message, charsmax(message), "(AUTOMATIC POWER) %s: %s^n",
										gSuperHeros[heroIndex][superpower], gSuperHeros[heroIndex][help])
		}
		else {
			formatex(message, charsmax(message), "BIND KEY TO ^"+POWER%d^": %s^n%s^n", gPlayerBinds[id][0]+1, gSuperHeros[heroIndex][superpower], gSuperHeros[heroIndex][help])
		}

		// Show the Hero Picked
		set_hudmessage(100, 100, 0, -1.0, 0.2, 0, 1.0, 20.0, 0.1, 0.2, -1)
		ShowSyncHudMsg(id, gHeroHudSync, "%s", message)

		// Bind Keys / Set Powers
		gPlayerPowers[id][0] = playerpowercount + 1
		gPlayerPowers[id][playerpowercount + 1] = heroIndex

		//Init This Hero!
		initHero(id, heroIndex, SH_HERO_ADD)
		
		displayPowers(id, true)

		// Show the Menu Again if they don't have enough skills yet!
	}
	menuSuperPowers(id, gPlayerMenuOffset[id])

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public cl_clearpowers(id)
{
	if ( !get_pcvar_num(sv_superheros) ) {
		console_print(id, "[SH] SuperHero Mod is currently disabled")
		return PLUGIN_HANDLED
	}

	if ( !get_pcvar_num(sh_alivedrop) && is_user_alive(id) ) {
		console_print(id, "[SH] You are not allowed to drop heroes while alive")
		chatMessage(id, _, "You are not allowed to drop heroes while alive")
		return PLUGIN_HANDLED
	}

	// When Client Fires, there won't be a 2nd parm (dispStatusText), so let's just make it true
	clearAllPowers(id, true)
	console_print(id, "[SH] All your powers have been cleared successfully")

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
clearAllPowers(id, bool:dispStatusText)
{
	// OK to fire if mod is off since we want heroes to clean themselves up
	gPlayerPowers[id][0] = 0
	gPlayerBinds[id][0] = 0

	new heroIndex
	new bool:userConnected = is_user_connected(id) ? true : false

	// Clear the power before sending the drop init
	for ( new x = 1; x <= gNumLevels && x <= SH_MAXLEVELS; x++ ) {

		// Save heroid for init forward
		heroIndex = gPlayerPowers[id][x]

		
		// Clear All Power slots for player
		gPlayerPowers[id][x] = -1

		// Only send drop on heroes user has
		if ( heroIndex != -1 && userConnected ) {
			new fwd_result=INIT_FWD_PASS
			if(!ExecuteForward(fwd_HeroInit_Pre, fwd_result, id, heroIndex, SH_HERO_DROP)){

				server_print("Hero init pre forward execution error!!!")
				return
			}
			initHero(id, heroIndex, SH_HERO_DROP)  // Disable this power
		}
	}

	if ( dispStatusText && userConnected ) {
		displayPowers(id, true)
		menuSuperPowers(id, gPlayerMenuOffset[id])
	}
}
//----------------------------------------------------------------------------------------------
public cl_superpowermenu(id)
{
	menuSuperPowers(id, 0)
}
//----------------------------------------------------------------------------------------------
public ham_PlayerSpawn_Post(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return HAM_IGNORED

	// The very first Ham_Spawn on a user will happen when he is
	// created, this user is not spawned alive into the game.
	// Alive check will block first Ham_Spawn call for clients.
	// Team check will block first Ham_Spawn call for bots. (bots pass alive check)
	if ( !is_user_alive(id) ) return HAM_IGNORED
	if ( cs_get_user_team(id) == CS_TEAM_UNASSIGNED ) return HAM_IGNORED

	//Prevents non-saved XP servers from having loading issues
	if ( !gLongTermXP ){
		Assign_BitVar(gReadXPNextRoundMask, id, false_for_macro);
	}
	/*

		responsibility exists for a reason

		the heroes themselves should clear their cooldown flags on spawn if they wish to do so

		removing task cannot clear those flags

		ok fuck it
		lets run this monstrocity here	 
	*/
	sh_set_one_client_cooldown_bit_for_all_heroes(id, false)

	remove_task(id+SH_COOLDOWN_TASKID, 1)		// 1 = look outside this plugin

	//Sets the stun and god timers back to normal
	gPlayerStunTimer[id] = -1
	gPlayerGodTimer[id] = -1
	set_user_godmode(id, 0)

	//These must be checked here to set the max variables correctly
	getMaxHealth(id)
	getMaxArmor(id)

	//Prevents this whole function from being called if its not a new round
	if ( !Get_BitVar(gNewRoundSpawnMask, id) ) {
		displayPowers(id, true)

		//Let heroes know someone just spawned mid-round
		ExecuteForward(fwd_Spawn, fwdReturn, id, 0)

		return HAM_IGNORED
	}

	if ( !gBetweenRounds ) setSpeedPowers(id, false)

	// Read the XP!
	if ( Get_BitVar(gFirstRoundMask,id) ) {
		Assign_BitVar(gFirstRoundMask, id, false_for_macro)
	}
	else if (  Get_BitVar(gReadXPNextRoundMask, id) ) {
		readXP(id)
	}

	//MercyXP system
	if ( gGiveMercyXP && !Get_BitVar(gReadXPNextRoundMask, id)&& !Get_BitVar(gBlockMercyXpMask, id) ) {
		new mercyxpmode = get_pcvar_num(sh_mercyxpmode)

		if ( mercyxpmode != 0 && gPlayerStartXP[id] >= gPlayerXP[id] && get_playersnum() > get_pcvar_num(sh_minplrsbhxp) ) {
			new XPtoGive = 0
			new mercyxp = get_pcvar_num(sh_mercyxp)

			if ( mercyxpmode == 1 ) {
				XPtoGive = mercyxp
			}
			else if ( mercyxpmode == 2 && gPlayerLevel[id] <= mercyxp ) {
				new giveLvl = mercyxp - gPlayerLevel[id]
				XPtoGive = gXPGiven[giveLvl] / 2
			}

			if ( XPtoGive != 0 ) {
				localAddXP(id, XPtoGive)
				chatMessage(id, _, "You were given %d MercyXP points", XPtoGive)
			}
		}
		gPlayerStartXP[id] = gPlayerXP[id]
	}

	//Display the XP and bind powers to their screen
	displayPowers(id, true)

	//Shows menu if the person is not in it already, always show for bots to choose powers
	if ( !Get_BitVar(gInMenuMask, id) && (is_user_bot(id) || !(gPlayerFlags[id] & SH_FLAG_NOAUTOMENU)) ) {
		menuSuperPowers(id, gPlayerMenuOffset[id])
	}

	//Prevents resetHUD from getting called twice in a round
	Assign_BitVar(gNewRoundSpawnMask,id, false_for_macro);

	//Reset this check for the mercyxp system
	Assign_BitVar(gBlockMercyXpMask, id, false_for_macro);

	//Prevents People from going invisible randomly
	set_user_rendering(id)

	//Makes armor system more reliable, also forces armor to reset if survived round
	//Note: might need to call this after forward is sent
	if ( getMaxArmor(id) != 0 && !(id == gXpBounsVIP && (getVipFlags()&VIP_BLOCK_ARMOR)) ) {
		cs_set_user_armor(id, 0, CS_ARMOR_NONE)
	}

	//Let heroes know someone just spawned from a new round
	ExecuteForward(fwd_Spawn, fwdReturn, id, 1)

	return HAM_IGNORED
}
//----------------------------------------------------------------------------------------------
//New Round
public event_HLTV()
{
	gRoundFreeze = true
	gRoundStarted = false

	//Remove all Monster Mod monsters, stops them from attacking during freezetime
	if ( gMonsterModRunning ) {
		new flags, monster = -1
		while ( (monster = engfunc(EngFunc_FindEntityByString, monster, "classname", "func_wall")) != 0 ) {
        		flags = pev(monster, pev_flags)
        		if ( flags & FL_MONSTER ) {
            			set_pev(monster, pev_flags, flags | FL_KILLME)
			}
		}
	}

	//Lets let all the heroes know
	ExecuteForward(fwd_NewRound, fwdReturn)
}
//----------------------------------------------------------------------------------------------
public round_Start()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	gRoundFreeze = false
	gBetweenRounds = false

	set_task(0.1, "roundStartDelay")
}
//----------------------------------------------------------------------------------------------
public roundStartDelay()
{
	for ( new x = 1; x <= gServersMaxPlayers; x++ ) {
		displayPowers(x, true)
		//Prevents People from going invisible randomly
		if ( is_user_alive(x) ) set_user_rendering(x)
	}

	gRoundStarted = true

	//Lets let all the heroes know
	ExecuteForward(fwd_RoundStart, fwdReturn)
}
//----------------------------------------------------------------------------------------------
public round_Restart()
{
	// Round end is not called when round is set to restart, so lets just force it right away.
	round_End()
	gGiveMercyXP = false
}
//----------------------------------------------------------------------------------------------
public round_End()
{
	gBetweenRounds = true

	gGiveMercyXP = false

	new CsTeams:idTeam

	for (new id = 1; id <= gServersMaxPlayers; id++) {

		Assign_BitVar(gNewRoundSpawnMask,id,true_for_macro)

		if ( !is_user_connected(id) ) continue

		idTeam = cs_get_user_team(id)

		if ( idTeam == CS_TEAM_UNASSIGNED ) continue

		Assign_BitVar(gFirstRoundMask, id, false_for_macro)

		// Player must be on a team beyond this point
		// Find if anyone needs mercy xp to avoid the more expenisve check during spawn
		if ( idTeam == CS_TEAM_SPECTATOR ) continue

		if ( !Get_BitVar(gBlockMercyXpMask, id) ) {
			gGiveMercyXP = true
		}
	}

	//Check CVARS for invalid settings
	cvarCheck()

	//Save XP Data
	if ( get_pcvar_num(sh_endroundsave) ) set_task(2.0, "memoryTableWrite")

	//Lets let all the heroes know
	ExecuteForward(fwd_RoundEnd, fwdReturn)
}
//----------------------------------------------------------------------------------------------
public cl_fullupdate(id)
{
	// This blocks "fullupdate" from resetting the HUD and doing bad things to heroes
	if ( is_user_alive(id) ) return PLUGIN_HANDLED

	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public powerKeyDown(id)
{
	if ( !get_pcvar_num(sv_superheros) || !is_user_connected(id) ) return PLUGIN_HANDLED

	// re-entrency check to prevent aliasing muliple powerkeys - currently untested
	//new Float:gametime = get_gametime()
	//if ( gametime - gLastKeydown[id] < 0.2 ) return PLUGIN_HANDLED
	//gLastKeydown[id] = gametime
	
	new cmd[12], whichKey
	read_argv(0, cmd, charsmax(cmd))
	whichKey = str_to_num(cmd[6])

	if ( whichKey > SH_MAXBINDPOWERS || whichKey <= 0 ) return PLUGIN_CONTINUE

	debugMsg(id, 5, "power%d Pressed", whichKey)
	if(is_user_bot(id)){

		server_print("Bot using power? They used power%d!^n",whichKey)
	}
	// Check if player is a VIP
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_POWERKEYS ) {
		sh_sound_deny(id)
		chatMessage(id, _, "VIP's are not allowed to use +power keys")
		return PLUGIN_HANDLED
	}
	if( sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)){

		sh_sound_deny(id)
		return PLUGIN_HANDLED
	}
	// Make sure player isn't stunned or asleep or frozen
	if ( (sh_get_id_bit(id, SH_IS_SLEEPING) || sh_get_id_bit(id, SH_IS_FROZEN) || (gPlayerStunTimer[id] > 0))  ) {
		sh_sound_deny(id)
		return PLUGIN_HANDLED
	}

	// Make sure there is a power bound to this key!
	if ( whichKey > gPlayerBinds[id][0] ) {
		sh_sound_deny(id)
		return PLUGIN_HANDLED
	}

	new heroIndex = gPlayerBinds[id][whichKey]
	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return PLUGIN_HANDLED

	//Make sure they are not already using this keydown
	if (gInPowerDown[id][whichKey]) return PLUGIN_HANDLED
	gInPowerDown[id][whichKey] = true

	if ( sh_get_user_has_hero(id, heroIndex) ) {

		ExecuteForward(fwd_HeroKey, fwdReturn, id, heroIndex, SH_KEYDOWN)

	}

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public powerKeyUp(id)
{
	if ( !get_pcvar_num(sv_superheros) || !is_user_connected(id) ) return PLUGIN_HANDLED

	new cmd[12], whichKey
	read_argv(0, cmd, charsmax(cmd))
	whichKey = str_to_num(cmd[6])

	if ( whichKey > SH_MAXBINDPOWERS || whichKey <= 0 ) return PLUGIN_CONTINUE

	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_POWERKEYS ) return PLUGIN_HANDLED

	// Make sure player isn't stunned (unless they were in keydown when stunned (or slept (or frozen!)))
	if ( (sh_get_id_bit(id, SH_IS_SLEEPING) || sh_get_id_bit(id, SH_IS_FROZEN) || (gPlayerStunTimer[id] > 0)) && !gInPowerDown[id][whichKey] )  return PLUGIN_HANDLED

	//Set this key as NOT in use anymore
	gInPowerDown[id][whichKey] = false

	debugMsg(id, 5, "power%d Released", whichKey)

	// Make sure there is a power bound to this key!
	if ( whichKey > gPlayerBinds[id][0] ) return PLUGIN_HANDLED

	new heroIndex = gPlayerBinds[id][whichKey]
	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return PLUGIN_HANDLED

	if ( sh_get_user_has_hero(id, heroIndex) ) {

		ExecuteForward(fwd_HeroKey, fwdReturn, id, heroIndex, SH_KEYUP)

	}

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public event_CurWeapon(id)
{
	// Change Weapon gets called  even when a player fires a weapon
	// To avoid spamming - set speed only when weapon is not the current weapon
	// Changing Weapons Resets the User speed!

	if ( !get_pcvar_num(sv_superheros) || !is_user_alive(id) ) return

	new weaponid = read_data(2)

	if ( gCurrentWeapon[id] != weaponid ) {
		gCurrentWeapon[id] = weaponid
		setSpeedPowers(id, false)
		//setGravityPowers(id)
	}
}
//----------------------------------------------------------------------------------------------
public event_SetFOV(id)
{
	// Sniper rifle scoping can reset user speed lets fix that

	if ( !get_pcvar_num(sv_superheros) || !is_user_alive(id) ) return

	new fov = read_data(1)

	if ( gCurrentFOV[id] != fov ) {
		gCurrentFOV[id] = fov

		switch(gCurrentWeapon[id]) {
			// Only need to check speed for sniper rifles
			case  CSW_SCOUT, CSW_SG550, CSW_AWP, CSW_G3SG1: {
				setSpeedPowers(id, false)
			}
		}
	}
}
//----------------------------------------------------------------------------------------------
public setPowers(id)
{
	if ( !is_user_alive(id) ) return

	setSpeedPowers(id, false)
	setArmorPowers(id)
	setGravityPowers(id)
	setHealthPowers(id)
}
//----------------------------------------------------------------------------------------------
//native sh_reset_max_speed(id)
public _sh_reset_max_speed()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new id = get_param(1)

	if ( !is_user_alive(id) ) return

	setSpeedPowers(id, true)
}
//----------------------------------------------------------------------------------------------
setSpeedPowers(id, bool:checkDefault)
{
	if ( !get_pcvar_num(sv_superheros) ) return
	if ( !is_user_alive(id) || gRoundFreeze || Get_BitVar(gReadXPNextRoundMask, id) ) return

	if ( gPlayerStunTimer[id] > 0 ) {
		static Float:stunSpeed;
		stunSpeed = gPlayerStunSpeed[id]
		engfunc(EngFunc_SetClientMaxspeed,id, gPlayerStunSpeed[id])
		debugMsg(id, 5, "Setting Stun Speed To %f", stunSpeed)
		return
	}

	static currentWeapon,
			Float:oldSpeed,
			Float:newSpeed;
			
	currentWeapon = gCurrentWeapon[id]
	oldSpeed = get_user_maxspeed(id)
	newSpeed = getMaxSpeed(id, currentWeapon)

	debugMsg(id, 10, "Checking Speeds - Old: %f - New: %f", oldSpeed, newSpeed)

	// OK SET THE SPEED
	if ( newSpeed != oldSpeed ) {
		switch(newSpeed) {
			case -1.0: {
				if ( checkDefault ) {
					if ( id == gXpBounsVIP ) {
						//Still need to check this because vip speed may not be blocked
						//and user may not have a hero with current weapon speed 
						engfunc(EngFunc_SetClientMaxspeed,id, 227.0)
					}
					else {
						// Set default weapon speed
						// Do not need to check for scoped sniper rifles as getMaxSpeed will
						// return that value since heroes can not effect scoped sniper rifles.
						engfunc(EngFunc_SetClientMaxspeed,id, sh_get_weapon_speed(currentWeapon))
					}
				}
			}
			default: {
				engfunc(EngFunc_SetClientMaxspeed,id, newSpeed)
				debugMsg(id, 5, "Setting Speed To %f", newSpeed)
			}
		}
	}
}
//----------------------------------------------------------------------------------------------
setHealthPowers(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return
	if ( !is_user_alive(id) || Get_BitVar(gReadXPNextRoundMask, id)) return

	new oldHealth = get_user_health(id)
	new newHealth = getMaxHealth(id)

	// Can't get health in the middle of a round UNLESS you didn't get shot...
	
	// Other plugins might use this, even maps
	if(sh_get_player_has_hero_prop(id,SH_HEALTH_CAP_HERO)){
		if ( oldHealth > newHealth){
			debugMsg(id, 5, "Setting Health to %d", newHealth)
			set_user_health(id, newHealth)
			return
		}
	}
	if ( oldHealth < newHealth && oldHealth >= 100 ) {
		debugMsg(id, 5, "Setting Health to %d", newHealth)
		set_user_health(id, newHealth)
	}
}
//----------------------------------------------------------------------------------------------
public msg_Health(msgid, dest, id)
{
	// Run even when mod is off, not a big deal
	if ( !is_user_alive(id) ) return

	// Fixes bug with health multiples of 256 showing 0 HP on HUD causes keys to be reversed
	static hp
	hp = get_msg_arg_int(1)

	if ( hp % 256 == 0 ) {
		set_msg_arg_int(1, ARG_BYTE, ++hp)
	}
}
//----------------------------------------------------------------------------------------------
setArmorPowers(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return
	if ( !is_user_alive(id) || Get_BitVar(gReadXPNextRoundMask, id)) return

	new CsArmorType:armorType
	new oldArmor = cs_get_user_armor(id, armorType)
	new newArmor = getMaxArmor(id)

	// Little check for armor system
	if ( oldArmor != 0 || oldArmor >= newArmor ) return

	// Set the armor to the correct value
	cs_set_user_armor(id, newArmor, CS_ARMOR_VESTHELM)

	debugMsg(id, 5, "Setting Armor to %d", newArmor)
}
//----------------------------------------------------------------------------------------------
//native sh_reset_min_gravity(id)
public _sh_reset_min_gravity()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new id = get_param(1)

	if ( !is_user_alive(id) ) return

	resetMinGravity(id)
}
//----------------------------------------------------------------------------------------------
resetMinGravity(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return

	if ( !is_user_alive(id) ) return

	new Float:newGravity = getMinGravity(id)
	if ( get_user_gravity(id) != newGravity ) {
		// Set to 1.0 or the next lowest Gravity
		set_user_gravity(id, newGravity)
	}
}
//----------------------------------------------------------------------------------------------
setGravityPowers(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return
	if ( !is_user_alive(id) || gRoundFreeze || Get_BitVar(gReadXPNextRoundMask, id)) return

	new Float:oldGravity = 1.0
	new Float:newGravity = getMinGravity(id)

	if ( oldGravity != newGravity ) {
		debugMsg(id, 5, "Setting Gravity to %f", newGravity)
		set_user_gravity(id, newGravity)
	}
}
//----------------------------------------------------------------------------------------------
public msg_StatusText()
{
	if ( !get_pcvar_num(sv_superheros) ) return PLUGIN_CONTINUE

	// Block sending StatusText sent by engine
	// Stops name from overwriting StatusText set by plugin
	// Will not block StatusText sent by plugin
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
writeStatusMessage(id, const message[256])
{
	/*// Crash Check, bots will crash server is message sent to them
	if ( !is_user_connected(id) || is_user_bot(id) ) return
	*/
	if ( !is_user_connected(id)) return

	if(is_user_bot(id)){
		return
	}
	// Message is a max of 64 characters including null terminator
	// Place in unreliable stream, not a necessary message
	if(HUDSYNC_MODE<=0){
		message_begin(MSG_ONE_UNRELIABLE, gmsgStatusText, _, id)
		write_byte(0)
		write_string(message)
		message_end()
		return
	}
	
	show_powers_hud_sync_mode(id, message)

}
show_powers_hud_sync_mode(id, const message[256]){

	static the_color_for_fx[4]

	static p_Hide_hud_here = 0;

	p_Hide_hud_here = get_pdata_int(id,m_iHideHUD,XO_PLAYER)
	
	set_pdata_int(id,m_iHideHUD,p_Hide_hud_here|HIDEHUD_HEALTH,XO_PLAYER)

	for(new i=0; i< ((sizeof the_color_for_fx)-1); i++){

		the_color_for_fx[i] = LineColors[the_color_const_to_use_fx][i]
	}
	the_color_for_fx[3] = 100

	set_hudmessage(LineColors[the_color_const_to_use_main][0],
					LineColors[the_color_const_to_use_main][1],
					LineColors[the_color_const_to_use_main][2],
					the_hud_sync_mode_xpos,
					the_hud_sync_mode_ypos,
					the_hud_sync_mode_fx_type,
					the_hud_sync_mode_fx_time,
					MAIN_TIMER_PERIOD,
					_,_,_,
					the_hud_sync_mode_alpha,
					the_color_for_fx)

	ShowSyncHudMsg(id,gStatusMessageHudSyncMsg,"%s",message)

}
//----------------------------------------------------------------------------------------------
displayPowers(id, bool:setThePowers)
{
	if ( !get_pcvar_num(sv_superheros) || !is_user_connected(id) ) return

	// To avoid recursion - displayPowers will call clearPowers<->Display Power Loop if we don't check for player powers
	if ( Get_BitVar(gIsPowerBannedMask, id)) {
		clearAllPowers(id, false) // Avoids Recursion with false
		writeStatusMessage(id, "[SH] You are banned from using powers")
		return
	}
	else if ( Get_BitVar(gReadXPNextRoundMask, id) ) {
		debugMsg(id, 5, "XP will load next round")
		writeStatusMessage(id, "[SH] Your XP will be loaded next round")
		return
	}

	debugMsg(id, 5, "Displaying and Setting Powers")

	// OK Test What Level this Fool is
	testLevel(id)

	static message[256], temp[256]
	static heroIndex, MaxBinds, bind_count, playerLevel, playerpowercount
	new menuid, mkeys

	bind_count = 0
	playerLevel = gPlayerLevel[id]

	if ( playerLevel < gNumLevels ) {
		formatex(message, charsmax(message), "LVL:%d/%d XP:(%d/%d)", playerLevel, gNumLevels, gPlayerXP[id], gXPLevel[playerLevel+1])
	}
	else {
		formatex(message, charsmax(message), "LVL:%d/%d XP:(%d)", playerLevel, gNumLevels, gPlayerXP[id])
	}

	//Resets All Bind assignments
	MaxBinds = min(get_pcvar_num(sh_maxbinds), SH_MAXBINDPOWERS)
	for ( new x = 1; x <= MaxBinds; x++ ) {
		gPlayerBinds[id][x] = -1
	}

	playerpowercount = getPowerCount(id)

	for ( new x = 1; x <= gNumLevels && x <= playerpowercount; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			// 2 types of heroes - auto heroes and bound heroes...
			

			if ( gSuperHeros[heroIndex][requiresKeys] ) {
				bind_count++
				if (bind_count <= 3) {
					if ( message[0] != '^0') add(message, charsmax(message), " ")
					formatex(temp, charsmax(temp), "%d=%s", bind_count, gSuperHeros[heroIndex])
					add(message, charsmax(message), temp)
				}
				// Make sure this players keys are bound correctly
				if ( bind_count <= get_pcvar_num(sh_maxbinds) && bind_count <= SH_MAXBINDPOWERS ) {
					gPlayerBinds[id][bind_count] = heroIndex
					gPlayerBinds[id][0] = bind_count
				}
				else {
					clearPower(id, x)
				}
			}
		}
	}

	if ( is_user_alive(id) ) {
		writeStatusMessage(id, message)
		if ( setThePowers ) set_task(0.6, "setPowers", id)
	}

	// Update menu incase already in menu and levels changed
	// or user is no longer in menu
	get_user_menu(id, menuid, mkeys)
	if ( menuid != gMenuID ) {
		Assign_BitVar(gInMenuMask, id, false_for_macro); 
	}
	else {
		menuSuperPowers(id, gPlayerMenuOffset[id])
	}
}
//----------------------------------------------------------------------------------------------
//This function is the ONLY way this plugin should add/subtract XP to a player
//There are checks to prevent overflowing
//To take XP away just send the function a negative (-) number
localAddXP(id, xp)
{
	
	new playerXP = gPlayerXP[id]
	new newTotal = playerXP + xp
	
	if ( xp > 0 && newTotal < playerXP ) {
		// Max possible signed 32bit int
		gPlayerXP[id] = 2147483647
	}
	else if ( xp < 0 && (newTotal < -1000000 || newTotal > playerXP) ) {
		gPlayerXP[id] = -1000000
	}
	else {
		if(is_user_bot(id)){
			if(gPlayerLevel[id]>gBotsMaxLevel){
			
				sh_set_user_lvl(id,gBotsMaxLevel)
				return;
			}
			else if(gPlayerLevel[id]<gBotsMinLevel){
			
				sh_set_user_lvl(id,gBotsMinLevel)
				return;
			}
	
	
	
		}
		gPlayerXP[id] = newTotal
	}
}
//----------------------------------------------------------------------------------------------
//native sh_add_kill_xp(id, victim, Float:multiplier = 1.0)
public _sh_add_kill_xp()
{
	new id = get_param(1)
	new victim = get_param(2)

	// Stupid check - but checking prevents crashes
	if ( id < 1 || id > gServersMaxPlayers || victim < 1 || victim > gServersMaxPlayers ) return

	if(is_user_bot(id)&&!gBotsEarnXP) return

	new xp_to_add=floatround(gXPGiven[gPlayerLevel[victim]] * get_param_f(3))
	localAddXP(id, xp_to_add)
}
//----------------------------------------------------------------------------------------------
//native sh_set_hero_dmgmult(heroID, pcvarDamage, const weaponID = 0)
public _sh_set_hero_dmgmult()
{
	new heroIndex = get_param(1)

	if ( heroIndex < 0 || heroIndex >= gSuperHeroCount ) return

	new pcvarDamageMult = get_param(2)
	new weaponID = get_param(3)

	debugMsg(0, 3, "Set Damage Multiplier -> HeroID: %d - Multiplier: %d - Weapon: %d", heroIndex, get_pcvar_num(pcvarDamageMult), weaponID)

	gHeroMaxDamageMult[heroIndex][weaponID] = pcvarDamageMult // pCVAR expected!
}
//----------------------------------------------------------------------------------------------
Float:getMaxDamageMult(id, weaponID)
{
	if ( id == gXpBounsVIP && getVipFlags() & VIP_BLOCK_EXTRADMG ) return 1.0

	static Float:returnDmgMult, x
	static playerpowercount, heroIndex, heroDmgMultPointer
	returnDmgMult = 1.0
	playerpowercount = getPowerCount(id)

	for ( x = 1; x <= playerpowercount; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			// Check hero for All weapons wildcard first
			heroDmgMultPointer = gHeroMaxDamageMult[heroIndex][0]
			if ( !heroDmgMultPointer ) {
				// Check hero for weapon that was passed in
				heroDmgMultPointer = gHeroMaxDamageMult[heroIndex][weaponID]

				if ( !heroDmgMultPointer ) continue
			}

			returnDmgMult = max_macro(returnDmgMult, get_pcvar_float(heroDmgMultPointer))
		}
	}

	return returnDmgMult
}
//----------------------------------------------------------------------------------------------
public ham_TakeDamage_Pre(victim, inflictor, attacker, Float:damage, damagebits)
{
	if ( damage <= 0.0 ) return HAM_IGNORED
	if ( !is_user_connected(attacker) || !is_user_alive(victim) ) return HAM_IGNORED
	//if ( victim != attacker && cs_get_user_team(victim) == cs_get_user_team(attacker) && !get_pcvar_num(sh_ffa) ) return HAM_IGNORED
	if ( attacker == gXpBounsVIP && getVipFlags() & VIP_BLOCK_EXTRADMG ) return HAM_IGNORED

	new weaponID
	if ( damagebits & (1<<24) )
	{
		weaponID = CSW_HEGRENADE
	}
	else if ( damagebits & DMG_BULLET && inflictor == attacker )
	{
		//includes knife and any other weapon
		weaponID = get_user_weapon(attacker)
	}

	//Damage not from a CS weapon
	if ( !weaponID ) return HAM_IGNORED

	new Float:dmgmult = getMaxDamageMult(attacker, weaponID)

	//Damage is not increased damage
	if ( dmgmult <= 1.0 ) return HAM_IGNORED

	SetHamParamFloat(4, (damage * dmgmult))

	return HAM_HANDLED
}
//----------------------------------------------------------------------------------------------

/*

	damage could not be done: result of this will be < -20

	Damage dealt to opponent with godmode: result of this will be >= -19 and < -17

	Damage dealt to opponent that blocked with damage forward: result of this will be >= -17 and < -15 

	Damage becomes zero before application!! >= -15 and < -13
	
	tried to kill teamate without friendly fire turned on: -13

	tried to hurt teamate without friendly fire turned on: -12

	Damage killed opponent: result of this will be > -12 and <= -10

	Damage was dealt and did NOT kill opponent: the result of this will be the final damage dealt! (> 0)

*/

/*

	enum sh_extra_damage_result{

		SH_DMG_RESULT_VICTIM_IS_DEAD = -30,
		SH_DMG_RESULT_ATTACKER_NOT_CONNECTED = -27,
		SH_DMG_RESULT_VICTIM_IS_IMMUNE_VIP = -25,
		SH_DMG_RESULT_VICTIM_IS_IN_GODMODE = -19,
		SH_DMG_RESULT_DMG_BLOCKED_BY_PRE_FWD = -17,
		SH_DMG_RESULT_ZERO_DMG = -15,
		SH_DMG_RESULT_TEAMATE_NO_FF_NOT_DEAD = -13,
		SH_DMG_RESULT_TEAMATE_NO_FF_NOT_HURT = -12,
		SH_DMG_RESULT_DMG_KILLED_OPPONENT = -11




	}
*/

public sh_extra_damage_result:_sh_extra_damage()
{
	static victim; victim = get_param(1)

	if ( !is_user_alive(victim) ){
		
		return SH_DMG_RESULT_VICTIM_IS_DEAD
	
	}
	static attacker; attacker = get_param(2)

	if ( !is_user_connected(attacker) ){

		return SH_DMG_RESULT_ATTACKER_NOT_CONNECTED
	}

	if ( attacker == gXpBounsVIP && getVipFlags() & VIP_BLOCK_EXTRADMG ){
		
		return SH_DMG_RESULT_VICTIM_IS_IMMUNE_VIP
	
	}
	if( get_user_godmode(victim)){

		return SH_DMG_RESULT_VICTIM_IS_IN_GODMODE
	}
	static damage_after,
			my_hitpoint_enum:bodypart,
			sh_damage_mode:mode,
			sh_extra_damage_flags:sh_extra_dmg_flags,
			bool:dmgStun,
			bool:dmgFFmsg,
			bool:make_hurt_sound,
			bool:create_punch_angle,
			dmg_type,
			sh_thrash_brat_dmg_type:thrashbrat_dmg_type,
			custom_wpn_id,
			Float:punch_angle_multiplier;
			

			

	damage_after = get_param(3)

	damage_after = max_macro(0,damage_after)

	if(damage_after <= 0){
		
		return SH_DMG_RESULT_ZERO_DMG
		
	}
	static Float:flArmor; flArmor = 0.0

	static wpnDescription[32]


	bodypart = my_hitpoint_enum:get_param(4)
	mode = sh_damage_mode:get_param(5)
	sh_extra_dmg_flags = sh_extra_damage_flags:get_param(6)

	dmgStun= bool:(sh_extra_dmg_flags & SH_EXTRA_DMG_FLAG_STUN),
	dmgFFmsg = bool:(sh_extra_dmg_flags & SH_EXTRA_DMG_FLAG_dmgFFmsg);

	make_hurt_sound = bool:(sh_extra_dmg_flags & SH_EXTRA_DMG_FLAG_hurt_sound);

	create_punch_angle = bool:(sh_extra_dmg_flags & SH_EXTRA_DMG_FLAG_punch_angle);


	static Float:dmgOrigin[3]
	get_array_f(7, dmgOrigin, 3)
	punch_angle_multiplier = get_param_f(8)
	dmg_type=get_param(9)
	thrashbrat_dmg_type=sh_thrash_brat_dmg_type:get_param(10)
	custom_wpn_id=get_param(11)

	static Float:vic_origin[3],
			Float:attacker_origin[3],
			damage_gore_threshold;

	custom_wpn_id = (is_valid_custom_dmg_source(custom_wpn_id))?custom_wpn_id:generic_weapon_id


				
	xmod_get_wpnlogname(custom_wpn_id,wpnDescription,charsmax(wpnDescription))



	
	/*
		this damage cannot be blocked!
	*/
	new passed_preparedWpnDmgOriginIntPre,
		passed_preparedWpnDmgOriginIntPost
	
	if((thrashbrat_dmg_type != SH_NEW_DMG_HEALTH_SET)){

		static passed_victim,
			passed_attacker,
			passed_damage_after,
			my_hitpoint_enum:passed_bodypart,
			sh_damage_mode:passed_mode,
			sh_extra_damage_flags:passed_sh_extra_dmg_flags,
			passed_dmg_type,
			sh_thrash_brat_dmg_type:passed_thrashbrat_dmg_type,
			passed_custom_wpn_id,
			Float:passed_punch_angle_multiplier;
			
		passed_victim = victim;
		passed_attacker = attacker;
		passed_damage_after = damage_after;
		passed_bodypart = bodypart;
		passed_mode = mode;
		passed_sh_extra_dmg_flags = sh_extra_dmg_flags;
		passed_dmg_type = dmg_type;
		passed_thrashbrat_dmg_type= thrashbrat_dmg_type;
		passed_custom_wpn_id = custom_wpn_id;
		passed_punch_angle_multiplier = punch_angle_multiplier
		
		static Float:passed_dmgOrigin[3];

		passed_dmgOrigin[0] = dmgOrigin[0]
		passed_dmgOrigin[1] = dmgOrigin[1]
		passed_dmgOrigin[2] = dmgOrigin[2]
		


		passed_preparedWpnDmgOriginIntPre=PrepareArray(_:passed_dmgOrigin,3,1)

		static dmg_fwd_ret_id:the_dmg_return_value;
		
		the_dmg_return_value =DMG_FWD_PASS

		static bool:values_should_change = false;

		values_should_change = false

		if (!ExecuteForward(fwd_ShDamagePre, 
						the_dmg_return_value,
						passed_victim,
						passed_attacker,
						passed_damage_after,
						passed_bodypart,
						passed_mode,
						passed_sh_extra_dmg_flags,
						passed_preparedWpnDmgOriginIntPre,
						passed_punch_angle_multiplier,
						passed_dmg_type,
						passed_thrashbrat_dmg_type,
						passed_custom_wpn_id,
						values_should_change)){
			
			server_print("Sh damage forward pre execute error.");
		}

		if((the_dmg_return_value==DMG_FWD_BLOCK)){

			return SH_DMG_RESULT_DMG_BLOCKED_BY_PRE_FWD
		}
		else if(values_should_change){
			
			damage_after = passed_damage_after
			victim = passed_victim;
			attacker = passed_attacker;
			bodypart = passed_bodypart;
			mode = passed_mode;
			sh_extra_dmg_flags = passed_sh_extra_dmg_flags;
			dmg_type = passed_dmg_type;
			dmgOrigin[0] = passed_dmgOrigin[0]
			dmgOrigin[1] = passed_dmgOrigin[1]
			dmgOrigin[2] = passed_dmgOrigin[2]
			punch_angle_multiplier = passed_punch_angle_multiplier

		}
	}
	static health,
		 CsArmorType:armorType,
		plrArmor;
		
	plrArmor = cs_get_user_armor(victim, armorType)

	health = get_user_health(victim)

	if ( mode == SH_DMG_KILL ) {
		damage_after = (health +1)
	}
	else {

		if(damage_after <= 0){
		
			return SH_DMG_RESULT_ZERO_DMG
			
		}
		// *** Damage calculation due to armor from: multiplayer/dlls/player.cpp ***
		// *** Note: this is not exactly CS damage method because we do not have that sdk ***
		static Float:flDamage,
			Float:flNewDamage;

		flDamage = float(damage_after)

		
		flNewDamage = flDamage * SH_ARMOR_RATIO
		flArmor = (flDamage - flNewDamage) * SH_ARMOR_BONUS

		// Does this use more armor than we have figured for?
		if ( flArmor > float(plrArmor) ) {
			flArmor = float(plrArmor) * ( 1 / SH_ARMOR_BONUS )
			flNewDamage = flDamage - flArmor
			plrArmor = 0
		}
		else {
			plrArmor = floatround(plrArmor - flArmor)
		}

		if ( mode == SH_DMG_NORM ){
			damage_after = floatround(flNewDamage)
		}
		//*** End of damage-armor calculations ***
	}

	static newHealth,
			FFon,
			freeforall,
			CsTeams:victimTeam,
			CsTeams:attackerTeam;

	newHealth = health - damage_after
	FFon = get_pcvar_num(mp_friendlyfire)
	freeforall = get_pcvar_num(sh_ffa)
	victimTeam = cs_get_user_team(victim)
	attackerTeam = cs_get_user_team(attacker)


	if ( newHealth < 1 ) {
		new bool:kill = false
		new attackerFrags = get_user_frags(attacker)
		new attackerMoney = cs_get_user_money(attacker)

		if ( victim == attacker ) {
			kill = true
		}
		else if ( victimTeam != attackerTeam || ( FFon && freeforall ) ) {
			kill = true
			new headshot=(bodypart==MY_HIT_HEAD)
			new Float:hsmult = get_pcvar_float(sh_hsmult)
			new xp_to_add=( (headshot && (hsmult > 1.0)))?floatround(gXPGiven[gPlayerLevel[victim]] * hsmult):gXPGiven[gPlayerLevel[victim]]
			localAddXP(attacker, xp_to_add)
			
			if (!ExecuteForward(fwd_ShXpPost, fwdReturn, attacker,xp_to_add,XP_KILL_XP)){
				server_print("Sh xp forward execute error.");
			}
			set_user_frags(attacker, ++attackerFrags)

			// Frag gives $300, make sure not to go over max
			if ( attackerMoney < 16000 ) {
				new money = min_macro((attackerMoney + 300), 16000)
				cs_set_user_money(attacker, money, 1)
			}
		}
		else if ( FFon ) {
			kill = true

			localAddXP(attacker, -gXPGiven[gPlayerLevel[attacker]])

			Assign_BitVar(gBlockMercyXpMask, attacker, true_for_macro);

			set_user_frags(attacker, --attackerFrags)

			client_print(attacker, print_center, "You killed a teammate")

			// Teamkill removes $3300, make sure not to go under min
			if ( attackerMoney > 0 ) {
				new money = max_macro((attackerMoney - 3300), 0)
				cs_set_user_money(attacker, money, 1)
			}
		}

		if ( !kill ){
			return SH_DMG_RESULT_TEAMATE_NO_FF_NOT_DEAD
		}

		// Kill the victim and block the message
		set_msg_block(gmsgScoreInfo, BLOCK_ONCE)


		gXrtaDmgClientKill = true
		gXtraDmgCustomWpnID = custom_wpn_id
		gXrtaDmgAttacker = attacker
		gXrtaDmgBodypart = bodypart
		// Kill the victim
		// pev_dmg_inflictor not set becase this will be self even if we did set it
		
		dllfunc(DLLFunc_ClientKill, victim)

		gXrtaDmgClientKill = false

		// Log the Kill
		logKill(attacker, victim, wpnDescription,damage_after,bodypart,custom_wpn_id)
		

		// Make camera turn toward attacker on death, thx Emp`
		set_pev(victim, pev_iuser3, attacker)


		// ClientKill removes a frag, give it back if not self inflicted
		new victimFrags = get_user_frags(victim)
		if ( victim != attacker ) {
			set_user_frags(victim, ++victimFrags)

			// Update attacker's statustext since his xp changed

			// Update victims scoreboard with correct info
			message_begin(MSG_ALL, gmsgScoreInfo)
			write_byte(victim)
			write_short(victimFrags)
			write_short(cs_get_user_deaths(victim))
			write_short(0)
			write_short(_:victimTeam)
			message_end()
		}
		static victim_name[128],
			attacker_name[128];


		get_user_name(victim,victim_name,charsmax(victim_name))
		get_user_name(attacker,attacker_name,charsmax(attacker_name))
		
		if ( Get_BitVar(gHasAnubisMask, attacker) && get_pcvar_num(sh_anubisdmg_check) && victim != attacker ) {
			set_hudmessage(0, 100, 200, -1.0, 0.55, 2, 0.1, 2.0, 0.02, 0.02, -1)
			ShowSyncHudMsg(attacker, gMsgSync1, "%d", damage_after)
			sh_chat_message(attacker, -1, "You killed: %s with: %d dmg using: %s",victim_name,damage_after,wpnDescription)
		}

		if ( Get_BitVar(gHasAnubisMask, victim) && get_pcvar_num(sh_anubisdmg_check) ) {
			set_hudmessage(200, 0, 0, -1.0, 0.48, 2, 0.1, 2.0, 0.02, 0.02, -1)
			ShowSyncHudMsg(victim, gMsgSync1, "%d", damage_after)
			sh_chat_message(victim, -1, "You were killed by: %s with: %d dmg using: %s",attacker_name,damage_after,wpnDescription)
		}

		// Update killers scoreboard with new info
		message_begin(MSG_ALL, gmsgScoreInfo)
		write_byte(attacker)
		write_short(attackerFrags)
		write_short(cs_get_user_deaths(attacker))
		write_short(0)
		write_short(_:attackerTeam)
		message_end()
		
		
		if ( dmgOrigin[0] == 0.0 && dmgOrigin[1] == 0.0 && dmgOrigin[2] == 0.0 ) {
			// Damage origin is attacker
			pev(attacker, pev_origin, dmgOrigin)
		}

		damage_gore_threshold = get_param(12)

		static bool:gore_enabled_here,
				gore_threshold_threshold_here,
				newHealthHere

		
		/*
		
			we know that "newHealth" it is non positive
		
		*/

		newHealthHere = abs_macro(newHealth)

		gore_enabled_here = bool:( cvar_val(num, sh_gore_enabled ) > 0 )

		gore_threshold_threshold_here = cvar_val(num, sh_damage_minimum_gore_threshold)


		if(DEBUG){

			server_print(
				
	"We got a kill... Will we gore?!^nGore threshold here: %d^nVictim health (should be negative) %d^nabsolute value of victim health: %d^nIs gore enabled? %s^nHow high does gore threshold need to be at least? %d^n",
														damage_gore_threshold,
														newHealth,
														newHealthHere,
														gore_enabled_here?"Yes!":"No...",
														gore_threshold_threshold_here)
		}

		if( (( damage_gore_threshold > 0 ) &&( (damage_gore_threshold>=gore_threshold_threshold_here) || (gore_threshold_threshold_here<=0))) && (newHealthHere > damage_gore_threshold) && ( gore_enabled_here) ){
			
			pev(attacker,pev_origin,attacker_origin)
			
			pev(victim,pev_origin,vic_origin)

			static vic_i_origin[3]

			blood_spray(vic_origin,4)
			
			FVecIVec(vic_origin,vic_i_origin)

			fx_blood_large(vic_i_origin,2)
			
			gross_kill_gibs_fx(victim,vic_origin,attacker_origin)


		} 

		return SH_DMG_RESULT_DMG_KILLED_OPPONENT
	}
	else 
	{
		new bool:hurt = false
		if ( victimTeam != attackerTeam || victim == attacker || ( FFon && freeforall ) ) {
			hurt = true
		}
		else if ( FFon ) {
			hurt = true
			if ( dmgFFmsg) {
				static name[32]
				get_user_name(attacker, name, charsmax(name))
				client_print(0, print_chat, "%s attacked a teammate", name)
			}
		}

		if ( !hurt ){
			return SH_DMG_RESULT_TEAMATE_NO_FF_NOT_HURT
		}

		if ( Get_BitVar(gHasAnubisMask, attacker)  && get_pcvar_num(sh_anubisdmg_check) && victim != attacker ) {
			set_hudmessage(0, 100, 200, -1.0, 0.55, 2, 0.1, 2.0, 0.02, 0.02, -1)
			ShowSyncHudMsg(attacker, gMsgSync2, "%d", damage_after)
		}

		if ( Get_BitVar(gHasAnubisMask, victim) && get_pcvar_num(sh_anubisdmg_check) ) {
			set_hudmessage(200, 0, 0, -1.0, 0.48, 2, 0.1, 2.0, 0.02, 0.02, -1)
			ShowSyncHudMsg(victim, gMsgSync2, "%d", damage_after)
		}
		
		
		// External plugins might use this
		// This should be set to the entity that caused the
		// damage, but lets just set it to attacker for now
		set_pev(victim, pev_dmg_inflictor, attacker)

		set_user_health(victim, newHealth)

		cs_set_user_armor(victim, plrArmor, armorType)

		// Slow down from damage, does not effect z vector
		if ( dmgStun && (pev(victim, pev_movetype) & MOVETYPE_WALK) ) {

			// Fake a slowdown from damage
			// Method needs improvement can not find how cs does it
			// possibly use a sh_get_velocity type of method adding to current velocity
			static Float:velocity[3]
			pev(victim, pev_velocity, velocity)
			velocity[0] = 0.0
			velocity[1] = 0.0
			// Keep [2] the same as current velocity
			set_pev(victim, pev_velocity, velocity)
		}

		
		if ( dmgOrigin[0] == 0.0 && dmgOrigin[1] == 0.0 && dmgOrigin[2] == 0.0 ) {
			// Damage origin is attacker
			pev(attacker, pev_origin, dmgOrigin)
		}
		static dmg_save;
		
		dmg_save= floatround(flArmor)
		// Damage message for showing damage bits only
		message_begin(MSG_ONE_UNRELIABLE, gmsgDamage, _, victim)
		write_byte(dmg_save)		// dmg_save
		write_byte(damage_after)	// dmg_take
		write_long(dmg_type)	// visibleDamageBits
		engfunc(EngFunc_WriteCoord, dmgOrigin[0])	// damageOrigin.x
		engfunc(EngFunc_WriteCoord, dmgOrigin[1])	// damageOrigin.y
		engfunc(EngFunc_WriteCoord, dmgOrigin[2])	// damageOrigin.z
		message_end()
		
		if(make_hurt_sound){
		
			emit_sound(victim, CHAN_BODY, "player/pl_pain2.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		
		}
		if(create_punch_angle){
			
			static Float:tmp_punch_angle[3],
					Float:damage_clamped_constant_thing,
					Float:damage_ratio = 1.0,
					Float:actual_punch_angle = 1.0
			
			damage_clamped_constant_thing = clamp_macro(float(damage_after),min_damage_for_punch_angle,max_damage_for_punch_angle);

			damage_ratio = (damage_clamped_constant_thing/max_damage_for_punch_angle)

			actual_punch_angle = (min_punch_angle 
												+
										(
											(max_punch_angle - min_punch_angle)

														*
											
											clamp_macro(damage_ratio,0.01,0.99)
										)
								) * punch_angle_multiplier

			pev(victim,pev_punchangle, tmp_punch_angle)
			
			if(PT2_DEBUG){

				server_print("We will create punch angle!^n It is like this at the beginning:^n")

				print_vector(tmp_punch_angle)
			}
			tmp_punch_angle[0] -= actual_punch_angle

			if(PT2_DEBUG){

				server_print("We will create punch angle!^n It is like this at the end:^n")

				print_vector(tmp_punch_angle)
			}
			set_pev(victim, pev_punchangle,tmp_punch_angle)


		}
		passed_preparedWpnDmgOriginIntPost=PrepareArray(_:dmgOrigin,3)

		(thrashbrat_dmg_type != SH_NEW_DMG_HEALTH_SET)?

		(
		(!ExecuteForward(fwd_ShDamagePost, 
						fwdReturn, 
						victim,
						attacker,
						damage_after,
						bodypart,
						mode,
						sh_extra_dmg_flags,
						passed_preparedWpnDmgOriginIntPost,
						punch_angle_multiplier,
						dmg_type,
						thrashbrat_dmg_type,
						custom_wpn_id))?
						
		(server_print("Sh damage forward post execute error.")):
		logHit(attacker, victim, wpnDescription,damage_after, floatround(flArmor),bodypart,custom_wpn_id,thrashbrat_dmg_type))
							:
		(logHit(attacker, victim, wpnDescription,damage_after, floatround(flArmor),bodypart,custom_wpn_id,thrashbrat_dmg_type))
		
		
		return sh_extra_damage_result:damage_after
		

	}
}

/*
This is the format:

//L 05/22/2026 - 13:11:15: "Maria chupa-beatas<263><BOT><CT>" attacked "LoveBleedingBubble<265><BOT><TERRORIST>" with "deagle" (damage "117") (damage_armor "19") (health "-68") (armor "252")


*/

logHit(id, victim, const weaponDescription[32], damage_after, armor_damage,my_hitpoint_enum:bodypart,wpnid, sh_thrash_brat_dmg_type:thrashbrat_dmg_type)
{
	/* I made this switchable.

		It generates.
		A
		LOT
		Of logs
		Specially with victim and poison damage and such 
	*/
		
	
	// Log This Hit
	if((damage_after<=0)){
		return
	}

	if ( (id != victim)) {

		custom_weapon_shot(wpnid, id)
		custom_weapon_dmg(wpnid, id, victim, damage_after, _:bodypart)
	}
	if(!cvar_val(bool,sh_enable_custom_weapon_logging)||((float(damage_after)<=cvar_val(float,sh_custom_weapon_log_dmg_threashold)))){

		return
	}
	switch(thrashbrat_dmg_type){

		case SH_NEW_DMG_DRAIN,
						SH_NEW_DMG_DRUG_POISON,
						SH_NEW_DMG_RADIATION_POISON,
						SH_NEW_DMG_BLEED,
						SH_NEW_DMG_FIRE:{


				return
		}

	}
	static namea[32], namev[32], authida[32], authidv[32], teama[16], teamv[16]

	static armor, health
	// Info On Attacker
	get_user_name(id, namea, charsmax(namea))
	get_user_team(id, teama, charsmax(teama))
	get_user_authid(id, authida, charsmax(authida))
	new auserid = get_user_userid(id)

	// Info On Victim
	get_user_name(victim, namev, charsmax(namev))
	get_user_team(victim, teamv, charsmax(teamv))
	get_user_authid(victim, authidv, charsmax(authidv))
	
	health=get_user_health(victim)
	armor=get_user_armor(victim)

	if ( (id != victim) ) {
		log_message("^"%s<%d><%s><%s>^" attacked ^"%s<%d><%s><%s>^" on the ^"%s^" with ^"%s^" (damage ^"%d^") (damage_armor ^"%d^") (health ^"%d^") (armor ^"%d^")",
			namea, auserid, authida, teama, namev, get_user_userid(victim), authidv, teamv, hitpoint_names[bodypart], weaponDescription, damage_after, armor_damage,health,armor )
	
	}
	else {
		log_message("^"%s<%d><%s><%s>^" attacked themselves on the ^"%s^" with ^"%s^" (damage ^"%d^") (damage_armor ^"%d^") (health ^"%d^") (armor ^"%d^")",
			namea, auserid, authida, teama, hitpoint_names[bodypart], weaponDescription, damage_after, armor_damage,health,armor )
	
	}
	

}
//---------------------------------------------------------------------------------------------
public fm_AlertMessage(atype, const msg[])
{
	// Keeps hl logs clean of commited suicide with world, caused by sh_extra_damage
	 return gXrtaDmgClientKill ? FMRES_SUPERCEDE : FMRES_IGNORED
}
//---------------------------------------------------------------------------------------------
logKill(id, victim, const weaponDescription[32],damage_after,my_hitpoint_enum:the_hitpart,abused_weapon_id)
{
	static namea[32], namev[32], authida[32], authidv[32], teama[16], teamv[16]

	// Info On Attacker
	get_user_name(id, namea, charsmax(namea))
	get_user_team(id, teama, charsmax(teama))
	get_user_authid(id, authida, charsmax(authida))
	new auserid = get_user_userid(id)

	// Info On Victim
	get_user_name(victim, namev, charsmax(namev))
	get_user_team(victim, teamv, charsmax(teamv))
	get_user_authid(victim, authidv, charsmax(authidv))

	// Log This Kill
	if ( id != victim ) {
		log_message("^"%s<%d><%s><%s>^" killed ^"%s<%d><%s><%s>^" with ^"%s^"",
			namea, auserid, authida, teama, namev, get_user_userid(victim), authidv, teamv, weaponDescription)

		custom_weapon_shot(abused_weapon_id, id)
		custom_weapon_dmg(abused_weapon_id, id, victim, damage_after, _:the_hitpart)
	}
	else {
		log_message("^"%s<%d><%s><%s>^" committed suicide with ^"%s^"",
			namea, auserid, authida, teama, weaponDescription)
	}


}
//----------------------------------------------------------------------------------------------
public msg_DeathMsg()
{
	// Send out the sh death forwards and change the hud death message for sh_extra_damage kill
	// Run this even with sh off so forward can still run and clean up what it needs to
	new attacker, bodypart, weaponDescription[32]

	if ( !gXrtaDmgClientKill ) {
		attacker = get_msg_arg_int(1)
		bodypart = (get_msg_arg_int(3)?HIT_HEAD:HIT_GENERIC)
	}
	else {
		attacker = gXrtaDmgAttacker
		bodypart = gXrtaDmgBodypart
		// Change HUD death message to show extradamage kill correctly
		set_msg_arg_int(1, ARG_BYTE, attacker)
		set_msg_arg_int(3, ARG_BYTE, (bodypart==HIT_HEAD))
		xmod_get_wpnlogname(gXtraDmgCustomWpnID,weaponDescription, charsmax(weaponDescription))
		set_msg_arg_string(4,weaponDescription)
	}

	// Send the sh_client_death forward
	ExecuteForward(fwd_Death, fwdReturn, get_msg_arg_int(2), attacker, my_hitpoint_enum:bodypart, gXtraDmgCustomWpnID)
}
//---------------------------------------------------------------------------------------------
// Must use death event since csx client_death does not catch worldspawn or suicides
public event_DeathMsg()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new killer = read_data(1)
	new victim = read_data(2)

	// Kill by extra damage will be skipped here since killer is self
	if ( killer && killer != victim && victim ) {

		if ( cs_get_user_team(killer) == cs_get_user_team(victim) && !get_pcvar_num(sh_ffa) ) {
			// Killed teammate
			Assign_BitVar(gBlockMercyXpMask, killer, true_for_macro);
			localAddXP(killer, -gXPGiven[gPlayerLevel[killer]])
		}
		else {
			new Float:hsmult = get_pcvar_float(sh_hsmult)
			//new headshot = read_data(3)
			new xp_to_add=( ((read_data(3)) && (hsmult > 1.0)) )?floatround(gXPGiven[gPlayerLevel[victim]] * hsmult):gXPGiven[gPlayerLevel[victim]]
			localAddXP(killer, xp_to_add)
			if (!ExecuteForward(fwd_ShXpPost, fwdReturn, killer,xp_to_add,XP_KILL_XP)){
				server_print("Sh xp forward execute error.");
			}
		}

	}

	gCurrentWeapon[victim] = 0
}
//----------------------------------------------------------------------------------------------
//native sh_reload_ammo(id, mode = 0)
public _sh_reload_ammo()
{
	new id = get_param(1)

	if ( !is_user_alive(id) ) return

	// re-entrency check
	new Float:gametime = get_gametime()
	if ( gametime - gReloadTime[id] < 0.5 ) return
	gReloadTime[id] = gametime

	new clip, ammo
	new my_weapon_ids:wpnid = my_weapon_ids:get_user_weapon(id, clip, ammo)
	new my_weapon_slots:wpnslot = wlt_get_def_slot(wpnid)

	if ( wpnslot != MY_SLOT_PRIMARY && wpnslot != MY_SLOT_SECONDARY ) return

	new mode = get_param(2)

	if ( mode == 0 ) {
		// Server decides what mode to use
		mode = get_pcvar_num(sh_reloadmode)
		if ( !mode ) return
	}

	switch(mode)
	{
		// No reload, reset max clip (most common)
		case 1: {
			if ( clip != 0 ) return

			new iWPNidx = -1
			new wpn[32]
			get_weaponname(_:wpnid, wpn, charsmax(wpn))

			while ( (iWPNidx = engfunc(EngFunc_FindEntityByString, iWPNidx, "classname", wpn)) != 0 ) {
				if (id == pev(iWPNidx, pev_owner)) {
					cs_set_weapon_ammo(iWPNidx, wlt_get_def_clip(wpnid))
					break
				}
			}
		}

		// Requires reload, but reset max backpack ammo
		case 2: {
			new maxbpammo = wlt_get_def_bp_ammo(wpnid)
			if ( ammo < maxbpammo ) {
				cs_set_user_bpammo(id, wpnid, maxbpammo)
			}
		}

		// Drop weapon and get a new one with full clip
		case 3: {
			if ( clip != 0 ) return

			new idSilence, idBurst
			if ( _:wpnid == CSW_M4A1 || _:wpnid == CSW_USP ) {
				new iWPNidx = -1
				new wpn[32]
				get_weaponname(wpnid, wpn, charsmax(wpn))
				while ( (iWPNidx = engfunc(EngFunc_FindEntityByString, iWPNidx, "classname", wpn)) != 0 ) {
					if (id == pev(iWPNidx, pev_owner)) {
						idSilence = cs_get_weapon_silen(iWPNidx)
						break
					}
				}
			}
			else if ( _:wpnid == CSW_FAMAS || _:wpnid == CSW_GLOCK18 ) {
				new iWPNidx = -1
				new wpn[32]
				get_weaponname(wpnid, wpn, charsmax(wpn))
				while ( (iWPNidx = engfunc(EngFunc_FindEntityByString, iWPNidx, "classname", wpn)) != 0 ) {
					if (id == pev(iWPNidx, pev_owner)) {
						idBurst = cs_get_weapon_burst(iWPNidx)
						break
					}
				}
			}

			dropWeapon(id, wpnid, true)

			new entityID = giveWeapon(id, wpnid, true)

			if ( idSilence ) {
				cs_set_weapon_silen(entityID, idSilence, 0)
			}
			else if ( idBurst ) {
				cs_set_weapon_burst(entityID, idBurst)
			}

			// Recheck speed just in case above not caught by CurWeapon
			setSpeedPowers(id, false)
		}
	}
}
//----------------------------------------------------------------------------------------------
timerAll()
{
	static id
	for ( id = 1; id <= gServersMaxPlayers; id++ ) {
		if ( is_user_alive(id) ) {
			// Switches are faster but we don't want to do anything with -1
			switch(gPlayerStunTimer[id]) {
				case -1: {/*Do nothing*/}
				case 0: {
					gPlayerStunTimer[id] = -1
					setSpeedPowers(id, true)
				}
				default: {
					gPlayerStunTimer[id]--
					gPlayerStunSpeed[id] = get_user_maxspeed(id) //is this really needed?
				}
			}

			switch(gPlayerGodTimer[id]) {
				case -1: {/*Do nothing*/}
				case 0: {
					gPlayerGodTimer[id] = -1
					set_user_godmode(id, 0)
					remove_glow_user(id,PRIO_RENDER_GODMODE,16,kRenderNormal)
				}
				default: {
					gPlayerGodTimer[id]--
				}
			}
			displayPowers(id,false)
		}
		else {
			gPlayerStunTimer[id] = -1
			gPlayerGodTimer[id] = -1
		}
	}
}
//----------------------------------------------------------------------------------------------
//native sh_set_stun(id, Float:howLong, Float:speed = 0.0)
public _sh_set_stun()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new id = get_param(1)

	if ( !is_user_alive(id) ) return

	new Float:howLong = get_param_f(2)

	if ( howLong > gPlayerStunTimer[id] ) {
		new Float:speed = get_param_f(3)
		if(speed <= 1.0){

			speed = get_pcvar_float(sh_default_stun_speed_pcvar)
		}
		debugMsg(id, 5, "Stunning for %f seconds at %f speed", howLong, speed)
		gPlayerStunTimer[id] = floatround(howLong)
		gPlayerStunSpeed[id] = speed
		engfunc(EngFunc_SetClientMaxspeed,id, speed)
	}
}
//----------------------------------------------------------------------------------------------
//native sh_get_stun(id)
public _sh_get_stun()
{
	if ( !get_pcvar_num(sv_superheros) ) return 0

	new id = get_param(1)

	if ( !is_user_alive(id) ) return 0

	return gPlayerStunTimer[id] > 0 ? 1 : 0
}
//----------------------------------------------------------------------------------------------
//native sh_set_godmode(id, Float:howLong)
public _sh_set_godmode()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new id = get_param(1)

	if ( !is_user_alive(id) ) return

	new Float:howLong = get_param_f(2)

	if ( howLong > gPlayerGodTimer[id] ) {
		debugMsg(id, 5, "Has God Mode for %f seconds", howLong)

		set_render_with_color_const(id,GODMODE_BLUE,1,16,_,0,1,howLong,_,_, kRenderNormal,PRIO_RENDER_GODMODE)
		set_user_godmode(id, 1)
		gPlayerGodTimer[id] = floatround(howLong)
	}
}
//----------------------------------------------------------------------------------------------
public cl_say(id)
{
	static said[192]
	read_args(said, charsmax(said))
	remove_quotes(said)

	if ( !get_pcvar_num(sv_superheros) ) {
		if ( containi(said, "powers") != -1 || containi(said, "superhero") != -1 ) {
			chatMessage(id, _, "SuperHero Mod is currently disabled")
		}
		return PLUGIN_CONTINUE
	}

	// If first character is "/" start command check after that character
	new pos
	if ( said[pos] == '/' ) pos++

	if ( equali(said[pos], "superherohelp") || equali(said[pos], "help") ) {
		showHelp(id)
		return PLUGIN_CONTINUE
	}
	else if ( equali(said[pos], "herolist") ) {
		showHeroList(id)
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "playerskills", 12) ) {
		showPlayerSkills(id, 1, said[pos+13])
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "playerlevels", 12) ) {
		showPlayerLevels(id, 1, said[pos+13])
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "whohas", 6) ) {
		if ( said[pos+7] == '^0' ) {
			chatMessage(id, _, "A partial hero name is required for that command")
			return PLUGIN_HANDLED
		}
		showWhoHas(id, 1, said[pos+7])
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "myheroes") ) {
		showHeroes(id)
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "clearpowers") ) {
		if ( !get_pcvar_num(sh_alivedrop) && is_user_alive(id) ) {
			chatMessage(id, _, "You are not allowed to drop heroes while alive")
			return PLUGIN_HANDLED
		}
		clearAllPowers(id, true)
		chatMessage(id, _, "All your powers have been cleared successfully")
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "showmenu") ) {
		menuSuperPowers(id, 0)
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "automenu") ) {
		chatMessage(id, _, "Automatically show Select Super Power menu %s", (gPlayerFlags[id] & SH_FLAG_NOAUTOMENU) ? "ENABLED" : "DISABLED")
		gPlayerFlags[id] ^= SH_FLAG_NOAUTOMENU
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "drop", 4) ) {
		dropPower(id, said,1)
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "helpon") ) {
		if ( gCMDProj > 0 ) {
			chatMessage(id, _, "Help HUD message enabled")
		}
		gPlayerFlags[id] |= SH_FLAG_HUDHELP
		return PLUGIN_HANDLED
	}
	else if ( equali(said[pos], "helpoff") ) {
		if ( gCMDProj > 0 ) {
			chatMessage(id, _, "Help HUD message disabled")
		}
		gPlayerFlags[id] &= ~SH_FLAG_HUDHELP
		return PLUGIN_HANDLED
	}
	else if ( containi(said, "powers") != -1 || containi(said, "superhero") != -1 ) {
		chatMessage(id, _, "For help with SuperHero Mod, say: /help")
		return PLUGIN_CONTINUE
	}

	return PLUGIN_CONTINUE
}
public _sh_strip_user_hero(iPlugin, iParams){
	new id= get_param(1),
		hero_id=get_param(2)

	new heroIndex
	new playerpowercount = getPowerCount(id)
	new bool:found=false;
	for ( new x = 1; x <= playerpowercount && x <= SH_MAXLEVELS; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			if(hero_id == heroIndex){

				
				clearPower(id, x)
				found=true
				break

			}
		}
	}
	server_print("User of id %d... They now have %d heroes!^n",id,gPlayerPowers[id][0])
		
	if(found){
		server_print("They SHOULD drop hero of id %d^n",hero_id)
		menuSuperPowers(id, gPlayerMenuOffset[id])
	}

	server_print("User of id %d... They now have %d heroes!^n",id,gPlayerPowers[id][0])

}
//----------------------------------------------------------------------------------------------
dropPower(id, const said[], showmenu,bool:from_plugin=false)
{
	if ( !get_pcvar_num(sh_alivedrop) && is_user_alive(id) && !from_plugin ) {
		chatMessage(id, _, "You are not allowed to drop heroes while alive")
		return
	}
	new heroName[32]
	new heroIndex
	new bool:found = false

	new spaceIdx = contain(said, " ")
	if ( spaceIdx > 0 && strlen(said) > spaceIdx+2 ) {
		copy(heroName, charsmax(heroName), said[spaceIdx+1] )
	}
	else {
		chatMessage(id, _, "Please provide at least two letters from the hero name you wish to drop")
		return
	}

	debugMsg(id, 2, "Trying to Drop Hero: %s", heroName)

	new playerpowercount = getPowerCount(id)
	for ( new x = 1; x <= playerpowercount && x <= SH_MAXLEVELS; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		if ( -1 < heroIndex < gSuperHeroCount ) {
			if ( containi( gSuperHeros[heroIndex][hero], heroName ) != -1 ) {
				debugMsg(id, 1, "Dropping Hero: %s", gSuperHeros[heroIndex][hero])
				clearPower(id, x)
				chatMessage(id, _, "Dropped Hero: %s", gSuperHeros[heroIndex][hero])
				found = true
				break
			}
		}
	}

	// Show the menu and the loss of power... or a message
	
	if ( found&&showmenu ) {
		menuSuperPowers(id, gPlayerMenuOffset[id])
	}
	else {
		chatMessage(id, _, "Could Not Find Power to Drop: %s", heroName)
	}
}
//----------------------------------------------------------------------------------------------
showHelp(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return

	show_motd(id, gHelpMotd, "SuperHero Mod Help")
}
//----------------------------------------------------------------------------------------------
showHeroList(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new buffer[1501]
	new n = 0

	n += copy(buffer[n], charsmax(buffer)-n, "<html><head><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>^n")

	n += copy(buffer[n], charsmax(buffer)-n, "TIP: Use ^"herolist^" in the console for better output and searchability.^n^n")
	n += copy(buffer[n], charsmax(buffer)-n, "Installed Heroes:^n^n")

	for (new x = 0; x < gSuperHeroCount; x++ ) {
		n += formatex(buffer[n], charsmax(buffer)-n, "%s (%d%s) - %s^n",
									gSuperHeros[x][hero],
									getHeroLevel(x),
									gSuperHeros[x][requiresKeys] ? "b" : "",
									gSuperHeros[x][superpower])
	}

	copy(buffer[n], charsmax(buffer)-n, "</pre></body></html>")

	show_motd(id, buffer, "SuperHero List")
}
//----------------------------------------------------------------------------------------------
showPlayerLevels(id, say, said[])
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new playerCount
	new players[SH_MAXSLOTS]

	if ( equal(said, "") ) copy(said, 30, "@ALL")

	new buffer[1501]
	new n = 0

	if ( say == 1 ) {
		n += copy(buffer[n], charsmax(buffer)-n,"<html><head><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>^n")
		n += copy(buffer[n], charsmax(buffer)-n,"Player Levels:^n^n")
	}
	else {
		console_print(id, "Player Levels:^n")
	}

	if ( said[0] == '@' ) {
		if ( equali("T", said[1]) ) {
			copy(said[1], 31, "TERRORIST")
		}

		if ( equali("ALL", said[1]) ) {
			get_players(players, playerCount, "h")
		}
		else {
			get_players(players, playerCount, "heg", said[1])
		}
		if ( playerCount == 0 ) {
			console_print(id, "No clients in such team")
			return
		}
	}
	else {
		players[0] = cmd_target(id, said, CMDTARGET_ALLOW_SELF)
		if ( !players[0] ) return
		playerCount = 1
	}

	new pid, teamName[5], name[32]
	for ( new team = 2; team >= 0; team-- ) {
		for ( new x = 0; x < playerCount; x++ ) {
			pid = players[x]
			if ( get_user_team(pid) != team ) continue
			get_user_name(pid, name, charsmax(name))

			teamName[0] = '^0'
			if ( get_user_team(pid) == 1 ) copy(teamName, charsmax(teamName), "T :")
			else if ( get_user_team(pid) == 2 ) copy(teamName, charsmax(teamName), "CT:")
			else copy(teamName, charsmax(teamName), "S :")

			if ( say == 1 ) {
				n += formatex(buffer[n], charsmax(buffer)-n, "%s%-24s (Level %d)(XP = %d)^n", teamName, name, gPlayerLevel[pid], gPlayerXP[pid])
			}
			else {
				console_print(id, "%s%-24s (Level %d)(XP = %d)", teamName, name, gPlayerLevel[pid], gPlayerXP[pid])
			}
		}
	}

	if ( say == 1 ) {
		copy(buffer[n], charsmax(buffer)-n, "</pre></body></html>")

		show_motd(id, buffer, "Players SuperHero Levels")
	}
	else {
		console_print(id, "")
	}
}
//----------------------------------------------------------------------------------------------
showPlayerSkills(id, say, said[])
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new playerCount
	new players[SH_MAXSLOTS]
	new name[32]

	if ( equal(said,"") ) copy(said, 31, "@ALL")

	new buffer[1501]
	new n = 0
	new tn = 0
	new temp[512]

	if ( say == 1 ) {
		n += copy(buffer[n], charsmax(buffer)-n,"<html><head><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>^n")

		n += copy(buffer[n], charsmax(buffer)-n,"Player Skills:^n^n")
	}
	else {
		console_print(id, "Player Skills:^n")
	}

	if ( said[0] == '@' ) {
		if (equali("T",said[1])) {
			copy(said[1], 31,"TERRORIST")
		}
		if ( equali("ALL", said[1]) ) {
			get_players(players, playerCount, "h")
		}
		else {
			get_players(players, playerCount, "heg", said[1] )
		}
		if ( playerCount == 0 ) {
			console_print(id, "No clients in such team")
			return
		}
	}
	else {
		players[0] = cmd_target(id, said, CMDTARGET_ALLOW_SELF)
		if ( !players[0] ) return
		playerCount = 1
	}

	new pid, teamName[5], idx, heroIndex, playerpowercount
	for ( new team = 2; team >= 0; team-- ) {
		for ( new x = 0; x < playerCount; x++) {
			tn = 0
			pid = players[x]
			if ( get_user_team(pid) != team) continue
			get_user_name(pid, name, charsmax(name))
			teamName[0] = '^0'
			if ( get_user_team(pid) == 1 ) copy(teamName, charsmax(teamName), "T :")
			else if ( get_user_team(pid) == 2 ) copy(teamName, charsmax(teamName), "CT:")
			else copy(teamName, charsmax(teamName), "S: ")
			tn += formatex(temp[tn], charsmax(temp)-tn, "%s%-24s (Level %d)(XP = %d)", teamName, name, gPlayerLevel[pid], gPlayerXP[pid])
			if (say == 0) {
				console_print(id, "%s", temp)
				tn = 0
				tn += copy(temp[tn], charsmax(temp)-tn, "   ")
			}
			playerpowercount = getPowerCount(pid)
			for ( idx = 1; idx <= playerpowercount; idx++ ) {
				heroIndex = gPlayerPowers[pid][idx]
				tn += formatex(temp[tn], charsmax(temp)-tn, "| %s ", gSuperHeros[heroIndex][hero])
				if ( idx % 6 == 0 ) {
					if (say == 1) {
						tn += copy(temp[tn], charsmax(temp)-tn, "|^n   ")
					}
					else {
						tn += copy(temp[tn], charsmax(temp)-tn, "|")
						console_print(id, "%s", temp)
						tn = 0
						tn += copy(temp[tn], charsmax(temp)-tn, "   ")
					}
				}
			}

			if (say == 1) {
				copy(temp[tn], charsmax(temp)-tn, "^n^n")
				n += copy(buffer[n], charsmax(buffer)-n, temp)
			}
			else {
				if ( gPlayerPowers[pid][0] > 0 ) {
					copy(temp[tn], charsmax(temp)-tn, "|")
				}
				console_print(id, "%s", temp)
			}
		}
	}

	if ( say == 1 ) {
		copy(buffer[n], charsmax(buffer)-n,"</pre></body></html>")

		show_motd(id, buffer, "Players SuperHero Skills")
	}
	else {
		console_print(id, "")
	}
}
public _sh_match_string_with_hero_name(iPlugins, iParams){


	if ( !get_pcvar_num(sv_superheros) ) return -1

	new id_who_sent_command = get_param(1)
	new the_string_to_match[MAX_HERO_NAME_LENGTH]

	get_string(2,the_string_to_match,charsmax(the_string_to_match))


	new heroIndex = -1

	for ( new i = 0; i < gSuperHeroCount; i++ ) {
		if ( containi(gSuperHeros[i][hero], the_string_to_match) != -1 ) {
			heroIndex = i
			break
		}
	}

	if ( heroIndex < 0 ) {
		console_print(id_who_sent_command, "[SH] Could not find a hero that matches: %s", the_string_to_match)
		return -1
	}

	set_string(2,gSuperHeros[heroIndex][hero],SH_HERO_NAME_SIZE-1)

	return heroIndex;

}
//----------------------------------------------------------------------------------------------
showWhoHas(id, say, said[])
{
	if ( !get_pcvar_num(sv_superheros) ) return

	new who[25]
	copy(who, charsmax(who), said)

	new heroIndex = -1

	for ( new i = 0; i < gSuperHeroCount; i++ ) {
		if ( containi(gSuperHeros[i][hero], who) != -1 ) {
			heroIndex = i
			break
		}
	}

	if ( heroIndex < 0 ) {
		if ( say == 1 ) {
			chatMessage(id, _, "Could not find a hero that matches: %s", who)
		}
		else {
			console_print(id, "[SH] Could not find a hero that matches: %s", who)
		}
		return
	}

	new buffer[1501], n

	if ( say == 1 ) {
		n += copy(buffer[n], charsmax(buffer)-n,"<html><head><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>^n")
	}

	n += formatex(buffer[n], charsmax(buffer)-n, "WhoHas: %s^n^n", gSuperHeros[heroIndex][hero])

	// Get a List of Players
	static players[SH_MAXSLOTS], playerCount
	get_players(players, playerCount, "h")

	new pid, teamName[5], name[32]
	for ( new team = 2; team >= 0; team-- ) {
		for (new x = 0; x < playerCount; x++) {
			pid = players[x]
			if ( get_user_team(pid) != team) continue
			get_user_name(pid, name, charsmax(name))
			teamName[0] = '^0'
			if (!sh_get_user_has_hero(pid, heroIndex)) continue
			if ( get_user_team(pid) == 1 ) copy(teamName, charsmax(teamName), "T :")
			else if ( get_user_team(pid) == 2 ) copy(teamName, charsmax(teamName), "CT:")
			else copy(teamName, charsmax(teamName), "S: ")
			n += formatex(buffer[n], charsmax(buffer)-n, "%s%-24s (Level %d)(XP = %d)^n", teamName, name, gPlayerLevel[pid], gPlayerXP[pid])
		}
	}

	if ( say == 1 ) {
		copy(buffer[n], charsmax(buffer)-n,"</pre></body></html>")

		new title[32]
		formatex(title, charsmax(title), "SuperHero WhoHas: %s", who)
		show_motd(id, buffer, title)
	}
	else {
		console_print(id, "%s", buffer)
	}
}
//----------------------------------------------------------------------------------------------
public adminSetLevel(id, level, cid)
{
	if ( !cmd_access(id, level, cid, 3) ) return PLUGIN_HANDLED

	if ( !get_pcvar_num(sv_superheros) ) {
		console_print(id, "[SH] SuperHero Mod is currently disabled")
		return PLUGIN_HANDLED
	}

	if ( read_argc() > 3 ) {
		console_print(id, "[SH] Too many arguments supplied. Do not use a space in the name.")
		console_print(id, "[SH] You only need to put in a partial name to use this command.")
		return PLUGIN_HANDLED
	}

	new arg2[4]
	read_argv(2, arg2, charsmax(arg2))

	if ( !isdigit(arg2[0]) ) {
		console_print(id, "[SH] Second argument must be a XP level.")
		console_print(id, "Usage:  amx_shsetlevel <nick | @team | @ALL | #userid> <level> - Sets SuperHero level on players")
		return PLUGIN_HANDLED
	}

	new setlevel = str_to_num(arg2)

	if ( setlevel < 0 || setlevel > gNumLevels ) {
		console_print(id, "[SH] Invalid Level - Valid Levels = 0 - %d", gNumLevels)
		return PLUGIN_HANDLED
	}

	new arg[32]
	read_argv(1, arg, charsmax(arg))

	new authid2[32], name2[32]
	get_user_name(id, name2, charsmax(name2))
	get_user_authid(id, authid2, charsmax(authid2))

	if ( arg[0] == '@' ) {
		new players[SH_MAXSLOTS], inum
		if ( equali("T", arg[1]) ) {
			copy(arg[1], charsmax(arg)-1, "TERRORIST")
		}

		if ( equali("ALL", arg[1]) ) {
			get_players(players, inum, "h")
		}
		else {
			get_players(players, inum, "heg", arg[1])
		}

		if ( !inum ) {
			console_print(id, "No clients in such team")
			return PLUGIN_HANDLED
		}

		new user
		for ( new a = 0; a < inum; a++ ) {
			user = players[a]
			gPlayerXP[user] = gXPLevel[setlevel]
		}

		show_activity(id, name2, "set level %d on %s players", setlevel, arg[1])

		console_print(id, "[SH] Set level %d on %s players", setlevel, arg[1])

		log_amx("[SH] ^"%s<%d><%s><>^" set level %d on %s players", name2, get_user_userid(id), authid2, setlevel, arg[1])
	}
	else {
		new player = cmd_target(id, arg, CMDTARGET_ALLOW_SELF)
		if ( !player ) return PLUGIN_HANDLED

		gPlayerXP[player] = gXPLevel[setlevel]

		new name[32], authid[32]
		get_user_name(player, name, charsmax(name))
		get_user_authid(player, authid, charsmax(authid))

		show_activity(id, name2, "set level %d on %s", setlevel, name)

		console_print(id, "[SH] Client ^"%s^" has been set to level %d", name, setlevel)

		log_amx("[SH] ^"%s<%d><%s><>^" set level %d on ^"%s<%d><%s><>^"", name2, get_user_userid(id), authid2, setlevel, name, get_user_userid(player), authid)
	}

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public adminSetXP(id, level, cid)
{
	if ( !cmd_access(id, level, cid, 3) ) return PLUGIN_HANDLED

	if ( !get_pcvar_num(sv_superheros) ) {
		console_print(id, "[SH] SuperHero Mod is currently disabled")
		return PLUGIN_HANDLED
	}

	if ( read_argc() > 3 ) {
		console_print(id, "[SH] Too many arguments supplied. Do not use a space in the name.")
		console_print(id, "[SH] You only need to put in a partial name to use this command.")
		return PLUGIN_HANDLED
	}

	new arg2[12]
	read_argv(2, arg2, charsmax(arg2))

	if ( !(isdigit(arg2[0]) || (equal(arg2[0], "-", 1) && isdigit(arg2[1]))) ) {
		console_print(id, "[SH] Second argument must be a XP value.")
		return PLUGIN_HANDLED
	}

	new xp = str_to_num(arg2)

	new cmd[32], arg[32]
	new bool:giveXP = false
	read_argv(0, cmd, charsmax(cmd))
	read_argv(1, arg, charsmax(arg))

	if ( equali(cmd, "amx_shaddxp") ) giveXP = true

	new name2[32], authid2[32]
	get_user_name(id, name2, charsmax(name2))
	get_user_authid(id, authid2, charsmax(authid2))

	if ( arg[0] == '@' ) {
		new players[SH_MAXSLOTS], inum
		if ( equali("T", arg[1]) ) {
			copy(arg[1], charsmax(arg)-1, "TERRORIST")
		}

		if ( equali("ALL", arg[1]) ) {
			get_players(players, inum, "h")
		}
		else {
			get_players(players, inum, "heg", arg[1])
		}

		if ( !inum ) {
			console_print(id, "No clients in such team")
			return PLUGIN_HANDLED
		}

		new user
		for ( new a = 0; a < inum; a++ ) {
			user = players[a]
			if ( giveXP ) localAddXP(user, xp)
			else gPlayerXP[user] = xp
		}

		show_activity(id, name2, "%s %d XP on %s players", giveXP ? "added" : "set", xp, arg[1])

		console_print(id, "[SH] %s %d XP on %s players", giveXP ? "Added" : "Set", xp, arg[1])

		log_amx("[SH] ^"%s<%d><%s><>^" %s %d XP on %s players", name2, get_user_userid(id), authid2, giveXP ? "added" : "set", xp, arg[1])
	}
	else {
		new player = cmd_target(id, arg, CMDTARGET_ALLOW_SELF)
		if ( !player ) return PLUGIN_HANDLED

		if ( giveXP ) localAddXP(player, xp)
		else gPlayerXP[player] = xp

		new name[32], authid[32]
		get_user_name(player, name, charsmax(name))
		get_user_authid(player, authid, charsmax(authid))

		show_activity(id, name2, "%s %d XP on %s", giveXP ? "added" : "set", xp, name)

		console_print(id, "[SH] Client ^"%s^" has been %s %d XP", name, giveXP ? "given" : "set to", xp)

		log_amx("[SH] ^"%s<%d><%s><>^" %s %d XP on ^"%s<%d><%s><>^"", name2, get_user_userid(id), authid2, giveXP ? "added" : "set", xp, name, get_user_userid(player), authid)
	}

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public adminBanXP(id, level, cid)
{
	if ( !cmd_access(id, level, cid, 2) ) return PLUGIN_HANDLED

	if ( read_argc() > 2 ) {
		console_print(id, "[SH] Too many arguments supplied. Do not use a space in the name.")
		console_print(id, "[SH] You only need to put in a partial name to use this command.")
		return PLUGIN_HANDLED
	}

	new arg[32]
	read_argv(1, arg, charsmax(arg))

	new player = cmd_target(id, arg, CMDTARGET_OBEY_IMMUNITY)
	if ( !player ) return PLUGIN_HANDLED

	new name[32], authid[32], bankey[MAX_PLAYER_SAVE_KEY_LENGTH]
	new userid = get_user_userid(player)
	get_user_name(player, name, charsmax(name))
	get_user_authid(player, authid, charsmax(authid))

	if ( Get_BitVar(gIsPowerBannedMask, player)) {
		console_print(id, "[SH] Client is already SuperHero banned: ^"%s<%d><%s>^"", name, userid, authid)
		return PLUGIN_HANDLED
	}

	if ( !getSaveKey(player, bankey) ) {
		console_print(id, "[SH] Unable to find valid Ban Key to write to file for client: ^"%s<%d><%s>^"", name, userid, authid)
		return PLUGIN_HANDLED
	}

	// "a" will create a file if it does not exist but not overwrite it if it does
	new banFile = fopen(gBanFile, "at")

	if ( !banFile ) {
		debugMsg(0, 0, "Failed to open nopowers.cfg, please verify file/folder permissions")
		console_print(id, "[SH] Failed to open/create nopowers.cfg to save ban")
		return PLUGIN_HANDLED
	}

	// Add a first line of description if file was just created
	if (  -1 < file_size(gBanFile, 1) < 2 ) fputs(banFile, "//List of SteamIDs / IPs Banned from using powers^n")

	fprintf(banFile, "%s^n", bankey)

	fclose(banFile)

	new name2[32], authid2[32]
	get_user_name(id, name2, charsmax(name2))
	get_user_authid(id, authid2, charsmax(authid2))

	Assign_BitVar(gIsPowerBannedMask, player,true_for_macro)
	clearAllPowers(player, false)	// Avoids Recursion with false
	writeStatusMessage(player, "You are banned from using powers")

	show_activity(id, name2, "banned %s from using superhero powers", name) 

	chatMessage(player, _, "You have been banned from using superhero powers")

	log_amx("[SH] ^"%s<%d><%s><>^" banned ^"%s<%d><%s><>^" from using superhero powers", name2, get_user_userid(id), authid2, name, userid, authid)

	console_print(id, "[SH] Successfully SuperHero banned ^"%s<%d><%s><>^"", name, userid, authid)

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public adminUnbanXP(id, level, cid)
{
	if ( !cmd_access(id, level, cid, 2) ) return PLUGIN_HANDLED

	if ( read_argc() > 2 ) {
		console_print(id, "[SH] Too many arguments supplied. Do not use a space in the name.")
		console_print(id, "[SH] You only need to put in a partial name to use this command.")
		return PLUGIN_HANDLED
	}

	if( !file_exists(gBanFile) ) {
		console_print(id, "[SH] There is no ban file to modify")
		return PLUGIN_HANDLED
	}

	new arg[32]
	read_argv(1, arg, charsmax(arg))

	new player = cmd_target(id, arg, CMDTARGET_ALLOW_SELF)

	new name2[32], authid2[32], bankey[MAX_PLAYER_SAVE_KEY_LENGTH]
	get_user_name(id, name2, charsmax(name2))
	get_user_authid(id, authid2, charsmax(authid2))

	if ( player ) {
		new name[32], authid[32]
		get_user_name(player, name, charsmax(name))
		get_user_authid(player, authid, charsmax(authid))
		new userid = get_user_userid(player)

		if ( !Get_BitVar(gIsPowerBannedMask,player)) {
			console_print(id, "[SH] Client is not SuperHero banned: ^"%s<%d><%s><>^"", name, userid, authid)
			return PLUGIN_HANDLED
		}

		if ( !getSaveKey(player, bankey) ) {
			console_print(id, "[SH] Unable to find valid Ban Key to remove from file for client: ^"%s<%d><%s>^"", name, userid, authid)
			return PLUGIN_HANDLED
		}

		if ( !removeBanFromFile(id, bankey) ) return PLUGIN_HANDLED;

		Assign_BitVar(gIsPowerBannedMask,player,false_for_macro);

		show_activity(id, name2, "unbanned %s from using superhero powers", name) 

		console_print(id, "[SH] Successfully SuperHero unbanned ^"%s<%d><%s><>^"", name, userid, authid)

		log_amx("[SH] ^"%s<%d><%s><>^" un-banned ^"%s<%d><%s><>^" from using superhero powers", name2, get_user_userid(id), authid2,name, userid, authid)
	}
	else {
		// Assume attempting to unban by steamid or IP
		copy(bankey, charsmax(bankey), arg)
		console_print(id, "[SH] Attemping to unban using argument: %s", bankey)

		if ( !removeBanFromFile(id, bankey) ) return PLUGIN_HANDLED

		console_print(id, "[SH] Successfully SuperHero unbanned: %s", bankey)
		console_print(id, "[SH] WARNING: If this user is connected they need to reconnect to use powers")

		log_amx("[SH] ^"%s<%d><%s><>^" un-banned ^"%s^" from using superhero powers", name2, get_user_userid(id), authid2, bankey)
	}

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
removeBanFromFile(adminID, const bankey[MAX_PLAYER_SAVE_KEY_LENGTH])
{
	new tempFile[128]
	formatex(tempFile, charsmax(tempFile), "%s~", gBanFile)

	new banFile = fopen(gBanFile, "rt")
	new tempBanFile = fopen(tempFile, "wt")

	if ( !banFile || !tempBanFile ) {
		debugMsg(0, 0, "Failed to open nopowers.cfg, please verify file/folder permissions")
		console_print(adminID, "[SH] Unable to edit nopowers.cfg ban file")
		return 0
	}

	new bool:found
	new data[128]

	while ( !feof(banFile) ) {
		fgets(banFile, data, charsmax(data))
		trim(data)

		// Blank line skip copying it
		if ( data[0] == '^0' ) continue

		if ( equali(data, bankey) ) {
			found = true
			continue
		}

		fprintf(tempBanFile, "%s^n", data)
	}

	fclose(banFile)
	fclose(tempBanFile)

	delete_file(gBanFile)

	if ( !rename_file(tempFile, gBanFile, 1) ) {
		debugMsg(0, 0, "Error renaming file: %s -> %s", tempFile, gBanFile)
		console_print(adminID, "[SH] Unable to rename ban file")
		return 0
	}

	if ( !found ) {
		console_print(adminID, "[SH] ^"%s^" not found in nopowers.cfg", bankey)
		return 0
	}

	return 1
}
//----------------------------------------------------------------------------------------------
#if SAVE_METHOD != 2
public adminImmuneXP(id, level, cid)
{
	if ( !cmd_access(id, level, cid, 2) ) return PLUGIN_HANDLED

	if ( !gLongTermXP ) {
		console_print(id, "[SH] Immunity from sh_savedays XP prune can not be set in non-saved XP mode.")
		return PLUGIN_HANDLED
	}

	new numOfArg = read_argc()

	if ( numOfArg > 3 ) {
		console_print(id, "[SH] Too many arguments supplied. Do not use a space in the name.")
		console_print(id, "[SH] You only need to put in a partial name to use this command.")
		return PLUGIN_HANDLED
	}

	new arg[32]
	read_argv(1, arg, charsmax(arg))

	new player = cmd_target(id, arg, CMDTARGET_ALLOW_SELF)
	if ( !player ) return PLUGIN_HANDLED

	new name[32], authid[32], bankey[MAX_PLAYER_SAVE_KEY_LENGTH]
	new userid = get_user_userid(player)
	get_user_name(player, name, charsmax(name))
	get_user_authid(player, authid, charsmax(authid))

	if ( !getSaveKey(player, bankey) ) {
		console_print(id, "[SH] Unable to find valid Save Key for client: ^"%s<%d><%s>^"", name, userid, authid)
		return PLUGIN_HANDLED
	}

	if ( numOfArg == 2 ) {
		// No on/off just supply what setting is at
		console_print(id, "[SH] Immunity from sh_savedays XP prune is %s on client: ^"%s<%d><%s><>^"", (gPlayerFlags[player] & SH_FLAG_XPIMMUNE) ? "ENABLED" : "DISABLED", name, userid, authid)
		return PLUGIN_HANDLED
	}

	new arg2[4], mode
	read_argv(2, arg2, charsmax(arg2))

	if ( equali(arg2, "on") ) mode = 1
	else if  ( equali(arg2, "off") ) mode = 0
	else mode = str_to_num(arg2)

	switch(mode) {
		case 0: {
			if ( !(gPlayerFlags[player] & SH_FLAG_XPIMMUNE) ) {
				console_print(id, "[SH] Client is already nonimmune to sh_savedays XP prune: ^"%s<%d><%s>^"", name, userid, authid)
				return PLUGIN_HANDLED
			}
			gPlayerFlags[player] &= ~SH_FLAG_XPIMMUNE
			chatMessage(player, _, "Your immunity from inactive user XP deletion has been removed")
		}
		case 1: {
			if ( gPlayerFlags[player] & SH_FLAG_XPIMMUNE ) {
				console_print(id, "[SH] Client is already immune from sh_savedays XP prune: ^"%s<%d><%s>^"", name, userid, authid)
				return PLUGIN_HANDLED
			}
			gPlayerFlags[player] |= SH_FLAG_XPIMMUNE

			chatMessage(player, _, "You have been given immunity from inactive user XP deletion")
		}
		default: {
			console_print(id, "[SH] Invalid 3rd parameter: %s", arg2)
			return PLUGIN_HANDLED
		}
	}

	// Update saved data now for safety
	memoryTableUpdate(player)

	new name2[32], authid2[32]
	get_user_name(id, name2, charsmax(name2))
	get_user_authid(id, authid2, charsmax(authid2))

	show_activity(id, name2, "%s %s immune from inactive user XP deletion", mode ? "Set" : "Unset", name) 

	log_amx("[SH] ^"%s<%d><%s><>^" %s immunity ^"%s<%d><%s><>^" from sh_savedays XP prune", name2, get_user_userid(id), authid2, mode ? "set" : "unset", name, userid, authid)

	console_print(id, "[SH] Successfully %s immunity from sh_savedays XP prune on client ^"%s<%d><%s><>^"", mode ? "set" : "unset", name, userid, authid)

	return PLUGIN_HANDLED
}
#endif
//----------------------------------------------------------------------------------------------
public adminEraseXP(id, level, cid)
{
	if ( !cmd_access(id, level, cid, 1) ) return PLUGIN_HANDLED

	console_print(id, "[SH] Please wait while the XP is erased")

	for ( new x = 1; x <= gServersMaxPlayers; x++ ) {
		gPlayerXP[x] = 0
		gPlayerLevel[x] = 0
		writeStatusMessage(x, "All XP has been ERASED")
		clearAllPowers(x, true)
	}

	cleanXP(true)

	new name[32], authid[32]
	get_user_name(id, name, charsmax(name))
	get_user_authid(id, authid, charsmax(authid))

	show_activity(id, name, "Erased ALL Saved XP")

	console_print(id, "[SH] All Saved XP has been Erased Successfully")

	log_amx("[SH] ^"%s<%d><%s><>^" erased all the XP", name, get_user_userid(id), authid)

	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
showHeroes(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return PLUGIN_CONTINUE

	new buffer[1501]
	new n = 0
	new heroIndex, bindNum, x
	new bindNumtxt[128], name_lvl[128]

	n += copy(buffer[n], charsmax(buffer)-n, "<html><head><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>^n")

	n += copy(buffer[n], charsmax(buffer)-n, "Your Heroes Are:^n^n")
	new playerpowercount = getPowerCount(id)
	for ( x = 1; x <= playerpowercount; x++ ) {
		heroIndex = gPlayerPowers[id][x]
		bindNum = getBindNumber(id, heroIndex)
		bindNumtxt[0] = '^0'

		if ( bindNum > 0 ) {
			formatex(bindNumtxt, charsmax(bindNumtxt), "- POWER #%d", bindNum)
		}

		formatex(name_lvl, charsmax(name_lvl), "%s(%d)",gSuperHeros[heroIndex][hero], getHeroLevel(heroIndex))
		n += formatex(buffer[n], charsmax(buffer)-n, "%d) %-18s- %s %s^n", x, name_lvl, gSuperHeros[heroIndex][superpower], bindNumtxt)
	}

	copy(buffer[n], charsmax(buffer)-n, "</pre></body></html>")

	show_motd(id, buffer, "Your SuperHero Heroes")
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public showSkillsCon(id, level, cid)
{
	if ( !cmd_access(id,level,cid,1) ) return PLUGIN_HANDLED

	if ( !get_pcvar_num(sv_superheros) ) {
		console_print(id, "[SH] SuperHero Mod is currently disabled")
		return PLUGIN_HANDLED
	}

	new arg1[32]
	read_argv(1, arg1, charsmax(arg1))

	showPlayerSkills(id, 0, arg1)
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public showLevelsCon(id,level,cid)
{
	if ( !cmd_access(id, level, cid, 1) ) return PLUGIN_HANDLED

	if ( !get_pcvar_num(sv_superheros) ) {
		console_print(id, "[SH] SuperHero Mod is currently disabled")
		return PLUGIN_HANDLED
	}

	new arg1[32]
	read_argv(1, arg1, charsmax(arg1))

	showPlayerLevels(id, 0, arg1)
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public showHeroListCon(id)
{
	if ( !get_pcvar_num(sv_superheros) ) {
		console_print(id, "[SH] SuperHero Mod is currently disabled")
		return PLUGIN_HANDLED
	}

	console_print(id, "^n----- Hero Listing -----")
	new argx[20]
	read_argv(1, argx, charsmax(argx))
	new start, end
	if ( !isdigit(argx[0]) && !equal("", argx) ) {
		new tmp[8], n=1
		read_argv(2, tmp, charsmax(tmp))
		start = str_to_num(tmp)
		if ( start < 0 ) start = 0
		if ( start != 0 ) start--
		end = start + HEROAMOUNT
		for( new x = 0; x < gSuperHeroCount; x++ ) {
			if ( (containi(gSuperHeros[x][hero], argx) != -1) || (containi(gSuperHeros[x][help], argx) != -1) ) {
				if ( n > start && n <= end ) {
					console_print(id, "%3d: %s (%d%s) - %s", n,
											gSuperHeros[x][hero],
											getHeroLevel(x),
											gSuperHeros[x][requiresKeys] ? "b" : "",
											gSuperHeros[x][help])
				}
				n++
			}
		}
		if ( start+1 > n-1 ) {
			console_print(id, "----- Highest Entry: %d -----", n-1)
		}
		else if ( n-1 == 0 ) {
			console_print(id, "----- No Matches for Your Search -----")
		}
		else if ( n-1 < end ) {
			console_print(id, "----- Entries %d - %d of %d -----", start+1, n-1, n-1)
		}
		else {
			console_print(id, "----- Entries %d - %d of %d -----", start+1, end, n-1)
		}

		if ( end < n-1 ) {
			console_print(id, "----- Use 'herolist %s %d' for more -----", argx, end+1)
		}
	}
	else {
		new arg1[8]
		start = read_argv(1, arg1, charsmax(arg1)) ? str_to_num(arg1) : 1
		if ( --start < 0 ) start = 0
		if ( start >= gSuperHeroCount ) start = gSuperHeroCount - 1
		end = start + HEROAMOUNT
		if ( end > gSuperHeroCount ) end = gSuperHeroCount
		for ( new i = start; i < end; i++ ) {
			console_print(id, "%3d: %s (%d%s) - %s", i+1,
											gSuperHeros[i][hero],
											getHeroLevel(i),
											gSuperHeros[i][requiresKeys] ? "b" : "",
											gSuperHeros[i][help])
		}
		console_print(id, "----- Entries %d - %d of %d -----", start+1, end, gSuperHeroCount)
		if ( end < gSuperHeroCount ) {
			console_print(id, "----- Use 'herolist %d' for more -----", end+1)
		}
	}
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
showHelpHud()
{
	if ( !get_pcvar_num(sv_superheros) ) return

	static flags[4]
	switch(gCMDProj)
	{
		case 1: copy(flags, charsmax(flags), "bch")	// show to dead non-bots only
		case 2: copy(flags, charsmax(flags), "ch")	// show to live or dead non-bots
		default: return			// off 
	}

	set_hudmessage(230, 100, 10, 0.80, 0.28, 0, 1.0, 1.0, 0.9, 0.9, -1)

	static players[SH_MAXSLOTS], numplayers, id, i
	get_players(players, numplayers, flags)

	for ( i = 0; i < numplayers; i++ ) {
		id = players[i]
		if ( gPlayerFlags[id] & SH_FLAG_HUDHELP ) {
			ShowSyncHudMsg(id, gHelpHudSync, "%s", gHelpHudMsg)
		}
	}
}
//----------------------------------------------------------------------------------------------
//Called when a client chooses a "team", not a "class type" (could be used to self kill)
public team_chosen(id)
{
	Assign_BitVar(gBlockMercyXpMask,id, true_for_macro)
}
//----------------------------------------------------------------------------------------------
//Called when a client types "kill" in the console
public client_kill(id)
{
	Assign_BitVar(gBlockMercyXpMask,id, true_for_macro)
}
//----------------------------------------------------------------------------------------------
public client_connect(id)
{
	// Don't want any left over residuals
	initPlayer(id)
}
//----------------------------------------------------------------------------------------------
public client_disconnected(id)
{
	// Don't want any left over residuals
	initPlayer(id)
	Assign_BitVar(gPlayerPutInServerMask, id, false_for_macro );
}
//----------------------------------------------------------------------------------------------
public client_putinserver(id)
{
	if ( id < 1 || id > gServersMaxPlayers ) return

	Assign_BitVar(gPlayerPutInServerMask, id, true_for_macro );

	// Find a czero bot to register Ham_Spawn
	/*if ( get_pcvar_num(bot_quota) > 0 && !gCZBotRegisterHam ) {
		for(new i=0;i<10;i++){
			console_print(0,"BOT LOGGGED AS CZBOT????^n")
			
		}
		// Delay for private data to initialize
		set_task(0.1, "czbotHookHam", id)
	}*/

	// Don't want to mess up already loaded XP
	if ( !Get_BitVar(gReadXPNextRoundMask, id) && gLongTermXP ) return

	// Load up XP if LongTerm is enabled
	if ( gLongTermXP ) {
		// Mid-round loads allowed?
		if(is_user_bot(id)){
			gPlayerLevel[id]=sh_set_user_lvl(id,generate_int(max(0,min(gBotsMinLevel,gBotsMaxLevel)),max(0,max(gBotsMinLevel,gBotsMaxLevel))))
			return;
		}
		if ( get_pcvar_num(sh_loadimmediate) ) {
			readXP(id)
		}
		else {
			Assign_BitVar(gReadXPNextRoundMask, id, true_for_macro);
		}
	}
	// If autobalance is on - promote this player by avg XP
	else if ( gAutoBalance ) {
		gPlayerXP[id] = getAverageXP()
	}
}
//----------------------------------------------------------------------------------------------
public czbotHookHam(id)
{
	// Thx to Avalanche and GunGame for which this method is based on.
	if ( gCZBotRegisterHam || !is_user_connected(id) ) return

	// Make sure it's a bot and if quota greater than 0 it's a cz bot.
	if ( get_pcvar_num(bot_quota) > 0) {
		// Post-spawn fix for cz bots, since RegisterHam does not work for them.
		RegisterHamFromEntity(Ham_Spawn, id, "ham_PlayerSpawn_Post", 1)
		RegisterHamFromEntity(Ham_TakeDamage, id, "ham_TakeDamage_Pre")
		for(new i=0;i<10;i++){
			console_print(0,"BOT LOGGGED AS CZBOT!!!!!^n")
			
		}
		gCZBotRegisterHam = true

		// Incase this CZ bot was spawned alive during a round, call the Ham_Spawn
		// because it would have happned before the RegisterHam.
		if ( is_user_alive(id) ) ham_PlayerSpawn_Post(id)
	}
}
//----------------------------------------------------------------------------------------------
getAverageXP()
{
	new count = 0
	new Float:sum = 0.0

	for ( new x = 1; x <= gServersMaxPlayers; x++) {
		if ( is_user_connected(x) && gPlayerXP[x] > 0 ) {
			count++
			sum += gPlayerXP[x]
		}
	}

	if ( count > 0 ) {
		return floatround(sum / count)
	}

	return 0
}
//----------------------------------------------------------------------------------------------
initPlayer(id)
{
	if ( id < 1 || id > gServersMaxPlayers ) return

	gPlayerXP[id] = 0
	gPlayerPowers[id][0] = 0
	gPlayerBinds[id][0] = 0
	gCurrentWeapon[id] = 0
	gPlayerStunTimer[id] = -1
	gPlayerGodTimer[id] = -1
	setLevel(id, 0)
	Assign_BitVar(gShieldRestrictMask, id, false_for_macro);
	gPlayerFlags[id] = SH_FLAG_HUDHELP;

	Assign_BitVar(gFirstRoundMask, id, true_for_macro);
	Assign_BitVar(gNewRoundSpawnMask, id, true_for_macro);
	Assign_BitVar(gIsPowerBannedMask,id, false_for_macro);
	Assign_BitVar(gReadXPNextRoundMask, id, gLongTermXP);

	clearAllPowers(id, false)
}
//----------------------------------------------------------------------------------------------
public fm_Touch(ptr, ptd)
{
	if ( !get_pcvar_num(sv_superheros) ) return FMRES_IGNORED
	if ( !pev_valid(ptr) || !pev_valid(ptd) ) return FMRES_IGNORED
	if ( ptd < 1 || ptd > gServersMaxPlayers ) return FMRES_IGNORED
	if ( !Get_BitVar(gShieldRestrictMask, ptd) ) return FMRES_IGNORED

	static entclass[32]
	entclass[0] = '^0'
	pev(ptr, pev_classname, entclass, charsmax(entclass))

	// Lets block the picking up of a shield
	if ( equal(entclass, "weapon_shield") ) {
		return FMRES_SUPERCEDE
	}

	return FMRES_IGNORED
}
//----------------------------------------------------------------------------------------------
// This is called when a user tries to buy a shield via a menu
public shieldbuy(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return PLUGIN_CONTINUE
	if ( id < 1 || id > gServersMaxPlayers ) return PLUGIN_CONTINUE

	if ( Get_BitVar(gShieldRestrictMask, id) ) {
		engclient_cmd(id, "menuselect", "10")
		client_print(id, print_center, "You are not allowed to buy a SHIELD due to a hero selection you have made")
		return PLUGIN_HANDLED
	}

	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
// This gets called when a user tries to buy a shield with the console command
public shieldqbuy(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return PLUGIN_CONTINUE
	if ( id < 1 || id > gServersMaxPlayers ) return PLUGIN_CONTINUE

	if ( Get_BitVar(gShieldRestrictMask, id) && cs_get_user_team(id) == CS_TEAM_CT ) {
		console_print(id, "[SH] You are not allowed to buy a SHIELD due to a hero selection you have made")
		client_print(id, print_center, "You are not allowed to buy a SHIELD due to a hero selection you have made")
		return PLUGIN_HANDLED
	}

	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
// This gets called when a user tries to use the autobuy feature
// Just block autobuying all together because they should have weapons already
public fn_autobuy(id)
{
	if ( !get_pcvar_num(sv_superheros) ) return PLUGIN_CONTINUE
	if ( id < 1 || id > gServersMaxPlayers ) return PLUGIN_CONTINUE

	if ( Get_BitVar(gShieldRestrictMask, id) ) {
		console_print(id, "[SH] You are not allowed to use AUTOBUY due to a hero selection you have made")
		client_print(id, print_center, "You are not allowed to use AUTOBUY due to a hero selection you have made")
		return PLUGIN_HANDLED
	}

	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
getVipFlags()
{
	static temp[8]
	get_pcvar_string(sh_blockvip, temp, charsmax(temp))

	return read_flags(temp)
}
//----------------------------------------------------------------------------------------------
getLoguserIndex()
{
	static loguser[80], name[32]
	read_logargv(0, loguser, charsmax(loguser))
	parse_loguser(loguser, name, charsmax(name))

	return get_user_index(name)
}
//----------------------------------------------------------------------------------------------
public vip_UserSpawned()
{
	// Save if user is a vip here instead of checking cs_get_user_vip all thru the code
	gXpBounsVIP = getLoguserIndex()
}
//----------------------------------------------------------------------------------------------
public vip_UserEscape()
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE

	new id = getLoguserIndex()

	if ( !is_user_connected(id) ) return PLUGIN_CONTINUE
	if ( id != gXpBounsVIP ) return PLUGIN_CONTINUE
	if ( cs_get_user_team(id) != CS_TEAM_CT ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	new XPtoGive = get_pcvar_num(sh_objectivexp)
	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, id,XPtoGive,XP_VIP_ESCAPE_XP)){
		server_print("Sh xp forward execute error.");
	}
	localAddXP(id, XPtoGive)
	chatMessage(id, _, "You got %d XP for escaping as the VIP", XPtoGive)
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public vip_Assassinated()
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE

	new attacker = getLoguserIndex()

	if ( !is_user_connected(attacker) ) return PLUGIN_CONTINUE
	if ( cs_get_user_team(attacker) != CS_TEAM_T ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	new XPtoGive = get_pcvar_num(sh_objectivexp)
	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, attacker,XPtoGive,XP_VIP_ASSASSINATE_XP)){
		server_print("Sh xp forward execute error.");
	}
	localAddXP(attacker, XPtoGive)
	chatMessage(attacker, _, "You got %d XP for assassinating the VIP", XPtoGive)
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public vip_Escaped()
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	new players[SH_MAXSLOTS], numplayers, ct
	new XPtoGive = get_pcvar_num(sh_objectivexp)

	get_players(players, numplayers, "h")

	// VIP is considered dead at this point, so we have to check dead players to find him
	for (new i = 0; i < numplayers; i++) {
		ct = players[i]
		if ( ct == gXpBounsVIP || (is_user_alive(ct) && cs_get_user_team(ct) == CS_TEAM_CT) ) {
			
			if (!ExecuteForward(fwd_ShXpPost, fwdReturn, ct,XPtoGive,XP_VIP_PROTECT_XP)){
				server_print("Sh xp forward execute error.");
			}		
			localAddXP(ct, XPtoGive)
			chatMessage(ct, _, "Your team got %d XP for a successful VIP esacpe", XPtoGive)
		}
	}
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public host_Killed()
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP) return

	new id = getLoguserIndex()

	if ( id < 1 || id > gServersMaxPlayers ) return

	new XPtoTake = get_pcvar_num(sh_objectivexp)
	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, id,XPtoTake, XP_KILL_HOSTAGE_XP)){
		server_print("Sh xp forward execute error.");
	}	
	localAddXP(id, -XPtoTake)
	chatMessage(id, _, "You lost %d XP for killing a hostage", XPtoTake)
}
//----------------------------------------------------------------------------------------------
public host_Rescued()
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP) return PLUGIN_CONTINUE

	new id = getLoguserIndex()

	if ( !is_user_connected(id) ) return PLUGIN_CONTINUE
	if ( cs_get_user_team(id) != CS_TEAM_CT ) return PLUGIN_CONTINUE
	if ( get_playersnum() < get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	// Give at least 1 xp per hostage even if sh_objectivexp is really low
	// gNumHostages should never be 0 if this is called so no need to check for div by 0
	new XPtoGive = max(1, floatround(get_pcvar_float(sh_objectivexp) / gNumHostages))
	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, id,XPtoGive,XP_HOSTAGE_RESCUED_XP)){
		server_print("Sh xp forward execute error.");
	}
	localAddXP(id, XPtoGive)
	chatMessage(id, _, "You got %d XP for rescuing a hostage", XPtoGive)
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public host_AllRescued()
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	new players[SH_MAXSLOTS], numplayers, ct
	new XPtoGive = get_pcvar_num(sh_objectivexp)

	get_players(players, numplayers, "ah")

	for (new i = 0; i < numplayers; i++) {
		ct = players[i]
		if ( cs_get_user_team(ct) != CS_TEAM_CT ) continue
		
		if (!ExecuteForward(fwd_ShXpPost, fwdReturn, ct,XPtoGive,XP_HOSTAGE_ALL_RESCUED_XP)){
			server_print("Sh xp forward execute error.");
		}
		localAddXP(ct, XPtoGive)
		chatMessage(ct, _, "Your team got %d XP for rescuing all the hostages", XPtoGive)
	}
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public bomb_HolderSpawned()
{
	new id = getLoguserIndex()

	if ( id < 1 || id > gServersMaxPlayers ) return

	// Find the Index of the bomb entity and save to be used as the one that gives xp
	new iWPNidx = -1
	while ((iWPNidx = engfunc(EngFunc_FindEntityByString, iWPNidx, "classname", "weapon_c4")) != 0) {
		if ( id == pev(iWPNidx, pev_owner) ) {
			// set iWPNidx to XP bomb
			gXpBounsC4ID = iWPNidx
			break
		}
	}
}
//----------------------------------------------------------------------------------------------
public bomb_planted(planter)
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE
	if ( !is_user_connected(planter) || !pev_valid(gXpBounsC4ID) ) return PLUGIN_CONTINUE
	if ( planter != pev(gXpBounsC4ID, pev_owner) ) return PLUGIN_CONTINUE
	if ( cs_get_user_team(planter) != CS_TEAM_T ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	// Only give this out once per round
	gXpBounsC4ID = -1

	new XPtoGive = get_pcvar_num(sh_objectivexp)
	
	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, planter,XPtoGive,XP_BOMB_PLANT_XP)){
		server_print("Sh xp forward execute error.");
	}
	localAddXP(planter, XPtoGive)
	chatMessage(planter, _, "You got %d XP for planting the bomb", XPtoGive)
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public bomb_defused(defuser)
{
	// Need to make sure gXpBounsC4ID was the bomb defused?
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE
	if ( !is_user_connected(defuser) ) return PLUGIN_CONTINUE
	if ( cs_get_user_team(defuser) != CS_TEAM_CT ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	new players[SH_MAXSLOTS], numplayers, ct
	new XPtoGive = get_pcvar_num(sh_objectivexp)

	get_players(players, numplayers, "ah")

	for (new i = 0; i < numplayers; i++) {
		ct = players[i]
		if ( cs_get_user_team(ct) != CS_TEAM_CT ){
			continue
		}
		
		if (!ExecuteForward(fwd_ShXpPost, fwdReturn, ct,XPtoGive,XP_BOMB_TARGET_SAVE_XP)){
			server_print("Sh xp forward execute error.");
		}
		localAddXP(ct, XPtoGive)
		chatMessage(ct, _, "Your team got %d XP for a successful bomb defusion", XPtoGive)
	}

	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, defuser,XPtoGive,XP_BOMB_DEFUSE_XP)){
		server_print("Sh xp forward execute error.");
	}
	localAddXP(defuser, XPtoGive)
	chatMessage(defuser, _, "Your got extra %d XP for being the defuser", XPtoGive)
	return PLUGIN_CONTINUE

}
//----------------------------------------------------------------------------------------------
public bomb_explode(planter, defuser)
{
	if ( !get_pcvar_num(sv_superheros) || !gObjectiveXP ) return PLUGIN_CONTINUE
	if ( get_playersnum() <= get_pcvar_num(sh_minplrsbhxp) ) return PLUGIN_CONTINUE

	new players[SH_MAXSLOTS], numplayers, terrorist
	new XPtoGive = get_pcvar_num(sh_objectivexp)

	get_players(players, numplayers, "ah")

	for (new i = 0; i < numplayers; i++) {
		terrorist = players[i]
		if ( cs_get_user_team(terrorist) != CS_TEAM_T ){
			continue
		}
		
		if (!ExecuteForward(fwd_ShXpPost, fwdReturn, terrorist,XPtoGive,XP_BOMB_EXPLODE_XP)){
			server_print("Sh xp forward execute error.");
		}
		localAddXP(terrorist, XPtoGive)
		chatMessage(terrorist, _, "Your team got %d XP for a successful bomb explosion", XPtoGive)

	}
	if (!ExecuteForward(fwd_ShXpPost, fwdReturn, planter,XPtoGive,XP_BOMB_PLANT_XP)){
		server_print("Sh xp forward execute error.");
	}
	localAddXP(planter, XPtoGive)
	chatMessage(planter, _, "Your got extra %d XP for being the planter", XPtoGive)

	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
getHeroLevel(heroIndex)
{
	return gSuperHeros[heroIndex][availableLevel]
}
//----------------------------------------------------------------------------------------------
getPlayerLevel(id)
{
	new newLevel = 0

	for ( new i = gNumLevels; i >= 0 ; i-- ) {
		if ( gXPLevel[i] <= gPlayerXP[id] ) {
			newLevel = i
			break
		}
	}
	static bool:user_is_bot; user_is_bot = bool:is_user_bot(id)
	new minLevel = clamp(get_pcvar_num((!user_is_bot)?sh_minlevel:sh_botsminlevel), 0, (!user_is_bot)?gNumLevels:min_macro(gBotsMaxLevel,gNumLevels))
	
	if ( newLevel < minLevel && !Get_BitVar(gReadXPNextRoundMask, id) ) {
		newLevel = minLevel
		gPlayerXP[id] = gXPLevel[newLevel]
	}
	if ( newLevel > gNumLevels ){
		newLevel = gNumLevels
	}

	if(user_is_bot){
		localAddXP(id,0)
	}
	return newLevel
}
//----------------------------------------------------------------------------------------------
// Use to set CVAR Variable to the proper level - If a Hero needs to know a level at least it's possible
setLevel(id, newLevel)
{
	// MAKE SURE THE VAR IS SET CORRECTLY...
	gPlayerLevel[id] = newLevel

}
//----------------------------------------------------------------------------------------------
testLevel(id)
{
	new newLevel, oldLevel, playerpowercount
	oldLevel = gPlayerLevel[id]
	newLevel = getPlayerLevel(id)

	// Play a Sound on Level Change!
	if ( oldLevel != newLevel ) {
		setLevel(id, newLevel)
		if ( newLevel != 0 ) client_cmd(id, "spk %s", gSoundLevel)
	}

	// Make sure player is allowed to have the heroes in their list
	if ( newLevel < oldLevel ) {
		new heroIndex
		playerpowercount = getPowerCount(id)
		for ( new x = 1; x <= gNumLevels && x <= playerpowercount; x++ ) {
			heroIndex = gPlayerPowers[id][x]
			if ( -1 < heroIndex < gSuperHeroCount ) {
				if ( getHeroLevel(heroIndex) > gPlayerLevel[id] ) {
					clearPower(id, x)
					x--
				}
			}
		}
	}

	// Uh oh - Rip away a level from powers if they loose a level
	playerpowercount = getPowerCount(id)
	if ( playerpowercount > newLevel ) {
		for ( new x = newLevel + 1; x <= playerpowercount && x <= SH_MAXLEVELS; x++ ) {
			clearPower(id, x) // Keep clearing level above cuz levels shift!
		}
		gPlayerPowers[id][0] = newLevel
	}

	// Go ahead and write this so it's not lost - hopefully no server crash!
	memoryTableUpdate(id)
}
//----------------------------------------------------------------------------------------------
public readXP(id)
{
	if ( !gLongTermXP ) return

	// Players XP already loaded, no need to do this again
	if ( !Get_BitVar(gReadXPNextRoundMask, id)) return

	static savekey[MAX_PLAYER_SAVE_KEY_LENGTH]

	// Get Key
	if ( !getSaveKey(id, savekey) ) {
		debugMsg(id, 1, "Invalid KEY found will try to Load XP again: ^"%s^"", savekey)
		set_task(5.0, "readXP", id)
		return
	}

	// Set if player is banned from powers or not
	checkBan(id, savekey)

	debugMsg(id, 1, "Loading XP using key: ^"%s^"", savekey)

	// Check Memory Table First
	if ( memoryTableRead(id, savekey) ) {
		debugMsg(id, 8, "XP Data loaded from memory table")
	}
	else if ( loadXP(id, savekey) ) {
		debugMsg(id, 8, "XP Data loaded from Vault, nVault, or MySQL save")
	}
	else {
		// XP Not able to load, will try again next round
		return
	}

	Assign_BitVar(gReadXPNextRoundMask, id, false_for_macro);
	memoryTableUpdate(id)
}
//----------------------------------------------------------------------------------------------
getSaveKey(id, savekey[MAX_PLAYER_SAVE_KEY_LENGTH])
{
	if ( is_user_bot(id) ) {
		static botname[MAX_PLAYER_SAVE_KEY_LENGTH]
		get_user_name(id, botname, charsmax(botname))

		// Get Rid of BOT Tag

		// PODBot
		replace(botname, charsmax(botname), "[POD]", "")
		replace(botname, charsmax(botname), "[P*D]", "")
		replace(botname, charsmax(botname), "[P0D]", "")

		// CZ Bots
		replace(botname, charsmax(botname), "[BOT] ", "")

		// Attempt to get rid of the skill tag so we save with bots true name
		new lastchar = strlen(botname) - 1
		if ( botname[lastchar] == ')' ) {
			for ( new x = lastchar - 1; x > 0; x-- ) {
				if ( botname[x] == '(' ) {
					botname[x - 1] = 0
					break
				}
				if ( !isdigit(botname[x]) ) break
			}
		}
		if ( botname[0] != '^0' ) {
			replace_all(botname, charsmax(botname), " ", "_")
			formatex(savekey, charsmax(savekey), "[BOT]%s", botname)
		}
	}
	else {	
		switch( get_pcvar_num(sh_saveby) )
		{
			//Forced save XP by name
			case 0: {
				get_user_name(id, savekey, charsmax(savekey))
			}

			//Auto Detect, save XP by SteamID or IP if LAN (default)
			case 1: {
				// Hack for STEAM's retardedness with listen servers
				if ( id == 1 && !is_dedicated_server() ) {
					copy(savekey, charsmax(savekey), "loopback")
				}
				else if ( get_pcvar_num(sv_lan) ) {
					get_user_ip(id, savekey, charsmax(savekey), 1)		// by ip without port
				}
				else {
					get_user_authid(id, savekey, charsmax(savekey))		// by steamid

					//Check both STEAM_ID_ and VALVE_ID_
					if ( equal(savekey[9], "LAN") ) {
						get_user_ip(id, savekey, charsmax(savekey), 1)	// by ip without port
					}
					else if ( equal(savekey[9], "PENDING") ) {
						// steamid not loaded yet, try again
						return false
					}
				}
			}

			//Forced save XP by IP
			case 2: {
				get_user_ip(id, savekey, charsmax(savekey), 1)
			}
		}
	}

	// Check to make sure we got something useable
	if ( savekey[0] == '^0' ) return false

	return true
}

//native sh_get_player_save_key_on_db(id,key_ret_result[])
public _sh_get_player_save_key_on_db(iPlugin,iParams){

	new id= get_param(1)
	new player_key_res[MAX_PLAYER_SAVE_KEY_LENGTH]={0, ...}

	getSaveKey(id,player_key_res)
	set_string(2,player_key_res,MAX_PLAYER_SAVE_KEY_LENGTH-1)
	
	


}
//----------------------------------------------------------------------------------------------
checkBan(id, const bankey[MAX_PLAYER_SAVE_KEY_LENGTH])
{
	if ( !file_exists(gBanFile) || Get_BitVar(gIsPowerBannedMask,id)) return

	new bool:idBanned, data[32]

	debugMsg(id, 4, "Checking for ban using key: ^"%s^"", bankey)

	new banFile = fopen(gBanFile, "rt")

	if ( !banFile ) {
		debugMsg(0, 0, "Failed to open nopowers.cfg, please verify file/folder permissions")
		return
	}

	while ( !feof(banFile) && !idBanned ) {
		fgets(banFile, data, charsmax(data))
		trim(data)

		switch(data[0]) {
			case '^0', '^n', ';', '/', '\', '#': continue
		}

		if ( equali(data, bankey) ) {
			idBanned = true;
			Assign_BitVar(gIsPowerBannedMask,id, true_for_macro);
			debugMsg(id, 1, "Ban loaded from banlist for this player")
		}
	}

	fclose(banFile)
}
//----------------------------------------------------------------------------------------------
memoryTableUpdate(id)
{
	if ( !get_pcvar_num(sv_superheros) || !gLongTermXP ) return
	if ( Get_BitVar(gIsPowerBannedMask,id) || Get_BitVar(gReadXPNextRoundMask, id)) return

	// Update this XP line in Memory Table
	static savekey[MAX_PLAYER_SAVE_KEY_LENGTH], x, powerCount

	if ( !getSaveKey(id, savekey) ) return

	// Check to see if there's already another id in that slot... (disconnected etc.)
	if ( gMemoryTableKeys[id][0] != '^0' && !equali(gMemoryTableKeys[id], savekey) ) {
		if ( gMemoryTableCount < gMemoryTableSize ) {
			copy(gMemoryTableKeys[gMemoryTableCount], charsmax(gMemoryTableKeys[]), gMemoryTableKeys[id])
			copy(gMemoryTableNames[gMemoryTableCount], charsmax(gMemoryTableNames[]), gMemoryTableNames[id])
			gMemoryTableXP[gMemoryTableCount] = gMemoryTableXP[id]
			gMemoryTableFlags[gMemoryTableCount] = gMemoryTableFlags[id]
			powerCount = gMemoryTablePowers[id][0]
			for ( x = 0; x <= powerCount && x <= SH_MAXLEVELS; x++ ) {
				gMemoryTablePowers[gMemoryTableCount][x] = gMemoryTablePowers[id][x]
			}
			gMemoryTableCount++  // started with position 33
		}
	}

	// OK copy to table now - might have had to write 1 record...
	copy(gMemoryTableKeys[id], charsmax(gMemoryTableKeys[]), savekey)
	get_user_name(id, gMemoryTableNames[id], charsmax(gMemoryTableNames[]))
	gMemoryTableXP[id] = gPlayerXP[id]
	gMemoryTableFlags[id] = gPlayerFlags[id]

	powerCount = getPowerCount(id)
	for ( x = 0; x <= powerCount && x <= SH_MAXLEVELS; x++ ) {
		gMemoryTablePowers[id][x] = gPlayerPowers[id][x]
	}
}
//----------------------------------------------------------------------------------------------
memoryTableRead(id, const savekey[])
{
	if ( !get_pcvar_num(sv_superheros) ) return false

	static x, p, idLevel, powerCount, tmpPowerCount, heroIndex

	for ( x = 1; x < gMemoryTableCount; x++ ) {
		if ( gMemoryTableKeys[x][0] != '^0' && equal(gMemoryTableKeys[x], savekey) ) {
			gPlayerXP[id] = gMemoryTableXP[x]
			idLevel = gPlayerLevel[id] = getPlayerLevel(id)
			setLevel(id, idLevel)
			gPlayerFlags[id] = gMemoryTableFlags[id]

			// Load the Powers
			gPlayerPowers[id][0] = 0
			
			tmpPowerCount = gMemoryTablePowers[x][0]
			
			powerCount = 0


			static bool:needs_update = false;

			needs_update = false
			for (p = 1; p <= idLevel && p <= tmpPowerCount; p++ ) {
				heroIndex =  gMemoryTablePowers[x][p]
				if(DEBUG){

					server_print("Someone tried to pick a hero from a memory table!")
				}
				new init_fwd_ret_id:fwd_result=INIT_FWD_PASS
				if(!ExecuteForward(fwd_HeroInit_Pre, fwd_result, id, heroIndex, SH_HERO_ADD)){

					server_print("Hero init pre forward execution error!!!")
					continue
				}
				if(fwd_result!=INIT_FWD_PASS){
					
					if(DEBUG){

						server_print("They failed!")
					}

					continue
				}

				initHero(id, heroIndex, SH_HERO_ADD)
				gPlayerPowers[id][powerCount+1] = heroIndex
				powerCount++

			}
			
			needs_update = (tmpPowerCount!=powerCount)
			if(needs_update){
				if(DEBUG){

					server_print("Update triggered!")
				}
				for (p = 1; p <= idLevel && p <= powerCount; p++ ) {
					
					heroIndex =  gPlayerPowers[x][p]
					gMemoryTablePowers[x][p] = heroIndex

				}
			}
			gPlayerPowers[id][0] = gMemoryTablePowers[x][0] = powerCount
			
	
			// Null this out so if the id changed - there won't be multiple copies of this guy in memory
			if ( id != x ) {
				gMemoryTableKeys[x][0] = '^0'
				memoryTableUpdate(id)
			}
			// Notify that this was found in memory...
			return true
		}
	}
	return false // If not found in memory table...
}
//----------------------------------------------------------------------------------------------
public plugin_end()
{
	// SAVE EVERYTHING...
	log_message("[SH] Making final XP save before plugin unloads")
	memoryTableWrite()

	// Final cleanup in the saving include
	saving_end()
	
}
//----------------------------------------------------------------------------------------------
readINI()
{
	static levelINIFile[128],
			iniActualFileName[128]
	
	levelINIFile[0] = 0
	
	iniActualFileName[0] = 0
	
	get_pcvar_string(sv_superhero_xp_ini_file_name,iniActualFileName,charsmax(iniActualFileName))

	formatex(levelINIFile, charsmax(levelINIFile), "%s/%s", gSHConfigDir,iniActualFileName)

	if ( !file_exists(levelINIFile) ){
	
		createINIFile(levelINIFile)
	
	}

	new levelsFile = fopen(levelINIFile, "rt")

	if ( !levelsFile ) {
		debugMsg(0, 0, "Failed to open %s, please verify file/folder permissions",iniActualFileName)
		return
	}

	// Only called once no need for static
	new data[1501], tag[20]
	new numLevels[6], loadCount = -1
	new XP[1501], XPG[1501]
	new LeftXP[32], LeftXPG[32]

	while (!feof(levelsFile)) {
		fgets(levelsFile, data, charsmax(data))
		trim(data)

		if ( data[0] == '^0' || equal(data, "##", 2) ) continue

		if ( equali(data, "NUMLEVELS", 9) ) {
			parse(data, tag, charsmax(tag), numLevels, charsmax(numLevels))
		}
		else if ( (equal(data, "XPLEVELS", 8) && !gLongTermXP) || (equal(data, "LTXPLEVELS", 10) && gLongTermXP) ) {
			copy(XP, charsmax(XP), data)
		}
		else if ( (equal(data, "XPGIVEN", 7) && !gLongTermXP) || (equal(data, "LTXPGIVEN", 9) && gLongTermXP) ) {
			copy(XPG, charsmax(XPG), data)
		}
	}
	fclose(levelsFile)

	if ( numLevels[0] == '^0' ) {
		debugMsg(0, 0, "No NUMLEVELS Data was found, aborting INI Loading")
		return
	}
	else if ( XP[0] == '^0' ) {
		debugMsg(0, 0, "No XP LEVELS Data was found, aborting INI Loading")
		return
	}
	else if ( XPG[0] == '^0' ) {
		debugMsg(0, 0, "No XP GIVEN Data was found, aborting INI Loading")
		return
	}

	debugMsg(0, 1, "Loading %s XP Levels", gLongTermXP ? "Long Term" : "Short Term")

	gNumLevels = str_to_num(numLevels)

	//This prevents variables from getting overflown
	if (gNumLevels > SH_MAXLEVELS) {
		debugMsg(0, 0, "NUMLEVELS in superhero.ini is defined higher than MAXLEVELS in the include file. Adjusting NUMLEVELS to %d", SH_MAXLEVELS)
		gNumLevels = SH_MAXLEVELS
	}

	//Get the data tag out of the way
	strbrkqt(XP, LeftXP, charsmax(LeftXP), XP, charsmax(XP))
	strbrkqt(XPG, LeftXPG, charsmax(LeftXPG), XPG, charsmax(XPG))

	while ( XP[0] != '^0' && XPG[0] != '^0' && loadCount < gNumLevels ) {
		loadCount++

		strbrkqt(XP, LeftXP, charsmax(LeftXP), XP, charsmax(XP))
		strbrkqt(XPG, LeftXPG, charsmax(LeftXPG), XPG, charsmax(XPG))

		gXPLevel[loadCount] = str_to_num(LeftXP)
		gXPGiven[loadCount] = str_to_num(LeftXPG)

		switch(loadCount) {
			case 0: {
				if ( gXPLevel[loadCount] != 0 ) {
					debugMsg(0, 0, "Level 0 must have an XP setting of 0, adjusting automatically")
					gXPLevel[loadCount] = 0
				}
			}
			default: {
				if ( gXPLevel[loadCount] < gXPLevel[loadCount - 1] ) {
					debugMsg(0, 0, "Level %d is less XP than the level before it (%d < %d), adjusting NUMLEVELS to %d", loadCount, gXPLevel[loadCount], gXPLevel[loadCount - 1], loadCount - 1)
					gNumLevels = loadCount - 1
					break
				}
			}
		}

		debugMsg(0, 3, "XP Loaded - Level: %d  -  XP Required: %d  -  XP Given: %d", loadCount, gXPLevel[loadCount], gXPGiven[loadCount])
	}

	if ( loadCount < gNumLevels ) {
		debugMsg(0, 0, "Ran out of levels to load, check your superhero.ini for errors. Adjusting NUMLEVELS to %d", loadCount)
		gNumLevels = loadCount
	}
}
//----------------------------------------------------------------------------------------------
createINIFile(const levelINIFile[])
{
	new levelsFile = fopen(levelINIFile, "wt")
	if (!levelsFile) {
		debugMsg(0, 0, "Failed to create superhero.ini, please verify file/folder permissions")
		return
	}

	fputs(levelsFile, "## NUMLEVELS  - The total Number of levels to award players^n")
	fputs(levelsFile, "## XPLEVELS   - How much XP does it take to earn each level (0..NUMLEVELS)^n")
	fputs(levelsFile, "## XPGIVEN    - How much XP is given when a Level(N) player is killed (0..NUMLEVELS)^n")
	fputs(levelsFile, "## LTXPLEVELS - Same as XPLEVELS but for Long-Term mode (sh_savexp 1)^n")
	fputs(levelsFile, "## LTXPGIVEN  - Same as XPGIVEN but for Long-Term mode (sh_savexp 1)^n")

	// Straight from WC3 - but feel free to change it in the INI file...
	fputs(levelsFile, "NUMLEVELS  10^n")
	fputs(levelsFile, "XPLEVELS   0 100 300 600 1000 1500 2100 2800 3600 4500 5500^n")
	fputs(levelsFile, "XPGIVEN    60 80 100 120 140 160 180 200 220 240 260^n")
	fputs(levelsFile, "LTXPLEVELS 0 100 200 400 800 1600 3200 6400 12800 25600 51200^n")
	fputs(levelsFile, "LTXPGIVEN  6 8 10 12 14 16 20 24 28 32 40")

	fclose(levelsFile)
}
//----------------------------------------------------------------------------------------------
createGiveWeaponConfig(const wpnBlockFile[])
{
	new blockWpnFile = fopen(wpnBlockFile, "wt")
	if ( !blockWpnFile ) {
		debugMsg(0, 0, "Failed to create shweapon.cfg, please verify file/folder permissions")
		return
	}

	fputs(blockWpnFile, "// Use this file to block SuperHero from giving weapons by map. This only blocks shmod from giving weapons.^n")
	fputs(blockWpnFile, "// For example you can block all heroes from giving any weapon on all ka_ maps instead of disabling the hero.^n")
	fputs(blockWpnFile, "// You can even force people to buy weapons for all maps by blocking all weapons on all maps.^n")
	fputs(blockWpnFile, "//^n")
	fputs(blockWpnFile, "// Usage for maps:^n")
	fputs(blockWpnFile, "// - The asterisk * symbol will act as wildcard or by itself will be all maps, ie de_* is all maps that start with de_^n")
	fputs(blockWpnFile, "// - If setting a map prefix with wildcard and setting a map that has the same prefix, place map name before the^n")
	fputs(blockWpnFile, "//     prefix is used to use it over the prefix. ie set de_dust before de_* to use de_dust over the de_* config.^n")
	fputs(blockWpnFile, "// Usage for weapon:^n")
	fputs(blockWpnFile, "// - Place available weapon shorthand names from list below inside quotes and separate by commas.^n")
	fputs(blockWpnFile, "// - Works like an on/off switch so if you set a weapon twice it will block then unblock it.^n")
	fputs(blockWpnFile, "// - A special ^"all^" shorthand name can be used to toggle all weapons at once.^n")
	fputs(blockWpnFile, "// Valid shorthand weapon names:^n")
	fputs(blockWpnFile, "// - all, p228, scout, hegrenade, xm1014, c4, mac10, aug, smokegrenade, elite, fiveseven, ump45, sg550, galil,^n")
	fputs(blockWpnFile, "// - famas, usp, glock18, awp, mp5navy, m249, m3, m4a1, tmp, g3sg1, flashbang, deagle, sg552, ak47, knife, p90^n")
	fputs(blockWpnFile, "//^n")
	fputs(blockWpnFile, "// Examples of proper usage are as follows (these can be used by removing the // from the line):^n")
	fputs(blockWpnFile, "// - below blocks sh from giving the awp and p90 on de_dust.^n")
	fputs(blockWpnFile, "//de_dust ^"awp, p90^"^n")
	fputs(blockWpnFile, "// - below blocks sh from giving all weapons on all ka_ maps.^n")
	fputs(blockWpnFile, "//ka_* ^"all^"^n")
	fputs(blockWpnFile, "// - below blocks sh from giving all weapons then unblocks hegrenade on all he_ maps.^n")
	fputs(blockWpnFile, "//he_* ^"all, hegrenade^"^n")

	fclose(blockWpnFile)
}
//----------------------------------------------------------------------------------------------
createHelpMotdFile(const helpMotdFile[])
{
	// Write as binary so if created on windows server the motd won't display double spaced
	new helpFile = fopen(helpMotdFile, "wb")
	if ( !helpFile ) {
		debugMsg(0, 0, "Failed to create sh_helpmotd.txt, please verify file/folder permissions")
		return
	}

	fputs(helpFile, "<html><head><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>^n")

	fputs(helpFile, "<b>How to get Heroes:</b>^n")
	fputs(helpFile, "As you kill opponents you gain Experience Points (XP), once you have^n")
	fputs(helpFile, "accumulated enough for a level up you will be able to choose a hero.^n")
	fputs(helpFile, "The higher the level of the person you kill the more XP you get.^n")
	fputs(helpFile, "The default starting point is level 0 and you cannot select any heroes.^n^n")

	fputs(helpFile, "<b>How to use Binds:</b>^n")
	fputs(helpFile, "To use some hero's powers you have to bind a key to:^n")
	fputs(helpFile, "	+power#^n^n")
	fputs(helpFile, "In order to bind a key you must open your console and use the bind command:^n")
	fputs(helpFile, "	bind ^"key^" ^"command^"^n^n")
	fputs(helpFile, "In this case the command is ^"+power#^". Here are some examples:^n")
	fputs(helpFile, "	bind f +power1		bind MOUSE3 +power2^n^n")

	fputs(helpFile, "<b>Available Say Commands:</b>^n")
	fputs(helpFile, "say /superherohelp	- This help menu^n")
	fputs(helpFile, "say /showmenu		- Displays Select Super Power menu^n")
	fputs(helpFile, "say /herolist		- Lets you see a list of heroes and powers^n")
	fputs(helpFile, "say /myheroes		- Displays your heroes^n")
	fputs(helpFile, "say /clearpowers	- Clears ALL powers^n")
	fputs(helpFile, "say /drop <hero>		- Drop one power so you can pick another^n")
	fputs(helpFile, "say /whohas <hero>		- Shows you who has a particular hero^n")
	fputs(helpFile, "say /playerskills [@ALL|@CT|@T|name] - Shows you what heroes other players have chosen^n")
	fputs(helpFile, "say /playerlevels [@ALL|@CT|@T|name] - Shows you what levels other players are^n^n")

	fputs(helpFile, "say /automenu	- Enable/Disable auto-show of Select Super Power menu^n")
	fputs(helpFile, "say /helpon	- Enable HUD Help message (by default only shown when dead)^n")
	fputs(helpFile, "say /helpoff	- Disable HUD Help message^n^n")

	fputs(helpFile, "Mod's Official Site: http://shero.alliedmods.net/")

	fputs(helpFile, "</pre></body></html>")

	fclose(helpFile)
}
//----------------------------------------------------------------------------------------------
buildHelpHud()
{
	// Max characters hud messages can be is 479
	// Message is 355 characters currently
	new n
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "SuperHero Mod Help^n^n")

	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "How To Use Powers:^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "--------------------^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "Input bind into console^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "Example:^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "bind h +power1^n^n")

	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "Say Commands:^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "--------------------^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/help^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/clearpowers^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/showmenu^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/drop <hero>^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/herolist^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/playerskills^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/playerlevels^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/myheroes^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/automenu^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "/help_of <hero>^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "--------------------^n")
	n += copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "Enable This HUD:  /helpon^n")
	copy(gHelpHudMsg[n], charsmax(gHelpHudMsg)-n, "Disable This HUD: /helpoff")
}
//----------------------------------------------------------------------------------------------
