#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_MATH_FUNCS
#include "../my_include/superheromod.inc"
#define I_WANT_PDATA_ALIASES
#define I_WANT_ENTITY_VECTORS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_MISC_FUNCS_4
#define I_WANT_MISC_FUNCS_3
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_pokemon_dmg_framework.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "track_fx_inc/track_fx.inc"
#include "salome_inc/sh_salome_l96_include.inc"
#include "salome_inc/sh_salome_general_include.inc"
#include "../my_include/my_author_header.inc"
#include "../my_include/auxiliar_stuff.inc"

#define PLUGIN_VER "1.0"
#define PLUGIN_NAME "SUPERHERO Salomé Freitas: L96 weapon_thingie"

#define SALOME_PROJECTILE_CLASSNAME "salome_projectile"


#define SALOME_L96_SHOTSOUND "weapons/salome_rifle/salome_rifle.wav"
#define SALOME_L96_SHOTSOUND_REVERB "shmod/generic_shero_sfx/tacky_grenadier_explode2.wav"
#define SALOME_L96_WALLHIT_SOUND "weapons/xbow_hit1.wav"

#define SALOME_PROJECTILE_KNOCKBACK 500.0

#define SALOME_REVERB_SHOT_DELAY 0.05

#define SALOME_PROJECTILE_DAMAGE 300.0
#define SALOME_PROJECTILE_DAMAGE_FALLOFF_DIST 2500.0


#define SALOME_PROJECTILE_DEPLOY_TIME 1.8888889
#define SALOME_PROJECTILE_SHOOT_PERIOD 0.66666667

#define SALOME_PROJECTILE_SPEED 6000.0
#define SALOME_PROJECTILE_GRAVITY_MULT 1.0
#define SALOME_PROJECTILE_PHYS_UPDATE_TIME 0.025

#define SALOME_PROJECTILE_MASS 1.0
#define SALOME_PROJECTILE_CAR 0.21
#define SALOME_PROJECTILE_DIAMETER 1.0
#define SALOME_PROJECTILE_AREA ((SALOME_PROJECTILE_DIAMETER*SALOME_PROJECTILE_DIAMETER)*M_PI)
#define SALOME_AIR_RESISTANCE 0.20
#define SALOME_PROJECTILE_DRAG_CONST (SALOME_PROJECTILE_AREA*SALOME_PROJECTILE_CAR*SALOME_AIR_RESISTANCE)

#define SALOME_L96_MAX_RECOIL 8.6
#define SALOME_L96_RECOIL 1.0
#define SALOME_L96_RECOIL_STACK 1.5

#define SALOME_PROJECTILE_LIFE 5.0

#define SALOME_L96_CLIP_SIZE 4


#define SALOME_PROJECTILE_SHOOT_RANDOMNESS 0.6
#define SALOME_PROJECTILE_ACCURACY_RECOVERY_SPEED 1.1


/*
enum
{
    CS_RESET_ZOOM = 0,      // Reset any zoom blocking (mode has no effect)
    CS_SET_NO_ZOOM,         // Disable any sort of zoom
    CS_SET_FIRST_ZOOM,      // Set first zoom level (AWP style)
    CS_SET_SECOND_ZOOM,     // Set second zoom level (AWP style)
    CS_SET_AUGSG552_ZOOM,   // Set AUG/SG552 zoom style
};
*/

enum{
	SALOME_NO_ZOOM=0,
	SALOME_FIRST_ZOOM=1,
	SALOME_SECOND_ZOOM=2,
	SALOME_MAX_ZOOM=3
}
enum{
	SEQ_IDLE1=0,
 	SEQ_SHOOT1=1,
	SEQ_SHOOT2=2,
	SEQ_SHOOT3=3,
	SEQ_RELOAD=4,
	SEQ_DRAW=5
}

new trigger_is_down_mask = 0
new trigger_was_down_mask = 0
new Float:g_Recoil[SH_MAXSLOTS+1][3]

new g_L96_clip[SH_MAXSLOTS+1]
new pcvar_dmg_headshot_mult,
	pcvar_xp_distance_mult;

