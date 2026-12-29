#define AUX_STUFF_GIVE_MACROS
#include <amxmisc>
#include <orpheu>
#include <engine>
#include <orpheu_stocks>
#include "../include/fakemeta.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_init_utilities.inc"
#include "my_include/auxiliar_stuff.inc"


#define PLUGIN "AMX Entity Cap"
#define VERSION "1.0.0"
#include "my_include/my_author_header.inc"

#define I_WANT_CUSTOM_COLORS
#define I_WANT_BASIC_MACROS
#include "my_heroes/sh_aux_stuff/sh_aux_consts.inc"

#define num_ents_print_cmd "print_num_ents"

#define num_ents_console_print_toggle_cmd "num_ents_console_print_toggle"

#define num_ents_hud_print_toggle_cmd "num_ents_hud_print_toggle"

#define name_of_default_map "de_dust2002"

#define count_entities_orpheu (OrpheuCall(EntityCount_OrpheuHook))

static engine_entity_cap = 0,
		bool:show_count_console_enabled = false,
		bool:show_count_hud_enabled = false,
		pcvar_entity_cap = -1,
		entity_cap_cached_value = 0,
		pcvar_print_num_ents_console_period = -1,
		pcvar_print_num_ents_hud_period = -1

static OrpheuFunction:EntityCreated_OrpheuHook = enum_zero,
	OrpheuFunction:EntityCount_OrpheuHook = enum_zero,
	bool:g_bMapChanging = false


new buff_for_entity_monitor_task_console[init_timer_entity_struct] 
			
			= {"entity_monitor_entity_console","num_ents_print_console",-1.0,-1,-1},
			
	buff_for_entity_monitor_task_admin_screens[init_timer_entity_struct] 

			= {"entity_monitor_entity_admin_screens","num_ents_print_admin_screens",-1.0,-1,-1}



static const sh_custom_color:the_color_const_to_use_main = WHITE,
		sh_custom_color:the_color_const_to_use_fx = FX_NONE,
		Float:the_hud_sync_mode_fx_time = 0.0,
		Float:the_hud_sync_mode_xpos = 0.0125,
		Float:the_hud_sync_mode_ypos = 0.4,
		the_hud_sync_mode_fx_type = 0,
		the_hud_sync_mode_alpha = 255

new gHudSyncForAdmins

public plugin_init(){



	register_plugin(PLUGIN, VERSION, AUTHOR);

	EntityCreated_OrpheuHook = OrpheuGetFunction("CREATE_NAMED_ENTITY")

	//./bin_zip/hlsdk/engine/eiface.h
	//the pfnNumberOfEntities thing is in here!
	//Get the file in the source notes 7!
	EntityCount_OrpheuHook = OrpheuGetEngineFunction("pfnNumberOfEntities", "NumberOfEntities")

	OrpheuRegisterHook(EntityCreated_OrpheuHook, "on_entity_created", OrpheuHookPost);

	pcvar_entity_cap = create_cvar("amx_num_ents_cap","500")
	
	pcvar_print_num_ents_console_period = create_cvar("amx_print_num_ents_console_period","2.0")
	
	pcvar_print_num_ents_hud_period = create_cvar("amx_print_num_ents_hud_period","2.0")
	
	// Retrieve the engine's hard maximum edict cap
	engine_entity_cap = global_get(glb_maxEntities);
	
	register_srvcmd(num_ents_console_print_toggle_cmd, "num_ents_console_print_toggle", ADMIN_IMMUNITY)
	
	register_srvcmd(num_ents_hud_print_toggle_cmd, "num_ents_hud_print_toggle", ADMIN_IMMUNITY)

	register_concmd(num_ents_print_cmd, "num_ents_print", ADMIN_IMMUNITY)
	
	gHudSyncForAdmins = CreateHudSyncObj()
}
public plugin_cfg(){
	
	entity_cap_cached_value = cvar_val(num, pcvar_entity_cap)
	
	buff_for_entity_monitor_task_console[s_monitor_enttiy_think_period_t]
							= cvar_val(float, pcvar_print_num_ents_console_period)
	
	buff_for_entity_monitor_task_admin_screens[s_monitor_enttiy_think_period_t]
							= cvar_val(float, pcvar_print_num_ents_hud_period)


	init_monitor_entity_based_global_struct(buff_for_entity_monitor_task_console)
	init_monitor_entity_based_global_struct(buff_for_entity_monitor_task_admin_screens)
}
public num_ents_print_console(ent_id){

	if(!is_valid_ent(ent_id)){

		return PLUGIN_CONTINUE
	}
	if(show_count_console_enabled){
		print_entity_count_status()
	}

	entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + buff_for_entity_monitor_task_console[s_monitor_enttiy_think_period_t])
	return PLUGIN_CONTINUE
}
public num_ents_print_admin_screens(ent_id){

	if(!is_valid_ent(ent_id)){

		return PLUGIN_CONTINUE
	}

	if(show_count_hud_enabled){



		static the_players[MAX_PLAYERS], pnum, id		
		get_players(the_players, pnum, "ah")
		for (new i = 0; i < pnum; i++) {
			
			id = the_players[i]

			if((get_user_flags(id)&ADMIN_IMMUNITY)){
				
				static display_entity_info_buff[1024]


				formatex(display_entity_info_buff, charsmax(display_entity_info_buff), "The map currently has:^n^n^nNum entities (from engine): %d^nPlugin cap: %d^nEngine cap: %d^n",
									count_entities_orpheu,
									entity_cap_cached_value,
									engine_entity_cap)

				static the_color_for_fx[4]


	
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
								buff_for_entity_monitor_task_admin_screens[s_monitor_enttiy_think_period_t],
								_,_,_,
								the_hud_sync_mode_alpha,
								the_color_for_fx)


				ShowSyncHudMsg(id,gHudSyncForAdmins,"%s",display_entity_info_buff)
				

			}
		}



	}

	entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + buff_for_entity_monitor_task_admin_screens[s_monitor_enttiy_think_period_t])
	return PLUGIN_CONTINUE
}
print_entity_count_status(id=-1){

	(id<0)?
	server_print("The map currently has:^n^n^nNum entities (from engine): %d^nPlugin cap: %d^nEngine cap: %d^n",
						count_entities_orpheu,
						entity_cap_cached_value,
						engine_entity_cap):
	console_print(id,"The map currently has:^n^n^nNum entities (from engine): %d^nPlugin cap: %d^nEngine cap: %d^n",
						count_entities_orpheu,
						entity_cap_cached_value,
						engine_entity_cap)
	

}
public num_ents_console_print_toggle(id,level,cid){

	if (!cmd_access(id,level,cid,1)){
		return PLUGIN_HANDLED
	}

	show_count_console_enabled=!show_count_console_enabled

	return PLUGIN_HANDLED
}
public num_ents_hud_print_toggle(id,level,cid){

	if (!cmd_access(id,level,cid,1)){
		return PLUGIN_HANDLED
	}

	show_count_hud_enabled=!show_count_hud_enabled

	return PLUGIN_HANDLED
}

public num_ents_print(id,level,cid){

	if (!cmd_access(id,level,cid,1)){
		return PLUGIN_HANDLED
	}

	print_entity_count_status(id)


	return PLUGIN_HANDLED
}
public OrpheuHookReturn:on_entity_created(){
	
	if((count_entities_orpheu >= (entity_cap_cached_value-1))&&!g_bMapChanging){

		g_bMapChanging = true
		print_entity_count_status()
		server_print("Entity limit reached! changing map!")
		engine_changelevel(name_of_default_map)

	}


}
