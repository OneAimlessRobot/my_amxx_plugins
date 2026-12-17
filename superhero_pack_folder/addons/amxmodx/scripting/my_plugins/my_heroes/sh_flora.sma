#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_MATH_VECTORS
#define I_WANT_INIT_UTILITIES
#define I_WANT_MISC_FUNCS_3
#define I_WANT_XS_FUNCS
#define I_WANT_BASIC_MACROS
#include "../my_include/superheromod.inc"
#include "flora_inc/flora_field.inc"
#include "flora_inc/flora_global.inc"
#include "wet_fx_inc/wet_fx.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "./superheromod_help_files_includes/superheromod_help_files.inc"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"



#define FLORA_PLAYER_MODEL "models/player/Flora/Flora.mdl"
#define FLORA_PLAYER_MODEL_T "models/player/Flora/FloraT.mdl"



stock const debug_hud_mode= false


// GLOBAL VARIABLES
#define gHeroName "Flora"


#define FLORA_CHARGE_PERIOD 0.1
#define FLORA_THINK_PERIOD 0.33

#define FLORA_CHARGE_RATE 100.0
#define FIELD_ACTIVE_TIME_BUFFER 10.0

#define FIELD_DEPLOYED "shmod/flora/fields/flora_deployed.wav"
#define FIELD_HUM "shmod/flora/fields/flora_fieldambience.wav"
#define FIELD_HEAL "shmod/flora/fields/flora_heal.wav"
#define FIELD_DESTROYED "shmod/flora/fields/field_destroy.wav"
#define FIELD_CHARGING "shmod/flora/fields/field_charging.wav"
#define FIELD_TELEPORT "shmod/flora/fields/flora_teleport.wav"
#define FIELD_JOIN_SFX "shmod/flora/fields/dbz_fusion_sfx.wav"
#define FIELD_DIG_SOUND "ambience/port_suckin1.wav"
#define FLORA_FIELD_MODEL "models/shmod/flora/field/fungus_small.mdl"
#define FLORA_FIELD_MODEL_T "models/shmod/flora/field/fungus_smallT.mdl"
#define FLORA_FIELD_MODEL_LARGE "models/shmod/flora/field/fungus_large.mdl"
#define FLORA_FIELD_MODEL_LARGE_T "models/shmod/flora/field/fungus_largeT.mdl"
#define FLORA_FIELD_MODEL_LARGER "models/shmod/flora/field/fungus_larger.mdl"
#define FLORA_FIELD_MODEL_LARGER_T "models/shmod/flora/field/fungus_largerT.mdl"
#define FLORA_FIELD_MODEL_LARGEST "models/shmod/flora/field/fungus_largest.mdl"
#define FLORA_FIELD_MODEL_LARGEST_T "models/shmod/flora/field/fungus_largestT.mdl"

#define FLORA_FIELD_DURATION_MERGE_EXTRA_MULT 1.15
#define FLORA_FIELD_RADIUS_MERGE_EXTRA_MULT 1.15
#define FLORA_FIELD_HEALTH_MERGE_EXTRA_MULT 1.15

#define FLORA_FIELD_STARTING_BBOX_SIZE 2.0
#define FIELD_HEALTH_EXTRA_BUFF 100000.0
#define FLORA_HEAL_GLOW_TIME 3.0

enum flora_sheltered_values{
  NONE=0,
  OUTSIDE,
  SHELTERED,
  DUNGEON_DWELLER
}

stock const sh_custom_color:flora_damage_colors[flora_sheltered_values]={
  GREEN,
  GREEN,
  YELLOW,
  RED

}


new g_curr_flora_noclip_mask=0,
	g_prev_flora_noclip_mask=0;

new const FLORA_HEAL_GLOWING_ON=0
new Float:g_flora_field_cooldown[SH_MAXSLOTS+1];

new g_prev_flora_button[SH_MAXSLOTS+1];
new g_curr_flora_button[SH_MAXSLOTS+1];
new g_flora_prev_inside[SH_MAXSLOTS+1]
new g_flora_curr_inside[SH_MAXSLOTS+1]
new g_flora_curr_charging[SH_MAXSLOTS+1]
new flora_sheltered_values:g_flora_sheltered_value[SH_MAXSLOTS+1]
new flora_sheltered_values:g_flora_prev_sheltered_value[SH_MAXSLOTS+1]
new sh_custom_color:g_flora_dmg_color[SH_MAXSLOTS+1]
new Float:g_flora_curr_dmg_mult[SH_MAXSLOTS+1]

new gHeroLevel = 0
new pcvar_gFloraHeroLvl
new pcvar_fire_dmg_vuln

new pcvar_flora_field_max_active_ammount

new generic_suffocation_wpn_id = -1
new pcvar_field_cooldown
new pcvar_field_radius
new pcvar_field_core_radius
new pcvar_flora_field_time
new pcvar_flora_charge_time
new pcvar_flora_dmg_coeff
new pcvar_flora_field_heal_mult
new pcvar_flora_stun_time
new pcvar_flora_invis_alpha_max
new pcvar_flora_base_stun_speed
new pcvar_flora_invis_alpha_min
new pcvar_flora_invis_alpha_dec_per_lvl
new pcvar_flora_teleport_reach_max_distance
new pcvar_bad_resurface_dmg_penalty_max_hp_ratio
new pcvar_flora_field_start_ammount

new field_drain_wpn_id
new dmg_source_name_short_field_drain[SAFE_BUFFER_SIZE+1]="field_drain"
new dmg_source_name_log_field_drain[SAFE_BUFFER_SIZE+1]="field_drain"



new cut_her_some_slack_start_of_round_mask = 0

#define FLORA_MONITOR_THINK_PERIOD 0.14
#define FLORA_MONITOR_THINKER_ENTITY_CLASSNAME "Flora_Monitor_Proximity_Entity"

#define FLORA_FIELD_MERGE_SIZE_RATIO 1.33333

#define FIELD_STARTING_HP 200.0

new flora_monitor_proximity_thinker_entity = -1

new thinker_forward_id = -1

stock ham_is_here=0
stock ham_is_on=0
stock HamHook:the_damage_ham_hook;
stock health_ham_is_here=0
stock health_ham_is_on=0
stock HamHook:the_health_ham_hook;