new pcvar_track_on_hit 

new pcvar_fake_headshots_allowed_here,
	pcvar_armor_piercing,
	pcvar_armor_piercing_pct;

new wpn_name_for_future_lookup[50];
new dmg_source_name_short_l96[SAFE_BUFFER_SIZE+1]="Salomé"
new dmg_source_name_log_l96[SAFE_BUFFER_SIZE+1]="Salomé's L96"
new custom_dmg_id_l96
new bool:is_hostage_map = false
//new HamHook:TakeDamage

//i give up on making this have collaterals. I give up
new const DEBUG = 0

new const H_E_A_V_Y__DEBUG = 0

new PLUGIN_ID_HERE
public plugin_init(){
	
	
	PLUGIN_ID_HERE = register_plugin(PLUGIN_NAME, PLUGIN_VER, AUTHOR);

	pcvar_dmg_headshot_mult = create_cvar("salome_dmg_headshot_mult","5")
	pcvar_xp_distance_mult = create_cvar("salome_xp_distance_mult","4")
	pcvar_track_on_hit = create_cvar("salome_track_on_hit","0")
	pcvar_fake_headshots_allowed_here = create_cvar("salome_fake_headshots_on", "1")
	pcvar_armor_piercing = create_cvar("salome_bullet_armor_piercing", "1")
	pcvar_armor_piercing_pct = create_cvar("salome_bullet_armor_piercing_pct", "0.5",_,_,true,0.1,true,0.9)

	register_forward(FM_CmdStart, "CmdStart");
	
	wlt_get_def_name(my_weapon_ids:SALOME_WEAPON_CLASSID,wpn_name_for_future_lookup,charsmax(wpn_name_for_future_lookup))
	RegisterHam(Ham_Item_Deploy, wpn_name_for_future_lookup, "fw_ItemDeployPre",_,true)
	RegisterHam(Ham_Weapon_PrimaryAttack, wpn_name_for_future_lookup, "fw_WeaponPrimaryAttackPre",_,true)
	RegisterHam(Ham_Weapon_PrimaryAttack, wpn_name_for_future_lookup, "fw_Weapon_PrimaryAttack_Post", 1,true)	
	RegisterHam(Ham_Item_PostFrame, wpn_name_for_future_lookup, "fw_Item_PostFrame",_,true)	
	
	
	
	RegisterHam(Ham_Weapon_Reload,wpn_name_for_future_lookup, "fw_WeaponReloadPre",_,true)
	RegisterHam(Ham_Weapon_Reload, wpn_name_for_future_lookup, "fw_Weapon_Reload_Post", 1,true)

	
	register_entity_as_wall_touchable(SALOME_PROJECTILE_CLASSNAME,"FwdTouchWorld")

	is_hostage_map =  (engfunc(EngFunc_FindEntityByString, -1, "classname", "hostage_entity") > 0)
	
	if(is_hostage_map){
		register_custom_touchable(SALOME_PROJECTILE_CLASSNAME,"FwdTouchWorld",hostage_vector,1)
	}

	register_think(SALOME_PROJECTILE_CLASSNAME, "bulette_thinque")
	register_custom_touchable(SALOME_PROJECTILE_CLASSNAME,"bullettttte_hit_fucker",player_vector,1)
	init_gravity_pcvar()
	init_poem_delims()

}
public plugin_natives(){
	
	register_native("l96_set_user_l96","_l96_set_user_l96");
}
public sh_round_new(){

	remove_entity_name(SALOME_PROJECTILE_CLASSNAME)

}

