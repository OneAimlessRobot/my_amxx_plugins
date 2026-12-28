#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS_2
#define I_WANT_MISC_FUNCS_4
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_PDATA_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_BASIC_MACROS
#define I_WANT_ENTITY_VECTORS
#include <amxmisc>
#include <newmenus>
#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt5.inc"


#define PLUGIN "SH_AuxFun5: player/wpn mdl REG"
#define VERSION "1.0.0"
#define GLOBAL_GLOW_TASK_LOOP_PERIOD 1.0
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"


#define ITEM_STRING_SIZE 50

#define SH_MAX_PLAYER_MODELS 30

#define SH_MAX_WPN_MODELS_PER_WPN 30

#define SAY_CMD_MDOELS "say /skins"

#define MODEL_MENU_NAME "Skins menu"

#define PLAYER_MODEL_MENU_NAME "Player skins menu"

#define CON_PLAYER_MODELS_MENU_CMD "sh_player_model_menu"


#define WEAPON_MODEL_MENU_NAME "Weapon model menu"

#define WEAPON_MODEL_SUBMENU_NAME "Weapon skins sub menu"

#define CON_WEAPON_MODELS_MENU_CMD "sh_weapon_model_menu"


new GLOW_TASKID

enum player_model_array_struct{

	player_model_hero_id,
	player_model_ct_file_path[STRING_SIZE],
	player_model_t_file_path[STRING_SIZE],
	player_model_morph_string[STRING_SIZE],
	player_model_morph_message[SH_HUD_MSG_BUFF_SIZE],
	player_model_unmorph_message[SH_HUD_MSG_BUFF_SIZE],
	player_model_custom_morph_sound_sample[STRING_SIZE],
	strlen_player_model_morph_message,
	strlen_player_model_unmorph_message

}
new curr_num_models_logged=0
new gPlayersCurrHeroModelID[SH_MAXSLOTS+1]={-1, ...}
new sh_array_of_player_model_structs[SH_MAX_PLAYER_MODELS+1][player_model_array_struct]


new invert_glow_model_colors_mask = 0

enum wpn_model_array_struct{

	wpn_model_hero_id,
	wpn_model_v_model_string[STRING_SIZE],
	wpn_model_p_model_string[STRING_SIZE],
	wpn_model_shooting_sound[STRING_SIZE],
	wpn_model_shooting_sound_silenced[STRING_SIZE],
	strlen_wpn_model_v_model_string,
	strlen_wpn_model_p_model_string,
	strlen_wpn_model_shooting_sound_string,
	strlen_wpn_model_shooting_sound_silenced_string,
	bool:ignore_v_model_if_empty,
	bool:ignore_p_model_if_empty

}

static const AUTO_CHOOSE_ON_PLAYERS = 1
/**

first macro param: wpn_id
second macro param: in-weapon model id
	strlen_wpn_model_v_model_string,
	strlen_wpn_model_p_model_string,

*/
#define strlen_of_v_model(%1,%2) (sh_array_of_wpn_model_structs[%1][%2][strlen_wpn_model_v_model_string])

#define strlen_of_p_model(%1,%2) (sh_array_of_wpn_model_structs[%1][%2][strlen_wpn_model_p_model_string])

#define strlen_of_shooting_sound(%1,%2) (sh_array_of_wpn_model_structs[%1][%2][strlen_wpn_model_shooting_sound_string])

#define strlen_of_silenced_shooting_sound(%1,%2) (sh_array_of_wpn_model_structs[%1][%2][strlen_wpn_model_shooting_sound_silenced_string])

new curr_num_models_logged_on_wpn[CSW_LAST_WEAPON+1] = {0, ...}
new gPlayersCurrHeroWpnModelID[SH_MAXSLOTS+1][CSW_LAST_WEAPON+1]

//num weapons | models per weapon | struct

new sh_array_of_wpn_model_structs[CSW_LAST_WEAPON+1][SH_MAX_WPN_MODELS_PER_WPN+1][wpn_model_array_struct]

new weapon_event_filenames_for_lookup[CSW_LAST_WEAPON+1][50]
new weapon_names_for_lookup[CSW_LAST_WEAPON+1][50]

new weapon_p_models_for_lookup[CSW_LAST_WEAPON+1][50]

new weapon_v_models_for_lookup[CSW_LAST_WEAPON+1][50]


new weapon_event_ids[CSW_LAST_WEAPON+1]

new gGunsEventIdsBitSum

stock const PRECACHE_EVENTS_DEBUG = 0

stock const PRECACHE_ASSETS_DEBUG = 0

stock const DEFAULT_WPN_MODELS_DEBUG = 0

stock const SOUND_DEBUG = 0


public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);


	register_clcmd(CON_PLAYER_MODELS_MENU_CMD, "sh_player_model_menu", ADMIN_ALL, PLAYER_MODEL_MENU_NAME)

	register_clcmd(CON_WEAPON_MODELS_MENU_CMD, "sh_weapon_model_menu", ADMIN_ALL, WEAPON_MODEL_MENU_NAME)


	register_clcmd(SAY_CMD_MDOELS, "say_for_tha_squines_squiline_squiline",  ADMIN_ALL, "All skins menu")

	register_event("CurWeapon", "weaponChange", "be", "1=1")

	register_forward(FM_PlaybackEvent, "fw_PlaybackEvent")


	prepare_shero_aux_lib_pt5()
	init_hud_syncs()

	GLOW_TASKID=allocate_typed_task_id(generic_task)
	set_task(GLOBAL_GLOW_TASK_LOOP_PERIOD,"global_glow_task",GLOW_TASKID,_,_,"b")
    
	
}