new const DEBUG = 0
new const HEAL_DEBUG = 0
//----------------------------------------------------------------------------------------------
public plugin_init()
{
	// Plugin Info
	register_plugin("SUPERHERO flora","1.1",AUTHOR)
	
	pcvar_gFloraHeroLvl = create_cvar("flora_level", "39" )
	pcvar_flora_field_max_active_ammount = create_cvar("flora_field_max_active_ammount", "10" )
	pcvar_fire_dmg_vuln = create_cvar("flora_fire_dmg_vuln", "3.0",_,_,true,1.2,true,5.0 )


	// FIRE THE EVENT TO CREATE THIS SUPERHERO!
	gHeroID=shCreateHero(gHeroName, "Sprawling Garden", "Create biohazard fields which weaken enemies!", true, "flora_level")
	
	
	
	sh_register_superheromod_model(gHeroID,
							FLORA_PLAYER_MODEL,
							FLORA_PLAYER_MODEL_T,
							"Flora",
							"",
							"")
							
	superheromod_help_link_hero(gHeroID, 2)

	sh_assign_hero_bit(gHeroID,SH_NEURODIVERGENT_HERO,true)

	sh_assign_hero_bit(gHeroID,SH_PLANT_HERO,true)
	
	pcvar_field_cooldown = create_cvar("flora_field_cooldown" ,"9.0" )
	pcvar_field_radius = create_cvar("flora_field_radius" ,"1000.0")
	pcvar_field_core_radius = create_cvar("flora_field_core_radius" ,"1000.0")
	
	pcvar_bad_resurface_dmg_penalty_max_hp_ratio =
					create_cvar("flora_bad_resurface_max_hp_penalty_ratio" ,"0.75")

	pcvar_flora_field_start_ammount = create_cvar("flora_field_start_ammount", "10" )
	pcvar_flora_field_time = create_cvar("flora_field_time" ,"30.0" )
	pcvar_flora_dmg_coeff = create_cvar("flora_dmg_coeff" ,"0.5" )
	pcvar_flora_field_heal_mult = create_cvar("flora_field_heal_mult" ,"0.5" )
	pcvar_flora_charge_time = create_cvar("flora_charge_time" ,"30.0" )
	pcvar_flora_stun_time = create_cvar("flora_stun_time" ,"30.0" )
	pcvar_flora_teleport_reach_max_distance = create_cvar("flora_teleport_reach_max_distance" ,"1000.0" )
	pcvar_flora_invis_alpha_max = create_cvar("flora_invis_alpha_max" ,"0.5" )
	pcvar_flora_invis_alpha_min = create_cvar("flora_invis_alpha_min" ,"0.1" )
	pcvar_flora_invis_alpha_dec_per_lvl = create_cvar("flora_invis_alpha_dec_per_lvl" ,"0.05" )
	pcvar_flora_base_stun_speed = create_cvar("flora_base_stun_speed","210.0")

	register_forward(FM_CmdStart, "flora_noclip_control")


	register_think(FLORA_FIELD_CLASSNAME, "field_think")
	
	init_monitor_entity_based_global(FLORA_MONITOR_THINKER_ENTITY_CLASSNAME, "flora_checks", FLORA_MONITOR_THINK_PERIOD,
											flora_monitor_proximity_thinker_entity,
											thinker_forward_id)


	init_progress_bar_msg_var()

}

public flora_noclip_control(id, uc_handle)
{	
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)||
			!Get_BitVar(g_curr_flora_noclip_mask,id)||
			sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)||sh_get_id_bit(id,SH_USER_IS_FLYING)){

			return FMRES_IGNORED;
	}
	
	static buttons;
	buttons = get_uc(uc_handle, UC_Buttons)

	if(buttons & IN_DUCK){

		buttons &= (~IN_DUCK)
		set_uc(uc_handle,UC_Buttons,buttons)
		return FMRES_SUPERCEDE

	}
	return FMRES_IGNORED;

}
public sh_round_end(){
	
	cut_her_some_slack_start_of_round_mask = exhausted_bitsum

}
public sh_round_start(){
	
	cut_her_some_slack_start_of_round_mask = exhausted_bitsum

}
public sh_round_new(){
	
	cut_her_some_slack_start_of_round_mask = exhausted_bitsum

}
public plugin_cfg(){

	gHeroLevel = cvar_val(num, pcvar_gFloraHeroLvl)
	field_drain_wpn_id=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_field_drain,
								dmg_source_name_log_field_drain,
								0)
	generic_suffocation_wpn_id = get_weapon_id_for_generic_dmg_source(SH_NEW_DMG_SUFFOCATION)
}
//this assumes lots of shit
noclip_flora(id){
	if(!Get_BitVar(g_prev_flora_noclip_mask,id)){

		emit_sound(id,CHAN_BODY, FIELD_DIG_SOUND, VOL_NORM, ATTN_NONE, 0, 110)

	}
	Assign_BitVar(g_curr_flora_noclip_mask,id, true_for_macro)
	entity_set_int(id,EV_INT_movetype,MOVETYPE_NOCLIP)
}

unoclip_flora(id){

	Assign_BitVar(g_curr_flora_noclip_mask,id, false_for_macro)
	entity_set_int(id,EV_INT_movetype,MOVETYPE_WALK)
}


