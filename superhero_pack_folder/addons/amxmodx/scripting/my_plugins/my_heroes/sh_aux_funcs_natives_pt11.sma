#define I_WANT_CONSTANTS
#include <amxmisc>
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"


#define PLUGIN "SH_AuxFun11: property gating"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt11.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "../my_include/auxiliar_stuff.inc"

enum hero_property_struct{
	name[64],
	description[100],
	number_of_times_max

}

static number_registered_heroes = -1
static const sh_hero_property_structs_array[hero_property_flags_id][hero_property_struct] =  {
			{"Blood thirsty", "Heroes that manipulate blood!", -1},
			
			{"Explosive", "Heroes that create explosions", 4},

			{"Sleep bender", "Heroes that can put players to sleep", -1},
			
			{"Core hero", "Complex heroes with loads of features", -1},
			
			{"Invisibility", "Heroes that can become invisible", -1},
			
			{"Healing", "Heroes that heal players", -1},
			
			{"Small", "Heroes with tiny size", -1},
			
			{"Dream eater", "Heroes that feed on your dreams", -1},
			
			{"Annoying hero", "Heroes that are annoying", -1},
			
			{"Health cap hero", "Heroes that have a healthcap", -1},
			
			{"No bots hero", "Heroes unable to be picked by bots", -1},
			
			{"Anti fall damage hero", "Heroes that do not take damage from falling", -1},
			
			{"Anti grenades hero", "Heroes that do not take damage from vanilla HE grenades", -1},
			
			{"Hitbox manipulating hero", "Heroes that can manipulate their own hitbox", -1},
			
			{"Respawning hero", "Heroes that respawn after dying", -1},
			
			{"M249 wielding hero", "Heroes that wield the M249", 1},
			
			{"TR45H P0W3R5 hero", "Heroes that can recycle weapons", -1},
			
			{"Unhealable hero", "Heroes that may not recover health", -1},
			
			{"Parasite hero I hate them", "I hate these heroes", -1},
			
			{"Fire retardant hero", "Heroes with fire resistance", -1},
			
			{"Radio detector hero", "Heroes that can detect radioactivity", -1},
			
			{"Ethereal hero", "Heroes that cannot be damaged by objects that make contact", -1},
			
			{"Elemental probe hero", "A peculiar but unmixable set of heroes.^nThey all have ^"Ethereal hero^" in common", 1},
			
			{"Demonic hero", "They all receive extra health and armor as well as no knockback from hitscan attacks", -1},
			
			{"Passive invisibility hero", "Heroes that grant passive, rapidly changing invisibility. Equipping many would get messy", 1},
			
			{"Lightning rod hero", "Upon getting shocked, these heroes wont let the current spread to teammates!",-1},

			{"Elderly hero", "Heroes that are very old", -1},

			{"Neurodivergent hero", "For heroes that think in a different way", -1},

			{"Disgusting freaks", "Gross...", -1},

			{"Plant heroes", "Plant logic applies to them", -1},

			{"Shield restrict hero", "Shield restrict hero", -1},

			{"Dweeb", "The poor guy is just a bit nerdy", -1}
			
}

enum property_counter{

	curr_picked_count,
	tmp_bias
}

static sh_player_hero_property_tracker[SH_MAXSLOTS+1][hero_property_flags_id][property_counter];


public plugin_init(){


	register_plugin(PLUGIN, VERSION, AUTHOR);

	
	register_concmd(player_flags_print,player_flags_print,ADMIN_ALL,"param 1: playername")

	
	register_concmd(hero_properties_print,hero_properties_print,ADMIN_ALL,"param 1: part of hero name")


	register_concmd(hero_properties_descriptions_print,hero_properties_descriptions_print,ADMIN_ALL)


	register_concmd(which_hero_has_prop_cmd,which_hero_has_prop_cmd,ADMIN_ALL,"Which heroes have property? Param 1 - valid property.")


}


public plugin_cfg(){


	number_registered_heroes = sh_get_num_registered_heroes()


	server_print("%s innited!^n %d registered heroes here!^n",PLUGIN,  number_registered_heroes)
	
}