public fw_PlaybackEvent(flags, invoker, eventid, Float:delay, Float:origin[3], Float:angles[3], Float:fparam1, Float:fparam2, iParam1, iParam2, bParam1, bParam2)
{
	if (!is_user_connected(invoker))
		return FMRES_IGNORED

	
	static wpn_id,
			model_id,
			wpn_ent

	wpn_id = experimental_get_user_weapon_id_with_ent(invoker,wpn_ent);

	model_id = gPlayersCurrHeroWpnModelID[invoker][wpn_id]
	if(model_id < 0){
		return FMRES_IGNORED
	}
	static is_silenced;
	is_silenced = cs_get_weapon_silen(wpn_ent)
	

	if(is_silenced&&(strlen_of_silenced_shooting_sound(wpn_id,model_id)<=0)){

		return FMRES_IGNORED

	}
	if(!is_silenced&&(strlen_of_shooting_sound(wpn_id,model_id)<=0)){

		return FMRES_IGNORED

	}
	if(!Get_BitVar(gGunsEventIdsBitSum,eventid)){
		return FMRES_IGNORED
	}
	
		
	engfunc(EngFunc_PlaybackEvent, flags | FEV_HOSTONLY, invoker, eventid, delay, origin, angles, fparam1, fparam2, iParam1, iParam2, bParam1, bParam2)

	static wpn_model_array_struct:the_const_to_use;

	the_const_to_use = is_silenced?wpn_model_shooting_sound_silenced:wpn_model_shooting_sound

	emit_sound(invoker,
					CHAN_WEAPON,
					sh_array_of_wpn_model_structs[wpn_id][model_id][the_const_to_use]
					,VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	
	if(SOUND_DEBUG){

		server_print("We played a custom weapon model sound!^nThe file name is: %s^n", sh_array_of_wpn_model_structs[wpn_id][model_id][wpn_model_shooting_sound])
	}

	
	return FMRES_SUPERCEDE
}

public fw_PrecacheEvent_Post(type, const name[])
{

	for(new i = 1; i<_:my_weapon_ids;i++){
		
		if (!is_weaponid_valid(i)){

			continue
		
		}
		if(equal(weapon_event_filenames_for_lookup[i], name)){

			weapon_event_ids[i] = get_orig_retval()

			gGunsEventIdsBitSum |= (1 << weapon_event_ids[i]);

			if(PRECACHE_EVENTS_DEBUG){

				server_print("Event id for weapon named %s is: %d.^nThe filename is: %s^n",
								weapon_names_for_lookup[i],
								weapon_event_ids[i],
								weapon_event_filenames_for_lookup[i])

			}
			if(DEFAULT_WPN_MODELS_DEBUG){


				server_print("Default p_model for weapon named %s is: %s^n",
								weapon_names_for_lookup[i],
								weapon_p_models_for_lookup[i])
				server_print("Default v_model for weapon named %s is: %s^n",
								weapon_names_for_lookup[i],
								weapon_v_models_for_lookup[i])

			}

			return FMRES_HANDLED;
		}




	}


	return FMRES_IGNORED;
}

public plugin_precache(){

	


	for(new i = 1; i<_:my_weapon_ids;i++){
		
		if (!is_weaponid_valid(i)){

			continue
		
		}
		wlt_get_events_file(my_weapon_ids:i,
							weapon_event_filenames_for_lookup[i],
							charsmax(weapon_event_filenames_for_lookup[]));

		wlt_get_def_p_model_filepath(my_weapon_ids:i,
							weapon_p_models_for_lookup[i],
							charsmax(weapon_p_models_for_lookup[]));

		wlt_get_def_v_model_filepath(my_weapon_ids:i,
							weapon_v_models_for_lookup[i],
							charsmax(weapon_v_models_for_lookup[]));
		

		engfunc(EngFunc_PrecacheModel,weapon_p_models_for_lookup[i] )
		engfunc(EngFunc_PrecacheModel,weapon_v_models_for_lookup[i] )

		if(PRECACHE_EVENTS_DEBUG){

			wlt_get_def_name(my_weapon_ids:i,weapon_names_for_lookup[i],charsmax(weapon_names_for_lookup[]))
		
		}
	}

	register_forward(FM_PrecacheEvent, "fw_PrecacheEvent_Post", 1)
	
	engfunc(EngFunc_PrecacheSound, default_morph_state_sound)
}
public say_for_tha_squines_squiline_squiline(id,level,cid){

    if (!cmd_access(id,level,cid,1))
        return PLUGIN_HANDLED

    if(!is_user_connected(id)){
        return PLUGIN_HANDLED
    }
	
    show_skin_menus_func(id)

    return PLUGIN_HANDLED
}

show_skin_menus_func(id){

	new gMenuID = menu_create(MODEL_MENU_NAME, "show_skin_menus_handler")
	
	static curr_menu_line_string[128],
			item_string[1]
		
	item_string[0] = 0
	

	formatex(curr_menu_line_string,charsmax(curr_menu_line_string),
						"%s",
						PLAYER_MODEL_MENU_NAME)

	menu_additem(gMenuID,curr_menu_line_string,item_string)
	
	item_string[0] = 1
	

	formatex(curr_menu_line_string,charsmax(curr_menu_line_string),
						"%s",
						WEAPON_MODEL_MENU_NAME)

	menu_additem(gMenuID,curr_menu_line_string,item_string)
	
	menu_display(id,gMenuID)

}
public show_skin_menus_handler(id, menu, item){


	if(item>=0){
		
		static item_string[1],
		menu_to_put = 0
		menu_item_getinfo(menu, item, _,item_string,sizeof(item_string))
		menu_to_put = item_string[0]
		

		menu_to_put ? (show_weapon_model_menu_func(id)):(show_player_model_menu_func(id))
		
	}


}


public sh_weapon_model_menu(id,level,cid){

    if (!cmd_access(id,level,cid,1))
        return PLUGIN_HANDLED

    if(!is_user_connected(id)){
        return PLUGIN_HANDLED
    }
	
    show_weapon_model_menu_func(id)

    return PLUGIN_HANDLED
}

show_weapon_model_menu_func(id){

	new gMenuID = menu_create(WEAPON_MODEL_MENU_NAME, "show_weapon_model_weapon_menu_handler")
	
	static curr_menu_line_string[128],
			weapon_fruity_name[50],
			item_string[1]
		
	new bool:should_show_menu = false
	for(new wpn_id = 1 ;wpn_id<= CSW_LAST_WEAPON;wpn_id++){

		if(is_weaponid_valid(wpn_id)&&((GUNS_BIT_SUM|(1<<CSW_KNIFE)) & (1<<wpn_id))){
			
			if(user_has_weapon(id,wpn_id)){
				
				new i = 0;
				for(;i<curr_num_models_logged_on_wpn[wpn_id];i++){
							
							
					new inner_hero_id=sh_array_of_wpn_model_structs[wpn_id][i][wpn_model_hero_id]
					
					if(sh_get_user_has_hero(id,inner_hero_id)){
				
						break;
					}
				}
				
				if(i >= curr_num_models_logged_on_wpn[wpn_id]){
					
					continue;

				}
				else if(!should_show_menu){

					should_show_menu = true
				}

				item_string[0] = wpn_id
				
				wlt_get_fruity_name(my_weapon_ids:wpn_id,weapon_fruity_name,charsmax(weapon_fruity_name))

				formatex(curr_menu_line_string,charsmax(curr_menu_line_string),
									"%s",weapon_fruity_name)

				menu_additem(gMenuID,curr_menu_line_string,item_string)
			}
		}
	}


	should_show_menu?menu_display(id,gMenuID):menu_destroy(gMenuID)

}
show_weapon_model_submenu_func(id,wpn_id){

	new gMenuID = menu_create(WEAPON_MODEL_SUBMENU_NAME, "show_weapon_model_menu_handler")
	static curr_menu_line_string[ITEM_STRING_SIZE],
			hero_name[MAX_HERO_NAME_LENGTH],
			weapon_fruity_name[50],
							item_string[2]

	item_string[0] = wpn_id
	item_string[1] = SH_MAX_WPN_MODELS_PER_WPN
	
	wlt_get_fruity_name(my_weapon_ids:wpn_id,weapon_fruity_name,charsmax(weapon_fruity_name))

	formatex(curr_menu_line_string, charsmax(curr_menu_line_string),
			"Remove weapon model for %s",weapon_fruity_name)

	menu_additem(gMenuID, curr_menu_line_string, item_string)
	
	for(new i=0;i<curr_num_models_logged_on_wpn[wpn_id];i++){
				
				
		new inner_hero_id=sh_array_of_wpn_model_structs[wpn_id][i][wpn_model_hero_id]
		
		if(sh_get_user_has_hero(id,inner_hero_id)){
			
			
			sh_get_hero_name_from_id(inner_hero_id,hero_name)

			formatex(curr_menu_line_string,charsmax(curr_menu_line_string),
								"%s",
								hero_name)
			
			item_string[0] = wpn_id
			item_string[1] = i

			menu_additem(gMenuID,curr_menu_line_string,item_string)
		}
	}


	menu_display(id,gMenuID)

}

public sh_player_model_menu(id,level,cid){

    if (!cmd_access(id,level,cid,1))
        return PLUGIN_HANDLED

    if(!is_user_connected(id)){
        return PLUGIN_HANDLED
    }
	
    show_player_model_menu_func(id)

    return PLUGIN_HANDLED
}

show_player_model_menu_func(id){

	new gMenuID = menu_create(PLAYER_MODEL_MENU_NAME, "player_model_menu_handler")
	static hero_name[MAX_HERO_NAME_LENGTH],
				curr_menu_line_string[ITEM_STRING_SIZE],
				item_string[1]

	item_string[0] = SH_MAX_PLAYER_MODELS
	
	menu_additem(gMenuID,"Remove player model",item_string)

	for( new i = 0; ( i < curr_num_models_logged ) ; i++ ){
		
		
		new inner_hero_id=sh_array_of_player_model_structs[i][player_model_hero_id]
		
		if(sh_get_user_has_hero(id,inner_hero_id)){
			
			
			sh_get_hero_name_from_id(inner_hero_id,hero_name)
			
			formatex(curr_menu_line_string,charsmax(curr_menu_line_string),
								"%s",
								hero_name)
			item_string[0] = i
			
			menu_additem(gMenuID,curr_menu_line_string,item_string)


		}
	}


	menu_display(id,gMenuID)

}


pick_player_model_from_menu_func(id,hero_model_id){

		new inner_hero_id=sh_array_of_player_model_structs[hero_model_id][player_model_hero_id]
		
		if(sh_get_user_has_hero(id,inner_hero_id)){
			
			player_morph_wrapper(id,hero_model_id)

		}

}

/**
 * Menu and menu item status codes
 */
/*
#define MENU_TIMEOUT    -4
#define MENU_EXIT       -3
#define MENU_BACK       -2
#define MENU_MORE       -1
#define ITEM_IGNORE     0
#define ITEM_ENABLED    1
#define ITEM_DISABLED   2*/

public player_model_menu_handler(id, menu, item)
{
	
	if(item>=0){
	
		static item_string[1],
		hero_model_id = 0
		menu_item_getinfo(menu, item, _,item_string,sizeof(item_string))
		hero_model_id = item_string[0]

		(hero_model_id>=SH_MAX_PLAYER_MODELS)?(sh_player_unmorph_task(id))
									:
				(pick_player_model_from_menu_func(id,hero_model_id))
	
	}

	menu_destroy(menu)

	return PLUGIN_HANDLED
}
public show_weapon_model_weapon_menu_handler(id, menu, item)
{

	if(item>=0){
		
		static item_string[1],
		weapon_id = 0
		menu_item_getinfo(menu, item, _,item_string,sizeof(item_string))
		weapon_id = item_string[0]
		

		show_weapon_model_submenu_func(id, weapon_id)
	}
	menu_destroy(menu)

	return PLUGIN_HANDLED
}
public show_weapon_model_menu_handler(id, menu, item)
{

	if(item>=0){
		
		static item_string[2],
		weapon_id = 0,
		wpn_model_id = 0
	
	
		menu_item_getinfo(menu, item, _,item_string,sizeof(item_string))
		weapon_id = item_string[0]
		wpn_model_id = item_string[1]

		weapon_model_pick_wrapper(id,weapon_id,wpn_model_id)

		apply_weapon_model_on_player_weapon(id,wpn_model_id,weapon_id)


	}

	menu_destroy(menu)

	return PLUGIN_HANDLED
}

player_morph_wrapper(id,hero_model_id){
	sh_player_unmorph_task(id)
	if((hero_model_id>=0)&&(hero_model_id<SH_MAX_PLAYER_MODELS)){

		static the_hero_id;
		the_hero_id=sh_array_of_player_model_structs[hero_model_id][player_model_hero_id]
		if(sh_get_user_has_hero(id,the_hero_id)){
			sh_player_morph_task(id,hero_model_id)
		}
	}
	return PLUGIN_HANDLED
}

public weaponChange(id)
{
	if (!sh_is_active()) return PLUGIN_CONTINUE

	// If user has a shield do not change model, since we don't have one with a shield
	if ( cs_get_user_shield(id) ) return PLUGIN_CONTINUE

	new wpnid = read_data(2)

	if(gPlayersCurrHeroWpnModelID[id][wpnid]< 0){
		
		return PLUGIN_CONTINUE
	}

	new wpn_id_of_player=gPlayersCurrHeroWpnModelID[id][wpnid]
	
	new the_hero_id=sh_array_of_wpn_model_structs[wpnid][wpn_id_of_player][wpn_model_hero_id]

	if(!sh_get_user_has_hero(id,the_hero_id)){

		gPlayersCurrHeroWpnModelID[id][wpnid]=-1
		return PLUGIN_CONTINUE

	}
	
	if(!(strlen_of_v_model(wpnid,wpn_id_of_player)<=0)||!sh_array_of_wpn_model_structs[wpnid][wpn_id_of_player][ignore_v_model_if_empty]){
		
		entity_set_string(id, EV_SZ_viewmodel,
		sh_array_of_wpn_model_structs[wpnid][wpn_id_of_player][wpn_model_v_model_string])
	}
		
	if(!(strlen_of_p_model(wpnid,wpn_id_of_player)<=0)||!sh_array_of_wpn_model_structs[wpnid][wpn_id_of_player][ignore_p_model_if_empty]){
		entity_set_string(id, EV_SZ_weaponmodel,
		sh_array_of_wpn_model_structs[wpnid][wpn_id_of_player][wpn_model_p_model_string])
	}
	return PLUGIN_CONTINUE

}

public sh_hero_init(id,heroID, sh_init_mode:mode){

	if(!is_user_connected(id)) return

	if(mode==SH_HERO_DROP){
		
		if((gPlayersCurrHeroModelID[id]>=0)){
			if(sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][player_model_hero_id]==heroID){
				
				sh_player_unmorph_task(id,1)

			}
		}
		for(new wpnid=1;wpnid<= CSW_LAST_WEAPON;wpnid++){

			if(gPlayersCurrHeroWpnModelID[id][wpnid]>= 0){
				new wpn_model_id=gPlayersCurrHeroWpnModelID[id][wpnid]

				if(sh_array_of_wpn_model_structs[wpnid][wpn_model_id][wpn_model_hero_id]==heroID){
					gPlayersCurrHeroWpnModelID[id][wpnid]=-1

					apply_weapon_model_on_player_weapon(id,-1,wpnid)
				}
				
			}
		}
	}
	else if((is_user_bot(id)||AUTO_CHOOSE_ON_PLAYERS) && (mode == SH_HERO_ADD)){

		if((curr_num_models_logged>0)&&(gPlayersCurrHeroModelID[id]<0)){

			for(new i = 0; i< curr_num_models_logged; i++){

				if(sh_array_of_player_model_structs[i][player_model_hero_id] == heroID){

					sh_player_morph_task(id,i)
					break;
				}

			}

		}

		for(new wpnid=1;wpnid<= CSW_LAST_WEAPON;wpnid++){

			if( ( gPlayersCurrHeroWpnModelID[id][wpnid] < 0 ) && ( curr_num_models_logged_on_wpn[wpnid] > 0 ) ){
				
				for(new i = 0; i< curr_num_models_logged_on_wpn[wpnid]; i++){

					if(sh_array_of_wpn_model_structs[wpnid][i][wpn_model_hero_id] == heroID){

						weapon_model_pick_wrapper(id, wpnid, i)
						apply_weapon_model_on_player_weapon(id,i,wpnid)
						break;
					}

				}
				
			}
		}
	}
}
public plugin_natives(){

	register_native("prepare_shero_aux_lib_pt5","_prepare_shero_aux_lib_pt5");
	register_native("sh_register_superheromod_model","_sh_register_superheromod_model")
	register_native("sh_register_superheromod_weapon_model","_sh_register_superheromod_weapon_model")
	register_native("sh_get_number_of_registered_player_models","_sh_get_number_of_registered_player_models")
	register_native("sh_get_player_superhero_player_model" , "_sh_get_player_superhero_player_model")
	register_native("sh_get_player_superhero_weapon_model" , "_sh_get_player_superhero_weapon_model")
	register_native("sh_get_player_superhero_player_model_from_model_id" , "_sh_get_player_superhero_player_model_from_model_id")
	register_native("sh_set_player_invert_teamglow_bit" , "_sh_set_player_invert_teamglow_bit")
	register_native("sh_get_player_invert_teamglow_bit" , "_sh_get_player_invert_teamglow_bit")


}