public _l96_set_user_l96(iPlugin,iParams){
	
	new id = get_param(1),
		bool:value = bool:get_param(2),
		start_ammo = get_param(3)


	sh_set_id_custom_weapon_ammo_ammount(id, SH_L96A1)
	
	sh_assign_id_custom_weapon_bit(id, SH_L96A1, value);
	if(value){

		sh_set_id_custom_weapon_ammo_ammount(id, SH_L96A1, max_macro(1,start_ammo))
		sh_give_weapon(id, SALOME_WEAPON_CLASSID,true)
		
		new weapon_id=get_weapon_ent_of_player(id,SALOME_WEAPON_CLASSID)
		if(is_valid_ent(weapon_id)){

			set_pdata_int(weapon_id, m_iClip, SALOME_L96_CLIP_SIZE, XO_WEAPON);
			cs_set_user_bpammo(id, SALOME_WEAPON_CLASSID,sh_get_id_custom_weapon_ammo_ammount(id, SH_L96A1)-SALOME_L96_CLIP_SIZE);
		}
	}
	else{
		if ( is_user_alive(id) ) {
			sh_drop_weapon(id, SALOME_WEAPON_CLASSID, true)
		}
	}

}
public plugin_cfg(){

	gHeroID = salome_get_hero_id()
	custom_dmg_id_l96=sh_log_custom_damage_source(-1,dmg_source_name_short_l96,dmg_source_name_log_l96,0)

}
public bulette_thinque(ent){


	if (!is_valid_ent(ent)) return
	
	static owner;
	owner=entity_get_edict(ent, EV_ENT_owner)

	if(!is_user_connected(owner)){

		remove_entity_safe(ent)	
		return
	}
	
	static Float:life_time_curr_here
	
	life_time_curr_here = entity_get_float(ent, EV_FL_fuser2)

	if(life_time_curr_here <= 0.0){

		remove_entity_safe(ent)
		return
	}

	orient_entity_with_move_vector(ent, EV_VEC_vuser2)

	entity_set_float(ent, EV_FL_fuser2, life_time_curr_here- SALOME_PROJECTILE_PHYS_UPDATE_TIME)

	projectile_air_drag_update_speed(ent,SALOME_PROJECTILE_DRAG_CONST,SALOME_PROJECTILE_GRAVITY_MULT,SALOME_PROJECTILE_PHYS_UPDATE_TIME)

	static Float:current_bullet_reverb_time;
	
	current_bullet_reverb_time = entity_get_float(ent,EV_FL_fuser1)
	if(!entity_get_int(ent,EV_INT_iuser1)){
		
		if(current_bullet_reverb_time>0.0){
			entity_set_float(ent,EV_FL_fuser1,current_bullet_reverb_time-SALOME_PROJECTILE_PHYS_UPDATE_TIME)
		}
		else{
			static Float:le_origine[3]
			entity_get_vector(ent, EV_VEC_origin,le_origine)
			entity_set_int(ent,EV_INT_iuser1,1)
			entity_set_float(ent,EV_FL_fuser1,0.0)

			create_fired_shot_disk(le_origine,ent,true)

			emit_sound(owner, CHAN_WEAPON, SALOME_L96_SHOTSOUND_REVERB, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

		}
	}
	
	

	if(H_E_A_V_Y__DEBUG){

		draw_bbox(ent,false)	
	}
	entity_set_float( ent, EV_FL_nextthink, floatadd(get_gametime( ) ,SALOME_PROJECTILE_PHYS_UPDATE_TIME));


}
public CmdStart(id, uc_handle)
{

	if(!anyone_has_weapon(SH_L96A1)){
		
		return FMRES_IGNORED

	}
	
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!client_is_weapon_user(id, SH_L96A1)){
		
		return FMRES_IGNORED
	}
	
	Assign_BitVar(trigger_was_down_mask, id,Get_BitVar(trigger_is_down_mask, id))

	static button;
	button = get_uc(uc_handle, UC_Buttons);
	
	
	Assign_BitVar(trigger_is_down_mask, id,(button & IN_ATTACK))


	static weapon;
	weapon = get_user_weapon(id);
	
	if((weapon==SALOME_WEAPON_CLASSID)){
		if(Get_BitVar(trigger_is_down_mask, id))
		{

			button &= ~IN_ATTACK;
			if(Get_BitVar(trigger_was_down_mask, id)||(sh_get_id_custom_weapon_ammo_ammount(id, SH_L96A1)<=0)){
				set_uc(uc_handle, UC_Buttons, button);
				return FMRES_SUPERCEDE
			}
			
		}
	}
	return FMRES_IGNORED;
}
public fw_Item_PostFrame(ent)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return HAM_IGNORED
	}
	if(pev_valid(ent) != 2){
		return HAM_IGNORED
	}
	static id; id = get_pdata_cbase(ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(id, SH_L96A1)){
		
		return HAM_IGNORED
	}
	static Float:flNextAttack; flNextAttack = get_pdata_float(id, m_flNextAttack, XO_PLAYER)
	static bpammo; bpammo = cs_get_user_bpammo(id, SALOME_WEAPON_CLASSID)
	
	static iClip; iClip = get_pdata_int(ent, m_iClip, XO_WEAPON)
	static fInReload; fInReload = get_pdata_int(ent, m_fInReload, XO_WEAPON)
	
	if(fInReload && flNextAttack <= 0.0)
	{
		static temp1
		temp1 = min(SALOME_L96_CLIP_SIZE - iClip, bpammo)

		set_pdata_int(ent, m_iClip, iClip + temp1, XO_WEAPON)
		cs_set_user_bpammo(id, SALOME_WEAPON_CLASSID, bpammo - temp1)		
		
		set_pdata_int(ent, m_fInReload, 0, XO_WEAPON)
		
		fInReload = 0
	}		
	
	return HAM_IGNORED
}