clear_user_fields(id,bool:newRound= false){
	

	if(!is_user_connected(id)) return
	new grenada = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME, id);
	while(grenada) {
		
		destroy_field(grenada,1,_, newRound,true)

		grenada = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME, id);
	}
	if(is_user_connected(id)){
		emit_sound(id, CHAN_VOICE, FIELD_HEAL, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		emit_sound(id, CHAN_AUTO, FIELD_TELEPORT, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
	}
	
}
public Float:_field_get_user_field_cooldown(iPlugin,iParams){
	new id=get_param(1)
	
	return g_flora_field_cooldown[id]


}
Float:get_player_alpha(id){
	
	new Float:alphaMult=1.0;
	new player_lvl,lvl_diff;
	if(is_user_alive(id)){
		if(sh_get_user_has_hero(id,gHeroID)){
			player_lvl=sh_get_user_lvl(id)
			lvl_diff=player_lvl-gHeroLevel
			alphaMult=max_macro(cvar_val(float, pcvar_flora_invis_alpha_min),cvar_val(float, pcvar_flora_invis_alpha_max)-(float(lvl_diff)*cvar_val(float, pcvar_flora_invis_alpha_dec_per_lvl)))
		}
	}
	return alphaMult
	

}
reset_flora_user(id, bool:newRound= false){


	Assign_BitVar(cut_her_some_slack_start_of_round_mask, id, newRound)
	clear_user_fields(id, newRound)
	uncharge_user(id)
	g_flora_field_cooldown[id]=0.0;
	sh_set_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM);
	g_flora_curr_charging[id]=-1
	g_flora_curr_inside[id]=-1
	g_flora_prev_inside[id]=-1
	sh_set_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELD_AMMO,cvar_val(num,pcvar_flora_field_start_ammount))
	unoclip_flora(id)
	
	
}
/*

this function assumes shite

*/
flora_damage_code_reduction(id,Float:the_suffocation_health_fraction=1.0, remove_god=false){

	if(!is_user_alive(id)){
		return
	}
	if(my_get_user_godmode(id)&&!remove_god){
		return
	}
	static Float:the_hp,
		Float:damage_to_take;
	
	the_hp = entity_get_float(id,EV_FL_health)

	damage_to_take = (the_hp*the_suffocation_health_fraction)

	sh_screen_shake(id, 6.0,4.0,30.0)
	
	sh_screen_fade(id, 0.5,4.0,100,0,0,200)

	sh_set_stun(id,4.0,130.0)

	user_slap(id,0,1)


	/*
	
	
	breaking myself into piieeceees

	This is my last resooort

	suffocation
	
	no breeeathiiinng
	
	*/

	set_damage_icon(id, dmg_icon_sfx_show, DMG_ICON_DROWN,LineColors[FX_STUN],4.0)
	
	if(remove_god){

		my_set_user_godmode(id)
		
	}
	sh_extra_damage(id,id,floatround(damage_to_take),
		_,_,_,_,_,_,
		remove_god?SH_NEW_DMG_HEALTH_SET:SH_NEW_DMG_SUFFOCATION,
		generic_suffocation_wpn_id)
}
destroy_field(field_id,make_sound=0,planting=0, bool:start_of_round= false, bool:drastic_removal=false){

	if(is_valid_ent(field_id)){

		if(entity_get_int(field_id, EV_INT_flags)&FL_KILLME){

			return
		}
		static owner;
		owner = entity_get_edict(field_id,EV_ENT_owner)
		
		if(make_sound){
		
			emit_sound(field_id, CHAN_AUTO, FIELD_DESTROYED, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		
		}
		
		suck_in_fx(field_id,0)
		emit_sound(field_id, CHAN_ITEM, FIELD_HUM, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		emit_sound(field_id, CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		if(is_user_connected(owner)){
			if(sh_get_user_has_hero(owner,gHeroID)){
				static prev_num_active_here;
				prev_num_active_here = sh_get_id_custom_weapon_ammo_ammount(owner, SH_FLORA_FIELDS_ACTIVE_NUM);
				if(!planting){

					sh_dec_id_custom_weapon_ammo_ammount(owner, SH_FLORA_FIELDS_ACTIVE_NUM);

				}
				if(is_user_alive(owner)&&!start_of_round){
					if(Get_BitVar(g_curr_flora_noclip_mask,owner)){
						static bool:flora_has_to_die;
						flora_has_to_die = (prev_num_active_here<=1)
							
						
						
						static Float:user_origin[3]
						entity_get_vector(owner,EV_VEC_origin,user_origin)
						if(!sh_hull_vacant(owner,user_origin,HULL_HUMAN)){
							/*
							
							wake me up inside
							(Cant wake up)
							Wake me up insi--
							(Saaave meeee)
							Call my name
							and saaaaave me
							frooom
							the
							daaaark



							You gotta kill this player fr
							Otherwise they [will] get stuck.
							And it ranges from annoying
							to "Youre 100% gonna die anyway"
							So lets slay them

							We have to remove godmode tho

							So the flag is set to 1 in the parameters

							...


							ooor
							we can just [not] take her noclip away
							if she has fields left...
							this will always result in her dying with no fields

							she is kind of slow

							so lets urge her on, anyway

							She is smart
							but she is slow
							We respect all kinds of minds, here.
							Its an ND friendly institution

							*/
							if(flora_has_to_die){
								Assign_BitVar(g_curr_flora_noclip_mask, owner, false_for_macro)
								sh_chat_message(owner, gHeroID, "You forgot, sweetie...")
							}
							sh_chat_message(owner, gHeroID, flora_has_to_die?"You had one field left. Im sorry, Flora":"Hey, please go back to a field. You'll suffocate")
							flora_damage_code_reduction(owner,1.0/(float(prev_num_active_here)),flora_has_to_die)
						}
					}
				}
				if(field_id==g_flora_curr_inside[owner]){
			
					g_flora_curr_inside[owner]=-1;
				}
				if(field_id==g_flora_prev_inside[owner]){
			
					g_flora_prev_inside[owner]=-1;
				}
		
			}
		}
		drastic_removal?remove_entity(field_id):remove_entity_safe(field_id)
	}
	
}
find_next_nearest_flora_field(player_id,field_to_exclude=-1,Float:distance, bool:filter_visibility = false){
	
	if ( !is_user_alive(player_id)||!sh_get_user_has_hero(player_id,gHeroID) ){
		
	
			return -1
	
	}
	static Float:distance_to_contain,
		bool:field_passed_is_valid,
		Float:mini_distance_to_use

	field_passed_is_valid = bool:is_valid_ent(field_to_exclude)


	static Float:distance_ratio;
	
	distance_ratio = field_passed_is_valid?FLORA_FIELD_MERGE_SIZE_RATIO:2.0;

	mini_distance_to_use = (field_passed_is_valid?(entity_get_float(field_to_exclude, EV_FL_fuser3)):cvar_val(float,pcvar_field_radius))
	
	distance_to_contain = min_macro(cvar_val(float,pcvar_flora_teleport_reach_max_distance),max_macro(distance,mini_distance_to_use*distance_ratio))
	
	
	static Float:best_distance;
	
	best_distance =9999999.0
	
	new field_id = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME,player_id)
	
	new best_id=-1

	while(field_id) {
		new new_field_id= find_ent_by_owner(field_id, FLORA_FIELD_CLASSNAME,player_id)
		
		if(field_passed_is_valid){
			
			if(field_to_exclude==field_id){
				field_id=new_field_id
				
				continue
			}
			
		}
		static ent_to_see,
			Float:distance_between,
			bool:can_see_each_other

		ent_to_see = field_passed_is_valid?field_to_exclude:player_id

		can_see_each_other = true

		if(filter_visibility){
			if((pev_valid(ent_to_see)!=2)||(pev_valid(field_id)!=2)){
				
				return -1
			}
			can_see_each_other = bool:(ExecuteHam(Ham_FVisible,ent_to_see,field_id))
		}

		distance_between = entity_range(field_passed_is_valid?field_to_exclude:player_id,field_id)
		
		if((distance_between<distance_to_contain)&&(distance_between<best_distance)&&can_see_each_other){
			
				best_distance=distance_between
				best_id=field_id
			
		}
		field_id=new_field_id
	}
	
	return best_id
	
}
public flora_checks(entity_id){


	if(!is_valid_ent(entity_id)){
		
		return PLUGIN_CONTINUE
	
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
		return PLUGIN_CONTINUE
	}

	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]
		

		if(!sh_get_user_has_hero(id,gHeroID)) continue
		

		
		if(g_flora_field_cooldown[id]>0.0){
		
			g_flora_field_cooldown[id] =  max_macro(0.0, g_flora_field_cooldown[id]  - FLORA_CHARGE_PERIOD)
		
		}
		
		floatround(cvar_val(float,pcvar_field_cooldown))

		
		g_prev_flora_button[id]=g_curr_flora_button[id]
		static button;
		button = entity_get_int(id,EV_INT_button);
		g_curr_flora_button[id]=button;

		Assign_BitVar(g_prev_flora_noclip_mask,id,Get_BitVar(g_curr_flora_noclip_mask,id));
		

		static is_on_the_ground,
			bool:is_crouched
		
		
		is_on_the_ground = (entity_get_int( id, EV_INT_flags ) & FL_ONGROUND  )

		is_crouched = bool:(g_curr_flora_button[id] & IN_DUCK )
		
		if((!is_on_the_ground&&!Get_BitVar(g_curr_flora_noclip_mask,id))){
			g_flora_sheltered_value[id]=enum_zero;
			apply_cloak(id)
			continue
		}
		
		g_flora_prev_sheltered_value[id]=g_flora_sheltered_value[id]
		
		static field_id,
			flora_sheltered_values:flora_sheltered_value;
		
		flora_sheltered_value = is_flora_user_in_owned_field(id,field_id,is_crouched)
		
		g_flora_sheltered_value[id]=flora_sheltered_value;
		

		static bool:did_we_get_stuck;
		
		did_we_get_stuck = false
		
		if(Get_BitVar(g_curr_flora_noclip_mask,id)){
			static Float:player_origin[3]
			
			static the_ent_we_got_stuck_on;
			
			the_ent_we_got_stuck_on = 0
			
			entity_get_vector(id,EV_VEC_origin,player_origin)
			
			/*

			she doesnt like free air. free air == stuck for her

			also lets cut her some slack if the round just started

			*/
			did_we_get_stuck=sh_hull_vacant(id,player_origin,HULL_HUMAN,the_ent_we_got_stuck_on)
			if(did_we_get_stuck){
				unoclip_flora(id)
				if(Get_BitVar(cut_her_some_slack_start_of_round_mask,id)||(g_flora_sheltered_value[id]>OUTSIDE)){
					
					if((g_flora_sheltered_value[id]<=OUTSIDE)){
					
						//the slack has been cut
					
						Assign_BitVar(cut_her_some_slack_start_of_round_mask,id, false_for_macro)
					
						sh_chat_message(id, gHeroID, "We cut you some slack due to being at round start")
					
					}
				}
				else if((g_flora_sheltered_value[id]<=OUTSIDE)){
					sh_chat_message(id, gHeroID, "You got stuck on furniture. You shall get punished.")
					
					static Float:max_distance,
						Float:the_distance=999999.0,
						field_id_nearest
					
					max_distance = cvar_val(float,pcvar_flora_teleport_reach_max_distance),
					
					the_distance = 999999.0,
					
					field_id_nearest = find_next_nearest_flora_field(id,_,the_distance);

					if(is_valid_ent(field_id_nearest)){
						the_distance = entity_range(field_id_nearest,id)
					}
					else{
						the_distance= max_distance
						
					}
					static Float:distance_ratio;
					
					distance_ratio = clamp_macro((the_distance/max_distance),0.01,cvar_val(float, pcvar_bad_resurface_dmg_penalty_max_hp_ratio))

					flora_damage_code_reduction(id,distance_ratio)
					apply_cloak(id)
					continue
				}
			}
			else if(user_has_weapon(id, CSW_KNIFE)&&(get_user_weapon(id)!=CSW_KNIFE)){
				sh_switch_weapon(id,CSW_KNIFE)
			}
		}
		
		if(g_flora_curr_inside[id]!=field_id){
			if(Get_BitVar(g_curr_flora_noclip_mask,id)){


			}
			g_flora_curr_dmg_mult[id]= ((g_flora_sheltered_value[id]>enum_zero?1.0:0.0))
							*floatpower(
							cvar_val(float,pcvar_flora_field_heal_mult),
							float(_:((Get_BitVar(g_curr_flora_noclip_mask,id)?DUNGEON_DWELLER:g_flora_sheltered_value[id])-enum_one)))
							

			g_flora_prev_inside[id]=g_flora_curr_inside[id]
			g_flora_curr_inside[id]=g_flora_sheltered_value[id]<=OUTSIDE?-1:field_id
		}

		g_flora_dmg_color[id]=flora_damage_colors[g_flora_sheltered_value[id]]
		
		
		/*
		
		if she isnt sheltered, only noclip controls invisibility
		
		*/
		
		if((g_flora_sheltered_value[id]<SHELTERED)){
			apply_cloak(id)
			continue
		}
		
		
		/*

		if (all this crap), make her noclip
		forcing her to uncrouch first
		as to maintain maxspeed

		*/

		if((g_curr_flora_button[id] & IN_RELOAD)&&
			(get_user_weapon(id)==CSW_KNIFE)&&
			!Get_BitVar(g_prev_flora_noclip_mask,id)&&
			!did_we_get_stuck&&
			is_crouched){
			

			static flags;
			flags = entity_get_int(id,EV_INT_flags)
			flags&= (~FL_DUCKING)
			entity_set_int(id,EV_INT_flags,flags)

			emit_sound(id,CHAN_BODY, FIELD_DIG_SOUND, VOL_NORM, ATTN_NONE, 0, 70)
			
			noclip_flora(id)

		}
		/*

		If she is not inside of a core,
		continue

		*/

		if((g_flora_sheltered_value[id]<DUNGEON_DWELLER)){

			apply_cloak(id)
			continue
		}
		/*
		
		we are inside of a core AND we had a positive crouch press?
		Teleport!
		
		*/

		if(!(g_prev_flora_button[id] & IN_DUCK)&&is_crouched){
			
			apply_teleport(id,field_id)
		}

		/*

		You reached your destination

		*/

		apply_cloak(id)

			
	}
	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + FLORA_MONITOR_THINK_PERIOD)
	return PLUGIN_CONTINUE
}
flora_sheltered_values:is_flora_user_in_owned_field(player_id,&field_id=-1, bool:user_is_crouched = false){
	
	new grenada = find_ent_by_owner(-1, FLORA_FIELD_CLASSNAME,player_id)
	while(grenada) {
		if(entity_get_int(grenada,EV_INT_iuser1)){
			
			static Float:distance,
					Float:normal_radius_here,
					Float:core_radius_here

			normal_radius_here = entity_get_float(grenada, EV_FL_fuser3)
			
			core_radius_here = entity_get_float(grenada, EV_FL_fuser4)

			distance=entity_range(grenada,player_id)
			

			if((distance < normal_radius_here)){
				
				field_id = grenada;

				if((distance < core_radius_here)&&user_is_crouched){
				
					return DUNGEON_DWELLER
				
				}
				
				return SHELTERED
			
			}
		}
		grenada = find_ent_by_owner(grenada, FLORA_FIELD_CLASSNAME,player_id)
	}
	field_id=-1
	return OUTSIDE
	
}
public plugin_precache(){



	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_T)
	
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGE)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGE_T)
	
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGER)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGER_T)
	
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGEST)
	engfunc(EngFunc_PrecacheModel,FLORA_FIELD_MODEL_LARGEST_T)


	engfunc(EngFunc_PrecacheSound,GENERIC_PAIN_SOUND)



	engfunc(EngFunc_PrecacheSound,FIELD_JOIN_SFX)
	engfunc(EngFunc_PrecacheSound,FIELD_DEPLOYED)
	engfunc(EngFunc_PrecacheSound,FIELD_DESTROYED)
	engfunc(EngFunc_PrecacheSound,FIELD_HUM)
	engfunc(EngFunc_PrecacheSound,FIELD_TELEPORT)
	engfunc(EngFunc_PrecacheSound,FIELD_HEAL)
	engfunc(EngFunc_PrecacheSound,FIELD_CHARGING)
	engfunc(EngFunc_PrecacheSound,FIELD_DIG_SOUND)
	
	
}