public bool:_sh_get_player_invert_teamglow_bit(iPlugins, iParams){
	new id = get_param(1)

	if(!client_is_within_range(id)){

		return false
	}

	return bool:Get_BitVar(invert_glow_model_colors_mask, id);

}

public _sh_set_player_invert_teamglow_bit(iPlugins, iParams){
	new id = get_param(1)

	if(!client_is_within_range(id)){

		return
	}
	new bool:the_value_to_set = bool:get_param(2);


	Assign_BitVar(invert_glow_model_colors_mask, id, the_value_to_set);

}

public _sh_get_number_of_registered_player_models(iPlugins, iParams){

	return curr_num_models_logged
}

sh_get_player_superhero_weapon_model_from_weapon_model_id_aux(model_id=-1, wpnId, weapon_model_name_array[STRING_SIZE]="", bool:copy_to_buffer = true, bool:wants_v_model_or_p_model = false){



	new result = -1;

	if((model_id>=0)&&(model_id<curr_num_models_logged_on_wpn[wpnId])){

		result = model_id;
		if(copy_to_buffer){
			copy(weapon_model_name_array,charsmax(weapon_model_name_array),sh_array_of_wpn_model_structs[wpnId][result][wants_v_model_or_p_model?wpn_model_v_model_string:wpn_model_p_model_string])
		}

	}
	else {

		weapon_model_name_array[0]=0

	}

	return result
}