public plugin_natives(){

	register_native("sh_get_player_has_hero_prop","_sh_get_player_has_hero_prop")
}
public bool:_sh_get_player_has_hero_prop(iPLugin,iParams){

	new id = get_param(1),
		hero_property_flags_id:hero_prop_id = hero_property_flags_id:get_param(2)
	
	return (sh_player_hero_property_tracker[id][hero_prop_id][curr_picked_count] > 0)
}

stock sh_hero_properties_descriptions_print_aux(id){
	console_print(id,"The state of hero prop flags for this player is:^n^n")
	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){
		
		console_print(id,"%d - %s, which is described as:^n",i,sh_hero_property_structs_array[i][name])
		
		console_print(id,"^"Marked on ^"%s^"^n",sh_hero_property_structs_array[i][description])


	}

}
public sh_hero_properties_descriptions_print(id,level,cid){

	if (!cmd_access(id,level,cid,0))
		return PLUGIN_HANDLED

	
	sh_hero_properties_descriptions_print_aux(id)

	return PLUGIN_HANDLED

}

public sh_which_hero_has_prop(id,level,cid){

	if (!cmd_access(id,level,cid,1))
		return PLUGIN_HANDLED

	static arg[32]
	arg[0] = 0
	read_argv(1,arg,31)

	static hero_property_flags_id:prop_id;

	prop_id = hero_property_flags_id:str_to_num(arg)


	if((prop_id<enum_zero) || (prop_id>=hero_property_flags_id)){


		console_print(id, "Invalid property. Props must be >= %d and < %d",enum_zero,hero_property_flags_id)
		return PLUGIN_HANDLED


	}

	sh_which_hero_has_prop_aux(id, prop_id)

	return PLUGIN_HANDLED


}
stock sh_which_hero_has_prop_aux(player_id, hero_property_flags_id:prop_id){

	static num_str[128];
	
	num_str="unlimited"
	
	if((sh_hero_property_structs_array[prop_id][number_of_times_max]>=0)){
		
		num_to_str(sh_hero_property_structs_array[prop_id][number_of_times_max],num_str,charsmax(num_str))
	
	}
	console_print(player_id,"%s^nHas been:^n - picked: %d times out of a maximum of %s^n",
					sh_hero_property_structs_array[prop_id][name],
					sh_player_hero_property_tracker[player_id][prop_id][curr_picked_count],
					num_str)


	console_print(player_id,"are you this property? %s^n",
					(sh_player_hero_property_tracker[player_id][prop_id][curr_picked_count] > 0)?"Yes!":"No..")


	console_print(player_id,"Heroes with property with name %s^n^nAnd index %d:^n^n",sh_hero_property_structs_array[prop_id][name],prop_id)


	static hero_name[MAX_HERO_NAME_LENGTH]

	hero_name[0] = 0

	for(new i=0; i< number_registered_heroes;i++){

		if(sh_get_hero_bit(i,prop_id)){

			
			sh_get_hero_name_from_id(i,hero_name)

			console_print(player_id,"%d - %s^n",i, hero_name)

		}


	}


}
stock sh_print_player_hero_flags_aux(id, player_target){
	console_print(id,"The state of hero prop flags for this player is:^n^n")
	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){
		
		static num_str[128];
		
		num_str="unlimited"
		
		if((sh_hero_property_structs_array[i][number_of_times_max]>=0)){
			
			num_to_str(sh_hero_property_structs_array[i][number_of_times_max],num_str,charsmax(num_str))
		
		}
		console_print(id,"%d - %s^nHas been:^n - picked: %d times out of a maximum of %s^n",
						i,
						sh_hero_property_structs_array[i][name],
						sh_player_hero_property_tracker[player_target][i][curr_picked_count],
						num_str)


		console_print(id,"is player this property? %s^n",
						(sh_player_hero_property_tracker[player_target][i][curr_picked_count] > 0)?"Yes!":"No..")


	}

}