public Field_got_hurt_sfx(this, idinflictor, idattacker, Float:damage, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)<=0){
		return HAM_IGNORED
	
	}
	
	if(pev_valid(idattacker)<=0){
		return HAM_IGNORED
	
	}
	if(!is_user_connected(idattacker)){
		return HAM_IGNORED
	
	}
	if(pev_valid(idinflictor)<=0){
		return HAM_IGNORED
	
	}
	if(!entity_is_of_classname(this, FLORA_FIELD_CLASSNAME)){

		return HAM_IGNORED
	}

	emit_sound(this, CHAN_WEAPON, GENERIC_PAIN_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	return HAM_IGNORED;
}
public Field_gothealth_sfx(this, Float:health, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)<=0){
		return HAM_IGNORED
	
	}
	
	if(!entity_is_of_classname(this, FLORA_FIELD_CLASSNAME)){

		return HAM_IGNORED
	}

	static owner;

	owner = entity_get_edict(this, EV_ENT_owner)

	if(!is_user_alive(owner)){

		return HAM_IGNORED
	}

	if(!sh_get_user_has_hero(owner,gHeroID)){


		return HAM_IGNORED
	}
	static Float:health,
			Float:max_health

	pev(this,pev_max_health,max_health)
	pev(this,pev_health,health)
	
	health -= FIELD_HEALTH_EXTRA_BUFF
	max_health -= FIELD_HEALTH_EXTRA_BUFF

	if(health<max_health){

		emit_sound(this, CHAN_WEAPON, FIELD_HEAL, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)


		if(HEAL_DEBUG){
			
			server_print("The field with id %d has %0.7f health and %0.7f max health!^n",this,health,max_health)

		}
	}
	else if(HEAL_DEBUG){
			
		server_print("The field was at max health!")

	}
	return HAM_IGNORED;
}

