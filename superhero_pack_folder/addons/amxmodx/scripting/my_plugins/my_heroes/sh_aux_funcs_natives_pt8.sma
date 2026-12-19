#define I_WANT_CONSTANTS
#define I_WANT_PRECACHE_UTILITIES
#define I_WANT_RESOURCE_ALIASES
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"


#define PLUGIN "SH_AuxFun8: safeguard fwds & hooks"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt8.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt8.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "../my_include/auxiliar_stuff.inc"

new gMessageId_curweapon,
	gMessageId_Armor


new num_death_sounds = 0 
stock death_sounds[][]={
	"headcrab/hc_die1.wav",
	"headcrab/hc_die2.wav",
	"headcrab/hc_pain1.wav",
	"headcrab/hc_pain2.wav",
	"headcrab/hc_pain3.wav",
	"headcrab/hc_pain2.wav",
	""
}

new num_death_sounds_smol = 0 
stock smol_death_sounds[][]={
	
	"shmod/chikoi_death_sound.wav",
	""
}

new const DEBUG = 0

public plugin_init(){


	register_plugin(PLUGIN, VERSION, AUTHOR);

	register_forward(FM_CmdStart, "CmdStart")
	
	gMessageId_curweapon = get_user_msgid("CurWeapon")
	gMessageId_Armor = get_user_msgid("Battery")
	
	//Making sure they really sound like themselves 
	register_forward(FM_EmitSound, "fw_EmitSound");

	//Making sure they really look like themselves 
	RegisterHam(Ham_BloodColor,"player","Hook_BloodColor",_, true)


	//fix negative ammo stuff
	register_message(gMessageId_curweapon, "on_CurWeapon_msg")
	// fix armor display for absurd values
	register_message(gMessageId_Armor, "on_Battery_msg")
	register_forward(FM_UpdateClientData, "fm_UpdateClientDataPost", 1)
	
}

public plugin_cfg(){

	server_print("%s innited!^n",PLUGIN)
}

public Hook_BloodColor(id)
{
	if ( sh_is_active()){
		if(is_user_alive(id)){
			if(sh_get_player_has_hero_prop(id, SH_DISGUSTING_FREAK)){
				SetHamReturnInteger(BLOOD_COLOR_YELLOW)
				return HAM_SUPERCEDE;
			}
		}
	}
	return HAM_IGNORED
}

public fm_UpdateClientDataPost(player, sendWeapons, cd)
{
	
	if(!sh_is_active()){
		return FMRES_IGNORED
	}

	/*
	freese time is freeze time.
	I dont want any "b- but veronika fire grenades in freeze t--"
	Shut your ASS up with that WEAK shit.
	Wait until freeze time is over you impatient goon
	Get actual adult issues
	*/

	if(!sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(player)){
			
		return FMRES_IGNORED
	}
	

	
	set_cd(cd, CD_flNextAttack, get_gametime()+1.0)
		
	return FMRES_HANDLED

}


