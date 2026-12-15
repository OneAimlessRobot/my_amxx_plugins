


#include "../include/amxmisc.inc"
#include "../include/amxconst.inc"
#include "../my_include/superheromod.inc"
#include "custom_grenades/custom_grenades.inc"

#include "chaff_fx_inc/chaff_fx.inc"

#include "disrupt_fx_inc/disrupt_fx.inc"

#include "tranq_gun_inc/sh_molotov_fx.inc"


#include "tranq_gun_inc/sh_tranq_fx.inc"

#include "freeze_fx/freeze_fx.inc"

#include "hallucinate_fx_inc/hallucinate_fx.inc"
#include "co2_fx_inc/co2_fx.inc"

#include "shock_fx_inc/shock_fx.inc"

#include "wet_fx_inc/wet_fx.inc"

#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "sh_aux_stuff/sh_pokemon_dmg_framework.inc"
#define I_WANT_MISC_FUNCS_3
#define I_WANT_MISC_FUNCS_4
#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_BASIC_MACROS
#define I_WANT_MATH_FUNCS
#define I_WANT_PDATA_ALIASES
#define I_WANT_INIT_UTILITIES
#include "sh_aux_stuff/sh_aux_inc.inc"

#include "track_fx_inc/track_fx.inc"

#include "bleed_knife_inc/sh_bknife_fx.inc"

#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "flora_inc/flora_field.inc"
#include "../my_include/stripweapons.inc"

#define PLUGIN "Superhero custom grenades module"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"

#define SH_CUSTOM_GRENADE_CLASSNAME "sh_custom_grenade"

#define CUSTOM_GRENADE_BOUNCE_SOUND "shmod/custom_grenades/grenade_bounce_sound.wav"


#define LANCIRANO_V_MODEL "models/shmod/heil_lancirano/v_lancirano.mdl"
#define LANCIRANO_P_MODEL "models/shmod/heil_lancirano/p_lancirano.mdl"
#define FIELD_JOIN_SFX "shmod/flora/fields/dbz_fusion_sfx.wav"

#define LANCIRANO_COCK_SOUND "weapons/lancirano/lancirano_cockback.wav"
#define LANCIRANO_SOUND "weapons/lancirano/lancirano_fire.wav"
#define LANCIRANO_PILL_MODEL "models/grenade.mdl"

enum cs_grenade_animation_sequences{

	cs_grenade_idle = 0,
	cs_grenade_pullpin,
	cs_grenade_throw,
	cs_grenade_deploy


}


#define GRENADE_TYPE_IS_VALID(%1) (((%1)>enum_zero)&&((%1)<sh_grenade_type))

#define PLAYER_GRENADE_IS_READY(%1,%2) (((grenade_curr_cooldown[%1][%2]<=0.0)))

#define BOT_PLAYER_IS_GRENADE_READY(%1) ((EVERY_USER_IS_BOT||is_user_bot(%1))&&(custom_grenade_cooldown[%1]<=0.0))


#define GRENADE_BOUNCE_MAX_TIMES 5

#define GRENADE_PROJECTILE_GRAVITY_MULT 1.0
#define GRENADE_PROJECTILE_PHYS_UPDATE_TIME 0.1

#define GRENADE_PROJECTILE_MASS 1.0
#define GRENADE_PROJECTILE_CAR 0.3073
#define GRENADE_PROJECTILE_DIAMETER 2.0
#define GRENADE_PROJECTILE_AREA ((GRENADE_PROJECTILE_DIAMETER*GRENADE_PROJECTILE_DIAMETER)*M_PI)
#define GRENADE_AIR_RESISTANCE 0.3
#define GRENADE_PROJECTILE_DRAG_CONST (GRENADE_PROJECTILE_AREA*GRENADE_PROJECTILE_CAR*GRENADE_AIR_RESISTANCE)

#define USER_IS_LANCIRANO_ON_CURRENT_NADE(%1)  (user_lancirano_nades_count[(%1)][curr_user_grenade[(%1)]]>0)

#define GRENADE_FIELD_DURATION_MERGE_EXTRA_MULT 1.15
#define GRENADE_FIELD_RADIUS_MERGE_EXTRA_MULT 1.15
#define GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT 1.15
#define GRENADE_FIELD_RADIUS_MERGE_EXTRA_MULT 1.15
#define GRENADE_MAX_FIELD_SIZE 7

#define GRENADE_FIELD_HEALTH_BUFF 10000.0
#define DEFAULT_FIELD_HP 1000.0

enum insta_detonate_choices{

	dont_insta = 0,
	insta_if_lancirano,
	insta_always

}
enum sh_grenade_struct{

    sh_grenade_name[64],
    sh_grenade_modelname[128],
    sh_grenade_v_modelname[128],
    sh_grenade_p_modelname[128],
    sh_grenade_break_sound[128],
	sh_grenade_def_wpn_name[50],
	my_weapon_ids:sh_grenade_weapon_classid,
	sh_custom_color:grenade_color_num,
	Float:blast_radius,
	Float:field_effect_radius,
    Float:sh_grenade_throw_speed,
	Float:min_charge_time,
	Float:max_charge_time,
	Float:throw_period,
	Float:after_touch_fuse,
	Float:grenade_total_cooldown,
	insta_detonate_choices:should_insta_on_player_touch,
	insta_detonate_choices:should_insta_on_world,
	bool:affects_teammates,
	bool:bot_allowed,
	bool:create_effect_field,
	bool:fields_are_mergeable,
	Float:effect_field_think_period,
	Float:effect_field_duration,
	field_create_callback_name[50],
	bool:has_create_callback,
	create_callback_id,
	field_think_payload_callback_name[50],
	bool:has_think_callback,
	think_callback_id,
	create_sound_filename[128],
	bool:has_create_sound,
	drone_sound_filename[128],
	bool:has_drone_sound,
	description[230]


}
#define NUM_ENTITIES 1500

new const LAG_MINIMIZE_MODE = 1

enum grenade_flags{

	fx_id:grenade_fx,
	bounces_left,
	bool:has_touched_a_player,
	bool:was_lancirano,
	Float:lancirano_fuse,
	insta_detonate_choices:insta_player_decision,
	insta_detonate_choices:insta_world_decision

}


enum field_flags{

	will_merge_with_entity_id

}
new grenade_flags_and_fields[NUM_ENTITIES][grenade_flags]
new field_flags_and_fields[NUM_ENTITIES][field_flags]

