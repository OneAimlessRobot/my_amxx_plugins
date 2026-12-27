#define I_WANT_CONSTANTS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_PDATA_ALIASES
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_XS_FUNCS
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"


#define PLUGIN "SH_AuxFun14: colored trcrs"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt14.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt14.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"

new const ENDPOS_DEBUG = 0
public plugin_init(){


	register_plugin(PLUGIN, VERSION, AUTHOR);

}


public plugin_cfg(){


	server_print("%s innited!^n",PLUGIN)
	
}
public plugin_natives(){

    
	register_native("generic_weapon_tracer_logic", "_generic_weapon_tracer_logic")


}
public bool:_generic_weapon_tracer_logic(iPlugins, iParams){

	static Attacker,
		bool:custom_boolean,
		weapon_id,
		hero_id,
		Float:endVec[3],
		weapon_tracer_fx_flags:the_bitsum_flags,
		sh_custom_color:color_vector_indices[3],
		shoot_sound_sample[128]

	Attacker = get_param(1)
	
	get_array_f(2,endVec,sizeof endVec)


	if(ENDPOS_DEBUG){

		server_print("End pos:^n")
		print_vector(endVec)
	}

	
	custom_boolean = bool:get_param(3)
	weapon_id = get_param(4)
	hero_id = get_param(5)


	get_array(6,color_vector_indices, sizeof( color_vector_indices))

	the_bitsum_flags = weapon_tracer_fx_flags:get_param(7)

	get_string(8,shoot_sound_sample, charsmax(shoot_sound_sample))

	if(!is_user_alive(Attacker)){
		return false
	}
	if(hero_id>=0){
		if(!sh_get_user_has_hero(Attacker, hero_id)){
			return false
		}
	}
	if(!custom_boolean){

		return false
	}


	static item; item = get_pdata_cbase(Attacker, m_pActiveItem, XO_PLAYER)

	if(pev_valid(item)!=2){
		return false
	}

	static iId; iId = get_pdata_int(item, m_iId, XO_WEAPON)
	if((iId==CSW_KNIFE)){


		return false
	}
	if(cs_is_valid_itemid(weapon_id,true)){
		
		
		if(iId!=weapon_id){
			return false
		}
	}
	
	
	if(sh_get_player_has_hero_projectile_weapon(Attacker,my_weapon_ids:iId)){
		

		return false
	}
	static Float:fvec1[3]
	if(the_bitsum_flags<=tracer_sfx_show_nothing){

		return false
	}
	if(the_bitsum_flags & tracer_sfx_show_laser_line){
		
		my_get_head_pos(Attacker,fvec1)

		if(ENDPOS_DEBUG){

			server_print("Head pos:^n")
			print_vector(fvec1)

			static Float:demovec[3]

			sub_3d_vectors(endVec,fvec1,demovec)

			server_print("Direction vector:^n")
			print_vector(demovec)
		}
		
		laser_line(Attacker,fvec1, endVec,true,color_vector_indices,false,true,
					bool:(the_bitsum_flags & tracer_sfx_show_play_shoot_sound),
					shoot_sound_sample)
	}

	if(the_bitsum_flags & tracer_sfx_show_glow_aura){
		//Index 1 for ct, index 0 for t. result of comparison gives index
		aura(Attacker,LineColors[color_vector_indices[(cs_get_user_team(Attacker)==CS_TEAM_CT)]])
	}
	return true

}