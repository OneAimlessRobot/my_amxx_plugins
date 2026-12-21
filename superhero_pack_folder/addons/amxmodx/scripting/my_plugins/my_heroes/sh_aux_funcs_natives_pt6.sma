#define I_WANT_CONSTANTS
#define I_WANT_BASIC_MACROS
#include <amxmisc>
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"


#define PLUGIN "SH aux funcs 6: xtra help files"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt4.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt6.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt9.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt10.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt11.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt12.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt17.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt15.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt18.inc"
#include "sh_aux_stuff/sh_pokemon_dmg_framework_consts.inc"
#include "superheromod_configs_aux/superheromod_configs_header_const.inc"

#include "sh_aux_stuff/sh_aux_stuff_natives_pt6.inc"

stock help_files_directory[STRLEN_FOR_FILES+1]

#define HELP_FILE_URL_SUBFOLDER "addons/amxmodx/configs/shero_extra_help/"


static configs_directory[128],
	full_shero_extra_help_directory[128],
	downloadurl_buff_base[128],
	downloadurl_buff[128]

new pcvar_download_url

#define NUM_OF_EXTRA_HELP_FILES 4



stock const help_file_dir_name[128]="/shero_extra_help/"

enum help_file_disk_list_node{

	file_name[128],
	file_path[128],
	callback_name_for_filling[128],
	callback_id,
	bool:validated


}


new help_file_structs_array[NUM_OF_EXTRA_HELP_FILES][help_file_disk_list_node] = {

	{"sh_extra_help_motd.html", "", "createHelpMotdFile", -1, false},
	{"sh_extra_help_motd_2.html", "", "createHelpMotdFilePt2", -1, false},
	{"sh_extra_help_motd_3.html", "", "createHelpMotdFilePt3", -1, false},
	{"sh_extra_help_motd_4.html", "", "createHelpMotdFilePt4", -1, false}



}
new const DEBUG = 0