new sh_grenade_structs_arr[sh_grenade_type][sh_grenade_struct]={

	{"none","",
					"",
					"",
					"",
					"",
					my_weapon_ids:0,
					CUSTOM,
					0.0,
					0.0,
					0.0,
					0.0,
					0.0,
					9999999.0,
					12211.0,
					0.0,
					dont_insta,
					dont_insta,
					false,
					false,
					false,
					false,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					""},
	
	
	{"molotov_cocktail",
					"models/shmod/custom_nades_hackaround/w_hegrenade.mdl",
					"models/v_hegrenade.mdl",
					"models/p_hegrenade.mdl",
					"shmod/custom_grenades/molotov_detonate.wav",
					"",
					MY_CSW_HEGRENADE,
					PINK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					insta_always,
					insta_always,
					false,
					true,
					true,
					true,
					0.33,
					30.0,
					"produce_grenade_field_create_sound_callback",
					false,
					-1,
					"remove_freeze_fields_callback",
					false,
					-1,
					"shmod/custom_grenades/molotov_detonate.wav",
					false,
					"shmod/custom_grenades/molotov_drone_sound.wav",
					false,
					"Puts players on fire!"},

	{"chaff_grenade","models/shmod/custom_nades_hackaround/w_smokegrenade.mdl",
					"models/v_smokegrenade.mdl",
					"models/p_smokegrenade.mdl",
					"shmod/custom_grenades/chaff_grenade.wav",
					"",
					MY_CSW_SMOKEGRENADE,
					WHITE,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					true,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Shields players from detection!"},


	{"sleep_grenade","models/shmod/custom_nades_hackaround/w_smokegrenade.mdl",
					"models/v_smokegrenade.mdl",
					"models/p_smokegrenade.mdl",
					SMOKE_EXPLODE_SOUND,
					"",
					MY_CSW_SMOKEGRENADE,
					BLUE,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					1.0,
					10.0,
					dont_insta,
					dont_insta,
					false,
					false,
					true,
					true,
					10.33,
					100.0,
					"cause_grenade_effect_callback",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Puts players asleep!"},

	{"CO2_grenade",
					"models/shmod/custom_nades_hackaround/w_smokegrenade.mdl",
					"models/v_smokegrenade.mdl",
					"models/p_smokegrenade.mdl",
					"shmod/custom_grenades/co2_grenade.wav",
					"",
					MY_CSW_SMOKEGRENADE,
					LTGREEN,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.9,
					10.0,
					dont_insta,
					dont_insta,
					true,
					true,
					true,
					true,
					1.0,
					40.0,
					"",
					false,
					-1,
					"remove_fire_grenade_field_callback",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Gives players fire immunity and puts them out!"},

	{"shock_grenade",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					SHOCK_GRENADE_SOUND,
					"",
					MY_CSW_FLASHBANG,
					LTBLUE,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					insta_if_lancirano,
					false,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Shocks players. it may propagate!"},

	{"freeze_grenade",
					"models/shmod/custom_nades_hackaround/w_smokegrenade.mdl",
					"models/v_smokegrenade.mdl",
					"models/p_smokegrenade.mdl",
					FROZEN_SFX,
					"",
					MY_CSW_SMOKEGRENADE,
					FROZEN_BLUE,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.66,
					10.0,
					insta_if_lancirano,
					insta_if_lancirano,
					true,
					true,
					true,
					true,
					1.0,
					40.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Freezes players"},

	{"disrupt_grenade",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					crush_stunned,
					"",
					MY_CSW_FLASHBANG,
					YELLOW,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					insta_if_lancirano,
					false,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Causes disorientation"},

	{"shrapnel_grenade",
					"models/shmod/custom_nades_hackaround/w_hegrenade.mdl",
					"models/v_hegrenade.mdl",
					"models/p_hegrenade.mdl",
					WOUND_SFX,
					"",
					MY_CSW_HEGRENADE,
					RED,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					insta_always,
					insta_always,
					false,
					true,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"makes players bleed"},

	{"marker_grenade",
					"models/shmod/custom_nades_hackaround/w_hegrenade.mdl",
					"models/v_hegrenade.mdl",
					"models/p_hegrenade.mdl",
					"shmod/komak/fast_shot.wav",
					"",
					MY_CSW_HEGRENADE,
					ORANGE,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					false,
					true,
					true,
					true,
					0.5,
					150.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"makes players visible on the radar of the team of who launches it!"},

	{"conc_grenade",
					"models/shmod/custom_nades_hackaround/w_hegrenade.mdl",
					"models/v_hegrenade.mdl",
					"models/p_hegrenade.mdl",
					crush_stunned,
					"",
					MY_CSW_HEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.25,
					10.0,
					insta_if_lancirano,
					insta_if_lancirano,
					true,
					true,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Concusses and projects players away"},

	{"wet_grenade",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_FLASHBANG,
					BABY_BLUE,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					insta_always,
					insta_always,
					true,
					true,
					true,
					true,
					1.0,
					20.0,
					"",
					false,
					-1,
					"remove_fire_grenade_field_callback",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Makes players wet (pause)"},

	{"random_fx_grenade",
					"models/shmod/custom_nades_hackaround/w_smokegrenade.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					SMOKE_EXPLODE_SOUND,
					"",
					MY_CSW_SMOKEGRENADE,
					CUSTOM,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					insta_if_lancirano,
					insta_if_lancirano,
					true,
					true,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Gives a player a random yakui effect"},

	{"haze_grenade",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					FROZEN_SFX,
					"",
					MY_CSW_SMOKEGRENADE,
					FX_COLOR_OFFSET(_:STUN),
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					true,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"Resets the status effects of a player"},

	//do whatever you want here
	{"test_grenades",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_SMOKEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These are supposed to lower a player's attack stat by one stage"},

	//do whatever you want here
	{"test_grenades2",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_SMOKEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These are supposed to increase a player's defense stat by one stage"},

	//do whatever you want here
	{"test_grenades3",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_SMOKEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These are supposed to reduce a player's attack stat by 6 stages!"},

	//do whatever you want here
	{"test_grenades4",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_SMOKEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These are supposed to reduce a player's attack stat by 5 stages!"},

	//do whatever you want here
	{"test_grenades5",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_SMOKEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These are supposed to reduce a player's attack stat by 4 stages!"},

	//do whatever you want here
	{"test_grenades6",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_flashbang.mdl",
					"models/p_flashbang.mdl",
					"",
					"",
					MY_CSW_SMOKEGRENADE,
					BLACK,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					dont_insta,
					dont_insta,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These are supposed to reduce a player's attack stat by 3 stages!"},

	//do whatever you want here
	{"lsd_grenade",
					"models/shmod/custom_nades_hackaround/w_flashbang.mdl",
					"models/v_smokegrenade.mdl",
					"models/p_hegrenade.mdl",
					SMOKE_EXPLODE_SOUND,
					"",
					MY_CSW_SMOKEGRENADE,
					LAVENDER,
					500.0,
					500.0,
					1200.0,
					1.0,
					5.0,
					1.5,
					0.5,
					10.0,
					insta_if_lancirano,
					insta_if_lancirano,
					true,
					false,
					false,
					true,
					-1.0,
					-1.0,
					"",
					false,
					-1,
					"",
					false,
					-1,
					"",
					false,
					"",
					false,
					"These release LSD and cause players to hallucinate..."}

}

#define GLOBAL_COOLDOWN_PERIOD 1.0

enum player_charging_struct{

	Float:curr_charge_time,
	sh_grenade_type:the_grenade_type

}

stock const DEBUG = 0

new const H_E_A_V_Y__DEBUG = 0

new const AIR_DRAG_FOR_NADES_ENABLED = 1

#define GRENADE_REAL_THINK_TIME (((AIR_DRAG_FOR_NADES_ENABLED>0)?(GRENADE_PROJECTILE_PHYS_UPDATE_TIME):(0.1)))

new const EVERY_USER_IS_BOT = 0

new curr_grenade_charge[SH_MAXSLOTS+1][player_charging_struct]

#define GLOBAL_CHARGE_PERIOD 0.1

#define CUSTOM_GRENADE_COOLDOWN_TIME 5.0

new Float:grenade_curr_cooldown[SH_MAXSLOTS+1][sh_grenade_type],
	
	user_lancirano_nades_count[SH_MAXSLOTS+1][sh_grenade_type]

new Float:custom_grenade_cooldown[SH_MAXSLOTS+1]


new curr_grenade_ammo[SH_MAXSLOTS+1][sh_grenade_type]

new grenade_cooldown_timer_timerstruct[init_timer_entity_struct] 
			
			= {"grenade_cooldown_timer","grenade_cooldown_timer_timerstruct_task",GLOBAL_COOLDOWN_PERIOD,-1,-1}



new grenade_charge_timer_timerstruct[init_timer_entity_struct] 
			
			= {"grenade_charge_timer","grenade_charge_timer_timerstruct_task",GLOBAL_CHARGE_PERIOD,-1,-1}



new IDLE_ANIMATION_AFTER_SHOOTING_TASKID = -1

new sh_grenade_type:curr_user_grenade[SH_MAXSLOTS+1] = {sh_grenade_type:0, ...},
	sh_grenade_type:prev_user_grenade[SH_MAXSLOTS+1] = {sh_grenade_type:0, ...}

new grenade_change_button_pressed_mask = 0
new bot_grenade_change_button_pressed_mask = 0

new sh_grenade_armed_mask = 0


switch_grenade_animation_on_player(id, cs_grenade_animation_sequences:the_sequence_id){



	native_playanim(id,_:the_sequence_id)

	
}

public play_animation_taskid(any:array[1],taskid){

	static id,
		cs_grenade_animation_sequences:the_sequence_to_play;

	id = taskid - IDLE_ANIMATION_AFTER_SHOOTING_TASKID

	the_sequence_to_play = array[0]

	native_playanim(id, the_sequence_to_play)

}
bool:is_weapon_id_grenade(wpn_id){

	return ((wpn_id==CSW_HEGRENADE)||(wpn_id==CSW_SMOKEGRENADE)||(wpn_id==CSW_FLASHBANG))

}

bool:user_has_grenade_on(id,&my_weapon_ids:weapon_id=my_weapon_ids:0){

	if(!is_user_connected(id)) return false

	static my_weapon_ids:wpn_id,
		bool:result;
	
	wpn_id = my_weapon_ids:experimental_get_user_weapon_id_with_ent(id)

	result = is_weapon_id_grenade(wpn_id)

	weapon_id=(result?(wpn_id):my_weapon_ids:-1)

	return result

}

#define EFFECT_FIELD_CLASSNAME "sh_grenade_effect_field_class"

new pcvar_lancirano_speed_mult,
	pcvar_lancirano_charge_speed_mult,
	pcvar_lancirano_cooldown_time_mult


#define LANCIRANO_CHARGE_BONUS_ON_NADE 3.0

new PLUGIN_ID_HERE
public plugin_init(){
	
	
	PLUGIN_ID_HERE = register_plugin(PLUGIN, VERSION, AUTHOR);
	
	for(new sh_grenade_type:i = sh_grenade_type:1; i<sh_grenade_type;i++ ){

		wlt_get_def_name(sh_grenade_structs_arr[i][sh_grenade_weapon_classid],
						
						sh_grenade_structs_arr[i][sh_grenade_def_wpn_name]
						
						,49)
		
		sh_grenade_structs_arr[i][has_think_callback] = (strlen(sh_grenade_structs_arr[i][field_think_payload_callback_name])>0)


		if(sh_grenade_structs_arr[i][has_think_callback]){

			sh_grenade_structs_arr[i][think_callback_id] =
			
				get_func_id(sh_grenade_structs_arr[i][field_think_payload_callback_name] )
			
		}

		sh_grenade_structs_arr[i][has_create_callback] = (strlen(sh_grenade_structs_arr[i][field_create_callback_name])>0)


		if(sh_grenade_structs_arr[i][has_create_callback]){

			sh_grenade_structs_arr[i][create_callback_id] =
			
				get_func_id(sh_grenade_structs_arr[i][field_create_callback_name] )
			
		}

	}

	register_forward(FM_CmdStart, "CmdStart");
	
	
	register_think(SH_CUSTOM_GRENADE_CLASSNAME,"sh_grenade_think")
	
	register_think(EFFECT_FIELD_CLASSNAME,"sh_effect_field_think")

	register_concmd("give_grenades", "give_grenades", ADMIN_IMMUNITY, "Give someone some test grenades. Parm1: part of playername. parm2: grenade type id, parm3: ammount, param4: give/take lancirano/lancirano grenades!")

	register_concmd("print_grenades", "print_grenades", ADMIN_IMMUNITY, "Print existing grenades. It will display id and description")

	pcvar_lancirano_speed_mult = create_cvar("sh_grenade_lancirano_speed_mult","3.0",_,_,true,1.5,true, 10.0)
	
	pcvar_lancirano_charge_speed_mult = create_cvar("sh_grenade_lancirano_charge_speed_mult","3.0",_,_,true,1.5,true, 5.0)
	
	pcvar_lancirano_cooldown_time_mult = create_cvar("sh_grenade_lancirano_cooldown_time_mult","3.0",_,_,true,0.1,true, 0.8)


	IDLE_ANIMATION_AFTER_SHOOTING_TASKID = allocate_typed_task_id(player_task)


	register_entity_as_wall_touchable(SH_CUSTOM_GRENADE_CLASSNAME,"sh_grenade_touch_things")
	register_custom_touchable(SH_CUSTOM_GRENADE_CLASSNAME,"sh_grenade_touch_things",player_vector,1)
	

	register_ham_for_weapon_bitsum(Ham_Weapon_PrimaryAttack,NADES_BITSUM,"nades_primary_attack",_,true,true)

	init_progress_bar_msg_var()

	init_gravity_pcvar()


	register_event("CurWeapon","event_curr_grenade","be", "1=1")

	init_monitor_entity_based_global_struct(grenade_cooldown_timer_timerstruct)

	init_monitor_entity_based_global_struct(grenade_charge_timer_timerstruct)
	

}

public plugin_natives(){
	
	register_native( "set_custom_grenade_ammo","_set_custom_grenade_ammo")
	register_native( "get_custom_grenade_ammo","_get_custom_grenade_ammo")
	register_native( "give_custom_grenades","_give_custom_grenades")
	register_native( "give_player_a_lancirano","_give_player_a_lancirano")
	
	
}
bool:user_has_any_custom_nades(id){

	if(!client_is_within_range(id)){

		return false
	}

	for(new sh_grenade_type:i = enum_one; i< sh_grenade_type; i++){
		
		if(curr_grenade_ammo[id][i]<=0){

			continue
		}

		return true
	
	}
	return false

}
bool:grenade_type_should_spawn_field(sh_grenade_type:the_gren_type){


	if(!sh_grenade_structs_arr[the_gren_type][create_effect_field]){

		return false

	}

	if((sh_grenade_structs_arr[the_gren_type][effect_field_duration] <
		sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_think_period]<=0.0)
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_duration]<=0.0)){


		return false


	}
	return true
}
bool:spawn_grenade_entity_field(owner_ent,Float:gren_origin[3], sh_grenade_type:the_gren_type){

	if(!sh_grenade_structs_arr[the_gren_type][create_effect_field]){

		return false

	}

	if((sh_grenade_structs_arr[the_gren_type][effect_field_duration] <
		sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_think_period]<=0.0)
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_duration]<=0.0)){


		return false


	}

	static field_ent = -1;

	field_ent = -1
	field_ent = create_entity("info_target")

	if(field_ent<=0){


		return false
	}

	entity_set_string(field_ent, EV_SZ_classname, EFFECT_FIELD_CLASSNAME)

	
	entity_set_edict(field_ent, EV_ENT_owner, owner_ent)

	entity_set_model(field_ent, SPHERE_MODEL)

	entity_set_int(field_ent, EV_INT_solid, SOLID_BBOX)

	entity_set_float(field_ent, EV_FL_takedamage, DAMAGE_YES)

	entity_set_int(field_ent, EV_INT_effects, LAG_MINIMIZE_MODE?0:EF_BRIGHTLIGHT)

	entity_set_float(field_ent,EV_FL_scale, 1.0)

	glow(field_ent,LineColors[sh_grenade_structs_arr[the_gren_type][grenade_color_num]][0],
				LineColors[sh_grenade_structs_arr[the_gren_type][grenade_color_num]][1],
				LineColors[sh_grenade_structs_arr[the_gren_type][grenade_color_num]][2],255,1)
	
	entity_set_int(field_ent, EV_INT_movetype, MOVETYPE_TOSS)

	entity_set_float(field_ent, EV_FL_health, DEFAULT_FIELD_HP+GRENADE_FIELD_HEALTH_BUFF)
	entity_set_float(field_ent, EV_FL_max_health, DEFAULT_FIELD_HP+GRENADE_FIELD_HEALTH_BUFF)

	entity_set_float(field_ent, EV_FL_fuser2,  sh_grenade_structs_arr[the_gren_type][field_effect_radius])

	entity_set_size(  field_ent, Float:{ -30.0, -30.0, -30.0 }, Float:{ 30.0, 30.0, 30.0 } );

	//newborn field has size 1!
	entity_set_int(field_ent,EV_INT_iuser3, 1)

	//newborn field isnt maxxed out
	entity_set_int(field_ent,EV_INT_iuser4, 0)
	
	entity_set_float(field_ent, EV_FL_gravity, 6.0)
	entity_set_int(field_ent,EV_INT_iuser1,the_gren_type)

	entity_set_float(field_ent, EV_FL_fuser1, sh_grenade_structs_arr[the_gren_type][effect_field_duration])

	gren_origin[2] += 100.0
	entity_set_origin(field_ent,gren_origin)



	drop_to_floor(field_ent);
	
	
	field_flags_and_fields[field_ent][will_merge_with_entity_id] = -1

	if(sh_grenade_structs_arr[the_gren_type][create_callback_id]>=0){

		callfunc_begin_i(sh_grenade_structs_arr[the_gren_type][create_callback_id])
		callfunc_push_int(field_ent)
		callfunc_push_int(owner_ent)
		callfunc_push_int(the_gren_type)
		callfunc_end()

	}

	entity_set_float(field_ent, EV_FL_nextthink, get_gametime() + sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
	
	
	return true
	
}

grenade_apply_radius_effect(entity_id,owner_entity,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(entity_id)){

		return
	}
	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(entity_id, EV_FL_fuser2)

	static entlist[33];
	new numfound = find_sphere_class(entity_id,"player",
					the_effect_radius,
					entlist,
					charsmax(entlist));

	for( new i= 0;(i< numfound);i++){

		new pid = entlist[i];
		if( !is_user_alive(pid) ) continue


		//oh my days...
		if(pev_valid(entity_id)!=2){

			return

		}

		if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
							&&
			sh_clients_are_same_team(owner_entity,pid)){
				
			continue

		}
		if(!ExecuteHam( Ham_FVisible,entity_id,pid)){
			
			continue

		}
		gren_effect_user(entity_id,pid,owner_entity,the_gren_type)
	}
}
public remove_freeze_fields_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(field_ent)){

		return
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(field_ent, EV_FL_fuser2)



	static entlist[33];
	new numfound = find_sphere_class(field_ent,EFFECT_FIELD_CLASSNAME,
					the_effect_radius,
					entlist,
					charsmax(entlist));
	
	static Float:floated_size;


	floated_size = float(entity_get_int(field_ent, EV_INT_iuser3))

	static num_affected = 0;

	num_affected = 0

	for( new i= 0;(i< numfound);i++){

		new eid = entlist[i];

		//oh my days...
		if(pev_valid(field_ent)!=2){

			return

		}

		if( !is_valid_ent(eid) ) continue
		
		if(!ExecuteHam( Ham_FVisible,field_ent,eid)){
			
			continue

		}


		static sh_grenade_type:the_gren_type_looped = enum_zero;
		
		the_gren_type_looped = sh_grenade_type:entity_get_int(eid,EV_INT_iuser1)

		if(the_gren_type_looped == GREN_FREEZE){
			
			static eid_owner
				
			eid_owner = entity_get_edict(eid,EV_ENT_owner)

			if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
								&&
				sh_clients_are_same_team(eid_owner,owner_ent)){
					
				continue

			}
			num_affected++
			ExecuteHamB(Ham_TakeDamage, eid, field_ent, eid_owner, floated_size*30.0, 0);
			continue
		}

	}


	if(num_affected>0){

		emit_sound(field_ent,CHAN_BODY, GENERIC_FIRE_EXTINGUISH_SOUND,
									VOL_NORM,
									ATTN_NORM,
									0,
									PITCH_NORM)
	}


	explosion_custom_entity(field_ent,the_effect_radius,floated_size*30.0,FLORA_FIELD_CLASSNAME,_,explosion_sfx_show_nothing)

}


public remove_fire_grenade_field_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){


	if(!is_valid_ent(field_ent)){

		return
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(field_ent, EV_FL_fuser2)


	static Float:floated_size;

	floated_size = float(entity_get_int(field_ent, EV_INT_iuser3))

	static entlist[33];
	new numfound = find_sphere_class(field_ent,EFFECT_FIELD_CLASSNAME,
					the_effect_radius,
					entlist,
					charsmax(entlist));
	
	static num_affected;
	
	num_affected = 0

	for( new i= 0;(i< numfound);i++){

		new eid = entlist[i];
		if( !is_valid_ent(eid) ) continue
		
		//oh my days...
		if(pev_valid(field_ent)!=2){

			return

		}
		if(!ExecuteHam( Ham_FVisible,field_ent,eid)){
			
			continue

		}


		static sh_grenade_type:the_gren_type_looped = enum_zero

		

		the_gren_type_looped = sh_grenade_type:entity_get_int(eid,EV_INT_iuser1)

		if((the_gren_type_looped == GREN_MOLLY)){
			static eid_owner
				
			eid_owner = entity_get_edict(eid,EV_ENT_owner)

			if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
								&&
				sh_clients_are_same_team(eid_owner,owner_ent)){
					
				continue

			}

			
			
			num_affected++
			ExecuteHamB(Ham_TakeDamage, eid, field_ent, eid_owner, floated_size*30.0, 0);
			continue
		}

	}

	if(num_affected>0){

		emit_sound(field_ent,CHAN_BODY, GENERIC_FIRE_EXTINGUISH_SOUND,
									VOL_NORM,
									ATTN_NORM,
									0,
									PITCH_NORM)
	}


	static entlist_2[33];
	new numfound_2 = find_sphere_class(field_ent,FLORA_FIELD_CLASSNAME,
					the_effect_radius,
					entlist_2,
					charsmax(entlist_2));
	
	static num_healed;

	num_healed = 0

	for( new j= 0;(j< numfound_2);j++){

		new eid_2 = entlist_2[j];


		if( !is_valid_ent(eid_2) ) continue
		
		//oh my days...
		if(pev_valid(field_ent)!=2){

			return

		}
		if(!ExecuteHam( Ham_FVisible,field_ent,eid_2)){
			
			continue

		}
		static eid_owner
				
		eid_owner = entity_get_edict(eid_2,EV_ENT_owner)

		if(!sh_grenade_structs_arr[the_gren_type][affects_teammates]
							&&
			sh_clients_are_same_team(eid_owner,owner_ent)){
				
			continue

		}
		ExecuteHamB(Ham_TakeHealth, eid_2, floated_size*30.0, 0);
		num_healed++
	}


	if(num_healed>0){

		emit_sound(field_ent,CHAN_BODY, GENERIC_HEALTH_PICKUP_SOUND,
									VOL_NORM,
									ATTN_NORM,
									0,
									PITCH_NORM)
	}

}

look_for_field_to_merge_with(field_ent,sh_grenade_type:the_gren_type){


	if(!is_valid_ent(field_ent)){

		return -1
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(field_ent, EV_FL_fuser2)



	static entlist[33];
	new numfound = find_sphere_class(field_ent,EFFECT_FIELD_CLASSNAME,
					the_effect_radius,
					entlist,
					charsmax(entlist));
	
	for( new i= 0;(i< numfound);i++){

		new eid = entlist[i];
		if( !is_valid_ent(eid) ) continue
		
		//oh my days...
		if(pev_valid(field_ent)!=2){

			return -1

		}
		if(!ExecuteHam( Ham_FVisible,field_ent,eid)){
			
			continue

		}


		static sh_grenade_type:the_gren_type_looped = enum_zero;
		
		the_gren_type_looped = sh_grenade_type:entity_get_int(eid,EV_INT_iuser1)

		if((eid!=field_ent)&&(the_gren_type_looped == the_gren_type)){

			return eid
		}

	}

	return -1
}
public sh_effect_field_think(field_ent){

	if(!is_valid_ent(field_ent)){

		return PLUGIN_CONTINUE
	}

	static sh_grenade_type:the_gren_type = enum_zero;
	
	the_gren_type = sh_grenade_type:entity_get_int(field_ent,EV_INT_iuser1)

	if(!sh_grenade_structs_arr[the_gren_type][create_effect_field]){

		remove_entity_safe(field_ent)
		return PLUGIN_CONTINUE

	}

	if((sh_grenade_structs_arr[the_gren_type][effect_field_duration] <
		sh_grenade_structs_arr[the_gren_type][effect_field_think_period])
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_think_period]<=0.0)
		
						||
		
		(sh_grenade_structs_arr[the_gren_type][effect_field_duration]<=0.0)){

		remove_entity_safe(field_ent)

		return PLUGIN_CONTINUE


	}
	static owner_ent = -1

	owner_ent = -1

	owner_ent = entity_get_edict(field_ent, EV_ENT_owner)

	if(!is_user_connected(owner_ent)){

		remove_entity_safe(field_ent)

		return PLUGIN_CONTINUE

	}

	static Float:remaining_time = 0.0,
		Float:current_health;

	remaining_time = 0.0

	
	remaining_time = entity_get_float(field_ent, EV_FL_fuser1)


	current_health 	= entity_get_float(field_ent, EV_FL_health)

	if((remaining_time<=0.0)||(current_health<=GRENADE_FIELD_HEALTH_BUFF)){


		suck_in_fx(field_ent,0)

		remove_entity_safe(field_ent)

		return PLUGIN_CONTINUE

	}

	if((pev(field_ent,pev_flags)&FL_INGROUND2)){
	
		static Float:origin_field[3]


		entity_get_vector(field_ent, EV_VEC_origin, origin_field)

		new bool:result_neutral_fx= gren_effect_neutral(field_ent,the_gren_type,origin_field,false)

		if(!result_neutral_fx){
			

			remove_entity_safe(field_ent)

			return PLUGIN_CONTINUE

		}
		if(sh_grenade_structs_arr[the_gren_type][has_drone_sound]){

			emit_sound(field_ent, CHAN_BODY, sh_grenade_structs_arr[the_gren_type][drone_sound_filename],
												VOL_NORM,
												ATTN_NORM,
												0,
												PITCH_NORM)
			
		}
		grenade_apply_radius_effect(field_ent,owner_ent,the_gren_type)
		if(sh_grenade_structs_arr[the_gren_type][think_callback_id]>=0){

			callfunc_begin_i(sh_grenade_structs_arr[the_gren_type][think_callback_id])
			callfunc_push_int(field_ent)
			callfunc_push_int(owner_ent)
			callfunc_push_int(the_gren_type)
			callfunc_end()

		}

		if(DEBUG){
			draw_bbox(field_ent,0)
		}
		
		//is field maxxed out yet
		static bool:is_maxxed_out;

		is_maxxed_out = ((entity_get_int(field_ent,EV_INT_iuser4))>0)
		
		if(sh_grenade_structs_arr[the_gren_type][fields_are_mergeable]&&!is_maxxed_out){
			if(!is_valid_ent(field_flags_and_fields[field_ent][will_merge_with_entity_id])){

				static the_ent_we_could_merge_with;
				
				the_ent_we_could_merge_with = look_for_field_to_merge_with(field_ent,the_gren_type)
				
				field_flags_and_fields[field_ent][will_merge_with_entity_id] = 
						is_valid_ent(the_ent_we_could_merge_with)?(the_ent_we_could_merge_with):-1

			
			}
			else if(!ent_about_to_die(field_flags_and_fields[field_ent][will_merge_with_entity_id])){

				form_merged_fields(owner_ent,field_flags_and_fields[field_ent][will_merge_with_entity_id],field_ent)


				emit_sound(field_ent,CHAN_WEAPON,FIELD_JOIN_SFX, VOL_NORM,ATTN_NORM,0,PITCH_NORM)

				suck_in_fx(field_flags_and_fields[field_ent][will_merge_with_entity_id],0)

				remove_entity_safe(field_flags_and_fields[field_ent][will_merge_with_entity_id])


				field_flags_and_fields[field_ent][will_merge_with_entity_id] = -1
				

				entity_set_float(field_ent, EV_FL_fuser1, max_macro(0.0,remaining_time + (3.0*sh_grenade_structs_arr[the_gren_type][effect_field_think_period])))


				entity_set_float(field_ent, EV_FL_nextthink, get_gametime() + (4.0*sh_grenade_structs_arr[the_gren_type][effect_field_think_period]))

				return PLUGIN_CONTINUE
			}
		}

		
	}

	entity_set_float(field_ent, EV_FL_fuser1, max_macro(0.0,remaining_time - sh_grenade_structs_arr[the_gren_type][effect_field_think_period]))


	entity_set_float(field_ent, EV_FL_nextthink, get_gametime() + sh_grenade_structs_arr[the_gren_type][effect_field_think_period])

	return PLUGIN_CONTINUE
	
}
public produce_grenade_field_create_sound_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(field_ent)){

		return PLUGIN_CONTINUE
	}
	if(sh_grenade_structs_arr[the_gren_type][has_create_sound]){
		emit_sound(field_ent,CHAN_BODY, sh_grenade_structs_arr[the_gren_type][create_sound_filename],
												VOL_NORM,
												ATTN_NORM,
												0,
												PITCH_NORM)
	}
	return PLUGIN_CONTINUE
}
public cause_grenade_effect_callback(field_ent,owner_ent,sh_grenade_type:the_gren_type){

	if(!is_valid_ent(field_ent)){

		return PLUGIN_CONTINUE
	}
	grenade_apply_radius_effect(field_ent,owner_ent,the_gren_type)
	return PLUGIN_CONTINUE
}

public nades_primary_attack(ent_id){

	if(pev_valid(ent_id)!=2){

		return FMRES_IGNORED
	}
	
	static owner;

	owner =  get_pdata_cbase(ent_id, m_pPlayer, XO_WEAPON)

	if(!is_user_alive(owner)){

		return FMRES_IGNORED
	}

	static bool:user_is_bot = false,
			bool:user_has_custom_nades_on = false

	user_is_bot = false;

	user_has_custom_nades_on = false;

	user_has_custom_nades_on = user_has_any_custom_nades(owner)


	if(!user_has_custom_nades_on){

		
		return HAM_IGNORED

	}

	if(!GRENADE_TYPE_IS_VALID(curr_user_grenade[owner])){

		return FMRES_IGNORED

	}
	user_is_bot = bool:is_user_bot(owner)

	return (EVERY_USER_IS_BOT||user_is_bot)?(!PLAYER_GRENADE_IS_READY(owner,curr_user_grenade[owner])||(custom_grenade_cooldown[owner]>0.0)?HAM_SUPERCEDE:HAM_IGNORED):HAM_IGNORED


}
reset_user_grenade_type_cooldown(id, sh_grenade_type:gren_type, bool:is_lancirano=false){
	if(GRENADE_TYPE_IS_VALID(gren_type)){
		grenade_curr_cooldown[id][gren_type]  = sh_grenade_structs_arr[gren_type][grenade_total_cooldown]*(is_lancirano?
																					
																					cvar_val(float, pcvar_lancirano_cooldown_time_mult)
																										:
																										1.0) 
	}
}
reset_grenade_cooldowns(id){

	if(client_is_within_range(id)){

		for(new sh_grenade_type:i = enum_one; i<sh_grenade_type; i++){
			reset_user_grenade_type_cooldown(id,i)
		}
		custom_grenade_cooldown[id] = CUSTOM_GRENADE_COOLDOWN_TIME
	}

}
public _give_player_a_lancirano(iPlugins, iParams){

	static id,
			sh_grenade_type:gren_type,
			value,
			bool:inc

	
	id = get_param(1)
	gren_type = sh_grenade_type:get_param(2)
	value = get_param(3)
	inc = bool:get_param(4)

	set_user_lancirano_on_grenade(id, gren_type, value,inc)


}
set_user_lancirano_on_grenade(id, sh_grenade_type:gren_type, value, bool:inc){

	if(client_is_within_range(id)){
	
		user_lancirano_nades_count[id][gren_type] = (
													(value<=0)&&!inc?

													curr_grenade_ammo[id][gren_type]
															:
							clamp_macro(user_lancirano_nades_count[id][gren_type]+(inc?(value):0),0,curr_grenade_ammo[id][gren_type])

													)

	
	}



}
put_lancirano_model_on_user(id){


	if(USER_IS_LANCIRANO_ON_CURRENT_NADE(id)){

		entity_set_string(id, EV_SZ_viewmodel, LANCIRANO_V_MODEL)
		entity_set_string(id, EV_SZ_weaponmodel,  LANCIRANO_P_MODEL)
		return
	}
	entity_set_string(id, EV_SZ_viewmodel, sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_v_modelname])
	entity_set_string(id, EV_SZ_weaponmodel, sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_p_modelname])

}
reset_user_custom_grenades(id){
	if(!sh_is_active()) return
	if(!client_is_within_range(id)) return


	arrayset(curr_grenade_ammo[id],0,sh_grenade_type)
	arrayset(user_lancirano_nades_count[id],0,sh_grenade_type)
	
	
	reset_grenade_cooldowns(id)

	curr_user_grenade[id]=enum_zero
	prev_user_grenade[id]=enum_zero



	if(!is_user_connected(id)) return
	
	for(new sh_grenade_type:i=enum_one;i<sh_grenade_type;i++){
		
		strip_weapon_for_my_grenade_heroes(id,_,
					sh_grenade_structs_arr[i][sh_grenade_weapon_classid],true)	
	
	}


	uncharge_user_primitive(id)
}