public fw_WeaponReloadPre(entity)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return HAM_IGNORED
	}

	if(pev_valid(entity)!=2)
		return HAM_IGNORED
	
	static pPlayer; pPlayer = get_pdata_cbase(entity, m_pPlayer,XO_WEAPON)
	
	if(!client_is_weapon_user(pPlayer, SH_L96A1)){
		
		return HAM_IGNORED
	}
	g_L96_clip[pPlayer] = -1
	static BPAmmo; BPAmmo = cs_get_user_bpammo(pPlayer, SALOME_WEAPON_CLASSID)
	static iClip; iClip = get_pdata_int(entity, m_iClip, XO_WEAPON)
	
	if(BPAmmo <= 0){
		return HAM_SUPERCEDE
	}
	if(iClip >= SALOME_L96_CLIP_SIZE){
		return HAM_SUPERCEDE		
	}
	g_L96_clip[pPlayer] = iClip		
	return HAM_IGNORED
}
public fw_Weapon_Reload_Post(ent)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return HAM_IGNORED
	}

	if(pev_valid(ent)!=2)
		return HAM_IGNORED
		
	static id; id = get_pdata_cbase(ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(id, SH_L96A1)){
		
		return HAM_IGNORED
	}

	if(g_L96_clip[id] == -1)
		return HAM_IGNORED

	
	set_pdata_int(ent, m_iClip, g_L96_clip[id] , XO_WEAPON)
	set_pdata_int(ent, m_fInReload, 1, XO_WEAPON);
	
	return HAM_IGNORED
}

public fw_ItemDeployPre(entity)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return HAM_IGNORED
	}

	if(pev_valid(entity)!=2)
		return HAM_IGNORED
		
	static pPlayer; pPlayer = get_pdata_cbase(entity, m_pPlayer,XO_WEAPON)
	
	if(!client_is_weapon_user(pPlayer, SH_L96A1)){
		
		return HAM_IGNORED
	}
	ExecuteHam(Ham_Item_Deploy, entity)
	set_pdata_float(pPlayer, m_flNextAttack, SALOME_PROJECTILE_DEPLOY_TIME ,XO_PLAYER)
	set_pdata_float(entity, m_flTimeWeaponIdle, SALOME_PROJECTILE_DEPLOY_TIME ,XO_WEAPON)
	set_pdata_int(entity, m_iClip ,min(SALOME_L96_CLIP_SIZE,get_pdata_int(entity, m_iClip, XO_WEAPON)), XO_WEAPON)
	return HAM_SUPERCEDE
}