public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	
	pcvar_download_url = get_cvar_pointer("sv_downloadurl")

	register_clcmd("say", "cl_say")
    
	
}
setup_help_files_env(){
	// Set Up Config Files
	get_configsdir(help_files_directory,  charsmax(help_files_directory))
	add(help_files_directory, charsmax(help_files_directory), help_file_dir_name, charsmax(help_file_dir_name))

	// Attempt to create directory if it does not exist
	if ( !dir_exists(help_files_directory) ) {
		mkdir(help_files_directory)
	}
}
//----------------------------------------------------------------------------------------------
public createHelpMotdFile(const extraHelpFile){
	

	fputs(extraHelpFile, "say /help_of [part of hero name] -^n	Shows you a help page for a particular hero (if available)^n^n^n")
	fputs(extraHelpFile, "say /skins - show menu for skins depending on heroes equipped. Both weapons and body^n^n^n")

	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_properties_descriptions_print)
	fputs(extraHelpFile, " - shows a list of descriptions for all hero properties registered^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_properties_print)
	fputs(extraHelpFile, " - shows a list hero properties that a hero is currently registered with^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, player_flags_print)
	fputs(extraHelpFile, " - shows a list of hero properties a player currently has (due to equipped heroes)^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, admin_compatibility_print)
	fputs(extraHelpFile, " - shows a list of admin/limited server pick heroes^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_incompatible_pairs_print)
	fputs(extraHelpFile, " - shows a list of the incompatible hero pairs registered in the server^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_healthcaps_print)
	fputs(extraHelpFile, " - shows a list of health capped heroes registered in the server^n^n")
}
//----------------------------------------------------------------------------------------------
public createHelpMotdFilePt2(extraHelpFile){
	
	fputs(extraHelpFile, "Part 2 of extra help file!^n^n^n")

	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, check_map_blacklist_for_hero)
	fputs(extraHelpFile, " - shows a list of maps that a hero cannot be played on. Requires part of hero name^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, check_map_whitelist_for_hero)
	fputs(extraHelpFile, " - shows a list of the only maps that a hero can be played on. Requires part of hero name^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, check_map_blacklist)
	fputs(extraHelpFile, " - shows a list of heroes that are blacklisted for at least one map^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, check_map_whitelist)
	fputs(extraHelpFile, " - shows a list of heroes that are whitelisted for at least one map^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, check_what_damage_types_exist)
	fputs(extraHelpFile, " - shows a list of the damage types that exist!^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, player_damage_recoveries_print)
	fputs(extraHelpFile, " - shows a list of damage types that this player can currently recover hp from!^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_damage_recoveries_print)
	fputs(extraHelpFile, " - shows a list of damage types that a hero allows a user to recover from!^n^n")
	
}
//----------------------------------------------------------------------------------------------
public createHelpMotdFilePt3(extraHelpFile){
	
	fputs(extraHelpFile, "Part 3 of extra help file!^n^n^n")

	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, player_unhealable_hero_skip_flags)
	fputs(extraHelpFile, " - Shows a list of damage types a player will heal from even if using unhealable heroes! Requires part of hero name^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_unhealable_hero_skip_flags)
	fputs(extraHelpFile, " - Shows a list of heroes that skip unhealable flags!^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, player_projectile_weapons_print)
	fputs(extraHelpFile, " -  A list of projectile weapon flags that a player has due to equipped heroes^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, hero_projectile_weapons_print)
	fputs(extraHelpFile, " - Shows a list of projectile weapons for a hero!^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, apply_player_pokemon_stat_change)
	fputs(extraHelpFile, " - Parm1: playername. Parm2: boost id, Parm3: boost stages, Parm4 go up or go down^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, print_pokemon_stat_descriptions)
	fputs(extraHelpFile, " - Parm1: playername^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, reset_player_pokemon_stats)
	fputs(extraHelpFile, " - Parm1: playername^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, print_player_pokemon_stats)
	fputs(extraHelpFile, " - Print pokemon stats of a player^n^n^n")

	
}
//----------------------------------------------------------------------------------------------
public createHelpMotdFilePt4(extraHelpFile){
	
	fputs(extraHelpFile, "Part 4 of extra help file!^n^n^n")
/*

#define PICK_HERO_CMD "sh_pick_hero"
#define DROP_HERO_CMD "sh_discard_hero"
#define extra_help_cmd "extra_help"
#define general_help_cmd "general_help"
#define tmp_config_menu_cmd "sh_tmp_cfg_menu"

*/
	fputs(extraHelpFile, "(Chat) /")
	fputs(extraHelpFile, PICK_HERO_CMD)
	fputs(extraHelpFile, " <part of hero name> -  Pick a hero using a part of the hero name!^n^n^n")
	fputs(extraHelpFile, "(Chat) /")
	fputs(extraHelpFile, DROP_HERO_CMD)
	fputs(extraHelpFile, " <part of hero name> -  Drop a hero using a part of the hero name!^n^n^n")
	fputs(extraHelpFile, "(Chat) ")
	fputs(extraHelpFile, extra_help_cmd)
	fputs(extraHelpFile, " - Obtain these help prints^n^n^n")
	fputs(extraHelpFile, "(Chat) ")
	fputs(extraHelpFile, general_help_cmd)
	fputs(extraHelpFile, " - Main help file of server!^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, tmp_config_menu_cmd)
	fputs(extraHelpFile, " -  Tmp config menu (Experimental)^n^n^n")


	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, which_hero_has_prop_cmd)
	fputs(extraHelpFile, " -  Check which heroes have a property. Valid Property id required^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, loadout_print_cmd)
	fputs(extraHelpFile, " - Print a player's current loadout! Requires part of player name. Takes optional hero property id for filtering^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, config_print_cmd)
	fputs(extraHelpFile, " - Print a config of a player! Requires player name and config index^n^n^n")
	fputs(extraHelpFile, "(console) ")
	fputs(extraHelpFile, config_store_cmd)
	fputs(extraHelpFile, " -  Stores current config of a player in one of their slots. Requires player name and config index^n^n^n")

	
}
//----------------------------------------------------------------------------------------------
showExtraHelp(id)
{	
	if(help_file_structs_array[0][validated]){
		show_motd(id, help_file_structs_array[0][file_path], "SuperHero extra Help")
	}
}
//----------------------------------------------------------------------------------------------
setupHelpMotds()
{

	setup_help_files_env()
	
	static extraHelpFile;

	for(new i = 0; i< NUM_OF_EXTRA_HELP_FILES; i++){

		formatex(help_file_structs_array[i][file_path], 127, "%s%s",help_files_directory, help_file_structs_array[i][file_name])
		extraHelpFile = 0

		if ( file_exists(help_file_structs_array[i][file_path]) ) {

			if(DEBUG>0){
			
				server_print("Deleting existing help file with path: %s^n",
						help_file_structs_array[i][file_path])
			
			}
			delete_file(help_file_structs_array[i][file_path])
		}
		// Write as binary so if created on windows server the motd won't display double spaced
		extraHelpFile = fopen(help_file_structs_array[i][file_path], "wb")
		if ( !extraHelpFile ) {
			log_amx("Failed to create %s, please verify file/folder permissions",help_file_structs_array[i][file_path])
			
		}
		else
		{
			help_file_structs_array[i][callback_id] = get_func_id(help_file_structs_array[i][callback_name_for_filling])
			if(help_file_structs_array[i][callback_id]<0){

				
				fclose(extraHelpFile)
				continue
			}
			
			fputs(extraHelpFile, "<!DOCTYPE html><html><head>")
			fputs(extraHelpFile, "<base href=^"")
			fputs(extraHelpFile, downloadurl_buff)
			fputs(extraHelpFile, "^"><style type=^"text/css^">pre{color:#FFB000;}body{background:#000000;margin-left:8px;margin-top:0px;}</style></head><body><pre>")


			callfunc_begin_i(help_file_structs_array[i][callback_id])
			callfunc_push_int(extraHelpFile)
			callfunc_end()



			new iprev = (i-1),
				inext = (i+1)

			if(iprev >= 0){

				fputs(extraHelpFile, "<a href=^"./")
				fputs(extraHelpFile, help_file_structs_array[iprev][file_name])
				fputs(extraHelpFile, "^">Previous extra help file entry</a>^n")
			}
			if(inext < NUM_OF_EXTRA_HELP_FILES){

				fputs(extraHelpFile, "<a href=^"./")
				fputs(extraHelpFile, help_file_structs_array[inext][file_name])
				fputs(extraHelpFile, "^">Next extra help file entry</a>^n")
			}

			fputs(extraHelpFile, "</pre></body></html>")

			fclose(extraHelpFile)

			help_file_structs_array[i][validated] = true
		}
		
		help_file_structs_array[i][validated] = true

	
	}

}
public plugin_cfg(){


prepare_shero_aux_lib_pt6()


}
public cl_say(id){

	static said[192]
	read_args(said, charsmax(said))
	remove_quotes(said)

	if ( !get_cvar_num("sv_superheros") ) {
		if ( containi(said, extra_help_cmd) ||  containi(said, general_help_cmd)  ) {
			sh_chat_message(id, _, "SuperHero Mod is currently disabled")
		}
		return PLUGIN_CONTINUE
	}

	
	if ( containi(said, "models") != -1 || containi(said, "superhero") != -1 ) {
		sh_chat_message(id, _, "For additional help with SuperHero Mod, say: /%s or /%s",
							extra_help_cmd,
							general_help_cmd)
		
		return PLUGIN_CONTINUE
	}

	// If first character is "/" start command check after that character
	new pos=0;
	if ( said[pos] == '/' ) pos++

	if ( equali(said[pos], extra_help_cmd, 4) ) {
		showExtraHelp(id)
		return PLUGIN_HANDLED
	}
	if ( equali(said[pos], general_help_cmd, 4) ) {
		show_motd(id,"motd.txt","REBORN SUPERHERO MOD general help file")
		return PLUGIN_HANDLED
	}


	return PLUGIN_CONTINUE
}
public plugin_natives(){


	register_native("prepare_shero_aux_lib_pt6","_prepare_shero_aux_lib_pt6");
}

public _prepare_shero_aux_lib_pt6(iPlugins, iParams){
	
	
	get_configsdir(configs_directory, charsmax(configs_directory))

	get_pcvar_string(pcvar_download_url, downloadurl_buff_base, charsmax(downloadurl_buff_base))
	formatex(full_shero_extra_help_directory, charsmax(full_shero_extra_help_directory),"%s%s", configs_directory,help_file_dir_name)

	formatex(downloadurl_buff, charsmax(downloadurl_buff), "%s%s", downloadurl_buff_base,full_shero_extra_help_directory)
	
	if(DEBUG>0){
	
		server_print("[SH Extra Help]: The obtained sv_downloadurl is: %s^n",
									downloadurl_buff_base)

		server_print("And the url_base for extra help files is: %s^n",
									downloadurl_buff)

		server_print("[SH Extra Help]: The base directory for these files is: %s^n",
									full_shero_extra_help_directory)
	
	}

	setupHelpMotds()
	server_print("%s innited!^n",PLUGIN)
}