sh_get_player_superhero_player_model_from_model_id_aux(model_id=-1, hero_model_name_array[STRING_SIZE]="", bool:copy_to_buffer = true){



	new result = -1;

	if((model_id>=0)&&(model_id<SH_MAX_PLAYER_MODELS)){

		result = model_id;
		if(copy_to_buffer){
			copy(hero_model_name_array,charsmax(hero_model_name_array),sh_array_of_player_model_structs[result][player_model_morph_string])
		}

	}
	else {

		hero_model_name_array[0]=0

	}

	return result
}



public _sh_get_player_superhero_player_model_from_model_id(iPlugins, iParams){

	new model_id=get_param(1);

	new result = -1;
	
	new hero_mode_name_array[STRING_SIZE]
	
	result = sh_get_player_superhero_player_model_from_model_id_aux(model_id, hero_mode_name_array)

	set_string(2,hero_mode_name_array,charsmax(hero_mode_name_array))

	return result;
}
public _sh_get_player_superhero_weapon_model(iPlugins, iParams){

	new id=get_param(1);

	new result = -1;

	if(!client_is_within_range(id)){

		return result;
	}
	new wpnId = get_param(2)


	if (!is_weaponid_valid(wpnId)){

		return result
	}
	new bool:copy_to_buffer = false

	new bool:wants_v_model_or_p_model = false

	copy_to_buffer = bool:get_param(4)

	wants_v_model_or_p_model = bool:get_param(5)

	new weapon_mode_name_array[STRING_SIZE]
	
	result = sh_get_player_superhero_weapon_model_from_weapon_model_id_aux(gPlayersCurrHeroModelID[id], wpnId, weapon_mode_name_array, copy_to_buffer, wants_v_model_or_p_model)
	if(copy_to_buffer){
		set_string(3,weapon_mode_name_array,charsmax(weapon_mode_name_array))
	}
	return result;


}
public _sh_get_player_superhero_player_model(iPlugins, iParams){

	new id=get_param(1);

	new result = -1;

	if(!client_is_within_range(id)){

		return result;
	}
	new bool:copy_to_buffer = false

	copy_to_buffer = bool:get_param(3)

	new hero_mode_name_array[STRING_SIZE]
	
	result = sh_get_player_superhero_player_model_from_model_id_aux(gPlayersCurrHeroModelID[id], hero_mode_name_array, copy_to_buffer)
	if(copy_to_buffer){
		set_string(2,hero_mode_name_array,charsmax(hero_mode_name_array))
	}
	return result;


}
play_morph_sound(id){

	if(!is_user_connected(id)) return

	emit_sound(id,CHAN_VOICE,
				
				sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][player_model_custom_morph_sound_sample],
				
				VOL_NORM,ATTN_NORM,SND_STOP,PITCH_NORM)
				
	
	emit_sound(id,CHAN_VOICE,
				
				sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][player_model_custom_morph_sound_sample],
				
				VOL_NORM,ATTN_NORM,0,PITCH_NORM)
}
//----------------------------------------------------------------------------------------------
sh_player_morph_task(id,hero_model_id)
{
	if ( !is_user_alive(id)) return

	gPlayersCurrHeroModelID[id]=hero_model_id

	
	cs_set_user_model(id, sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][player_model_morph_string])
	play_morph_sound(id)
	// Message
	
	if(sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][strlen_player_model_morph_message]){
			superhero_protected_hud_message(superhero_hud_msg_sync,id, "%s",
						sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][player_model_morph_message])
	}
	
}
//----------------------------------------------------------------------------------------------
sh_player_unmorph_task(id,take_away_model=1)
{
	if ( !is_user_connected(id) ) return
	if ( (gPlayersCurrHeroModelID[id]>=0 )) {
		// Message
		
		if(sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][strlen_player_model_unmorph_message]){
			superhero_protected_hud_message(superhero_hud_msg_sync,id, "%s",
						sh_array_of_player_model_structs[gPlayersCurrHeroModelID[id]][player_model_unmorph_message])
		}
		if(take_away_model){
			cs_reset_user_model(id)
		}
		if(sh_get_player_cloak_pct(id)<=0){

			remove_glow_user(id,PRIO_RENDER_PASSIVE,kRenderNormal)
		}
		play_morph_sound(id)
		gPlayersCurrHeroModelID[id]=(take_away_model?-1:gPlayersCurrHeroModelID[id])

	}
}
public _sh_register_superheromod_model(iPlugins, iParams){

	if(curr_num_models_logged>=SH_MAX_PLAYER_MODELS){

		return -1
	}
	new hero_id= get_param(1)

	if (hero_id<0 || hero_id >=SH_MAXHEROS){

		return -1
	}
	new result=curr_num_models_logged
	sh_array_of_player_model_structs[result][player_model_hero_id]=hero_id
	get_string(2,sh_array_of_player_model_structs[result][player_model_ct_file_path],STRING_SIZE-1)
	get_string(3,sh_array_of_player_model_structs[result][player_model_t_file_path],STRING_SIZE-1)
	get_string(4,sh_array_of_player_model_structs[result][player_model_morph_string],STRING_SIZE-1)
	get_string(5,sh_array_of_player_model_structs[result][player_model_morph_message],SH_HUD_MSG_BUFF_SIZE-1)
	sh_array_of_player_model_structs[result][strlen_player_model_morph_message] = strlen(sh_array_of_player_model_structs[result][player_model_morph_message])
	
	get_string(6,sh_array_of_player_model_structs[result][player_model_unmorph_message],SH_HUD_MSG_BUFF_SIZE-1)


	sh_array_of_player_model_structs[result][strlen_player_model_unmorph_message] = strlen(sh_array_of_player_model_structs[result][player_model_unmorph_message])
	
	get_string(7,sh_array_of_player_model_structs[result][player_model_custom_morph_sound_sample],STRING_SIZE-1)

	/*server_print("Index: %d^nCT Player model load attempted: %s",result,
								sh_array_of_player_model_structs[result][player_model_ct_file_path])
	*/
	engfunc(EngFunc_PrecacheGeneric,sh_array_of_player_model_structs[result][player_model_ct_file_path])
	/*
	server_print("Index: %d^nT Player model load attempted: %s",result,
								sh_array_of_player_model_structs[result][player_model_t_file_path])
	*/
	engfunc(EngFunc_PrecacheGeneric,sh_array_of_player_model_structs[result][player_model_t_file_path])
	
	/*
	server_print("Index: %d^nPlayer morph sound load attempted: %s",result,
								sh_array_of_player_model_structs[result][player_model_custom_morph_sound_sample])
	*/
	engfunc(EngFunc_PrecacheSound,sh_array_of_player_model_structs[result][player_model_custom_morph_sound_sample])
	
	curr_num_models_logged++
	
	return result
}