form_field(id)
{
	if(!sh_is_active()||sh_is_freezetime()) return
	
	if(!is_user_alive(id)) return

	if(!sh_get_user_has_hero(id,gHeroID)) return
	
	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELD_AMMO)<=0){
		
		client_print(id,print_center,"You ran out of fields")
		return
		
	}
	if(g_flora_field_cooldown[id]>0.0){
		
		sh_chat_message(id,gHeroID,"Field not loaded")
		return
	}

	
	static Float:Origin[3],  Ent
	
	entity_get_vector(id, EV_VEC_origin , Origin)
	
	Ent = create_entity("func_breakable")
	
	if(pev_valid(Ent)!=2){
		
		sh_chat_message(id,gHeroID,"Field failure!");
		return
	}
	
	
	entity_set_string(  Ent, EV_SZ_classname, FLORA_FIELD_CLASSNAME );
	entity_set_int(  Ent , EV_INT_solid, SOLID_BBOX);
	entity_set_model(  Ent , FLORA_FIELD_MODEL );
	entity_set_float( Ent, EV_FL_takedamage, DAMAGE_NO)

	

	static Float:new_core_hp,
		Float:new_core_max_hp

	new_core_hp = FIELD_STARTING_HP +FIELD_HEALTH_EXTRA_BUFF

	new_core_max_hp = (FIELD_STARTING_HP*2.0) +FIELD_HEALTH_EXTRA_BUFF

	entity_set_float(Ent, EV_FL_health, new_core_hp)
	entity_set_float(Ent, EV_FL_max_health, new_core_max_hp)

	static Float:fl_vecminsx[3],
			Float:fl_vecmaxsx[3]
	for (new i=0;i<3;i++){
		fl_vecminsx[i]=-FLORA_FIELD_STARTING_BBOX_SIZE
		fl_vecmaxsx[i]=FLORA_FIELD_STARTING_BBOX_SIZE
	
	}
	if(!ham_is_here){
		the_damage_ham_hook=RegisterHam(Ham_TakeDamage,"func_breakable","Field_got_hurt_sfx",_,true)
		ham_is_here=1;
	}
	if(!ham_is_on){
		EnableHamForward(the_damage_ham_hook)
		ham_is_on=1;
	}
	if(!health_ham_is_here){
		the_health_ham_hook=RegisterHam(Ham_TakeHealth,"func_breakable","Field_gothealth_sfx",_,true)
		health_ham_is_here=1;
	}
	if(!health_ham_is_on){
		EnableHamForward(the_health_ham_hook)
		health_ham_is_on=1;
	}

	entity_set_vector(Ent, EV_VEC_mins,fl_vecminsx)
	entity_set_vector(Ent, EV_VEC_maxs,fl_vecmaxsx)
	
	
	entity_set_edict(Ent, EV_ENT_owner, id)
	entity_set_float(Ent,EV_FL_fuser1,0.0)
	entity_set_origin(Ent,Origin);
	g_flora_curr_charging[id]=Ent;
	
	entity_set_int(Ent, EV_INT_movetype, MOVETYPE_TOSS)
	entity_set_int(Ent,EV_INT_rendermode,kRenderTransAlpha)
	entity_set_int(Ent,EV_INT_renderfx,kRenderFxGlowShell)
	
	
	
	glow(Ent,LineColors[ORANGE][0],LineColors[ORANGE][1],LineColors[ORANGE][2],100,1)
	//set deployed status
	entity_set_int(Ent,EV_INT_iuser1,0)
	//set field size
	entity_set_int(Ent,EV_INT_iuser2,0)
	//who will this fool merge with? Nobody for now...
	entity_set_edict(Ent, EV_ENT_euser1,0)


	progressBar(id, floatround(cvar_val(float,pcvar_flora_charge_time)))


	emit_sound(Ent, CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	entity_set_float(Ent,EV_FL_nextthink,floatadd(get_gametime(),FLORA_CHARGE_PERIOD))
}
/*

	we assume field two is already fully initialized!

	field one is the "new guy" and will be destroyed!

*/
form_merged_fields(id, field_one, field_two){

	if(!is_user_alive(id)){

				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Creator isnt alive! Nor merging")
		}
		return
	}

	if(pev_valid(field_one)!=2){
		
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Donor pdata unsafe! not merging")
		}
		return
	
	}
	
	if(pev_valid(field_two)!=2){
		
				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Host pdata unsafe! not merging")
		}
		return
	
	}
	
	if(!is_valid_ent(field_one)){

				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Donor invalid! not merging")
		}
		return
	}

	if(!is_valid_ent(field_two)){

				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Host invalid! not merging")
		}
		return
	}

	if(ent_about_to_die(field_one)){


				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Donor about to die! not merging")
		}
		return
	}
	if(ent_about_to_die(field_two)){


				
		if(DEBUG){
			sh_chat_message(id,gHeroID,"Host about to die! not merging")
		}
		return
	}

	static Float:origin_one[3],
			Float:origin_two[3],
			Float:ground_midpoint[3],
			Float:field_one_time,
			Float:field_one_radius,
			Float:field_one_core_radius,

			Float:field_two_time,
			Float:field_two_radius,
			Float:field_two_core_radius,

			field_one_size,
			field_two_size,

			Float:field_one_health,
			Float:field_two_health,

			Float:field_one_max_health,
			Float:field_two_max_health


	field_one_time = entity_get_float(field_one,EV_FL_fuser2)

	field_one_radius = entity_get_float(field_one, EV_FL_fuser3)

	field_one_core_radius = entity_get_float(field_one, EV_FL_fuser4)

	field_two_time = entity_get_float(field_two,EV_FL_fuser2)

	field_two_radius = entity_get_float(field_two, EV_FL_fuser3)

	field_two_core_radius = entity_get_float(field_two, EV_FL_fuser4)


	field_one_size = entity_get_int(field_one,EV_INT_iuser2)

	field_two_size = entity_get_int(field_two,EV_INT_iuser2)


	field_one_health = entity_get_float(field_one,EV_FL_health)-FIELD_HEALTH_EXTRA_BUFF

	field_two_health = entity_get_float(field_two,EV_FL_health)-FIELD_HEALTH_EXTRA_BUFF

	field_one_max_health = entity_get_float(field_one,EV_FL_max_health)-FIELD_HEALTH_EXTRA_BUFF

	field_two_max_health = entity_get_float(field_two,EV_FL_max_health)-FIELD_HEALTH_EXTRA_BUFF





	static Float:fl_vecminsx_one[3],
			Float:fl_vecmaxsx_one[3],
			Float:fl_vecminsx_two[3],
			Float:fl_vecmaxsx_two[3],
			Float:fl_vecminsx_final[3],
			Float:fl_vecmaxsx_final[3]


	entity_get_vector(field_one, EV_VEC_mins, fl_vecminsx_one)
	entity_get_vector(field_one, EV_VEC_maxs, fl_vecmaxsx_one)

	entity_get_vector(field_two, EV_VEC_mins, fl_vecminsx_two)
	entity_get_vector(field_two, EV_VEC_maxs, fl_vecmaxsx_two)


	add_3d_vectors(fl_vecminsx_one,fl_vecminsx_two,fl_vecminsx_final)
	add_3d_vectors(fl_vecmaxsx_one,fl_vecmaxsx_two,fl_vecmaxsx_final)



	entity_set_vector(field_two, EV_VEC_mins, fl_vecminsx_final)
	entity_set_vector(field_two, EV_VEC_maxs, fl_vecmaxsx_final)

	entity_get_vector(field_one, EV_VEC_origin, origin_one)
	entity_get_vector(field_two, EV_VEC_origin, origin_two)

	add_3d_vectors(origin_two,origin_one,ground_midpoint)

	multiply_3d_vector_by_scalar(ground_midpoint,0.5,ground_midpoint)
	
	static Float:new_time,
			Float:new_radius,
			Float:new_core_radius,
			Float:new_core_hp,
			Float:new_core_max_hp



	new_core_hp = (square_cube_law_inc(field_one_health,field_two_health)*FLORA_FIELD_HEALTH_MERGE_EXTRA_MULT)+FIELD_HEALTH_EXTRA_BUFF


	new_core_max_hp = (square_cube_law_inc(field_one_max_health,field_two_max_health)*FLORA_FIELD_HEALTH_MERGE_EXTRA_MULT)+FIELD_HEALTH_EXTRA_BUFF

	new_radius = square_cube_law_inc(field_one_radius,field_two_radius)*FLORA_FIELD_RADIUS_MERGE_EXTRA_MULT

	new_core_radius = square_cube_law_inc(field_one_core_radius,field_two_core_radius)*FLORA_FIELD_RADIUS_MERGE_EXTRA_MULT
	
	new_time = square_cube_law_inc(field_one_time,field_two_time)*FLORA_FIELD_DURATION_MERGE_EXTRA_MULT

	entity_set_float(field_two,EV_FL_health, new_core_hp)
	entity_set_float(field_two, EV_FL_max_health, new_core_max_hp)
	
	entity_set_float(field_two,EV_FL_fuser2, new_time)

	entity_set_float(field_two, EV_FL_fuser3, new_radius)
	entity_set_float(field_two, EV_FL_fuser4, new_core_radius)

	entity_set_int(field_two, EV_INT_sequence, 0)



	sh_chat_message(id,gHeroID,"Hey, Flora. Note it down. This field will last %0.2f seconds. Can your remember that for mommie, sweetie?",

																	new_time)

	//is field maxxed out yet
	static bool:is_maxxed_out;

	is_maxxed_out = ((entity_get_int(field_two,EV_INT_iuser3))>0)

	entity_set_int(field_two,EV_INT_iuser2,field_two_size+field_one_size)
	
	entity_set_float(field_two,EV_FL_fuser1,cvar_val(float,pcvar_flora_charge_time))
	
	
	if(DEBUG){

		sh_chat_message(id,gHeroID,"Donor size is: %d", field_one_size)
		sh_chat_message(id,gHeroID,"Host size is: %d", field_two_size)

	}
	/*
	
		old size was 1. replace the model
	
	
	*/

	static final_size;
	final_size = field_two_size+field_one_size
	switch(final_size){
		case 0,1,2:{


			if(DEBUG){
				
				if(final_size!=2){
					sh_chat_message(id,gHeroID,"What?")
				}

			}
			
		}
		case 3,4:{


			entity_set_model(  field_two , FLORA_FIELD_MODEL_LARGE );

			if(DEBUG){

				sh_chat_message(id,gHeroID,"We just set the model to the large one!")
				

			}

		}
		case 5,6:{


			entity_set_model(  field_two , FLORA_FIELD_MODEL_LARGER );

			if(DEBUG){

				sh_chat_message(id,gHeroID,"We just set the model to the larger one!")
				

			}

		}
		default:{

			if(!is_maxxed_out){
				
				entity_set_int(field_two,EV_INT_iuser3,!is_maxxed_out)

				entity_set_model(  field_two , FLORA_FIELD_MODEL_LARGEST );

				if(DEBUG){

					sh_chat_message(id,gHeroID,"We just set the model to the LARGEST one!")
					

				}
				sh_chat_message(id,gHeroID,"That one is huge, sweetie! I'm so proud of you.")
			}
		}
	}
	entity_set_origin(field_two, ground_midpoint)

	sh_chat_message(id,gHeroID,"This spore is close to another one of yours! A bigger one will be formed between them.")
	sh_chat_message(id,gHeroID,"Did you hear what he said, Flora? You need to remember this. Promise?")





}
public field_deploy_task(id,field_id){
	
	if(pev_valid(field_id)!=2){
		
		return
	
	}
	
	static Float:origin[3]

	entity_set_int(field_id,EV_INT_solid, SOLID_BBOX)
	entity_set_vector(field_id,EV_VEC_velocity,null_vector)
	entity_set_int(field_id,EV_INT_movetype, MOVETYPE_TOSS)
	entity_set_float( field_id, EV_FL_takedamage, DAMAGE_YES)
	
	static curr_num;
	
	curr_num = sh_dec_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELD_AMMO)

	sh_inc_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM);
	
	g_flora_curr_charging[id]=-1

	client_print(id,print_center,"You have %d fields left!",curr_num)
	progressBar(id,0)
	g_flora_field_cooldown[id]=cvar_val(float,pcvar_field_cooldown)
	

	//set field size
	entity_set_int(field_id,EV_INT_iuser2,1)

	//field not maxxed out yet
	entity_set_int(field_id,EV_INT_iuser3,0)

	entity_set_int(field_id, EV_INT_sequence, 0)
	

	entity_get_vector(field_id,EV_VEC_origin,origin)
	origin[2]+=10.0
	entity_set_origin(field_id, origin)
	



	static Float:new_time,
			Float:new_radius,
			Float:new_core_radius

	static material[128]
	
	num_to_str(_:MAT_FLESH,material,charsmax(material))
	DispatchKeyValue( field_id, "material", material );

	new_radius = cvar_val(float, pcvar_field_radius)

	new_core_radius = cvar_val(float, pcvar_field_core_radius)
	
	new_time = cvar_val(float,pcvar_flora_field_time)

	entity_set_float(field_id,EV_FL_fuser2,new_time +FIELD_ACTIVE_TIME_BUFFER)

	entity_set_float(field_id, EV_FL_fuser3, new_radius)
	entity_set_float(field_id, EV_FL_fuser4, new_core_radius)

	
	sh_chat_message(id,gHeroID,"Hey, Flora. Note it down. This field will last %0.2f seconds. Can your remember that for mommie, sweetie?",

																	new_time)



	emit_sound(field_id, CHAN_ITEM, FIELD_HUM, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	entity_set_float(field_id,EV_FL_nextthink,floatadd(get_gametime(),FLORA_THINK_PERIOD))

	
}

