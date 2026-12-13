#define I_WANT_QUICK_CHECKS
#include "../include/amxmod.inc"
#include "../include/amxmodx.inc"
#include "../include/amxmisc.inc"
#include "../../include/sqlx.inc"
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "superheromod_configs_aux/superheromod_configs_header_const.inc"
#include "superheromod_configs_aux/superheromod_configs_header.inc"



#define PLUGIN "Superhero config_funcs"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


#define SHCONFIGS_CFG_FILENAME "shero_configs.cfg"
#define SHCONFIGS_CFG_DIRECTORY "/shero_configs"

#define MAX_CHARS_STRING 128
#define MAX_CONFIGS_PER_PLAYER_HARD_CAP 20




stock Handle:MySQL_Handle,
    Handle:MySQL_Tuple

stock shconfigs_cfg_folder[128],shconfigs_cfg_file[128]


#define MAX_PLAYER_NUM_CONFIG_SLOTS 10


static memory_table_player_configs[SH_MAXHEROS][MAX_PLAYER_NUM_CONFIG_SLOTS]


/*

    to check if a player "id" has hero "hero_id" (eg. "10") in config number "config_id" (eg. "5"):


    Get_BitVar(memory_table_player_configs[hero_id][config_id], id)


    to assign a value to a player with the same parameters...


    Assign_BitVar(memory_table_player_configs[hero_id][config_id], id, true_for_macro/false_for_macro)




*/
stock bool:number_of_configs_allowed(num){


    return ((num>=1) && (num<= MAX_CONFIGS_PER_PLAYER_HARD_CAP))

}

stock const DEFAULT_DB_NAME[MAX_CHARS_STRING] = "sh_skill_configs"
stock const DEFAULT_USER_NAME[MAX_CHARS_STRING] = "Terezka_Broucku"
stock const DEFAULT_USER_PASS[MAX_CHARS_STRING] = "white_gown_queen_xd"


enum setting_ids{
    SETTING_MAX_NUM_CONFIGS=0,
    SETTING_MYSQL_HOST,
    SETTING_MYSQL_DB,
    SETTING_MYSQL_USER,
    SETTING_MYSQL_PASS,
    SETTING_MYSQL_ROOT_USER,
    SETTING_MYSQL_ROOT_PASS,
    MAX_SETTING_IDS
}
enum setting_init_data_type{
    data_type_num=0,
    data_type_float,
    data_type_str,
    max_setting_init_data_type

}
stock const setting_init_data_type_names[_:max_setting_init_data_type][]={
    "INT",
    "FLOAT",
    "STRING"
}
enum setting_struct{
    cvar_p,
    value_num,
    Float:value_float,
    value_string[MAX_CHARS_STRING]
}
enum cvar_struct{

    setting_data_type,
    default_value[MAX_CHARS_STRING],
    setting_name[MAX_CHARS_STRING],
    cvar_name[MAX_CHARS_STRING]

}
stock const CVAR_INIT[_:MAX_SETTING_IDS][cvar_struct]={
    
    {_:data_type_num,"10","max_configs_per_player","sh_max_configs_per_player"},
    {_:data_type_str,"","configs_db_host","sh_configs_db_host"},
    {_:data_type_str,"","configs_db_name","sh_configs_db_name"},
    {_:data_type_str,"","configs_db_user","sh_configs_db_user"},
    {_:data_type_str,"","configs_db_password","sh_configs_db_password"},
    {_:data_type_str,"","configs_db_root_user","sh_configs_db_root_user"},
    {_:data_type_str,"","configs_db_root_password","sh_configs_db_root__password"}
}

stock setting_struct_arr[_:MAX_SETTING_IDS][setting_struct]


stock initialize_settings(){

    for(new i=0;i<_:MAX_SETTING_IDS;i++){
        setting_struct_arr[i][cvar_p]=create_cvar(CVAR_INIT[i][cvar_name],CVAR_INIT[i][default_value])
    }
}