public grenade_cooldown_timer_timerstruct_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_COOLDOWN_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_COOLDOWN_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]

		for(new sh_grenade_type:i = enum_one; i< sh_grenade_type;i++){
		
			if(grenade_curr_cooldown[id][i] >0.0){
		
				grenade_curr_cooldown[id][i]  =
				
								max_macro(0.0, grenade_curr_cooldown[id][i] - GLOBAL_COOLDOWN_PERIOD)
		
			}

		}

		if(custom_grenade_cooldown[id] > 0.0){

			custom_grenade_cooldown[id] =
							max_macro(0.0, custom_grenade_cooldown[id] - GLOBAL_COOLDOWN_PERIOD)
		}
	
	}
	

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_COOLDOWN_PERIOD)
	return PLUGIN_CONTINUE


}

/*

	we assume field two is already fully initialized!

	field one is the "new guy" and will be destroyed!

*/
form_merged_fields(id, field_one, field_two){

	static bool:will_print;

	will_print = bool:is_user_connected(id)

	if(pev_valid(field_one)!=2){
		
		if(DEBUG&&will_print){
			sh_chat_message(id,gHeroID,"Donor pdata unsafe! not merging")
		}
		return
	
	}
	
	if(pev_valid(field_two)!=2){
		
				
		if(DEBUG&&will_print){
			sh_chat_message(id,gHeroID,"Host pdata unsafe! not merging")
		}
		return
	
	}
	
	if(!is_valid_ent(field_one)){

				
		if(DEBUG&&will_print){
			sh_chat_message(id,gHeroID,"Donor invalid! not merging")
		}
		return
	}

	if(!is_valid_ent(field_two)){

				
		if(DEBUG&&will_print){
			sh_chat_message(id,gHeroID,"Host invalid! not merging")
		}
		return
	}

	if(ent_about_to_die(field_one)){


				
		if(DEBUG&&will_print){
			sh_chat_message(id,gHeroID,"Donor about to die! not merging")
		}
		return
	}
	if(ent_about_to_die(field_two)){


		if(DEBUG&&will_print){
			sh_chat_message(id,gHeroID,"Host about to die! not merging")
		}
		return
	}

	static Float:origin_one[3],
			Float:origin_two[3],
			Float:ground_midpoint[3],
			Float:field_one_time,
			Float:field_one_radius,

			Float:field_two_time,
			Float:field_two_radius,

			field_one_size,
			field_two_size,

			Float:field_one_health,
			Float:field_two_health,

			Float:field_one_max_health,
			Float:field_two_max_health,

			Float:field_one_scale,
			Float:field_two_scale


	field_one_time = entity_get_float(field_one,EV_FL_fuser1)

	field_one_radius = entity_get_float(field_one, EV_FL_fuser2)

	field_two_time = entity_get_float(field_two,EV_FL_fuser1)

	field_two_radius = entity_get_float(field_two, EV_FL_fuser2)

	field_one_size = entity_get_int(field_one,EV_INT_iuser3)

	field_two_size = entity_get_int(field_two,EV_INT_iuser3)

	field_one_scale = entity_get_float(field_one,EV_FL_scale)

	field_two_scale = entity_get_float(field_two,EV_FL_scale)

	


	field_one_health = entity_get_float(field_one,EV_FL_health)-GRENADE_FIELD_HEALTH_BUFF

	field_two_health = entity_get_float(field_two,EV_FL_health)-GRENADE_FIELD_HEALTH_BUFF

	field_one_max_health = entity_get_float(field_one,EV_FL_max_health)-GRENADE_FIELD_HEALTH_BUFF

	field_two_max_health = entity_get_float(field_two,EV_FL_max_health)-GRENADE_FIELD_HEALTH_BUFF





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
			Float:new_core_hp,
			Float:new_core_max_hp,
			Float:new_core_scale



	new_core_hp = (square_cube_law_inc(field_one_health,field_two_health)*GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT)+GRENADE_FIELD_HEALTH_BUFF


	new_core_scale = (square_cube_law_inc(field_one_scale,field_two_scale)*GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT)+GRENADE_FIELD_HEALTH_BUFF


	new_core_max_hp = (square_cube_law_inc(field_one_max_health,field_two_max_health)*GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT)+GRENADE_FIELD_HEALTH_BUFF

	new_radius = square_cube_law_inc(field_one_radius,field_two_radius)*GRENADE_FIELD_RADIUS_MERGE_EXTRA_MULT

	new_time = square_cube_law_inc(field_one_time,field_two_time)*GRENADE_FIELD_DURATION_MERGE_EXTRA_MULT

	entity_set_float(field_two,EV_FL_health, new_core_hp)
	entity_set_float(field_two, EV_FL_max_health, new_core_max_hp)
	
	entity_set_float(field_two,EV_FL_fuser1, new_time)

	entity_set_float(field_two, EV_FL_fuser2, new_radius)

	entity_set_float(field_two,EV_FL_scale, new_core_scale)


	entity_set_int(field_two,EV_INT_iuser3,field_two_size+field_one_size)
	
	entity_set_int(field_two,EV_INT_iuser4,(field_two_size+field_one_size)>=GRENADE_MAX_FIELD_SIZE)
	
	
	if(DEBUG&&will_print){

		sh_chat_message(id,gHeroID,"Donor size is: %d", field_one_size)
		sh_chat_message(id,gHeroID,"Host size is: %d", field_two_size)

	}
	entity_set_origin(field_two, ground_midpoint)
	
	if(will_print){
	
		sh_chat_message(id,gHeroID,"This field is close to another one of the same type! A bigger one will be formed between them.")
	
	}




}