public apply_teleport(id,field_inside) {
	
	if(pev_valid(field_inside)!=2){
		
		return
	
	}
	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
		
		return

	}
	static Float:fOrigin[ 3 ],Float:other_field_origin[3]
	entity_get_vector( id, EV_VEC_origin, fOrigin );
	

	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM)>1){
		new field_id=find_next_nearest_flora_field(id,field_inside,999999.0)
		if(is_valid_ent(field_id)){


			entity_get_vector( field_id, EV_VEC_origin, other_field_origin );

			other_field_origin[2] += 50.0
			if(!sh_hull_vacant(id,other_field_origin,HULL_HUMAN)){
				
				sh_chat_message(id, gHeroID, "You will get stuck. Dont do it")
				return
			}
			entity_set_origin( id,  other_field_origin );
			emit_sound(id, CHAN_AUTO, FIELD_TELEPORT, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			static entlist[33];
			
			static Float:normal_radius_here

			normal_radius_here = entity_get_float(field_id, EV_FL_fuser3)

			new numfound = find_sphere_class(field_id,"player", normal_radius_here ,entlist, 32);

			for( new i= 0;(i< numfound);i++){
			
				new pid = entlist[i];

				if(pid==id){

					continue
				}

				if(!is_user_alive(pid)){

					continue

				}
				//oh my days...
				if(pev_valid(field_id)!=2){

					return

				}
				if(!ExecuteHam( Ham_FVisible,field_id,pid)){
					
					continue

				}
				if(sh_clients_are_same_team(id,pid)){

					sh_chat_message(pid, gHeroID,"Flora asks: ^"Hey! Do you like bugs?^"")
					break;
				}

			}
		}
		else{
			sh_chat_message(id,gHeroID,"Teleporting was not possible (too far)")
			
			
		}
	}
	return
}