stock assign_setting_values(){

    for(new i=0;i<_:MAX_SETTING_IDS;i++){
       // server_print("Assigning value on setting named %s:^nfrom cvar named %s (with type %s)...^n^n",CVAR_INIT[i][setting_name],CVAR_INIT[i][cvar_name],setting_init_data_type_names[CVAR_INIT[i][setting_data_type]])
        switch(CVAR_INIT[i][setting_data_type]){
            case data_type_num:{
                setting_struct_arr[i][value_num]=get_pcvar_num(setting_struct_arr[i][cvar_p])
                //server_print("^n...with value %d^n^n",setting_struct_arr[i][value_num])
            }
            case data_type_float:{

                setting_struct_arr[i][value_float]=get_pcvar_float(setting_struct_arr[i][cvar_p])
                //server_print("^n...with value %0.2f^n^n",setting_struct_arr[i][value_float])
                
            }
            case data_type_str:{
                
                get_pcvar_string(setting_struct_arr[i][cvar_p], setting_struct_arr[i][value_string], MAX_CHARS_STRING)
                //server_print("^n...with value %s^n^n",setting_struct_arr[i][value_string])
                
            }
            default:{

                continue
            }


        }
    }


}

/*
//these work

sh_get_player_save_key_on_db(id,player_key_from_id)
        
client_cmd(id,"clearpowers")
    


 */



//----------------------------------------------------------------------------------------------
public plugin_init()
{
    // Plugin Info
    register_plugin(PLUGIN, VERSION, AUTHOR)

    
    register_concmd(loadout_print_cmd,loadout_print_cmd,ADMIN_ALL,"Print current skills of a player")
    
    register_concmd(config_print_cmd,config_print_cmd,ADMIN_IMMUNITY,"Print current config of a player")
    
    register_concmd(config_store_cmd,config_store_cmd,ADMIN_IMMUNITY,"Store current loadout of a player into a config!")
    
    initialize_settings()
    setupConfig()
    loadConfig()
    loadCVARS()
    initialize_config_engine()



}
public plugin_natives(){

    register_native("fetch_player_config", "_fetch_player_config")

}

bool:clear_user_config(id, config_id=0){


    if(!client_is_within_range(id)){

        return false
    }

    if((config_id<0) ||(config_id >= MAX_PLAYER_NUM_CONFIG_SLOTS)){

        return false

    }

    for(new i=0;i<SH_MAXHEROS;i++){

        Assign_BitVar(memory_table_player_configs[i][config_id], id, false_for_macro)
    }
    
    return true

}
bool:store_player_config(id, config_id=0){

    if(!client_is_within_range(id)){

        return false
    }

    if((config_id<0) ||(config_id >= MAX_PLAYER_NUM_CONFIG_SLOTS)){

        return false

    }

    static hero_array[SH_MAXHEROS],
            num_heroes = 0;

    num_heroes = 0

    store_player_heroes(id,hero_array,num_heroes)
    
    if(num_heroes<=0){

        return false
    
    }

    clear_user_config(id, config_id)

    for(new i=0; i<num_heroes; i++){

        static hero_id_here;

        hero_id_here = hero_array[i]
        
        Assign_BitVar(memory_table_player_configs[hero_id_here][config_id], id, true_for_macro)


    }

    return true


}

print_player_config(id, tg_player, config_id=0){

    if(!client_is_within_range(id)||!client_is_within_range(tg_player)){

        return
    }

    static curr_hero_name_here[MAX_HERO_NAME_LENGTH]

    curr_hero_name_here[0] = 0

    for(new i=0;i<SH_MAXHEROS;i++){

        if(Get_BitVar(memory_table_player_configs[i][config_id],tg_player)){


            static bool:hero_id_is_valid;
            
            hero_id_is_valid = sh_get_hero_name_from_id(i,curr_hero_name_here)

            if(hero_id_is_valid){
                
                console_print(id, "- %s^n",curr_hero_name_here)

            }

        }



    }



}


print_user_loadout(id, tg_player, hero_property_flags_id:hero_property_filter=enum_minus_one){

    static hero_array[SH_MAXHEROS],
            num_heroes = 0;

    num_heroes = 0

    store_player_heroes(tg_player,hero_array,num_heroes, hero_property_filter)
    
    if(num_heroes<=0){

        console_print(id, "No heroes found^n")
        
        return
    
    }
    static curr_hero_name_here[MAX_HERO_NAME_LENGTH]

    curr_hero_name_here[0] = 0

    for(new i=0; i<num_heroes; i++){

        static hero_id_here;

        hero_id_here = hero_array[i]

        sh_get_hero_name_from_id(hero_id_here,curr_hero_name_here)

        
        console_print(id, "- %s^n",curr_hero_name_here)


        curr_hero_name_here[0] = 0

    }

}