//-------
public on_Battery_msg(msgid, dest, id){

	if ( !is_user_alive(id) ) return

	static the_armor_ammount
	the_armor_ammount = get_msg_arg_int(1)

	if ( the_armor_ammount > 999) {
		set_msg_arg_int(1, ARG_SHORT, 999)
	}
}
//-------
public on_CurWeapon_msg(msgid, dest, id){

	if ( !is_user_alive(id) ) return

	static the_clip_ammo_ammount
	the_clip_ammo_ammount = get_msg_arg_int(3)

	if ( the_clip_ammo_ammount > (nth_power_of_two(SIZE_OF_BYTE-1)-1)) {
		set_msg_arg_int(3, ARG_BYTE, (nth_power_of_two(SIZE_OF_BYTE-1)-1))
	}
}
//----------------------------------------------------------------------------------------------
public CmdStart(id, uc_handle)
{
	if(!sh_is_active()){
		return FMRES_IGNORED
	}

	/*
	freese time is freeze time.
	I dont want any "b- but veronika fire grenades in freeze t--"
	Shut your ASS up with that WEAK shit.
	Wait until freeze time is over you impatient goon
	Get actual adult issues
	*/

	if(!sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(id)){
			
		return FMRES_IGNORED
	}

	new button = get_uc(uc_handle, UC_Buttons);

	if((button& IN_ATTACK) ||(button& IN_ATTACK2)){
		button &= ~IN_ATTACK
		button &= ~IN_ATTACK2

		set_uc(uc_handle,UC_Buttons,button)
		return FMRES_SUPERCEDE
	}
	return FMRES_IGNORED
}
public sh_client_spawn(id){

	give_item(id,"weapon_knife")
	if (get_user_team(id)==1){
		give_item(id,"weapon_glock18")
		give_item(id,"ammo_9mm")
		give_item(id,"ammo_9mm")
	}
	else{
		give_item(id,"weapon_usp")
		give_item(id,"ammo_45acp")
		give_item(id,"ammo_45acp")
	}
	if(client_is_within_range(id)){

		sh_assign_id_bit(id,SH_USER_IS_FLYING, false)
		sh_assign_id_bit(id,SH_USING_HOOK_ATTACK, false)
		sh_assign_id_bit(id,SH_CONTROLLING_VEHICLE, false)
	}
}

//----------------------------------------------------------------------------------------------
public fw_EmitSound(id, channel, const sample[], Float:volume, Float:attn, flags, pitch)
{
	if ( !is_user_connected(id) || !sh_is_active() || (!sh_get_player_has_hero_prop(id, SH_DISGUSTING_FREAK)&&!sh_get_player_has_hero_prop(id, SH_SMALL_HERO)) ){
		return FMRES_IGNORED;
	}
	static bool:death_sound_attempted;

	death_sound_attempted = false
	for(new i=0; player_death_sounds[i][0];i++){

		if(equali(player_death_sounds[i],sample)){
			

			death_sound_attempted = true

			break;
		}


	}
	if(!death_sound_attempted){

		return FMRES_IGNORED;

	}
	if(sh_get_player_has_hero_prop(id, SH_DISGUSTING_FREAK)){

		engfunc(EngFunc_EmitSound,
					id,
					CHAN_VOICE,
					death_sounds[generate_int(0,num_death_sounds -1)],
					1.0, 
					0.0,
					0,
					generate_int(PITCH_LOW,PITCH_HIGH,40))
		
		return FMRES_SUPERCEDE;



	}
	if(sh_get_player_has_hero_prop(id, SH_SMALL_HERO)){

		engfunc(EngFunc_EmitSound,
					id,
					CHAN_VOICE,
					smol_death_sounds[generate_int(0, num_death_sounds_smol -1)],
					1.0, 
					0.0,
					0,
					generate_int(PITCH_LOW,PITCH_HIGH,40))
		
		return FMRES_SUPERCEDE;



	}
	
	return FMRES_IGNORED;


}

public plugin_precache(){

	num_death_sounds = count_null_terminated_string_array(death_sounds,
															"parasite death sounds",
															"Filename",
															DEBUG)

	precache_null_terminated_resource_list(death_sounds,PRECACHE_SOUNDS, DEBUG)

	num_death_sounds_smol = count_null_terminated_string_array(smol_death_sounds,
															"Smol death sounds",
															"Filename",
															DEBUG)

	precache_null_terminated_resource_list(smol_death_sounds,PRECACHE_SOUNDS, DEBUG)

}
public sh_client_death(id){

	if(client_is_within_range(id)){

		sh_assign_id_bit(id,SH_USER_IS_FLYING, false)
		sh_assign_id_bit(id,SH_USING_HOOK_ATTACK, false)
		sh_assign_id_bit(id,SH_CONTROLLING_VEHICLE, false)

	}
}