apply_cloak(id){

	new Float:alpha_to_use=get_player_alpha(id)

	new alpha_value_to_use=floatround(float(255)*alpha_to_use)
	if(((g_flora_sheltered_value[id]>=SHELTERED)&&((g_curr_flora_button[id] & IN_DUCK )))||Get_BitVar(g_curr_flora_noclip_mask,id)){

		set_render_with_color_const(id,INVIS,1,alpha_value_to_use,_,0,_,FLORA_MONITOR_THINK_PERIOD,0,_,_,PRIO_RENDER_INVISIBILITY,gHeroID)
	
	}
}
//----------------------------------------------------------------------------------------------
public field_think(ent)
{
	if ( pev_valid(ent)!=2 ){
		
	
			return
	
	}
	static Float:gametime
	static Float:ent_pos[3]
	static entlist[33];
	gametime = get_gametime()
	static owner;
	owner = entity_get_edict(ent,EV_ENT_owner)

	if(!is_user_alive(owner)){

		return
	}
	//get deployed status
	static deployed;
	deployed = entity_get_int(ent,EV_INT_iuser1)
	if(!deployed){
		


		charge_iteration(owner,ent)

		return
	}
	
	if ((entity_get_float(ent,EV_FL_fuser2)<FIELD_ACTIVE_TIME_BUFFER)||(entity_get_float(ent,EV_FL_health)<=FIELD_HEALTH_EXTRA_BUFF)) {
		if(pev_valid(ent)==2){
			sh_chat_message(owner,gHeroID,"Field died!")
			
			destroy_field(ent,1)
		}
		return
	}
	else{//60
		
		static ent_to_merge,
			Float:field_size;

		field_size = max_macro(1.0,float(entity_get_int(ent,EV_INT_iuser2)))

		ent_to_merge = entity_get_edict(ent, EV_ENT_euser1)
		if(is_valid_ent(ent_to_merge)&&!ent_about_to_die(ent_to_merge)){
			
			//who will this fool merge with? Nobody for now...
			form_merged_fields(owner, ent_to_merge, ent)
			
			
			emit_sound(ent,CHAN_BODY,FIELD_JOIN_SFX,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

			destroy_field(ent_to_merge,1,0,true)


			entity_set_edict(ent, EV_ENT_euser1,0)


			entity_set_float(ent,EV_FL_nextthink,floatadd(gametime,FLORA_THINK_PERIOD*3.0))
			
			return
		}
		if(!is_valid_ent(ent_to_merge)){
			
			static test_edict;
			test_edict = find_next_nearest_flora_field(owner,ent,0.0, true)

			if(is_valid_ent(test_edict)){
				
				if(entity_get_int(test_edict,EV_INT_iuser1)&&!ent_about_to_die(test_edict)){
				

		
					
					entity_set_edict(ent, EV_ENT_euser1,test_edict)

					entity_set_float(ent,EV_FL_fuser2,floatsub(entity_get_float(ent,EV_FL_fuser2),FLORA_THINK_PERIOD))
					entity_set_float(ent,EV_FL_nextthink,floatadd(gametime,FLORA_THINK_PERIOD))
					
				
					return
				}
				
			}
		}
		static Float:normal_radius_here,
			Float:core_radius_here

		normal_radius_here = entity_get_float(ent, EV_FL_fuser3)
		
		core_radius_here = entity_get_float(ent, EV_FL_fuser4)
		
		entity_get_vector(ent, EV_VEC_origin, ent_pos)
		make_shockwave(ent_pos, normal_radius_here,{255, 255, 0},_,_,_,_,60)
		make_shockwave(ent_pos, core_radius_here, {255, 128, 0},_,_,_,_,60)

		static bool:is_crouched;
		
		is_crouched = bool:(g_curr_flora_button[owner] & IN_DUCK )
		
		if(is_crouched){

			static numfound;
			numfound = find_sphere_class(ent,"player", normal_radius_here,entlist, 32);

			for( new i= 0;(i< numfound);i++){
			
				static pid;
				pid = entlist[i];

				if(pid==owner){

					continue
				}

				if(!is_user_alive(pid)){
					if(is_user_connected(pid)){
						set_render_with_color_const(pid,INVIS,1,10,_,0,_,_,_,_,_,PRIO_RENDER_INVISIBILITY)
					}
					
					continue
				
				}
				//oh my days...
				if(pev_valid(ent)!=2){

					return

				}
					

				if(!ExecuteHam( Ham_FVisible,ent,pid)){
					
					continue

				}
				if(sh_clients_are_same_team(pid,owner)){

					continue
				}
				if(g_flora_sheltered_value[owner]>OUTSIDE){
					static Float:fdamage,
						Float:needs_health,
						actual_damage,
						Float:owner_health,
						Float:pid_health

					owner_health = entity_get_float(owner, EV_FL_health)

					pid_health = entity_get_float(pid, EV_FL_health)
					
					fdamage = min_macro(owner_health , floatmul(pid_health,min_macro(max_macro(0.0,cvar_val(float,pcvar_flora_dmg_coeff)*g_flora_curr_dmg_mult[owner]*floatpower(g_flora_curr_dmg_mult[owner],max_macro(1.0,0.66667*field_size))),0.99)))
					
					
					needs_health =float(sh_get_max_hp(owner))-owner_health
					
					actual_damage=floatround(max_macro(0.0+(g_flora_sheltered_value[owner]>SHELTERED?(field_size*2.0):0.0),min_macro(needs_health-1.0,fdamage)))
									
					static sh_extra_damage_result:result_here;
					
					result_here = sh_extra_damage(pid,owner,actual_damage,
									_,_,_,_,_,_,
									SH_NEW_DMG_DRAIN,
									field_drain_wpn_id)
					
					if(result_here>enum_zero){

						sh_set_stun(pid,cvar_val(float,pcvar_flora_stun_time),cvar_val(float,pcvar_flora_base_stun_speed))
						set_render_with_color_const(pid,g_flora_dmg_color[owner],1,255,90,1,_,
										cvar_val(float,pcvar_flora_stun_time),0,_,_,PRIO_RENDER_INFORMATIVE)
						set_damage_icon(pid,dmg_icon_sfx_flash,DMG_ICON_BIO,LineColors[g_flora_dmg_color[owner]],1.0)
						generic_heal(owner,float(_:result_here),_,g_flora_dmg_color[owner],FLORA_HEAL_GLOWING_ON,FLORA_HEAL_GLOW_TIME,100,1,1,FIELD_HEAL)
					
					}
				}
			}
		}
		entity_set_float(ent,EV_FL_nextthink,floatadd(gametime,FLORA_THINK_PERIOD))
		entity_set_float(ent,EV_FL_fuser2,floatsub(entity_get_float(ent,EV_FL_fuser2),FLORA_THINK_PERIOD))
	
	}
}
uncharge_user(id){
	
	if(pev_valid(g_flora_curr_charging[id])==2){
		
		emit_sound(g_flora_curr_charging[id], CHAN_ITEM, NULL_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		emit_sound(g_flora_curr_charging[id], CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		destroy_field(g_flora_curr_charging[id],0,1)
	
		progressBar(id,0)

		g_flora_curr_charging[id]=-1;
	}
	
	
	
}

public charge_iteration(owner,field_id){

	
	
	if(!is_user_alive(owner)||!sh_get_user_has_hero(owner,gHeroID)){
		uncharge_user(owner)
		return
	}
	
	if(pev_valid(field_id)!=2) {
		uncharge_user(owner)
		return
	}
	
	
	if(!(entity_get_int( owner, EV_INT_flags ) & FL_ONGROUND  )){
		
		sh_sound_deny(owner)
		sh_chat_message(owner, gHeroID, "Charging stopped. You cannot charge a field while airborne")
		uncharge_user(owner)
		return
		
	}
	static Float:vOrigin[3],
		Float:velocity[3]
	entity_get_vector(owner, EV_VEC_origin, vOrigin)
	
	vOrigin[2]-=10.0
	entity_set_origin(field_id, vOrigin)
	entity_get_vector(owner, EV_VEC_velocity, velocity)
	entity_set_vector(field_id, EV_VEC_velocity,  velocity)
	
	// switch to knife
	
	
	if(user_has_weapon(owner, CSW_KNIFE)&&(get_user_weapon(owner)!=CSW_KNIFE)){
		sh_switch_weapon(owner,CSW_KNIFE)
	}
	
	entity_set_float(field_id,EV_FL_fuser1,floatadd(entity_get_float(field_id,EV_FL_fuser1),FLORA_CHARGE_PERIOD))
	
	
	if(entity_get_float(field_id,EV_FL_fuser1)>cvar_val(float,pcvar_flora_charge_time)){
		//set deployed status

		emit_sound(field_id, CHAN_ITEM, NULL_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		emit_sound(field_id, CHAN_ITEM, FIELD_CHARGING, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
		entity_set_int(field_id,EV_INT_iuser1,1)
		field_deploy_task(owner,field_id)
	}
	else{
		entity_set_float(field_id,EV_FL_nextthink,floatadd(get_gametime(),FLORA_CHARGE_PERIOD))
	}
	
	
	
	
}








public plugin_natives(){



	register_native("flora_get_hero_id", "_flora_get_hero_id")

	
}






































public sh_on_co2_start_fwd(id,attacker,Float:the_time){

	
	if ( !sh_is_active() || !is_user_alive(id)){
	
		return
	}

	if ( sh_get_user_has_hero(id,gHeroID) ) {
		static bool:user_is_wet,
				fx_id:user_curr_fx_id;

		user_curr_fx_id = fx_id:(get_id_fx_num(id))

		user_is_wet = sh_get_id_bit(id, SH_IS_WET)

		generic_heal(id,(sh_get_id_bit(id, SH_IS_WET)?2.0:1.0)*60.0,_,_,1,_,50,1,1)
		
		if(!FX_ID_IS_APPLIABLE(user_curr_fx_id)&&user_is_wet&&is_user_connected(attacker)){
			sh_effect_user_direct(id,attacker,20.0,-1,MORPHINE)
			sh_unwet_user(id)
		}
	}

}
public sh_on_wet_start_fwd(id,attacker,Float:the_time){

	
	if ( !sh_is_active() || !is_user_alive(id)){
	
		return
	}

	if ( sh_get_user_has_hero(id,gHeroID) ) {
	
		generic_heal(id,60.0,_,_,1,_,50,1,1)
	}

}
public _flora_get_hero_id(iPlugin,iParams){
	
	return gHeroID

}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}
	if ( sh_get_user_has_hero(id,gHeroID) ) {
		reset_flora_user(id ,true)
	}
}
//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return

	reset_flora_user(id, true)
}

public client_disconnected(id){
	
	reset_flora_user(id)

}

//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID) ) return

switch(key)
{
	case SH_KEYDOWN: {
		flora_kd(id)
	}
	
	case SH_KEYUP: {
		
		flora_ku(id)
	}
}
}
//----------------------------------------------------------------------------------------------
public flora_kd(id)
{
	if ( !is_user_alive(id) ||!sh_get_user_has_hero(id,gHeroID) ) {
		return PLUGIN_CONTINUE
	}

	if((g_flora_field_cooldown[id]>0.0)){
		if(!is_user_bot(id)){
			sh_sound_deny(id)
			sh_chat_message(id, gHeroID, "Field deployment still in cooldown! Wait %0.2f more seconds!",g_flora_field_cooldown[id])
		
		}
		return PLUGIN_HANDLED
		
		
	}

	static curr_num;

	curr_num = sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM)
	
	if(curr_num>=cvar_val(num,pcvar_flora_field_max_active_ammount)){
		
		
		if(!is_user_bot(id)){
				sh_chat_message(id, gHeroID, "Already at %d fields out of %d (the max)",curr_num,
							cvar_val(num,pcvar_flora_field_max_active_ammount))
		}
		return PLUGIN_HANDLED
		
	}
	form_field(id)
	return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public flora_ku(id)
{
	
	if ( !is_user_alive(id) ||!sh_get_user_has_hero(id,gHeroID) ) {
		return PLUGIN_HANDLED
	}
	
	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_FLORA_FIELDS_ACTIVE_NUM)<
			cvar_val(num,pcvar_flora_field_max_active_ammount)){
		
		uncharge_user(id)
		
		return PLUGIN_HANDLED
	}
	
	
	return PLUGIN_HANDLED
}