store_player_heroes(id, hero_array[SH_MAXHEROS], &num_heroes = 0, hero_property_flags_id:hero_property_filter=enum_minus_one){

    num_heroes = 0;
    if(!client_is_within_range(id)){

        return
    }
    for(new i=0;i<SH_MAXHEROS;i++){

        if(hero_property_filter>=enum_zero){
            
            if(!sh_get_hero_bit(i,hero_property_filter)){

                continue
            }
        
        }
        if(sh_get_user_has_hero(id,i)){

            hero_array[num_heroes] = i
            num_heroes++
        }



    }


}
public amx_store_config(id,level,cid){

    if (!cmd_access(id,level,cid,2))
        return PLUGIN_HANDLED

    new arg[32]
    read_argv(1,arg,31)
    
    static config_id;

    config_id = enum_minus_one;

    new player = cmd_target(id,arg,2)

    if(!player){

        console_print(id, "Error: String %s did not match the name of exactly one currently connected player^n",
                        arg)

        return PLUGIN_HANDLED


    }


    config_id = read_argv_int(2)

    static client_name[128]

    get_user_name(player, client_name, charsmax(client_name))

    if((config_id>=0)&&(config_id<MAX_PLAYER_NUM_CONFIG_SLOTS)){

        console_print(id, "Fetching heroes on config %d from player named %s!^n",config_id,
                                        client_name)

    }
    else{

        console_print(id, "Invalid config id %d! It must be between %d and %d!^nNot printing^n",config_id,0,MAX_PLAYER_NUM_CONFIG_SLOTS)


        return PLUGIN_HANDLED
    }
    
    store_player_config(player,config_id)
    return PLUGIN_HANDLED

}
public amx_print_config(id,level,cid){

    if (!cmd_access(id,level,cid,2))
        return PLUGIN_HANDLED

    new arg[32]
    read_argv(1,arg,31)
    
    static config_id;

    config_id = enum_minus_one;

    new player = cmd_target(id,arg,2)

    if(!player){

        console_print(id, "Error: String %s did not match the name of exactly one currently connected player^n",
                        arg)

        return PLUGIN_HANDLED


    }


    config_id = read_argv_int(2)

    static client_name[128]

    get_user_name(player, client_name, charsmax(client_name))

    if((config_id>=0)&&(config_id<MAX_PLAYER_NUM_CONFIG_SLOTS)){

        console_print(id, "Fetching heroes on config %d from player named %s!^n",config_id,
                                        client_name)

    }
    else{

        console_print(id, "Invalid config id %d! It must be between %d and %d!^nNot printing^n",config_id,0,MAX_PLAYER_NUM_CONFIG_SLOTS-1)


        return PLUGIN_HANDLED
    }

    print_player_config(id,player,config_id)
    
    return PLUGIN_HANDLED
}
public amx_print_loadout(id,level,cid){

    if (!cmd_access(id,level,cid,1))
        return PLUGIN_HANDLED

    new arg[32]
    read_argv(1,arg,31)
    new argc_here;

    argc_here = read_argc()
    static hero_property_flags_id:hero_prop;

    hero_prop = enum_minus_one;

    new player = cmd_target(id,arg,2)

    if(!player){

        console_print(id, "Error: String %s did not match the name of exactly one currently connected player^n",
                        arg)

        return PLUGIN_HANDLED


    }
    if(argc_here >= 3){


        hero_prop = hero_property_flags_id:read_argv_int(2)


    }
    static client_name[128]

    get_user_name(player, client_name, charsmax(client_name))

    if((hero_prop>=enum_zero)&&(hero_prop<hero_property_flags_id)){

        console_print(id, "Fetching heroes with property %d from player named %s!^n",hero_prop,
                                        client_name)

    }
    else{

        console_print(id, "Fetching heroes from player named %s!^n", client_name)

        hero_prop = enum_minus_one
    }


    print_user_loadout(id,player,hero_prop)
    
    return PLUGIN_HANDLED
}