public grenade_charge_timer_timerstruct_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_CHARGE_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_CHARGE_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]



			
		new my_weapon_ids:wpn_id=my_weapon_ids:get_user_weapon(id)
		if((wpn_id==sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_weapon_classid])&&
					Get_BitVar(sh_grenade_armed_mask,id)){
			
			static bool:user_is_lancirano_here = false;
			
			user_is_lancirano_here = bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id);
			
			curr_grenade_charge[id][curr_charge_time] =
	min_macro(sh_grenade_structs_arr[curr_user_grenade[id]][max_charge_time], floatadd(curr_grenade_charge[id][curr_charge_time],GLOBAL_CHARGE_PERIOD*(user_is_lancirano_here?(cvar_val(float, pcvar_lancirano_charge_speed_mult)):1.0)))

			if(((100.0*(curr_grenade_charge[id][curr_charge_time]/sh_grenade_structs_arr[curr_user_grenade[id]][max_charge_time])))==100.0){
				
				launch_custom_grenade(id,curr_user_grenade[id])
				continue
			}

			
		}
	}

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + GLOBAL_CHARGE_PERIOD)
	return PLUGIN_CONTINUE


}
public print_grenades(id,level,cid){

	if (!cmd_access(id,level,cid,0)){
		return PLUGIN_HANDLED
	}
	console_print(id,"The grenades available on the server are: ^n^n")
	
	for(new sh_grenade_type:i = enum_one; i< sh_grenade_type;i++){

		console_print(id,"Grenade %d:^n",i)
		console_print(id,"Name - %s^n",sh_grenade_structs_arr[i][sh_grenade_name])
		console_print(id,"Description - %s^n",sh_grenade_structs_arr[i][description])
	
	

	}

	return PLUGIN_HANDLED
}
public give_grenades(id,level,cid){

	if (!cmd_access(id,level,cid,4)){
		return PLUGIN_HANDLED
	}
	new arg1[128],arg2[8],arg3[8], arg4[8]

	read_argv(1, arg1, charsmax(arg1))

	new player = cmd_target(id,arg1,2)

	if (!player) return PLUGIN_HANDLED

	read_argv(2, arg2, charsmax(arg2))


	new sh_grenade_type:grenade_type = sh_grenade_type:str_to_num(arg2)

	if((grenade_type<=enum_zero)||(grenade_type>=sh_grenade_type)){

		return PLUGIN_HANDLED

	}

	read_argv(3, arg3, charsmax(arg3))
	
	new num_of_nades = str_to_num(arg3)

	read_argv(4,arg4, charsmax(arg4))

	new heil_our_lord_lancriano = str_to_num(arg4)


	give_custom_grenades_aux(player,grenade_type, max_macro(num_of_nades,1))

	if(heil_our_lord_lancriano){
		
		set_user_lancirano_on_grenade(player,grenade_type,(heil_our_lord_lancriano),true)
	
	}
	return PLUGIN_HANDLED
}
Float:calculate_charge_ratio(id, sh_grenade_type:type){

	return (clamp_macro((curr_grenade_charge[id][curr_charge_time]/sh_grenade_structs_arr[type][max_charge_time]),0.1,0.99))

}
Float:calculate_lancirano_fuse(id, sh_grenade_type:type){

	return sh_grenade_structs_arr[type][min_charge_time] +

			(
			
			(sh_grenade_structs_arr[type][max_charge_time] - sh_grenade_structs_arr[type][min_charge_time] )


												*

			(1.0-calculate_charge_ratio(id, type))

			)

}
grenade_switch_notification(id){
	if(!is_user_bot(id)){
		client_print(id,print_center,"(%s -> %s)! (%d (%d) left)",
			sh_grenade_structs_arr[prev_user_grenade[id]][sh_grenade_name],
			sh_grenade_structs_arr[curr_user_grenade[id]][sh_grenade_name],
			curr_grenade_ammo[id][curr_user_grenade[id]],
			user_lancirano_nades_count[id][curr_user_grenade[id]]);
	}
}
public event_curr_grenade(id){
	
	if(!sh_is_active()) return PLUGIN_CONTINUE;	
	
	new my_weapon_ids:wpn_id=my_weapon_ids:0
	static bool:user_has_grenade = false


	user_has_grenade=user_has_grenade_on(id, wpn_id)

	if(task_exists(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)){
		
		remove_task(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)
	
	}
	
	if(!user_has_grenade){
		
		if(Get_BitVar(sh_grenade_armed_mask,id)){
		
			uncharge_user_primitive(id)
		}
		return PLUGIN_CONTINUE
	
	}

	prev_user_grenade[id]=curr_user_grenade[id]

	if(wpn_id==sh_grenade_structs_arr[prev_user_grenade[id]][sh_grenade_weapon_classid]){

		curr_user_grenade[id]=prev_user_grenade[id]

		put_lancirano_model_on_user(id)
		uncharge_user_primitive(id, cs_grenade_deploy)

		return PLUGIN_CONTINUE
	}


	for(new sh_grenade_type:i=sh_grenade_type:1;i<sh_grenade_type;i++){

		if((wpn_id==sh_grenade_structs_arr[i][sh_grenade_weapon_classid])&&(curr_grenade_ammo[id][i]>0)){

				curr_user_grenade[id]=i

				put_lancirano_model_on_user(id)

				if(curr_user_grenade[id]!=prev_user_grenade[id]){
					
					grenade_switch_notification(id)
				}
				uncharge_user_primitive(id, cs_grenade_deploy)
				return PLUGIN_CONTINUE
		}
	}
	
	curr_user_grenade[id]=sh_grenade_type:0
	return PLUGIN_CONTINUE
}