public _sh_register_superheromod_weapon_model(iPlugins, iParams){

	new hero_id= get_param(1)

	if (hero_id<0 || hero_id >=SH_MAXHEROS){

		return -1
	}

	new wpn_id=get_param(2)

	if (!is_weaponid_valid(wpn_id)){

		return -1
	}

	if(curr_num_models_logged_on_wpn[wpn_id]>=SH_MAX_WPN_MODELS_PER_WPN){

		return -1
	}

	new result=curr_num_models_logged_on_wpn[wpn_id]
	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_v_model_string] = 0

	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_p_model_string] = 0
	

	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_shooting_sound_string] = 0

	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_shooting_sound_silenced_string] = 0
	
	sh_array_of_wpn_model_structs[wpn_id][result][ignore_v_model_if_empty]=bool:get_param(7)
	sh_array_of_wpn_model_structs[wpn_id][result][ignore_p_model_if_empty]=bool:get_param(8)
	
	sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_hero_id]=hero_id
	get_string(3,sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_v_model_string],STRING_SIZE-1)

	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_v_model_string] = strlen(sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_v_model_string])

	static wpn_name[50]

	if(PRECACHE_ASSETS_DEBUG){

		wlt_get_def_name(any:wpn_id,wpn_name,charsmax(wpn_name))
	}

	if(strlen_of_v_model(wpn_id,result)<=0){

		if(PRECACHE_ASSETS_DEBUG){
			
			
			server_print("Warning: weapon model number %d from weapon %s (weapon id = %d):^nLoad attempted with empty filename on v model!^nFirst person model must be present in server!^nFirst person model will not be present...^n",
						result,
						wpn_name,
						wpn_id,
						sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_v_model_string])
		}
	}
	else{
		
	
		if(PRECACHE_ASSETS_DEBUG){
		
			server_print("Note: Weapon first person model load attempted: %s^nWeapon model number %d from weapon %s (weapon id = %d):^nLoaded!",
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_v_model_string],
					result,
					wpn_name,
					wpn_id)
		
		}
		engfunc(EngFunc_PrecacheModel,sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_v_model_string])
	
	}
	get_string(4,sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_p_model_string],STRING_SIZE-1)
	
	
	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_p_model_string] = strlen(sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_p_model_string])



	if(strlen_of_p_model(wpn_id,result)<=0){


		if(PRECACHE_ASSETS_DEBUG){
			
			server_print("Warning: weapon model number %d from weapon %s (weapon id = %d):^nLoad attempted with empty filename on p model!!^nWorld model will not be present...^n",
					result,
					wpn_name,
					wpn_id,
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_p_model_string])
		}
	}
	else{
	
		if(PRECACHE_ASSETS_DEBUG){
			
			server_print("Note: Weapon world model load attempted: %s^nWeapon model number %d from weapon %s (weapon id = %d):^nLoaded!",
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_p_model_string],
					result,
					wpn_name,
					wpn_id)
		}
		engfunc(EngFunc_PrecacheModel,sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_p_model_string])
		
	}

	get_string(5,sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound],STRING_SIZE-1)
	
	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_shooting_sound_string] = strlen(sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound])


	if(strlen_of_shooting_sound(wpn_id,result)<=0){


		if(PRECACHE_ASSETS_DEBUG){
			
			server_print("Warning: weapon model number %d from weapon %s (weapon id = %d):^nLoad attempted with empty filename on shooting sound!!^nShooting sound wont be present...^n",
				result,
					wpn_name,
					wpn_id,
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound])
		
		}
	}
	else{
		
		if(PRECACHE_ASSETS_DEBUG){
			
			server_print("Note: Weapon shooting sound load attempted: %s^nWeapon model number %d from weapon %s (weapon id = %d):^nLoaded!",
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound],
					result,
					wpn_name,
					wpn_id)
		}
		engfunc(EngFunc_PrecacheSound, sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound])
		
	}

	get_string(6,sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound_silenced],STRING_SIZE-1)
	
	sh_array_of_wpn_model_structs[wpn_id][result][strlen_wpn_model_shooting_sound_silenced_string] = strlen(sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound_silenced])


	if(strlen_of_silenced_shooting_sound(wpn_id,result)<=0){


		if(PRECACHE_ASSETS_DEBUG){
			
			server_print("Warning: weapon model number %d from weapon %s (weapon id = %d):^nLoad attempted with empty filename on silenced shooting sound!!^nSilenced Shooting sound wont be present...^n",
				result,
					wpn_name,
					wpn_id,
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound_silenced])
		
		}
	}
	else{
		
		if(PRECACHE_ASSETS_DEBUG){
			
			server_print("Note: Weapon silenced shooting sound load attempted: %s^nWeapon model number %d from weapon %s (weapon id = %d):^nLoaded!",
					sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound_silenced],
					result,
					wpn_name,
					wpn_id)
		}
		engfunc(EngFunc_PrecacheSound, sh_array_of_wpn_model_structs[wpn_id][result][wpn_model_shooting_sound_silenced])
		
	}
	
	
	curr_num_models_logged_on_wpn[wpn_id]++
	
	return result
}