public fw_WeaponPrimaryAttackPre(entity)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return HAM_IGNORED
	}
	
	if(pev_valid(entity)!=2)
		return HAM_IGNORED
		
	static pPlayer; pPlayer = get_pdata_cbase(entity, m_pPlayer,XO_WEAPON)
	if ( !is_user_alive(pPlayer)||sh_is_freezetime()) return HAM_IGNORED;
	if(!client_is_weapon_user(pPlayer, SH_L96A1)){
		
		return HAM_IGNORED
	}
	  

	static iClip, iPlaybackEvent
	iClip = get_pdata_int(entity, m_iClip, XO_WEAPON)
	if(iClip)
	{
		iPlaybackEvent = register_forward(FM_PlaybackEvent, "fm_PlaybackEventPre")
		
	}

	ExecuteHam(Ham_Weapon_PrimaryAttack, entity)
	if(!iClip){
		return HAM_SUPERCEDE
	}

	get_player_punch_angle(pPlayer,
								SALOME_L96_RECOIL,
								dummy_vector,
								g_Recoil[pPlayer])
								
	launch_bullet(pPlayer)
	g_L96_clip[pPlayer]=get_pdata_int(entity, m_iClip, XO_WEAPON)
	sh_set_id_custom_weapon_next_attack(pPlayer, SH_L96A1, get_gametime() + ((SALOME_PROJECTILE_SHOOT_PERIOD*2.0)/SALOME_PROJECTILE_ACCURACY_RECOVERY_SPEED))
	set_pdata_float(entity, m_flNextPrimaryAttack, SALOME_PROJECTILE_SHOOT_PERIOD ,XO_WEAPON)
	set_pdata_float(entity, m_flTimeWeaponIdle, SALOME_PROJECTILE_SHOOT_PERIOD ,XO_WEAPON)
	
	entity_get_vector(pPlayer, EV_VEC_punchangle, g_Recoil[pPlayer])
	native_playanim(pPlayer, SEQ_SHOOT1)
	
	unregister_forward(FM_PlaybackEvent, iPlaybackEvent)
	return HAM_SUPERCEDE
}

public fw_Weapon_PrimaryAttack_Post(Ent)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return
	}

	
	if(pev_valid(Ent)!=2)
		return
		
	static id; id = get_pdata_cbase(Ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(id, SH_L96A1)){
		
		return
	}

	static iClip;iClip = get_pdata_int(Ent, m_iClip, XO_WEAPON)
	if(iClip<=0){

		return
	}
	modulate_player_recoil(id,g_Recoil[id],
									SALOME_L96_RECOIL_STACK,
									SALOME_L96_MAX_RECOIL)
}