bool:switch_grenade_logic(id,my_weapon_ids:wpn_id, cs_grenade_animation_sequences:play_anim = cs_grenade_deploy){
	
	static bool:changed_greande;
	
	changed_greande=false;

	static sh_grenade_type:curr;
			
	curr=((curr_user_grenade[id]+sh_grenade_type:1)%sh_grenade_type)
	
	for(new sh_grenade_type:it=enum_zero; it<sh_grenade_type; it++){
		
		
		if(wpn_id!=sh_grenade_structs_arr[curr][sh_grenade_weapon_classid]||
					(curr_grenade_ammo[id][curr]<=0)){
			
			curr= ((curr+sh_grenade_type:1)%sh_grenade_type)
			continue
		}
		changed_greande=true

		if(task_exists(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)){
			
			remove_task(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)
		
		}
		
		prev_user_grenade[id]=curr_user_grenade[id]
		curr_user_grenade[id]=curr

		put_lancirano_model_on_user(id)

		if(prev_user_grenade[id]>GREN_NONE){
			grenade_switch_notification(id)
		}
		uncharge_user_primitive(id,play_anim)
		break;
	}
	return changed_greande;
}
//execute inside cmd start only!!

bool:handle_grenade_change_button(id,wpn_id, button){
	
	static bool:changed_greande;
	
	changed_greande=false;
	
	if(button & IN_ALT1){

		if(!Get_BitVar(grenade_change_button_pressed_mask,id)){
			Set_BitVar(grenade_change_button_pressed_mask,id)

			changed_greande = switch_grenade_logic(id, my_weapon_ids:wpn_id)

		}
	}
	else{

		UnSet_BitVar(grenade_change_button_pressed_mask,id)
	}
	return changed_greande
}
recalculate_custom_nades(id,ent,my_weapon_ids:wpn_id){
	if(ent){

		new total_classid_nades=0
		for(new sh_grenade_type:i=sh_grenade_type:1;i<sh_grenade_type;i++){

			if((wpn_id==sh_grenade_structs_arr[i][sh_grenade_weapon_classid])&&
								(curr_grenade_ammo[id][i]>0)){
					total_classid_nades+=curr_grenade_ammo[id][i]
			}
		}

		cs_set_user_bpammo(id,wpn_id,min(total_classid_nades,
						cs_get_user_bpammo(id,wpn_id)))
		if(total_classid_nades<=0){
			strip_weapon_for_my_grenade_heroes(id,_,wpn_id,true)
		}

	}
}
//----------------------------------------------------------------------------------------------
public CmdStart(id, uc_handle)
{
	
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if (!is_user_alive(id)) return FMRES_IGNORED;

	if(sh_get_id_bit(id, SH_IS_SLEEPING)){
	
		uncharge_user_primitive(id)
		return FMRES_IGNORED
	
	}
	if(sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)){
	
		uncharge_user_primitive(id)
		return FMRES_IGNORED
	
	}
	static sh_grenade_type:gren_type,
		my_weapon_ids:wpn_id;
	
	gren_type = curr_user_grenade[id]
	wpn_id = my_weapon_ids:-1
	
	if(!user_has_grenade_on(id,wpn_id)||(gren_type<=GREN_NONE)){

		return FMRES_IGNORED
	}

	static ent;
	
	ent = experimental_get_user_weapon_ent_with_id(id)

	static button,prev_button; 
	button = get_uc(uc_handle, UC_Buttons)
	
	prev_button = entity_get_int(id, EV_INT_oldbuttons)

	if(BOT_PLAYER_IS_GRENADE_READY(id)){

		if((button & IN_ATTACK)&&(!(prev_button & IN_ATTACK))){

			button &= ~IN_ATTACK
			set_uc(uc_handle, UC_Buttons, button)
			if(!Get_BitVar(bot_grenade_change_button_pressed_mask,id)){

				Assign_BitVar(bot_grenade_change_button_pressed_mask,id,true_for_macro)
				
				static sh_grenade_type:curr;
						
				curr=((curr_user_grenade[id]+sh_grenade_type:1)%sh_grenade_type)

				for(new sh_grenade_type:it=enum_zero; it<sh_grenade_type; it++){
					
					
					if(wpn_id!=sh_grenade_structs_arr[curr][sh_grenade_weapon_classid]||
								(curr_grenade_ammo[id][curr]<=0) || !sh_grenade_structs_arr[curr][bot_allowed] 
								|| !PLAYER_GRENADE_IS_READY(id,curr)){
						
						curr= ((curr+sh_grenade_type:1)%sh_grenade_type)
						continue
					}
					prev_user_grenade[id]=curr_user_grenade[id]
					curr_user_grenade[id]=curr
					curr_grenade_charge[id][curr_charge_time] = (sh_grenade_structs_arr[gren_type][min_charge_time] +
									
									(generate_float(0.5,0.80,60) *
								
								(sh_grenade_structs_arr[gren_type][max_charge_time]
									
									- 
								
								sh_grenade_structs_arr[gren_type][min_charge_time]))
					)

					launch_custom_grenade(id,curr)
					recalculate_custom_nades(id,ent,wpn_id)
					return FMRES_SUPERCEDE
				}
			}
		}
		else{

			UnSet_BitVar(bot_grenade_change_button_pressed_mask,id)
		}
		return FMRES_SUPERCEDE

	}
	
	static bool:changed_custom_grenade,bool:attk2_pressed,bool:is_same_grenade;
	changed_custom_grenade=handle_grenade_change_button(id,wpn_id,button)
	is_same_grenade=(!changed_custom_grenade)
	

	if(!is_same_grenade) return FMRES_IGNORED


	attk2_pressed= bool:(button & IN_ATTACK2)

	if(attk2_pressed&&(prev_button & IN_ATTACK2)&&PLAYER_GRENADE_IS_READY(id,gren_type))
	{
		//no need to consume attack2. cs doesnt use it with grenades!

		if( !(is_user_alive(id))){
			 return FMRES_IGNORED
		}
		
		if(!Get_BitVar(sh_grenade_armed_mask,id)){
			
			charge_user_primitive(id,gren_type)
			return FMRES_IGNORED
		}
	}
	else if(Get_BitVar(sh_grenade_armed_mask,id)){
		if((curr_grenade_charge[id][curr_charge_time]>=sh_grenade_structs_arr[gren_type][min_charge_time])){
			launch_custom_grenade(id,gren_type)
			
		}
		else{

			uncharge_user_primitive(id,cs_grenade_idle)
			return FMRES_IGNORED
		}
	}
	//we are only here because a grenade was thrown
	recalculate_custom_nades(id,ent,wpn_id)
	return FMRES_IGNORED;
}

