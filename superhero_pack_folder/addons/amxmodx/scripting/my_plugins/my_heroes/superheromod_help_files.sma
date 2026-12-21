#include <amxmisc>
#include <newmenus>
#define I_WANT_BASIC_MACROS
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_consts.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt6.inc"
#include "./superheromod_help_files_includes/superheromod_help_files.inc"

#define KEYS (MENU_KEY_0|MENU_KEY_2|MENU_KEY_3|MENU_KEY_4|MENU_KEY_5|MENU_KEY_6|MENU_KEY_7|MENU_KEY_8|MENU_KEY_9|MENU_BACK|MENU_EXIT)

#define MAX_SIZE_HTML 1900
#define LINE_FETCH_LEN 1024

static num_registered_heroes;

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


stock help_files_directory[STRLEN_FOR_FILES+1]
stock help_files_titles_directory[STRLEN_FOR_FILES+1]
stock help_files_styles_directory[STRLEN_FOR_FILES+1]
stock help_files_full_url_path[STRLEN_FOR_FILES+1]
stock help_files_full_url[STRLEN_FOR_FILES+1]

stock const config_directory_name[128]="/shero_help_files/"
stock const titles_directory_name[128]="titles/"
stock const styles_directory_name[128]="styles/"

enum superhero_help_struct{

	DIR_NAME[STRLEN_FOR_FILES+1],
	STYLESHEET_PATH[STRLEN_FOR_FILES+1],
	TITLES_PATH[STRLEN_FOR_FILES+1],
	HERO_NAME[MAX_HERO_NAME_LENGTH],
	num_of_entries

};

new const DEBUG = 0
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
public plugin_cfg(){


	num_registered_heroes = sh_get_num_registered_heroes()

}
//sh_get_hero_id(string);