public sh_print_player_hero_flags(id,level,cid){

	if (!cmd_access(id,level,cid,1))
		return PLUGIN_HANDLED

	new arg[32]
	read_argv(1,arg,31)

	new player = cmd_target(id,arg,2)

	if (!player) return PLUGIN_HANDLED

	sh_print_player_hero_flags_aux(id, player)

	return PLUGIN_HANDLED
}
stock sh_print_hero_property_flags_aux(id, hero_name_partial[MAX_HERO_NAME_LENGTH]){

	
	new hero_id = sh_match_string_with_hero_name(id, hero_name_partial)
	
	if(hero_id<0){

		return
	}
	
	console_print(id,"The properties that %s has are:^n^n",hero_name_partial)
	
	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){


		if(!sh_get_hero_bit(hero_id,i)){

				continue;

		}

		static num_str[128];
		
		num_str="unlimited"
		
		if((sh_hero_property_structs_array[i][number_of_times_max]>=0)){
			
			num_to_str(sh_hero_property_structs_array[i][number_of_times_max],num_str,charsmax(num_str))
		
		}

		console_print(id,"The property number %d (which is named %s)^nPlayers can have %s heroes with this property!^n",
																	i,
																	sh_hero_property_structs_array[i][name],
																	num_str)


	}

}
public sh_print_hero_property_flags(id,level,cid){

	if (!cmd_access(id,level,cid,1))
		return PLUGIN_HANDLED

	new arg[MAX_HERO_NAME_LENGTH]
	read_argv(1,arg, charsmax(arg))

	sh_print_hero_property_flags_aux(id, arg)

	return PLUGIN_HANDLED
}

public init_fwd_ret_id:sh_hero_init_pre(id,heroID, sh_init_mode:mode){
	new init_fwd_ret_id:true_return_result = INIT_FWD_PASS
	
	if(!client_is_within_range(id)){

		return INIT_FWD_PASS
	}
	if(( heroID < 0 )||(heroID >= SH_MAXHEROS)){
		return INIT_FWD_PASS
	}
	if(mode!=SH_HERO_ADD){
		
		return INIT_FWD_PASS
	}
	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){
		
		//dont take these into account. unlimited heroes allowed!
		if(sh_hero_property_structs_array[i][number_of_times_max]<0){
			
			continue

		}
		if(sh_get_hero_bit(heroID,i)){
			if(sh_player_hero_property_tracker[id][i][curr_picked_count]
					>=
				sh_hero_property_structs_array[i][number_of_times_max]){
			

				sh_chat_message(id,-1,"[SH hero property manager] You have picked heroes with ^"%s^" too many times! %d out of %d times...",
							sh_hero_property_structs_array[i][name],
							sh_player_hero_property_tracker[id][i][curr_picked_count],
							sh_hero_property_structs_array[i][number_of_times_max])

				sh_chat_message(id,-1,"[SH hero property manager] type ^"%s <part of hero name>^" to check hero properties for a specific hero",
							hero_properties_print)
			
				true_return_result =  INIT_FWD_BLOCK
				break;
			}
		}
	}

	return true_return_result
}
public sh_hero_init(id,heroID, sh_init_mode:mode){
	
	if(!client_is_within_range(id)){

		return
	}

	if(( heroID < 0 )||(heroID >= SH_MAXHEROS)){
		return
	}


	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){

		sh_player_hero_property_tracker[id][i][tmp_bias] = 0
	}
	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){
		
		if(sh_get_hero_bit(heroID,i)){
			switch(mode){

				case SH_HERO_ADD:{

					if((sh_player_hero_property_tracker[id][i][curr_picked_count]
							<
						sh_hero_property_structs_array[i][number_of_times_max])
						
						||
						
						(sh_hero_property_structs_array[i][number_of_times_max]<0)){
						
						sh_player_hero_property_tracker[id][i][tmp_bias]++
					

					}
				}
				case SH_HERO_DROP:{
					
					if(sh_player_hero_property_tracker[id][i][curr_picked_count]>0){
						
						sh_player_hero_property_tracker[id][i][tmp_bias]--

					}

				}

			}
			

		}

	}
	for(new hero_property_flags_id:i=enum_zero;i<hero_property_flags_id;i++){

		if(sh_get_hero_bit(heroID,i)){
			sh_player_hero_property_tracker[id][i][curr_picked_count]+=sh_player_hero_property_tracker[id][i][tmp_bias]
		}
	}
}