public sh_round_new(){

	remove_entity_name(EFFECT_FIELD_CLASSNAME)
	remove_entity_name(SH_CUSTOM_GRENADE_CLASSNAME)

}
uncharge_user_primitive(id, cs_grenade_animation_sequences:played_anim = enum_minus_one){

	if(!client_is_within_range(id)){

		return
	}
	if(Get_BitVar(sh_grenade_armed_mask,id)){
		progressBar(id, 0)

		UnSet_BitVar(sh_grenade_armed_mask,id)

	}

	if((played_anim>enum_minus_one)&&(played_anim<cs_grenade_animation_sequences)){

		switch_grenade_animation_on_player(id,
										played_anim)
	
	}
}
charge_user_primitive(id, sh_grenade_type:gren_type){

	if(!client_is_within_range(id)){

		return
	}
	
	static bool:user_is_lancirano_here = false;
	
	user_is_lancirano_here = bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id);

	if(user_is_lancirano_here){
		
		emit_sound(id,CHAN_WEAPON,LANCIRANO_COCK_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
	
	}
	curr_grenade_charge[id][curr_charge_time]=0.0;
	Set_BitVar(sh_grenade_armed_mask,id)

	progressBar(id,
			floatround(sh_grenade_structs_arr[gren_type][max_charge_time]*(user_is_lancirano_here?
													(1.0/cvar_val(float, pcvar_lancirano_charge_speed_mult))
																		:
																	 1.0)))

	switch_grenade_animation_on_player(id,cs_grenade_pullpin)
	

}
public _give_custom_grenades(iPlugin, iParams){
	new id=get_param(1)
	new sh_grenade_type:gren_type= sh_grenade_type:get_param(2)
	new grenade_ammount= get_param(3)

	give_custom_grenades_aux(id, gren_type, grenade_ammount)


}
give_custom_grenades_aux(id,sh_grenade_type:gren_type, grenade_ammount){

	if ( sh_is_active() && is_user_alive(id)){

		new ammo=cs_get_user_bpammo(id,
					sh_grenade_structs_arr[gren_type][sh_grenade_weapon_classid]);

		cs_set_user_bpammo(id,
					sh_grenade_structs_arr[gren_type][sh_grenade_weapon_classid],ammo+grenade_ammount);
		
		sh_give_weapon(id,sh_grenade_structs_arr[gren_type][sh_grenade_weapon_classid],false)
		
		emit_sound(id,CHAN_AUTO,GENERIC_PICKUP_AMMO_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

		curr_grenade_ammo[id][gren_type]=grenade_ammount
	}

}
public _set_custom_grenade_ammo(iPlugin,iParams){
	new id=get_param(1)
	new sh_grenade_type:gren_type= sh_grenade_type:get_param(2)
	new grenade_ammount= get_param(3)

	curr_grenade_ammo[id][gren_type]=grenade_ammount
	
	
}
public _get_custom_grenade_ammo(iPlugin,iParams){
	new id=get_param(1)
	new sh_grenade_type:gren_type= sh_grenade_type:get_param(2)

	return curr_grenade_ammo[id][gren_type]
	
	
}


public custom_grenade_post_launch_callback(Ent, id, Float:Velocity[3], &bool:modified_speed_flag){


if(!is_valid_ent(Ent)){

	return
}
if(!is_user_alive(id)){

	return
	
}
static sh_grenade_type:the_type

the_type = curr_grenade_charge[id][the_grenade_type]

reset_user_grenade_type_cooldown(id, the_type, bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id))

custom_grenade_cooldown[id] = CUSTOM_GRENADE_COOLDOWN_TIME *(bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id)?
																					
																					cvar_val(float, pcvar_lancirano_cooldown_time_mult)
																										:
																										1.0) 
