#include <amxmisc>
#define I_WANT_BASIC_MACROS
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_consts.inc"
#include "./superheromod_help_files_includes/superheromod_help_files.inc"

#define MAX_SIZE_HTML 1900
#define LINE_FETCH_LEN 1024

static downloadurl_buff_base[128],
	downloadurl_buff[128],
	my_webserver_hostname[128],
	my_webserver_subdir[128],
	my_webserver_port;


new pcvar_download_url,
	pcvar_websserver_hostname,
	pcvar_websserver_port,
	pcvar_websserver_subdir


#define PLUGIN "Superhero help file funcs"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


#define help_cmd "help_of"

stock help_files_directory[STRLEN_FOR_FILES+1]
stock help_files_full_url_path[STRLEN_FOR_FILES+1]
stock help_files_full_url[STRLEN_FOR_FILES+1]

stock const config_directory_name[128]="/shero_help_files/"
stock const default_directory_name[128]="shero_def_dir/"
stock const default_index_name[128]="shero_no_help_found.html"
stock const default_title[128]="No Help Found for the specified hero."

stock default_directory[STRLEN_FOR_FILES+1]
stock default_file[STRLEN_FOR_FILES+1]
enum superhero_help_struct{

	TITLE[STRLEN_FOR_FILES+1],
	INDEX_NAME[STRLEN_FOR_FILES+1],
	DIR_NAME[STRLEN_FOR_FILES+1],
	STYLESHEET_PATH[STRLEN_FOR_FILES+1],
	HERO_NAME[MAX_HERO_NAME_LENGTH],

};

new const DEBUG = 1
stock superhero_help_files[SH_MAXHEROS][superhero_help_struct];

public plugin_init()
{
	// Plugin Info
	register_plugin(PLUGIN, VERSION, AUTHOR)

	pcvar_download_url = get_cvar_pointer("sv_downloadurl")


	pcvar_websserver_hostname = create_cvar("sh_help_webserver_hostname", "lenasattic.ddns.net")


	pcvar_websserver_port = create_cvar("sh_help_webserver_port", "11020")


	pcvar_websserver_subdir = create_cvar("sh_help_webserver_subdir", "webcrookedstuff/cstrike_folder")



	setup_configs()
	register_clcmd("print_help_files", "print_current_help_files")
	register_clcmd("say", "cl_say")


}

//sh_get_hero_id(string);

setup_configs(){

	get_pcvar_string(pcvar_websserver_hostname, my_webserver_hostname, charsmax(my_webserver_hostname))

	get_pcvar_string(pcvar_websserver_subdir, my_webserver_subdir, charsmax(my_webserver_subdir))

	my_webserver_port = get_pcvar_num(pcvar_websserver_port)


	get_configsdir(help_files_directory,  charsmax(help_files_directory))
	add(help_files_directory, charsmax(help_files_directory), config_directory_name, charsmax(config_directory_name))

	add(default_file, charsmax(default_file), help_files_directory, charsmax(help_files_directory))
	add(default_file, charsmax(default_file), default_directory_name, charsmax(default_directory_name))
	add(default_file, charsmax(default_file), default_index_name, charsmax(default_index_name))
	add(default_directory, charsmax(default_directory), help_files_directory, charsmax(help_files_directory))
	add(default_directory, charsmax(default_directory), default_directory_name, charsmax(default_directory_name))
	
	formatex(help_files_full_url_path, charsmax(help_files_full_url_path), "%s%s",my_webserver_subdir,help_files_directory)

	formatex(help_files_full_url, charsmax(help_files_full_url), "http://%s:%d%s",
										my_webserver_hostname,
										my_webserver_port,
										help_files_full_url_path)
	
	get_pcvar_string(pcvar_download_url, downloadurl_buff_base, charsmax(downloadurl_buff_base))


	formatex(downloadurl_buff, charsmax(downloadurl_buff), "%s%s", downloadurl_buff_base,help_files_directory)
	
	if(DEBUG>0){
	
		server_print("[SH Heroes Help]: The obtained sv_downloadurl is: %s^nAnd the url_base for our help files is: %s^n",
									downloadurl_buff_base,
									downloadurl_buff)

		server_print("[SH Heroes Help]: The full url is: %s^n",
									help_files_full_url)
		server_print("[SH Heroes Help]: The full path is: %s^n",
									help_files_full_url_path)

		server_print("[SH Heroes Help]: The base directory for these files is: %s^n",
									help_files_directory)
	
	}

	
	for(new i=0;i<SH_MAXHEROS;i++){
		
		set_hero_id_entry_to_default(i)
	}
	// Attempt to create directory if it does not exist
	if ( !dir_exists(help_files_directory) ) {
		mkdir(help_files_directory)
		if ( !dir_exists(help_files_directory) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											help_files_directory) 
			return
		}
	}
	if ( !dir_exists(default_directory) ) {
		mkdir(default_directory)
		if ( !dir_exists(default_directory) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											default_directory)
			return;
		}
	}
	fclose(fopen(default_file, "a+"));
	if(!file_exists(default_file)){
		log_error(AMX_ERR_NOTFOUND,"File of path %s (THE DEFAULT OAAANNEEEEEEE!!!!!11111!!!!!1!&!&!/&!) could not be created^nEven when it doesnt exist!!!^n",
										default_file)
		return
	}
}
set_hero_id_entry_to_default(hero_id){
	if((hero_id<0)||(hero_id>=SH_MAXHEROS)){
		return;
	}
	arrayset(superhero_help_files[hero_id][INDEX_NAME],0,STRLEN_FOR_FILES)
	arrayset(superhero_help_files[hero_id][DIR_NAME],0,STRLEN_FOR_FILES)
	arrayset(superhero_help_files[hero_id][TITLE],0,STRLEN_FOR_FILES)
	add(superhero_help_files[hero_id][INDEX_NAME],STRLEN_FOR_FILES,default_file, charsmax(default_file))
	add(superhero_help_files[hero_id][DIR_NAME],STRLEN_FOR_FILES,default_directory, charsmax(default_directory))
	add(superhero_help_files[hero_id][TITLE],STRLEN_FOR_FILES,default_title, charsmax(default_title))
}