public bullet_post_launch_callback(Ent, id, Float:Velocity[3], &bool:modified_speed_flag){


if(!is_valid_ent(Ent)){

	return
}
static Float:Origin[3]

entity_get_vector(Ent,EV_VEC_origin, Origin)


static resume_zoom;

resume_zoom = get_pdata_bool(id,m_bResumeZoom,XO_PLAYER*4)


randomize_vector_using_last_player_weapon_attack(id,Velocity,((resume_zoom)?0.5:1.0)*(
										(get_user_curr_speed_ratio(id)*SALOME_PROJECTILE_SHOOT_RANDOMNESS)
													+
										SALOME_PROJECTILE_SHOOT_RANDOMNESS*0.5),
										sh_get_id_custom_weapon_next_attack(id, SH_L96A1),
										SALOME_PROJECTILE_SHOOT_PERIOD,
										my_weapon_ids:SALOME_WEAPON_CLASSID,
										false)




//bullet launch pos
entity_set_vector(Ent,EV_VEC_vuser1,Origin)

entity_set_float(Ent,EV_FL_fuser1,SALOME_REVERB_SHOT_DELAY)
entity_set_int(Ent,EV_INT_iuser1,0)



//the life
entity_set_float(Ent,EV_FL_fuser2, SALOME_PROJECTILE_LIFE)

sh_dec_id_custom_weapon_ammo_ammount(id, SH_L96A1)

trail(Ent,ORANGE,20,3,220)

modified_speed_flag = true

}
launch_bullet(id)
{

if(!client_is_weapon_user(id, SH_L96A1)){
		
	return
}

static func_id = -1;

if(func_id<0){

	func_id = get_func_id("bullet_post_launch_callback",PLUGIN_ID_HERE)
}

emit_sound(id, CHAN_WEAPON, SALOME_L96_SHOTSOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

launch_projectile_native(id,id,id,
	SALOME_PROJECTILE_SPEED,
	SALOME_PROJECTILE_PHYS_UPDATE_TIME,
	SALOME_PROJECTILE_CLASSNAME,
	"models/shell.mdl",
	"info_target",
	Float:{-2.0,-2.0,-2.0},
	Float:{2.0,2.0,2.0},
	4.0,
	5.0,
	true,
	SOLID_BBOX,
	MOVETYPE_TOSS,
	0,
	SALOME_PROJECTILE_GRAVITY_MULT*0.5,
	PLUGIN_ID_HERE,
	func_id)
}

public FwdTouchWorld( bull_et, World ) {

	if(!is_valid_ent(bull_et)) return

	static Float:origin[3]
	entity_get_vector(bull_et,EV_VEC_origin,origin);

	gun_shot_decal(origin,true,bull_et)
	
	if(!is_valid_ent(World)){
		
		remove_entity_safe(bull_et)
		return
	}
	
	static szClassname[32]
	entity_get_string(World,EV_SZ_classname,szClassname, charsmax(szClassname))
	if(equal(szClassname,"func_breakable")||(is_hostage_map&&(equal(szClassname,"hostage_entity")))){
		static Float:bullet_launch_pos[3]
				
		entity_get_vector(bull_et,EV_VEC_vuser1,bullet_launch_pos)

		new Float:damage = calculate_nuanced_projectile_damage(bull_et,
							bullet_launch_pos,
							SALOME_PROJECTILE_DAMAGE,
							SALOME_PROJECTILE_DAMAGE_FALLOFF_DIST,
							SALOME_PROJECTILE_SPEED)

		new owner=entity_get_edict(bull_et,EV_ENT_owner)
		ExecuteHamB(Ham_TakeDamage, World, bull_et, owner, damage, 0);

	}
	remove_entity_safe(bull_et)
}


public bullettttte_hit_fucker(pToucher,pTouched){

	
	if(!is_valid_ent(pToucher)){
		
		return PLUGIN_CONTINUE

	}

	
	if(!is_user_alive(pTouched)){

		return PLUGIN_CONTINUE

	}
	static oid
		
	oid = entity_get_edict(pToucher, EV_ENT_owner)

	if(!is_user_connected(oid)){
		

		return PLUGIN_CONTINUE


	}
	
	if(sh_clients_are_same_team(pTouched,oid)||(pTouched==oid)){

		return PLUGIN_CONTINUE

	}

	static Float:bullet_launch_pos[3],
		Float:origin[3],
		Float:damage,
		Float:falloff_coeff,
		Float:damage_index,
		Float:distance,
		my_hitpoint_enum:the_hitpoint,
		bool:headshot=false


	headshot = false;
	
	static Float:speed[3]

	entity_get_vector(pToucher, EV_VEC_vuser2, speed)

	damage_index = (max_macro(0.1,vector_length_3d(speed)/SALOME_PROJECTILE_SPEED))
	


	
				
	entity_get_vector(pToucher,EV_VEC_vuser1,bullet_launch_pos)


	damage = calculate_nuanced_projectile_damage(pToucher,
						bullet_launch_pos,
						SALOME_PROJECTILE_DAMAGE,
						SALOME_PROJECTILE_DAMAGE_FALLOFF_DIST,
						SALOME_PROJECTILE_SPEED,
						distance,
						falloff_coeff)





	the_hitpoint= get_projectile_hit_hitpoint(pToucher,
										pTouched,
										speed,
										cvar_val(num, pcvar_fake_headshots_allowed_here)>0,
										_,DEBUG)
	if(DEBUG){

		sh_chat_message(oid,gHeroID,"We hit them in the %s",hitpoint_names[the_hitpoint])

	}
	if(the_hitpoint==MY_HIT_HEAD){
		
		headshot=true;
		damage*=float(cvar_val(num, pcvar_dmg_headshot_mult));
	}
	static Float:the_period;
	the_period=(headshot?0.33:1.0);
	static Float:the_time;
	the_time=(headshot?float(cvar_val(num, pcvar_dmg_headshot_mult)):the_period)*10.0;
	

	damage *= damage_index


	static bool:they_are_in_godmode = false;


	they_are_in_godmode = my_get_user_godmode(pTouched)

	
	if((cvar_val(num, pcvar_armor_piercing)>0)&&they_are_in_godmode){


		static Float:damage_cut_portion = 0.0

		damage_cut_portion = (damage * cvar_val(float, pcvar_armor_piercing_pct))

		if(DEBUG){


			
			sh_chat_message(oid,gHeroID,"The bullet pierces godmode! %0.7f out of %0.7f damage absorbed, though",
																						damage_cut_portion,
																						damage)
		}

		my_set_user_godmode(pTouched)
		damage-=damage_cut_portion

	}

	entity_get_vector(pToucher,EV_VEC_origin,origin);

	static sh_extra_damage_result:the_extra_damage_result;
		
	the_extra_damage_result = sh_extra_damage(pTouched,oid,max_macro(1,floatround(damage)),
						the_hitpoint,
						_,SH_EXTRA_DMG_FLAG_STUN|SH_EXTRA_DMG_FLAG_hurt_sound,_,_,
						DMG_BULLET,
						SH_NEW_DMG_SUPER_BULLET,
						custom_dmg_id_l96,100);
						
	if((the_extra_damage_result>enum_zero)||(the_extra_damage_result ==SH_DMG_RESULT_DMG_KILLED_OPPONENT)){
			

		bleed_fx_for_projectile_funcs(pTouched,origin,headshot)

		if((the_extra_damage_result>enum_zero)){
		
			
			sh_screen_shake(pTouched,14.5,the_time/3.0,20.0)

			sh_set_stun(pTouched,the_time/3.0)
			unfade_screen_user(pTouched)
			set_velocity_from_origin(pTouched,origin,SALOME_PROJECTILE_KNOCKBACK-(SALOME_PROJECTILE_KNOCKBACK*(35.0*falloff_coeff)))
		}
	}
	


	
	if((cvar_val(num,pcvar_track_on_hit)>0)&&(get_id_fx_num(pTouched)!=RADIOACTIVE)){
			track_user(pTouched,oid,1,0.07,the_period,the_time,ORANGE,true)
	}
	
	sh_set_user_xp(oid,floatround(distance)*(headshot?
			cvar_val(num, pcvar_dmg_headshot_mult):1)*
			cvar_val(num, pcvar_xp_distance_mult),true);
	new random_number=generate_int(0,num_detected_poems-1)
	
	if(!is_user_bot(pTouched)){
		send_poem_function(pTouched, poem_idx:random_number);
	}
	remove_entity_safe(pToucher)
	return PLUGIN_CONTINUE
}

public plugin_precache()
{

engfunc(EngFunc_PrecacheModel,"models/shell.mdl")
//engfunc(EngFunc_PrecacheModel,"models/grenade.mdl")
engfunc(EngFunc_PrecacheSound, SALOME_L96_SHOTSOUND)
engfunc(EngFunc_PrecacheSound, SALOME_L96_SHOTSOUND_REVERB)
//engfunc(EngFunc_PrecacheSound, SALOME_L96_WALLHIT_SOUND)

}
public fm_PlaybackEventPre(flags, 
							invoker, 
							eventid, 
							Float:delay, 
							Float:origin[3], 
							Float:angles[3], 
							Float:fparam1, 
							Float:fparam2, 
							iParam1, 
							iParam2, 
							bParam1, 
							bParam2)
{


	if(!anyone_has_weapon(SH_L96A1)){
		
		return FMRES_IGNORED	
	}

	if (!is_user_alive(invoker))
		return FMRES_IGNORED	
	
	if(!client_is_weapon_user(invoker, SH_L96A1)){
		return FMRES_IGNORED
	}
	
	return FMRES_SUPERCEDE
}