/*

set grenade type!

Its iuser3!

*/

set_pev(Ent, pev_iuser3,_:the_type)

new my_weapon_ids:the_wpn_gren_id = sh_grenade_structs_arr[the_type][sh_grenade_weapon_classid]

static bool:was_user_lancirano,
		bool:did_user_stay_lancirano,
		bool:user_unlanciranoed;

was_user_lancirano = USER_IS_LANCIRANO_ON_CURRENT_NADE(id);

grenade_flags_and_fields[Ent][has_touched_a_player] = false
grenade_flags_and_fields[Ent][bounces_left] = GRENADE_BOUNCE_MAX_TIMES
grenade_flags_and_fields[Ent][was_lancirano] = was_user_lancirano
grenade_flags_and_fields[Ent][lancirano_fuse] = calculate_lancirano_fuse(id,the_type)
grenade_flags_and_fields[Ent][insta_player_decision] = sh_grenade_structs_arr[the_type][should_insta_on_player_touch]
grenade_flags_and_fields[Ent][insta_world_decision] = sh_grenade_structs_arr[the_type][should_insta_on_world]

emit_sound(id, CHAN_WEAPON, !was_user_lancirano?THROWABLE_LAUNCH_SFX:LANCIRANO_SOUND, VOL_NORM, ATTN_NORM, 0, was_user_lancirano
																																	?
																														calculate_ratioed_pitch(calculate_charge_ratio(id,the_type),35,180)
																																	:
																																PITCH_NORM)

gren_trail_fx(Ent,the_type)

//set curr grenade touched wall -> 0 as a start
//set prev grenade touched wall -> 0 as a start

set_pev(Ent, pev_iuser1,0)
set_pev(Ent, pev_iuser2,0)

entity_set_float(Ent, EV_FL_fuser2, sh_grenade_structs_arr[the_type][blast_radius])
curr_grenade_ammo[id][the_type]=max(0,curr_grenade_ammo[id][the_type]-1)

if(was_user_lancirano){

	user_lancirano_nades_count[id][the_type]=max(0,user_lancirano_nades_count[id][the_type]-1)

}

did_user_stay_lancirano=bool:USER_IS_LANCIRANO_ON_CURRENT_NADE(id)

user_unlanciranoed = (was_user_lancirano&&!did_user_stay_lancirano)

new prev_vanilla_ammo=
	cs_get_user_bpammo(id,
	the_wpn_gren_id)


cs_set_user_bpammo(id,the_wpn_gren_id,
	prev_vanilla_ammo-1)

if(curr_grenade_ammo[id][the_type]<=0)
{
	
	if(!is_user_bot(id)){
		client_print(id, print_center, "You are out of %s grenades.",
								sh_grenade_structs_arr[the_type][sh_grenade_name])
	}
	if(!switch_grenade_logic(id, the_wpn_gren_id)&&user_has_weapon(id, CSW_KNIFE)){

		sh_switch_weapon(id, CSW_KNIFE)
	}
	
}
else{
	if(!is_user_bot(id)){
		client_print(id, print_center, "You have %d %s grenades left.",
								get_custom_grenade_ammo(id,the_type),
								sh_grenade_structs_arr[the_type][sh_grenade_name])
	}

	if(task_exists(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)){
		
		remove_task(id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID)
	
	}
	
	//update the model only when necessary
	if(user_unlanciranoed){

		put_lancirano_model_on_user(id)
	}

	uncharge_user_primitive(id, user_unlanciranoed?(cs_grenade_deploy):cs_grenade_throw)

	static any:parm[1];
	parm[0] = cs_grenade_idle
	set_task(1.0,"play_animation_taskid",id+IDLE_ANIMATION_AFTER_SHOOTING_TASKID,parm,sizeof(parm))


}

}
launch_custom_grenade(id,sh_grenade_type:the_type)
{

if(!is_user_alive(id)){

	return
}


static func_id;
func_id = get_func_id("custom_grenade_post_launch_callback",PLUGIN_ID_HERE)

curr_grenade_charge[id][the_grenade_type] = the_type;

static the_model_name_here[128]

USER_IS_LANCIRANO_ON_CURRENT_NADE(id)
						?
		copy(the_model_name_here, charsmax(the_model_name_here), LANCIRANO_PILL_MODEL)

						:
		copy(the_model_name_here, charsmax(the_model_name_here), sh_grenade_structs_arr[the_type][sh_grenade_modelname])

		
launch_projectile_native(id,
	(USER_IS_LANCIRANO_ON_CURRENT_NADE(id)?cvar_val(float, pcvar_lancirano_speed_mult):1.0)*sh_grenade_structs_arr[the_type][sh_grenade_throw_speed]*
				(curr_grenade_charge[id][curr_charge_time]/sh_grenade_structs_arr[the_type][max_charge_time]),
	GRENADE_REAL_THINK_TIME,
	SH_CUSTOM_GRENADE_CLASSNAME,
	the_model_name_here,
	"info_target",
	Float:{-2.0,-2.0,-2.0},
	Float:{2.0,2.0,2.0},
	10.0,
	5.0,
	true,
	SOLID_BBOX,
	MOVETYPE_BOUNCE,
	LAG_MINIMIZE_MODE?0:EF_DIMLIGHT,
	1.0,
	PLUGIN_ID_HERE,
	func_id)


}



public sh_grenade_think(id_grenade){

if ( !pev_valid(id_grenade) ) return

new owner=pev(id_grenade, pev_owner);

if(!is_user_connected(owner)){
	remove_entity_safe(id_grenade)
	return
}
static bool:prev_touched_wall,
		bool:curr_touched_wall,
		sh_grenade_type:the_type 

//get grenade type!
the_type = sh_grenade_type:pev(id_grenade, pev_iuser3)

if(the_type<=sh_grenade_type:0){


	remove_entity_safe(id_grenade)
	return

}

//get touched wall state of grenade


prev_touched_wall = bool:pev(id_grenade, pev_iuser2)
curr_touched_wall = bool:pev(id_grenade, pev_iuser1)
set_pev(id_grenade, pev_iuser2, _:curr_touched_wall)

if(!curr_touched_wall){

/*
if we havent touched a wall
keep waiting for the flag to be set by the touch hook
for the fuse to activate
*/

/*
also they follow air drag logic now. neat

*/
if(H_E_A_V_Y__DEBUG){

	static Float:velocity[3]
	entity_get_vector(id_grenade,EV_VEC_velocity, velocity)
	server_print("This grenade currently travels at %0.2f speed!",vector_length_var(velocity,3))

}
if(AIR_DRAG_FOR_NADES_ENABLED>0){

	projectile_air_drag_update_speed(id_grenade,
			GRENADE_PROJECTILE_DRAG_CONST,
			GRENADE_PROJECTILE_GRAVITY_MULT,
			GRENADE_PROJECTILE_PHYS_UPDATE_TIME)

}

set_pev(id_grenade, pev_nextthink,get_gametime() + GRENADE_REAL_THINK_TIME)
return


}
static bool:will_insta_if_wall = false,
		bool:will_insta_if_player = false,
		bool:will_insta = false



will_insta_if_wall = (
	
						(
							grenade_flags_and_fields[id_grenade][insta_world_decision]==insta_always)

												||
							(grenade_flags_and_fields[id_grenade][was_lancirano] 
												&&
												
								(grenade_flags_and_fields[id_grenade][insta_world_decision] == insta_if_lancirano))
						
						)


will_insta_if_player = (
	
						(
							grenade_flags_and_fields[id_grenade][insta_player_decision]==insta_always)

												||
							(grenade_flags_and_fields[id_grenade][was_lancirano] 
												&&
												
								(grenade_flags_and_fields[id_grenade][insta_player_decision] == insta_if_lancirano))
						
						)

will_insta = (grenade_flags_and_fields[id_grenade][has_touched_a_player]?
					will_insta_if_player
							:
					will_insta_if_wall)
			


if(!prev_touched_wall&&!will_insta){

	if(DEBUG){

		server_print("are we lancirano? %s^n",grenade_flags_and_fields[id_grenade][was_lancirano]?"yes!":"No...")

		if(grenade_flags_and_fields[id_grenade][was_lancirano]){

			
			server_print("We are. Our lancirano fuse is...? %0.7f^n",grenade_flags_and_fields[id_grenade][lancirano_fuse])


		}
	}
	set_pev(id_grenade, pev_nextthink,
		get_gametime()+ (grenade_flags_and_fields[id_grenade][was_lancirano]
		
														?
		
										grenade_flags_and_fields[id_grenade][lancirano_fuse]
														:
												
										sh_grenade_structs_arr[the_type][after_touch_fuse]))
	return

}
static Float:fl_vExplodeAt[3]
pev(id_grenade, pev_origin, fl_vExplodeAt)

big_gun_shot_decal(fl_vExplodeAt,
			floatround(sh_grenade_structs_arr[the_type][blast_radius]))


/*
lets us decide

on whether or not

to proceed with individual fx stuff

*/
new bool:result_neutral_fx= gren_effect_neutral(id_grenade,the_type,fl_vExplodeAt)

/*

if not we exit early!

*/

if(!result_neutral_fx){
	remove_entity_safe(id_grenade)
	return


}
if(grenade_type_should_spawn_field(the_type)){


	spawn_grenade_entity_field(owner,fl_vExplodeAt,the_type)
}
else{
	grenade_apply_radius_effect(id_grenade,owner,the_type)
}

remove_entity_safe(id_grenade)

}