public dmg_fwd_ret_id:sh_extra_damage_fwd_pre(&victim,
							&attacker,
							&damage,
							&my_hitpoint_enum:bodypart,
							&sh_damage_mode:dmgMode,
							&sh_extra_damage_flags:sh_extra_dmg_flags,
							const Float:dmgOrigin[3],
							&Float:punch_angle_multiplier,
							&dmg_type,
							const sh_thrash_brat_dmg_type:new_dmg_type,const custom_weapon_id,
							&bool:values_should_change){
	
	if(damage <= 0){
            
		return DMG_FWD_PASS
	}
	
	
	if ( !sh_is_active() || !is_user_alive(victim)){
	
		return DMG_FWD_PASS
	}
	new dmg_fwd_ret_id:result= DMG_FWD_PASS
	if((new_dmg_type==SH_NEW_DMG_FIRE)){
		if(sh_get_user_has_hero(victim,gHeroID)&&!sh_get_id_bit(victim,SH_IS_WET) ){
			
			static Float:floated_damage = 1.0;

			floated_damage = float(damage)
			
			
			floated_damage *= (cvar_val(float, pcvar_fire_dmg_vuln))

			damage = floatround(floated_damage)

			
			values_should_change = true
		}
	}
	return result
}

public sh_client_death(id)
{
if(is_user_connected(id)){
	if(sh_get_user_has_hero(id,gHeroID) ){
		reset_flora_user(id)
	}
}
}