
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

stock const debug_hud_mode= false