public sh_on_create_hero_post(const heroID,const heroName[]){

	if (heroID<0 || heroID >=SH_MAXHEROS){
		return
	}

	
	add(superhero_help_files[heroID][HERO_NAME],STRLEN_FOR_FILES,heroName, 24)



}

//----------------------------------------------------------------------------------------------
public cl_say(id)
{
	static said[192]
	read_args(said, charsmax(said))
	remove_quotes(said)

	if ( !get_cvar_num("sv_superheros") ) {
		if ( containi(said, help_cmd) ) {
			sh_chat_message(id, _, "SuperHero Mod is currently disabled")
		}
		return PLUGIN_CONTINUE
	}

	// If first character is "/" start command check after that character
	new pos=0;
	if ( said[pos] == '/' ) pos++

	if ( equali(said[pos], help_cmd, 4) ) {
		show_hero_help(id, said)
		return PLUGIN_HANDLED
	}

	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public show_hero_help(id, const said[])
{
	static heroName[MAX_HERO_NAME_LENGTH],
			heroIndex=-1,
			spaceIdx; 
	
	heroIndex = -1
	spaceIdx = contain(said, " ")
	if ( spaceIdx > 0 && strlen(said) > spaceIdx+2 ) {
		copy(heroName, charsmax(heroName), said[spaceIdx+1] )
	}
	else {
		sh_chat_message(id, _, "Please provide at least two letters from the hero name you wish to check the help file for")
		return
	}

	heroIndex = sh_match_string_with_hero_name(id,heroName)

	if (heroIndex<0 || heroIndex >=SH_MAXHEROS){
		return
	}
	
	show_superhero_help_file_aux(id, heroIndex)
}
//----------------------------------------------------------------------------------------------
public plugin_natives(){

	register_native("superheromod_help_link_hero","_superheromod_help_link_hero");
	
	register_native("superheromod_help_show_hero_help","_superheromod_help_show_hero_help");
	
}

public _superheromod_help_show_hero_help(iPlugins,iParams){
	

	new id=get_param(1);
	new hero_id=get_param(2);

	show_superhero_help_file_aux(id,hero_id)

}
show_superhero_help_file_aux(id,hero_id){

	if(!is_user_connected(id)){
		return
	}
	if((hero_id<0)||(hero_id>=SH_MAXHEROS)){
		show_motd(id, default_file, default_title)
		return
	}

/*

	static full_buff_for_html[MAX_SIZE_HTML],
			tmp_line_buff[MAX_SIZE_HTML],
			curr_written,
			curr_read


	full_buff_for_html[0] = 0
	tmp_line_buff[0] = 0
	curr_written = 0
	curr_read = 0


	curr_written += formatex(full_buff_for_html[curr_written],
									charsmax(full_buff_for_html),
									"<!DOCTYPE html>^n<html>^n<head>^n^n^n")

	curr_written += formatex(full_buff_for_html[curr_written],
									charsmax(full_buff_for_html),
									"<base href=^"%s/%s/^"^n^n^n",
												help_files_full_url,
												superhero_help_files[hero_id][DIR_NAME])





<!DOCTYPE html>
<html>
<head>

<base href="http://lenasattic.ddns.net:11020/webcrookedstuff/cstrike_folder/addons/amxmodx/configs/shero_help_files/ksun_folder/">

<link type="text/css" rel="stylesheet" href="./help_menu_style.css">
</head>
<body>



*/

	show_motd(id, superhero_help_files[hero_id][INDEX_NAME],superhero_help_files[hero_id][TITLE])

}
public _superheromod_help_link_hero(iPlugins,iParams){
	new hero_id=get_param(1);
	static dir_name[STRLEN_FOR_FILES+1],
		index_name[STRLEN_FOR_FILES+1],
		title[STRLEN_FOR_FILES+1]
	
	
	if(HERO_ID_IS_VALID(hero_id)){
		return
	}
	arrayset(superhero_help_files[hero_id][INDEX_NAME],0,STRLEN_FOR_FILES)
	
	arrayset(superhero_help_files[hero_id][DIR_NAME],0,STRLEN_FOR_FILES)
			
	arrayset(superhero_help_files[hero_id][TITLE],0,STRLEN_FOR_FILES)
			
	get_string(2, superhero_help_files[hero_id][TITLE], STRLEN_FOR_FILES-1);
	get_string(3, dir_name, charsmax(dir_name));
	get_string(4, index_name, charsmax(index_name));
	add(superhero_help_files[hero_id][TITLE],STRLEN_FOR_FILES,title, charsmax(title))
	add(superhero_help_files[hero_id][DIR_NAME],STRLEN_FOR_FILES,help_files_directory, charsmax(help_files_directory))
	add(superhero_help_files[hero_id][DIR_NAME],STRLEN_FOR_FILES,dir_name, charsmax(dir_name))
	add(superhero_help_files[hero_id][INDEX_NAME],STRLEN_FOR_FILES,help_files_directory, charsmax(help_files_directory))
	add(superhero_help_files[hero_id][INDEX_NAME],STRLEN_FOR_FILES,dir_name, charsmax(dir_name))
	add(superhero_help_files[hero_id][INDEX_NAME],STRLEN_FOR_FILES,index_name, charsmax(index_name))
	
	if ( !dir_exists(superhero_help_files[hero_id][DIR_NAME]) ) {
		mkdir(superhero_help_files[hero_id][DIR_NAME])
		if ( !dir_exists(superhero_help_files[hero_id][DIR_NAME]) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											superhero_help_files[hero_id][DIR_NAME])
			set_hero_id_entry_to_default(hero_id)
			return;
		}
	}
	if(!file_exists(superhero_help_files[hero_id][INDEX_NAME])){
	
		fclose(fopen(superhero_help_files[hero_id][INDEX_NAME], "a+"));
		if(!file_exists(superhero_help_files[hero_id][INDEX_NAME])){
			log_error(AMX_ERR_NOTFOUND,"File of path %s could not be created^nEven when it doesnt exist!!!^n",
											superhero_help_files[hero_id][INDEX_NAME]) 
			set_hero_id_entry_to_default(hero_id)
			return
		}
	}
	/*server_print("Registered help file of hero named %s sucessfully!!!!!^n",hero_name)*/
	/*server_print_help_file(hero_id)*/
	
}
//----------------------------------------------------------------------------------------------
stock print_help_file(id,hero_index){

		if(is_user_connected(id)){
			console_print(id,"[SH] (Hero help files): Hero help title: %s",
						superhero_help_files[hero_index][TITLE])
			console_print(id,"[SH] (Hero help files): Hero help directory name: %s",
						superhero_help_files[hero_index][DIR_NAME])
			console_print(id,"[SH] (Hero help files): Hero help index name: %s",
						superhero_help_files[hero_index][INDEX_NAME])
			console_print(id,"[SH] (Hero help files): Hero name: %s",
						superhero_help_files[hero_index][HERO_NAME])
		}

}
//----------------------------------------------------------------------------------------------
stock server_print_help_file(hero_index){

		server_print("[SH] (Hero help files): Hero help title: %s",
					superhero_help_files[hero_index][TITLE])
		server_print("[SH] (Hero help files): Hero help directory name: %s",
						superhero_help_files[hero_index][DIR_NAME])
		server_print("[SH] (Hero help files): Hero help index name: %s",
						superhero_help_files[hero_index][INDEX_NAME])
		server_print("[SH] (Hero help files): Hero name: %s",
					superhero_help_files[hero_index][HERO_NAME])

}
//----------------------------------------------------------------------------------------------
public print_current_help_files(id){

	for(new i=0;i<SH_MAXHEROS;i++){
	
		if(is_user_connected(id)){
			print_help_file(id,i)
		}
	}

}



//fopen(const filename[], const mode[], bool:use_valve_fs = false, const valve_path_id[] = "GAME");
//file_exists(const file[], bool:use_valve_fs = false);