setup_configs(){

	get_pcvar_string(pcvar_websserver_hostname, my_webserver_hostname, charsmax(my_webserver_hostname))

	get_pcvar_string(pcvar_websserver_subdir, my_webserver_subdir, charsmax(my_webserver_subdir))

	my_webserver_port = get_pcvar_num(pcvar_websserver_port)


	get_configsdir(help_files_directory,  charsmax(help_files_directory))
	add(help_files_directory, charsmax(help_files_directory), config_directory_name, charsmax(config_directory_name))

	add(help_files_titles_directory, charsmax(help_files_titles_directory), help_files_directory, charsmax(help_files_directory))
	add(help_files_titles_directory, charsmax(help_files_titles_directory), titles_directory_name, charsmax(titles_directory_name))
	add(help_files_styles_directory, charsmax(help_files_styles_directory), help_files_directory, charsmax(help_files_directory))
	add(help_files_styles_directory, charsmax(help_files_styles_directory), styles_directory_name, charsmax(styles_directory_name))
	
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
	// Attempt to create directory if it does not exist
	if ( !dir_exists(help_files_directory) ) {
		mkdir(help_files_directory)
		if ( !dir_exists(help_files_directory) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											help_files_directory) 
			return
		}
	}
	if ( !dir_exists(help_files_titles_directory) ) {
		mkdir(help_files_titles_directory)
		if ( !dir_exists(help_files_titles_directory) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											help_files_titles_directory)
			return;
		}
	}
	if ( !dir_exists(help_files_styles_directory) ) {
		mkdir(help_files_styles_directory)
		if ( !dir_exists(help_files_styles_directory) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											help_files_styles_directory)
			return;
		}
	}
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

	if (heroIndex<0 || heroIndex >=num_registered_heroes){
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

write_into_html_buff(hero_id,full_buff_for_html[MAX_SIZE_HTML]){
	static curr_written


	full_buff_for_html[0] = 0
	curr_written = 0


	curr_written += formatex(full_buff_for_html[curr_written],
									charsmax(full_buff_for_html)-curr_written,
									"<!DOCTYPE html>^n<html>^n<head>^n^n^n")

	curr_written += formatex(full_buff_for_html[curr_written],
									charsmax(full_buff_for_html)-curr_written,
									"<base href=^"%s%s^">^n^n^n",
												help_files_full_url,
												superhero_help_files[hero_id][HERO_NAME])

	curr_written += formatex(full_buff_for_html[curr_written],
									charsmax(full_buff_for_html)-curr_written,
									"<link type=^"text/css^" rel=^"stylesheet^" href=^"./%s%s_style.css^">^n^n^n",
											styles_directory_name,
											superhero_help_files[hero_id][HERO_NAME])



									
	curr_written += formatex(full_buff_for_html[curr_written],
									charsmax(full_buff_for_html)-curr_written,
									"</head>^n^n<body>^n^n<pre>^nhello from pre^n</pre>^n^n</body>^n^n</html>")

	return curr_written
}
write_default_style_for_hero(full_buff_for_css[MAX_SIZE_HTML]){
	static curr_written

/*




 body {
  background-image: url('./undermyroom.png');
  background-repeat: no-repeat;
  background-attachment: fixed;
  background-size: 100% 100%;
}


*/
	full_buff_for_css[0] = 0
	curr_written = 0


	curr_written += formatex(full_buff_for_css[curr_written],
									charsmax(full_buff_for_css)-curr_written,
					"body {^n	background-repeat: no-repeat;^n	background-image: url('../undermyroom.png');^n	background-attachment: fixed;^n	background-size: 100% 100%;^n^n}^n")

	return curr_written
}
bool:show_superhero_help_file_aux(id,hero_id){

	if(!is_user_connected(id)){
		return false
	}
	if((hero_id<0)||(hero_id>=num_registered_heroes)){
		
		client_print(id,print_chat, "No such hero was found!")
		
		return false
	}

	if(superhero_help_files[hero_id][num_of_entries]<=0){

		client_print(id,print_chat, "The hero named ^"%s^" has no help file entries!",superhero_help_files[hero_id][HERO_NAME])
		return false

	}
	static title_for_menu[STRLEN_FOR_FILES]




	formatex(title_for_menu,STRLEN_FOR_FILES, "Help of %s", superhero_help_files[hero_id][HERO_NAME])



	new menuID = menu_create(title_for_menu, "sh_hero_help_submenu_handler")

	static menu_item_title_string[128],
			full_menu_item_title_string[128],
			item_string[128]
		
	static bool:should_show_menu;
	should_show_menu = false

	static bool:titles_file_present;
	

	titles_file_present = (superhero_help_files[hero_id][TITLES_PATH][0]!=0) //if it was initialized, it has to exist!
	
	static titles_file_handle;

	titles_file_handle = 0
	if(titles_file_present){
	

		titles_file_handle = fopen(superhero_help_files[hero_id][TITLES_PATH], "r+")

		if(!titles_file_handle){
			
			//Or maybe not...

			titles_file_present=false

		}
	}
	static curr_file_line_of_titles[128]

	static curr_chars_read_for_titles;

	curr_chars_read_for_titles = 0

	for (new i = 0; i < superhero_help_files[hero_id][num_of_entries]; i++) {
		
		formatex(menu_item_title_string,STRLEN_FOR_FILES, "%s: Pt.%d", title_for_menu, i+1)


		if(titles_file_present){

			curr_chars_read_for_titles = 
					fgets(titles_file_handle,curr_file_line_of_titles,charsmax(curr_file_line_of_titles))

		}
		formatex(menu_item_title_string,STRLEN_FOR_FILES, "%s: Pt.%d", title_for_menu, i+1)

		if(titles_file_present && (curr_chars_read_for_titles>1)){

			//At this stage, if we are here and we are at last line of actual titles,
			//this should be true
			//if we are indiscriminate, we will lose one character on the last title line.
			static bool:we_are_last_line_and_there_is_a_title;

			we_are_last_line_and_there_is_a_title = (i==(superhero_help_files[hero_id][num_of_entries]-1))
			static decrement_to_apply;

			decrement_to_apply = (we_are_last_line_and_there_is_a_title)?0:1
			curr_file_line_of_titles[curr_chars_read_for_titles-decrement_to_apply] = 0

			formatex(full_menu_item_title_string,STRLEN_FOR_FILES, "%s - %s",
																	menu_item_title_string,
																	curr_file_line_of_titles)



		}
		else{

			formatex(full_menu_item_title_string,STRLEN_FOR_FILES, "%s",
																menu_item_title_string)
		}
		
		if(feof(titles_file_handle)){

			fclose(titles_file_handle)
			titles_file_handle = 0
			titles_file_present = false	
		}

		bzero(item_string)

		formatex(item_string,STRLEN_FOR_FILES,"%s/%s_%d.html",
					superhero_help_files[hero_id][DIR_NAME],
					superhero_help_files[hero_id][HERO_NAME],i)
		
		if(!should_show_menu){

			should_show_menu = true

		}

		menu_additem(menuID,full_menu_item_title_string,item_string)

	}
	if(titles_file_present){

		fclose(titles_file_handle)
	}

	should_show_menu?menu_display(id,menuID):menu_destroy(menuID)
	
/*
									




<!DOCTYPE html>
<html>
<head>

<base href="http://lenasattic.ddns.net:11020/webcrookedstuff/cstrike_folder/addons/amxmodx/configs/shero_help_files/ksun_folder/">

<link type="text/css" rel="stylesheet" href="./help_menu_style.css">
</head>
<body>



*/

	//show_motd(id, superhero_help_files[hero_id][INDEX_NAME],superhero_help_files[hero_id][TITLE])

	return true
}
public sh_hero_help_submenu_handler(id, menu, item){


	if(item <0){

		return PLUGIN_HANDLED
	}

	static item_string[128],
			item_title[128]

	menu_item_getinfo(menu, item, _,item_string,sizeof(item_string),item_title,sizeof(item_title))


	show_motd(id, item_string, item_title)

	return PLUGIN_CONTINUE

}
public bool:_superheromod_help_link_hero(iPlugins,iParams){
	new hero_id=get_param(1),
		num_entries = get_param(2)


	if(num_entries<=0){
		if(DEBUG>0){
			server_print("Number of entries %d seems to be invalid. canceling hero help registration^n", num_entries)
			
		}

		return false
	}
	static index_name[STRLEN_FOR_FILES+1]

	

	
	
	if(!HERO_ID_IS_VALID(hero_id)){
		if(DEBUG>0){
			server_print("hero index %d seems to be invalid. canceling hero help registration^n", hero_id)
			
		}
		return false
	}



	static merged;
	merged = add(superhero_help_files[hero_id][DIR_NAME],STRLEN_FOR_FILES,help_files_directory, charsmax(help_files_directory))
	
	formatex(superhero_help_files[hero_id][DIR_NAME][merged],STRLEN_FOR_FILES-merged,"%s",superhero_help_files[hero_id][HERO_NAME])

	formatex(superhero_help_files[hero_id][TITLES_PATH],STRLEN_FOR_FILES,"%s%s_titles.txt",
					help_files_titles_directory,
					superhero_help_files[hero_id][HERO_NAME])

	formatex(superhero_help_files[hero_id][STYLESHEET_PATH],STRLEN_FOR_FILES,"%s%s_style.css",
					help_files_styles_directory,
					superhero_help_files[hero_id][HERO_NAME])

	if(DEBUG>0){

		server_print("We are about to create a directory with path:^n")

		server_print("%s^n",superhero_help_files[hero_id][DIR_NAME])
	}
	if ( !dir_exists(superhero_help_files[hero_id][DIR_NAME]) ) {
		mkdir(superhero_help_files[hero_id][DIR_NAME])
		if ( !dir_exists(superhero_help_files[hero_id][DIR_NAME]) ) {
			log_error(AMX_ERR_NOTFOUND,"Directory of path %s could not be created^nEven when it doesnt exist!!!^n",
											superhero_help_files[hero_id][DIR_NAME])
			superhero_help_files[hero_id][num_of_entries] = -1
			return false
		}
	}

	static file_handle;

	file_handle = 0;

	if(!file_exists(superhero_help_files[hero_id][TITLES_PATH])){

		file_handle = fopen(superhero_help_files[hero_id][TITLES_PATH], "w+")
		fclose(file_handle);
		if(!file_exists(superhero_help_files[hero_id][TITLES_PATH])){
			log_error(AMX_ERR_NOTFOUND,"Title file of path %s could not be created^nEven when it doesnt exist!!!^n",
											superhero_help_files[hero_id][TITLES_PATH])

			superhero_help_files[hero_id][TITLES_PATH][0] = 0

		}//if not existed but was created
		else if(DEBUG){

			server_print("We created a titles file for hero named %s!^n",superhero_help_files[hero_id][HERO_NAME])

			server_print("The title file path is: %s^n",superhero_help_files[hero_id][TITLES_PATH])
		}

	}//if already existed
	else if(DEBUG){

		server_print("We found a titles file for hero named %s!^n",superhero_help_files[hero_id][HERO_NAME])

		server_print("The title file path is: %s^n",superhero_help_files[hero_id][TITLES_PATH])
	}

	if(!file_exists(superhero_help_files[hero_id][STYLESHEET_PATH])){

		file_handle = fopen(superhero_help_files[hero_id][STYLESHEET_PATH], "w+")
		if(!file_exists(superhero_help_files[hero_id][STYLESHEET_PATH])){
			log_error(AMX_ERR_NOTFOUND,"Style file of path %s could not be created^nEven when it doesnt exist!!!^n",
											superhero_help_files[hero_id][STYLESHEET_PATH])

			superhero_help_files[hero_id][STYLESHEET_PATH][0] = 0

		}//if not existed but was created
		else {
			
			static curr_read,
				total_read
			curr_read = 0
			total_read = 0
			static any:full_buff_for_css[MAX_SIZE_HTML]
			static num_to_proceess;

			num_to_proceess = write_default_style_for_hero(full_buff_for_css)


			while((curr_read=fwrite_blocks(file_handle,full_buff_for_css[total_read],min(1024,num_to_proceess),BLOCK_CHAR))>0){

				if(DEBUG){

					server_print("We wrote stuff! into the css file!^n")
				}

				total_read += curr_read

				if(total_read>=num_to_proceess){

					break
				}



			}
			if(DEBUG){

				server_print("We created a style file for hero named %s!^n",superhero_help_files[hero_id][HERO_NAME])

				server_print("The style file path is: %s^n",superhero_help_files[hero_id][STYLESHEET_PATH])
			}
		}
		if(file_handle){

			fclose(file_handle);
		}

	}//if already existed
	else if(DEBUG){

		server_print("We found a styles file for hero named %s!^n",superhero_help_files[hero_id][HERO_NAME])

		server_print("The style file path is: %s^n",superhero_help_files[hero_id][STYLESHEET_PATH])
	}
	
	for(new i=0;i<num_entries;i++){

		file_handle = 0;
		bzero(index_name)

		merged = add(index_name,STRLEN_FOR_FILES,superhero_help_files[hero_id][DIR_NAME], STRLEN_FOR_FILES-1)
		
		formatex(index_name[merged],STRLEN_FOR_FILES-merged,"/%s_%d.html",superhero_help_files[hero_id][HERO_NAME],i)

		if(DEBUG>3){

			server_print("We are about to create a file with path:^n")

			server_print("%s^n",index_name)
		}
		

		if(file_exists(index_name)){

			superhero_help_files[hero_id][num_of_entries]++

			if(DEBUG){

				server_print("%d entries found so far!^n",superhero_help_files[hero_id][num_of_entries])
			}
			continue
		}
			
		file_handle = fopen(index_name, "w+")
		if(!file_exists(index_name)){
			log_error(AMX_ERR_NOTFOUND,"File of path %s could not be created^nEven when it doesnt exist!!!^n",
											index_name)
			
			fclose(file_handle);
			file_handle = 0
			continue
		}
		static any:full_buff_for_html[MAX_SIZE_HTML]
		static curr_read,
			total_read;
		curr_read = 0
		total_read = 0
		full_buff_for_html[0] = any:0

		static num_to_proceess;
		num_to_proceess = write_into_html_buff(hero_id,full_buff_for_html)


		while((curr_read=fwrite_blocks(file_handle,full_buff_for_html[total_read],min(1024,num_to_proceess),BLOCK_CHAR))>0){
			if(DEBUG){

				server_print("We wrote stuff! into help file number %d!^n",i)
			}

			total_read += curr_read

			if(total_read>=num_to_proceess){

				break
			}


		
		}

		
		superhero_help_files[hero_id][num_of_entries]++
		if(DEBUG){

			server_print("%d entries found so far!^n",superhero_help_files[hero_id][num_of_entries])
		}

		fclose(file_handle);

	}
	
	/*server_print("Registered help file of hero named %s sucessfully!!!!!^n",hero_name)*/
	/*server_print_help_file(hero_id)*/
	
	return true
}
//----------------------------------------------------------------------------------------------
stock print_help_file(id,hero_index){

		if(is_user_connected(id)){
			console_print(id,"[SH] (Hero help files): Hero help directory name: %s",
						superhero_help_files[hero_index][DIR_NAME])
			console_print(id,"[SH] (Hero help files): Hero name: %s",
						superhero_help_files[hero_index][HERO_NAME])
		}

}
//----------------------------------------------------------------------------------------------
stock server_print_help_file(hero_index){

		server_print("[SH] (Hero help files): Hero help directory name: %s",
						superhero_help_files[hero_index][DIR_NAME])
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