public sh_client_spawn(id){

	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}


}
public bool:_fetch_player_config(iPlugin,iParams){

    new player_id= get_param(1)
    new config_id= get_param(2)

    new player_key_from_id[MAX_PLAYER_SAVE_KEY_LENGTH]
    sh_get_player_save_key_on_db(player_id,player_key_from_id)
    server_print("This is a dummy function, for now.^nConfig utility not yet implemented!^nDummy parameters received:^nplayer_id= %d^nconfig_id: %d^nTheir save key is: %s^n",
                        player_id,
                        config_id,
                        player_key_from_id)

    
    return true


}
loadCVARS(){

    assign_setting_values()



}
//----------------------------------------------------------------------------------------------
setupConfig()
{
    // Set Up Config Files
    get_configsdir(shconfigs_cfg_folder, charsmax(shconfigs_cfg_folder))
    add(shconfigs_cfg_folder, charsmax(shconfigs_cfg_folder), SHCONFIGS_CFG_DIRECTORY, 20)

    // Attempt to create directory if it does not exist
    if ( !dir_exists(shconfigs_cfg_folder) ) {
        mkdir(shconfigs_cfg_folder)
    }

    formatex(shconfigs_cfg_file, charsmax(shconfigs_cfg_file), "%s/%s", shconfigs_cfg_folder,SHCONFIGS_CFG_FILENAME)
}


//----------------------------------------------------------------------------------------------
loadConfig()
{
	//Load SH Config File
	if ( file_exists(shconfigs_cfg_file) ) {
		
		log_amx("Loading shero_configs.cfg")

		server_cmd("exec %s", shconfigs_cfg_file)

		server_exec()
	}
	else {
		log_amx("Could not find %s file", shconfigs_cfg_file)
	}
}

mySQLConnectForConfigs()
{

    // Only create the tuple it was not done yet or a connection could not be made
    if ( !MySQL_Tuple ) {
        

        //mysql only for now
        SQL_SetAffinity("mysql")

        // Set up the tuple, cache the information
        MySQL_Tuple = SQL_MakeDbTuple(setting_struct_arr[SETTING_MYSQL_HOST][value_string],
                                setting_struct_arr[SETTING_MYSQL_USER][value_string],
                                setting_struct_arr[SETTING_MYSQL_PASS][value_string],
                                setting_struct_arr[SETTING_MYSQL_DB][value_string])
    }

    // Attempt to connect
    static error[128]
    new errcode
    if ( MySQL_Tuple ) MySQL_Handle = SQL_Connect(MySQL_Tuple, errcode, error, charsmax(error))

    if ( MySQL_Handle == Empty_Handle ) {
        /*console_print(0,"MySQL connect error: [%d] '%s' (%s,%s,%s)^n", errcode, error,
                                        setting_struct_arr[SETTING_MYSQL_HOST][value_string],
                                        setting_struct_arr[SETTING_MYSQL_USER][value_string],
                                        setting_struct_arr[SETTING_MYSQL_DB][value_string])*/

        // Free the tuple on a connection error
        SQL_FreeHandle(MySQL_Tuple)
        MySQL_Tuple = Empty_Handle
        return
    }
    /*console_print(0,"MySQL connect sucessfull!: [%d] '%s' (%s,%s,%s)^n", errcode, error,
                                        setting_struct_arr[SETTING_MYSQL_HOST][value_string],
                                        setting_struct_arr[SETTING_MYSQL_USER][value_string],
                                        setting_struct_arr[SETTING_MYSQL_DB][value_string])*/

}

//----------------------------------------------------------------------------------------------
close_mysql()
{
	if ( MySQL_Handle == Empty_Handle ) return

	SQL_FreeHandle(MySQL_Handle)
	MySQL_Handle = Empty_Handle
}
config_saving_end()
{
	if ( MySQL_Handle != Empty_Handle ) {
		SQL_FreeHandle(MySQL_Handle)
		MySQL_Handle = Empty_Handle
		
	}

	if ( MySQL_Tuple != Empty_Handle ) {
		SQL_FreeHandle(MySQL_Tuple)
		MySQL_Tuple = Empty_Handle
	}
}

initialize_config_engine(){


    mySQLConnectForConfigs()
    close_mysql()
    config_saving_end()

}