public _prepare_shero_aux_lib_pt5(iPlugins, iParams){
	
	server_print("%s innited!^n",PLUGIN)
}

weapon_model_pick_wrapper(id, wpn_id, wpn_model_id){


	if(!is_weaponid_valid(wpn_id)){
		console_print(id,"Invalid weapon id %d!^nInput a wpn_id from 1 to %d!^n",
						wpn_id,
						CSW_LAST_WEAPON)
	}
	else if((wpn_model_id>=0)&&(wpn_model_id<curr_num_models_logged_on_wpn[wpn_id])){

		static the_hero_id;
		the_hero_id=sh_array_of_wpn_model_structs[wpn_id][wpn_model_id][wpn_model_hero_id]
		if(sh_get_user_has_hero(id,the_hero_id)){
			gPlayersCurrHeroWpnModelID[id][wpn_id]=wpn_model_id
		
		}
	}
	else{


			gPlayersCurrHeroWpnModelID[id][wpn_id] = -1


	}
}

apply_weapon_model_on_player_weapon(id,model_id_on_wpn,weapon_id){

	if(!is_user_alive(id)){

		return

	}


	if(!user_has_weapon(id,weapon_id)){

		return
	}
	
	if(get_user_weapon(id)!=weapon_id){

		return
	}


	if((model_id_on_wpn < 0)||(model_id_on_wpn >= SH_MAX_WPN_MODELS_PER_WPN)){

		entity_set_string(id, EV_SZ_viewmodel,weapon_v_models_for_lookup[weapon_id])
		entity_set_string(id, EV_SZ_weaponmodel,weapon_p_models_for_lookup[weapon_id])

		return
	}
	
	if(!(strlen_of_v_model(weapon_id,model_id_on_wpn)<=0)||!sh_array_of_wpn_model_structs[weapon_id][model_id_on_wpn][ignore_v_model_if_empty]){
		
		entity_set_string(id, EV_SZ_viewmodel,
		sh_array_of_wpn_model_structs[weapon_id][model_id_on_wpn][wpn_model_v_model_string])
	}
		
	if(!(strlen_of_p_model(weapon_id,model_id_on_wpn)<=0)||!sh_array_of_wpn_model_structs[weapon_id][model_id_on_wpn][ignore_p_model_if_empty]){
		entity_set_string(id, EV_SZ_weaponmodel,
		sh_array_of_wpn_model_structs[weapon_id][model_id_on_wpn][wpn_model_p_model_string])
	}
	
}
public sh_client_death(id)
{
	if(!is_user_connected(id)) return

	sh_player_unmorph_task(id,0)
	
	Assign_BitVar(invert_glow_model_colors_mask,id, false_for_macro)

}
public client_connect(id){

	arrayset(gPlayersCurrHeroWpnModelID[id],-1,sizeof gPlayersCurrHeroWpnModelID[])
	gPlayersCurrHeroModelID[id] = -1;
	Assign_BitVar(invert_glow_model_colors_mask,id, false_for_macro)

}
public sh_client_spawn(id){

	if(!is_user_connected(id)) return

	if(gPlayersCurrHeroModelID[id]>=0){

			sh_player_morph_task(id,gPlayersCurrHeroModelID[id])

	}

}
//assumes player is connected and all that
//to be executed in the task!
teamglow_player(id){

	if(sh_get_player_cloak_pct(id)>0) return 

	static CsTeams:curr_player_team

	curr_player_team=cs_get_user_team(id)

	static bool:invert_render_team_here;

	invert_render_team_here = bool:Get_BitVar(invert_glow_model_colors_mask,id);


	switch(curr_player_team){
		
		case CS_TEAM_T:{

			set_render_with_color_const(id,invert_render_team_here?BLUE:RED,1,16,_,0,_,GLOBAL_GLOW_TASK_LOOP_PERIOD,0,_,kRenderNormal,PRIO_RENDER_PASSIVE)
		}
		case CS_TEAM_CT:{

			set_render_with_color_const(id,invert_render_team_here?RED:BLUE,1,16,_,0,_,GLOBAL_GLOW_TASK_LOOP_PERIOD,0,_,kRenderNormal,PRIO_RENDER_PASSIVE)

		}



	}
}
public global_glow_task(task_id){

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]

		if(gPlayersCurrHeroModelID[id]<0) continue
		

		teamglow_player(id)



	}


}