public sh_grenade_touch_things(pToucher, pTouched)
{
	
	
	if(!pev_valid(pToucher)) return PLUGIN_CONTINUE

	if(grenade_flags_and_fields[pToucher][bounces_left]<=0){
	
		 return PLUGIN_CONTINUE
	
	}

	if(pev_valid(pTouched)){

		if(is_user_alive(pTouched)){

			if(!grenade_flags_and_fields[pToucher][has_touched_a_player]){
				grenade_flags_and_fields[pToucher][has_touched_a_player] = true
			}
			else{
				return PLUGIN_CONTINUE
			}
	
		}
	}
	

	if(pev(pToucher, pev_iuser1)<=0){

		set_pev(pToucher, pev_iuser1,1)
	}
	static Float:velocity[3]
	pev(pToucher, pev_velocity ,velocity)
	if(vector_length_var(velocity,3)> 50.0){

		if(!is_user_alive(pTouched)){
			emit_sound(pToucher, CHAN_WEAPON, CUSTOM_GRENADE_BOUNCE_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		}

		velocity[0]*=0.33
		velocity[1]*=0.33
		velocity[2]*=0.33
		set_pev(pToucher, pev_velocity ,velocity)


	}
	
	if(grenade_flags_and_fields[pToucher][bounces_left]>0){
		grenade_flags_and_fields[pToucher][bounces_left]--
	}

	return PLUGIN_CONTINUE
}

public plugin_precache()
{

engfunc(EngFunc_PrecacheSound,"ambience/particle_suck2.wav")

engfunc(EngFunc_PrecacheSound, CUSTOM_GRENADE_BOUNCE_SOUND)

engfunc(EngFunc_PrecacheSound, FIELD_JOIN_SFX)



engfunc(EngFunc_PrecacheSound, THROWABLE_LAUNCH_SFX)

engfunc(EngFunc_PrecacheModel, SPHERE_MODEL)

engfunc(EngFunc_PrecacheSound, GENERIC_PICKUP_AMMO_SOUND)

engfunc(EngFunc_PrecacheSound, LANCIRANO_COCK_SOUND)

engfunc(EngFunc_PrecacheModel, LANCIRANO_V_MODEL)

engfunc(EngFunc_PrecacheSound, LANCIRANO_SOUND)

engfunc(EngFunc_PrecacheModel, LANCIRANO_P_MODEL)

engfunc(EngFunc_PrecacheModel, LANCIRANO_P_MODEL)

engfunc(EngFunc_PrecacheModel, LANCIRANO_PILL_MODEL)

engfunc(EngFunc_PrecacheSound, GENERIC_FIRE_EXTINGUISH_SOUND)

engfunc(EngFunc_PrecacheSound, GENERIC_HEALTH_PICKUP_SOUND)

for(new sh_grenade_type:i=sh_grenade_type:1;i<sh_grenade_type;i++){
	
	if(strlen(sh_grenade_structs_arr[i][sh_grenade_break_sound])>0){
		engfunc(EngFunc_PrecacheSound, sh_grenade_structs_arr[i][sh_grenade_break_sound])
	}

	if(strlen(sh_grenade_structs_arr[i][drone_sound_filename])>0){
	
		engfunc(EngFunc_PrecacheSound, sh_grenade_structs_arr[i][drone_sound_filename])
	
		sh_grenade_structs_arr[i][has_drone_sound] = true
	
	}
	else{
	
		sh_grenade_structs_arr[i][has_drone_sound] = false
	
	}
	if(strlen(sh_grenade_structs_arr[i][create_sound_filename])>0){
	
		engfunc(EngFunc_PrecacheSound, sh_grenade_structs_arr[i][create_sound_filename])
	
		sh_grenade_structs_arr[i][has_create_sound] = true
	
	}
	else{
	
		sh_grenade_structs_arr[i][has_create_sound] = false
	
	}

	engfunc(EngFunc_PrecacheModel, sh_grenade_structs_arr[i][sh_grenade_modelname])
	engfunc(EngFunc_PrecacheModel, sh_grenade_structs_arr[i][sh_grenade_v_modelname])
	engfunc(EngFunc_PrecacheModel, sh_grenade_structs_arr[i][sh_grenade_p_modelname])
}


}
public sh_client_death(id)
{
	reset_user_custom_grenades(id)
}

public sh_client_spawn(id)
{
	
	reset_grenade_cooldowns(id)

}
public client_connect(id){

	reset_user_custom_grenades(id)

}
public client_disconnected(id){

	reset_user_custom_grenades(id)

}

random_fx_gren_effect_func(grenade_ent, Float:the_origin_of_expolosion[3],bool:make_sound=true){

	if ( !is_valid_ent(grenade_ent) || (pev_valid(grenade_ent)<=0) ) return



	new owner=pev(grenade_ent, pev_owner);

	if(!is_user_connected(owner)){
		remove_entity_safe(grenade_ent)
		return
	}

	static sh_custom_color:the_color,
			fx_id:fx_num;

	fx_num =  grenade_flags_and_fields[grenade_ent][grenade_fx]


	the_color = FX_COLOR_OFFSET(fx_num)

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(grenade_ent, EV_FL_fuser2)

	the_origin_of_expolosion[2] = the_origin_of_expolosion[2]+30.0
	make_shockwave(the_origin_of_expolosion,
				the_effect_radius*0.5,
				LineColors[the_color],1,20,20,1)

	if(make_sound&&strlen(sh_grenade_structs_arr[GREN_RANDOM_FX][sh_grenade_break_sound])>0){

		emit_sound(grenade_ent, CHAN_WEAPON,
						sh_grenade_structs_arr[GREN_RANDOM_FX][sh_grenade_break_sound],
						VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
}
default_neutral_effect_func(grenade_ent,sh_grenade_type:gren_type, Float:the_origin_of_expolosion[3],bool:make_sound=true){

	if ( !is_valid_ent(grenade_ent) ) return

	new owner=pev(grenade_ent, pev_owner);

	if(!is_user_connected(owner)){
		remove_entity_safe(grenade_ent)
		return
	}

	static Float:the_effect_radius;

	the_effect_radius = entity_get_float(grenade_ent, EV_FL_fuser2)


	the_origin_of_expolosion[2] = the_origin_of_expolosion[2]+30.0
	make_shockwave(the_origin_of_expolosion,
				the_effect_radius*0.5,
				LineColors[sh_grenade_structs_arr[gren_type][grenade_color_num]],1,20,20,1)

	if(make_sound&&(strlen(sh_grenade_structs_arr[gren_type][sh_grenade_break_sound])>0)){

		emit_sound(grenade_ent, CHAN_WEAPON,
						sh_grenade_structs_arr[gren_type][sh_grenade_break_sound],
						VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
}

gren_trail_fx(ent_id,sh_grenade_type:gren_type){

	static sh_custom_color:color_const,
			fx_id:fx_num

	color_const = sh_grenade_structs_arr[gren_type][grenade_color_num]
	fx_num = FX_ID_NONE

	switch(gren_type){

		case GREN_NONE:{

			return
		
		}
		case GREN_RANDOM_FX:{

			/*
			
				this strategy has very, very, very short legs...
				
				but it will work for now.

				I will need a gigantic entity array eventually,
				
				like I have with penguin and gambit, though...

			*/

			fx_num = sh_gen_effect()
			color_const = FX_COLOR_OFFSET(fx_num)
			
			grenade_flags_and_fields[ent_id][grenade_fx] = fx_num



		}
		default:{

		}
	}
	glow(ent_id, LineColors[color_const][0],LineColors[color_const][1],LineColors[color_const][2],150, true)
	trail(ent_id,color_const,10,5)
	
}
bool:gren_effect_neutral(grenade_ent, sh_grenade_type:gren_type, Float:the_origin_of_expolosion[3], bool:make_sound=true){

	switch(gren_type){

		case GREN_NONE:{
			return false
		}
		case GREN_RANDOM_FX:{

			random_fx_gren_effect_func(grenade_ent,the_origin_of_expolosion,make_sound)
			return true

		}
		case GREN_CONC:{
			
			static Float:the_effect_radius;

			the_effect_radius = entity_get_float(grenade_ent, EV_FL_fuser2)


			tank_impact_shot_fx(grenade_ent,the_origin_of_expolosion,
						floatround(0.04*the_effect_radius),
						255,
						0.04*the_effect_radius)

			explosion(-1,grenade_ent,the_effect_radius,100.0,5.0,2000.0,0,1,_,explosion_sfx_show_nothing,
								_,_,_,_,_,true)
			return false
		}
		default:{

			default_neutral_effect_func(grenade_ent,gren_type,the_origin_of_expolosion,make_sound)
			return true
		}
	}
	return false
}
gren_effect_user(grenade_ent,tg,attacker,sh_grenade_type:gren_type){

	switch(gren_type){

		case GREN_SLEEP:{

			sh_sleep_user(tg,attacker, _,_,true,-1)
		
		}
		case GREN_CHAFF:{

			sh_chaff_user(tg)
		}
		case GREN_MOLLY:{
			
			
			sh_molly_user(tg,attacker)
		}
		case GREN_CO2:{
			
			sh_co2_user(tg,attacker)
			
		}
		case GREN_SHOCK:{
			sh_shock_user(tg,attacker,3.0,_,_,250.0)
		}
		case GREN_FREEZE:{
			
			sh_freeze_user(tg,_,130.0)
		}
		case GREN_DISRUPT:{
			
			sh_disrupt_user(tg,attacker, _,-1)
		}
		case GREN_SHRAPNEL:{
			
			sh_bleed_user(tg,attacker,BLEED_MINI,-1,0)
		}
		case GREN_MARKER:{
			
			track_user(tg,attacker,1,0.1,2.0,20.0,
					sh_grenade_structs_arr[gren_type][grenade_color_num],true,1.0)
		}
		case GREN_WET:{
			
			sh_wet_user(tg,attacker,90.0);
		}
		case GREN_RANDOM_FX:{
			sh_effect_user_direct(tg, attacker,10.0,-1,grenade_flags_and_fields[grenade_ent][grenade_fx])
		}
		case GREN_HAZE:{
			
			sh_reset_player_stat_boosts(tg,attacker)

		
		}
		case GREN_TEST:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,1,false)
		}
		case GREN_TEST2:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_DEFENSE_MULT,1,true)
		}
		case GREN_TEST3:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,6,false)
		}
		case GREN_TEST4:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,5,false)
		}
		case GREN_TEST5:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,4,false)
		}
		case GREN_TEST6:{
		
			sh_apply_staged_stat_boost(tg,attacker,STAT_ATTACK_MULT,3,false)
		}
		case GREN_LSD:{
		
			sh_hallucinate_user(tg,attacker,300.0,0.0,-1)
		}

	}
	
}