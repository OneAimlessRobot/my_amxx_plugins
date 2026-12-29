#define I_WANT_CONSTANTS
#define I_WANT_QUICK_CHECKS
#define I_WANT_MISC_FUNCS
#define I_WANT_MISC_FUNCS_4
#define I_WANT_MISC_FUNCS_3
#define I_WANT_MATH_FUNCS
#define I_WANT_PDATA_ALIASES
#define I_WANT_ENTITY_VECTORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_BASIC_MACROS
#include "../my_include/superheromod.inc"
#include "tranq_gun_inc/sh_larissa_get_set.inc"
#include "bleed_knife_inc/sh_bknife_fx.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "sh_aux_stuff/sh_pokemon_dmg_framework.inc"
#include "tranq_gun_inc/sh_tranq_fx.inc"
#include "tranq_gun_inc/sh_tranq_funcs.inc"
#include "../my_include/auxiliar_stuff.inc"
#include "special_fx_inc/sh_gatling_special_fx.inc"

#define PLUGIN "Superhero larissa tranq funcs"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


#define SILENT_TRANQS_SFX  "shmod/larissa/silent_tranq/mga_soccom_pistol_sound.wav"
#define UNSILENT_TRANQS_SFX  "shmod/larissa/silent_tranq/makarob.wav"



#define DART_CLASSNAME "tranq_dart"
enum{
    seq_idle=0,
    seq_idle_leftempty,
    seq_shoot_left1,
    seq_shoot_left2,
    seq_shoot_left3,
    seq_shoot_left4,
    seq_shoot_left5,
    seq_shoot_leftlast,
    seq_shoot_right1,
    seq_shoot_right2,
    seq_shoot_right3,
    seq_shoot_right4,
    seq_shoot_right5,
    seq_shoot_rightlast,
    seq_reload,
    seq_draw
}


new const DEBUG = 0
new const PUNCH_ANGLE_DEBUG = 0


#define DART_DAMAGE 20.0
#define DART_DAMAGE_UNSIL 35.0

#define DART_DAMAGE_FALLOFF_DIST 2500.0
#define DART_DAMAGE_FALLOFF_DIST_UNSIL 5500.0


#define DART_SPEED_SIL 1500.0
#define DART_SPEED_UNSIL 2500.0

#define DART_SHOOT_PERIOD ((def_ELITE_fire_period)*1.2)
#define DART_DEPLOY_TIME 1.25



#define DART_GRAVITY_MULT 0.34
#define DART_GRAVITY_MULT_UNSIL 0.1


#define DART_PROJECTILE_KNOCKBACK 75.0

#define DART_PHYS_UPDATE_TIME 0.05

#define DART_MASS 1.0
#define DART_CAR 0.15146
#define DART_CAR_UNSIL 0.0958
#define DART_DIAMETER_SIL 2.0
#define DART_DIAMETER_UNSIL 1.0
#define DART_DIAMETER (dart_is_sil?DART_DIAMETER_SIL:DART_DIAMETER_UNSIL)
#define DART_AREA ((DART_DIAMETER*DART_DIAMETER)*M_PI)
#define TRANQ_AIR_RESISTANCE 0.125
#define DART_DRAG_CONST (DART_AREA*(dart_is_sil?(DART_CAR):DART_CAR_UNSIL)*TRANQ_AIR_RESISTANCE)


#define DART_PISTOL_MAX_RECOIL 3.0

#define DART_PISTOL_RECOIL 0.2
#define DART_PISTOL_RECOIL_UNSIL 0.7

#define DART_PISTOL_RECOIL_STACK 1.2
#define DART_PISTOL_RECOIL_STACK_UNSIL 1.5


#define DART_SHOOT_RANDOMNESS 0.23
#define DART_ACCURACY_RECOVERY_SPEED 1.1

#define DART_PISTOL_CLIP_SIZE 8


new Float:g_Recoil[SH_MAXSLOTS+1][3]
new trigger_is_down_mask = 0
new trigger_was_down_mask = 0
new silencer_mode_mask = 0
new mode_selector_is_down_mask = 0
new mode_selector_was_down_mask = 0
new g_Tranq_Clip[SH_MAXSLOTS+1]

new pcvar_fake_headshots_allowed_here

new wpn_name_for_future_lookup[50]
new super_dart_weapon_id
new dmg_source_name_short_super_dart[SAFE_BUFFER_SIZE+1]="super_dart"
new dmg_source_name_log_super_dart[SAFE_BUFFER_SIZE+1]="super_dart"

new dart_weapon_id
new dmg_source_name_short_dart[SAFE_BUFFER_SIZE+1]="dart"
new dmg_source_name_log_dart[SAFE_BUFFER_SIZE+1]="dart"

static Float:def_ELITE_fire_period

public plugin_init(){


	register_plugin(PLUGIN, VERSION, AUTHOR);
	

	register_forward(FM_CmdStart, "CmdStart");

	wlt_get_def_name(my_weapon_ids:DART_GUN_WEAPON_CLASSID,wpn_name_for_future_lookup,charsmax(wpn_name_for_future_lookup))
	
	def_ELITE_fire_period = wlt_get_def_prim_atk_delay(my_weapon_ids:DART_GUN_WEAPON_CLASSID)
	
	RegisterHam(Ham_Item_Deploy,wpn_name_for_future_lookup, "fw_ItemDeployPre",_,true)
	RegisterHam(Ham_Weapon_PrimaryAttack,wpn_name_for_future_lookup, "fw_WeaponPrimaryAttackPre",_,true)
	RegisterHam(Ham_Weapon_PrimaryAttack,wpn_name_for_future_lookup, "fw_Weapon_PrimaryAttack_Post", 1,true)
	
	RegisterHam(Ham_Item_PostFrame,wpn_name_for_future_lookup, "fw_Item_PostFrame",_,true)

	RegisterHam(Ham_Weapon_Reload,wpn_name_for_future_lookup, "fw_WeaponReloadPre",_,true)
	RegisterHam(Ham_Weapon_Reload,wpn_name_for_future_lookup, "fw_Weapon_Reload_Post", 1,true)
	
	register_custom_touchable(DART_CLASSNAME,"chorazy_II_toumpaeeeehm",player_vector,1)

	pcvar_fake_headshots_allowed_here = create_cvar("larissa_fake_headshots_allowed_here", "1")

	register_entity_as_wall_touchable(DART_CLASSNAME,"FwdTouchWorld")

	register_think(DART_CLASSNAME, "tranque_thinque")

	init_gravity_pcvar()


}
public plugin_natives(){
	register_native("tranq_set_user_tranq","_tranq_set_user_tranq");


}
public _tranq_set_user_tranq(iPlugin,iParams){
	
	new id = get_param(1),
		bool:value = bool:get_param(2),
		start_ammo = get_param(3)

	sh_set_id_custom_weapon_ammo_ammount(id, SH_TRANQ_DART_GUN)
	sh_assign_id_custom_weapon_bit(id, SH_TRANQ_DART_GUN, value);
	if(value){

		
		sh_set_id_custom_weapon_ammo_ammount(id, SH_TRANQ_DART_GUN, max_macro(1,start_ammo))
		sh_give_weapon(id, DART_GUN_WEAPON_CLASSID,true)
	
		new weapon_id=get_weapon_ent_of_player(id,DART_GUN_WEAPON_CLASSID)
		if(is_valid_ent(weapon_id)){
			
			set_pdata_int(weapon_id, m_iClip, DART_PISTOL_CLIP_SIZE, XO_WEAPON);
			cs_set_user_bpammo(id, DART_GUN_WEAPON_CLASSID,sh_get_id_custom_weapon_ammo_ammount(id, SH_TRANQ_DART_GUN)-DART_PISTOL_CLIP_SIZE);
		}
	}
	else{
		if ( is_user_alive(id) ) {
			sh_drop_weapon(id, DART_GUN_WEAPON_CLASSID, true)
		}
	}

}

public sh_round_new(){

	remove_entity_name(DART_CLASSNAME)
}


public plugin_cfg(){

	gHeroID = larissa_get_hero_id()

	super_dart_weapon_id=sh_log_custom_damage_source(
								-1,
								dmg_source_name_short_super_dart,
								dmg_source_name_log_super_dart,
								0)


	dart_weapon_id=sh_log_custom_damage_source(
								-1,
								dmg_source_name_short_dart,
								dmg_source_name_log_dart,
								0)

	
}
public FwdTouchWorld( dirt, World ) {

	if(!is_valid_ent(dirt)) return

	static Float:origin[3]
	entity_get_vector(dirt,EV_VEC_origin,origin);
	
	static is_sil;

	is_sil = entity_get_int(dirt, EV_INT_iuser2)
	if(is_sil){
		emit_sound(dirt, CHAN_WEAPON, GLASS_BREAK_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		make_sparks(origin);
		gun_shot_decal(origin);
	}
	else{

		gun_shot_decal(origin,true,dirt);

	}
	remove_entity_safe(dirt)
}
public tranque_thinque(ent){


	if (!is_valid_ent(ent)) return

	new owner=entity_get_edict(ent, EV_ENT_owner)

	if(!is_user_connected(owner)){

		remove_entity_safe(ent)
		return
	}


	static dart_is_sil;
	dart_is_sil =entity_get_int(ent,EV_INT_iuser2)

	orient_entity_with_move_vector(ent, EV_VEC_vuser2)


	projectile_air_drag_update_speed(ent,DART_DRAG_CONST,dart_is_sil?(DART_GRAVITY_MULT):DART_GRAVITY_MULT_UNSIL,DART_PHYS_UPDATE_TIME)


	entity_set_float( ent, EV_FL_nextthink, floatadd(get_gametime( ) ,DART_PHYS_UPDATE_TIME));

}

public CmdStart(id, uc_handle)
{

	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return FMRES_IGNORED
	}

	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}

	if (!client_is_weapon_user(id, SH_TRANQ_DART_GUN)) return FMRES_IGNORED;

	
	Assign_BitVar(mode_selector_was_down_mask, id,Get_BitVar(mode_selector_is_down_mask, id));
	
	Assign_BitVar(trigger_was_down_mask, id,Get_BitVar(trigger_is_down_mask, id));

	static button;
	
	button = get_uc(uc_handle, UC_Buttons);
	
	Assign_BitVar(mode_selector_is_down_mask, id,(button & IN_ATTACK2));
	
	Assign_BitVar(trigger_is_down_mask, id,(button & IN_ATTACK))

	static weapon;
	weapon = get_user_weapon(id);

	if(weapon==DART_GUN_WEAPON_CLASSID){
		if(Get_BitVar(trigger_is_down_mask, id))
		{

			button &= ~IN_ATTACK;
			if(Get_BitVar(trigger_was_down_mask, id)||(sh_get_id_custom_weapon_ammo_ammount(id, SH_TRANQ_DART_GUN)<=0)){
				set_uc(uc_handle, UC_Buttons, button);
				return FMRES_SUPERCEDE
			}

		}

		if(Get_BitVar(mode_selector_is_down_mask, id)){
			
			button &= ~IN_ATTACK2;
			if(!Get_BitVar(mode_selector_was_down_mask,id)){
				set_uc(uc_handle, UC_Buttons, button);
				Assign_BitVar(silencer_mode_mask,id,!Get_BitVar(silencer_mode_mask, id))

				if(!is_user_bot(id)){
					client_print(id,print_center,"Tranquilizer guns: %s",Get_BitVar(silencer_mode_mask, id)?"Silencer on":"Silencer off")
				}
				emit_sound( id, CHAN_WEAPON,GENERIC_WEAPON_MODE_CHANGE,VOL_NORM, ATTN_NORM, 0, PITCH_NORM )

			}
		}
	}

	return FMRES_IGNORED;
}

public fw_Item_PostFrame(ent)
{


	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return HAM_IGNORED
	}

	new validity=pev_valid(ent);
	if(validity!=2){

		return HAM_IGNORED

	}
	static id; id = get_pdata_cbase(ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(id, SH_TRANQ_DART_GUN)){

		return HAM_IGNORED;
	}
	static Float:flNextAttack; flNextAttack = get_pdata_float(id, m_flNextAttack, XO_PLAYER)
	static bpammo; bpammo = cs_get_user_bpammo(id, DART_GUN_WEAPON_CLASSID)

	static iClip; iClip = get_pdata_int(ent, m_iClip, XO_WEAPON)
	static fInReload; fInReload = get_pdata_int(ent, m_fInReload, XO_WEAPON)

	if(fInReload && flNextAttack <= 0.0)
	{
		static temp1
		temp1 = min(DART_PISTOL_CLIP_SIZE - iClip, bpammo)

		set_pdata_int(ent, m_iClip, iClip + temp1, XO_WEAPON)
		cs_set_user_bpammo(id, DART_GUN_WEAPON_CLASSID, bpammo - temp1)

		set_pdata_int(ent, m_fInReload, 0, XO_WEAPON)

		fInReload = 0
	}

	return HAM_IGNORED
}

public fw_WeaponReloadPre(entity)
{


	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return HAM_IGNORED
	}

	if(pev_valid(entity)!=2){
		return HAM_IGNORED
	}

	static pPlayer; pPlayer = get_pdata_cbase(entity, m_pPlayer,XO_WEAPON)

	if(!client_is_weapon_user(pPlayer, SH_TRANQ_DART_GUN)){

		return HAM_IGNORED
	}
	g_Tranq_Clip[pPlayer] = -1

	static BPAmmo; BPAmmo = cs_get_user_bpammo(pPlayer, DART_GUN_WEAPON_CLASSID)
	static iClip; iClip = get_pdata_int(entity, m_iClip, XO_WEAPON)

	if(BPAmmo <= 0){
		return HAM_SUPERCEDE
	}
	if(iClip >= DART_PISTOL_CLIP_SIZE){
		return HAM_SUPERCEDE
	}
	g_Tranq_Clip[pPlayer] = iClip
	return HAM_HANDLED
}
public fw_Weapon_Reload_Post(ent)
{
	if(pev_valid(ent)!=2){
		return HAM_IGNORED
	}
	static id; id = get_pdata_cbase(ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(id, SH_TRANQ_DART_GUN)){

		return HAM_IGNORED
	}

	if(g_Tranq_Clip[id] == -1)
		return HAM_IGNORED

	
	set_pdata_int(ent, m_iClip, g_Tranq_Clip[id], XO_WEAPON)
	set_pdata_int(ent, m_fInReload, 1, XO_WEAPON);
	
	return HAM_IGNORED
}
public fw_ItemDeployPre(entity)
{


	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return HAM_IGNORED
	}

	if(pev_valid(entity)!=2){
		return HAM_IGNORED
	}
	static pPlayer; pPlayer =get_pdata_cbase(entity, m_pPlayer,XO_WEAPON)

	if(!client_is_weapon_user(pPlayer, SH_TRANQ_DART_GUN)){
		return HAM_IGNORED
	}
	ExecuteHam(Ham_Item_Deploy, entity)
	set_pdata_float(entity, m_flNextPrimaryAttack, DART_DEPLOY_TIME ,XO_WEAPON)
	set_pdata_float(entity, m_flTimeWeaponIdle, DART_DEPLOY_TIME ,XO_WEAPON)
	set_pdata_int(entity, m_iClip,min(DART_PISTOL_CLIP_SIZE,get_pdata_int(entity, m_iClip, XO_WEAPON)), XO_WEAPON)
	return HAM_SUPERCEDE
}


public fw_WeaponPrimaryAttackPre(entity)
{


	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return HAM_IGNORED
	}

	if(pev_valid(entity)!=2){
		return HAM_IGNORED
	}
	static pPlayer; pPlayer = get_pdata_cbase(entity, m_pPlayer,XO_WEAPON)

	if ( !is_user_alive(pPlayer)||sh_is_freezetime()) return HAM_IGNORED;
	if(!client_is_weapon_user(pPlayer, SH_TRANQ_DART_GUN)){
		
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
								Get_BitVar(silencer_mode_mask,pPlayer)
									?
								DART_PISTOL_RECOIL
									:
								DART_PISTOL_RECOIL_UNSIL,
								dummy_vector,
								g_Recoil[pPlayer],
								_,
								PUNCH_ANGLE_DEBUG>0)

	launch_dart(pPlayer)
	g_Tranq_Clip[pPlayer]=get_pdata_int(entity, m_iClip, XO_WEAPON)
	
	sh_set_id_custom_weapon_next_attack(pPlayer, SH_TRANQ_DART_GUN, get_gametime() + ((DART_SHOOT_PERIOD*2.0)/DART_ACCURACY_RECOVERY_SPEED))
	set_pdata_float(entity, m_flNextPrimaryAttack, DART_SHOOT_PERIOD ,XO_WEAPON)
	set_pdata_float(entity, m_flTimeWeaponIdle, DART_SHOOT_PERIOD ,XO_WEAPON)


	native_playanim(pPlayer, generate_int(seq_shoot_left1,seq_shoot_rightlast))
	unregister_forward(FM_PlaybackEvent, iPlaybackEvent)

	return HAM_SUPERCEDE
}

public fw_Weapon_PrimaryAttack_Post(Ent)
{


	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return
	}

	if(pev_valid(Ent)!=2){
		return
	}

	static id; id = get_pdata_cbase(Ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(id, SH_TRANQ_DART_GUN)){
		return;
	}

	static iClip;iClip = get_pdata_int(Ent, m_iClip, XO_WEAPON)
	if(iClip<=0){

		return
	}
	modulate_player_recoil(id,g_Recoil[id],
									Get_BitVar(silencer_mode_mask,id)
												?
									DART_PISTOL_RECOIL_STACK
												:
									DART_PISTOL_RECOIL_STACK_UNSIL,
									DART_PISTOL_MAX_RECOIL,
									PUNCH_ANGLE_DEBUG>0)
	

}
launch_dart(id)
{
	if(!client_is_weapon_user(id, SH_TRANQ_DART_GUN)){

		return
	}
	static Float:Origin[3], Float:Velocity[3], Float:vAngle[3], Ent

	entity_get_vector(id, EV_VEC_origin , Origin)
	entity_get_vector(id, EV_VEC_v_angle, vAngle)


	Ent = create_entity("info_target")

	if (!Ent) return

	entity_set_string(Ent, EV_SZ_classname, DART_CLASSNAME)
	engfunc(EngFunc_SetModel,Ent, "models/shell.mdl")

	static Float:MinBox[3] = {-1.0, -1.0, -1.0},
		Float:MaxBox[3] = {1.0, 1.0, 1.0}
	

	entity_set_origin(Ent, Origin)
	entity_set_vector(Ent, EV_VEC_angles, vAngle)

	entity_set_int(Ent, EV_INT_effects, EF_MUZZLEFLASH)
	entity_set_int(Ent, EV_INT_solid, SOLID_BBOX)
	entity_set_int(Ent, EV_INT_movetype, (MOVETYPE_TOSS))
	engfunc(EngFunc_SetSize,Ent, MinBox,MaxBox)

	entity_set_float(Ent,EV_FL_gravity, Get_BitVar(silencer_mode_mask,id)?(DART_GRAVITY_MULT):(DART_GRAVITY_MULT_UNSIL))

	entity_set_edict(Ent, EV_ENT_owner, id)

	my_velocity_by_aim(id, Get_BitVar(silencer_mode_mask,id)?(DART_SPEED_SIL):DART_SPEED_UNSIL , Velocity)


	randomize_vector_using_last_player_weapon_attack(id,Velocity,
												(get_user_curr_speed_ratio(id)*DART_SHOOT_RANDOMNESS)
															+
												DART_SHOOT_RANDOMNESS*0.5,
												sh_get_id_custom_weapon_next_attack(id, SH_TRANQ_DART_GUN),
												DART_SHOOT_PERIOD,
												my_weapon_ids:DART_GUN_WEAPON_CLASSID,
												false,PUNCH_ANGLE_DEBUG>0)
	
	entity_set_vector(Ent, EV_VEC_velocity ,Velocity)

	sh_dec_id_custom_weapon_ammo_ammount(id, SH_TRANQ_DART_GUN)

	new bool:dart_hurts=false;
	if(larissa_get_is_max_points(id)){
		dart_hurts=true
		//dart will cause damage on top of sleeping
		entity_set_int(Ent,EV_INT_iuser1,dart_hurts)

		//dart launch pos is stored here
		entity_set_vector(Ent,EV_VEC_vuser1,Origin)

	}
	//dart can be silence shot or not
	entity_set_int(Ent,EV_INT_iuser2,Get_BitVar(silencer_mode_mask,id))
	

	emit_sound(id, CHAN_WEAPON, Get_BitVar(silencer_mode_mask,id)?(SILENT_TRANQS_SFX):UNSILENT_TRANQS_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)


	trail(Ent,dart_hurts?RED:WHITE,3,2)

	entity_set_float( Ent, EV_FL_nextthink, floatadd(get_gametime( ) ,DART_PHYS_UPDATE_TIME));
}


public chorazy_II_toumpaeeeehm(pToucher, pTouched)
{

	if(!is_valid_ent(pToucher)){
		
		return PLUGIN_CONTINUE
	
	}

	if(!is_user_alive(pTouched))
	{

		return PLUGIN_CONTINUE
	
	}
	static oid;
	oid = entity_get_edict(pToucher, EV_ENT_owner)
	

	if(sh_clients_are_same_team(pTouched,oid)||(pTouched==oid)){

		return PLUGIN_CONTINUE
	}

	
	
	static dart_is_sil,
		dart_hurts,
		Float:bullet_launch_pos[3],
		Float:origin[3],
		Float:velocity[3],
		Float:damage,
		Float:falloff_coeff,
		Float:distance,
		my_hitpoint_enum:the_hitpoint,
		bool:headshot=false


	headshot = false;

	dart_hurts = entity_get_int(pToucher,EV_INT_iuser1)
				
	
	dart_is_sil = entity_get_int(pToucher,EV_INT_iuser2)

	entity_get_vector(pToucher,EV_VEC_vuser2,velocity)


	
	the_hitpoint= get_projectile_hit_hitpoint(pToucher,
										pTouched,
										velocity,
										cvar_val(num, pcvar_fake_headshots_allowed_here)>0
										,_,DEBUG,origin)
	
	if(dart_hurts||!dart_is_sil){
		


		entity_get_vector(pToucher,EV_VEC_vuser1,bullet_launch_pos)

		damage = calculate_nuanced_projectile_damage(pToucher,
							bullet_launch_pos,
							dart_is_sil?(DART_DAMAGE):DART_DAMAGE_UNSIL,
							dart_is_sil?(DART_DAMAGE_FALLOFF_DIST):DART_DAMAGE_FALLOFF_DIST_UNSIL,
							dart_is_sil?(DART_SPEED_SIL):DART_SPEED_UNSIL,
							distance,
							falloff_coeff)

		if(the_hitpoint==MY_HIT_HEAD){

			headshot=true;
			damage*=4.0;
		}
		static sh_extra_damage_result:the_extra_damage_result;
		
		the_extra_damage_result = sh_extra_damage(pTouched,oid,floatround(damage),
					the_hitpoint,
					_,SH_EXTRA_DMG_FLAG_STUN|SH_EXTRA_DMG_FLAG_hurt_sound,_,_,_,
					SH_NEW_DMG_SUPER_BULLET,
					dart_hurts?super_dart_weapon_id:dart_weapon_id)
					
		
		if((the_extra_damage_result>enum_zero)||(the_extra_damage_result ==SH_DMG_RESULT_DMG_KILLED_OPPONENT)){
			
			bleed_fx_for_projectile_funcs(pTouched,origin,headshot,DEBUG>0,dart_hurts?3:1,dart_hurts?2:1,the_hitpoint)

			if((the_extra_damage_result>enum_zero)&&!dart_is_sil){
			
				set_velocity_from_origin(pTouched,origin,DART_PROJECTILE_KNOCKBACK-(DART_PROJECTILE_KNOCKBACK*(0.35*falloff_coeff)))
				
				
			}

			if(dart_hurts&&sh_get_user_has_hero(oid,gHeroID)){

				sh_effect_user_direct(oid,oid,5.0,gHeroID,COCAINE)
			}

			if(!dart_is_sil){

				static stages_to_apply = 1;


				stages_to_apply = 1

				if(the_hitpoint==MY_HIT_HEAD){

					stages_to_apply++

				}

				static bool:stat_applied = false

				stat_applied = sh_apply_staged_stat_boost(pTouched,oid,STAT_DEFENSE_MULT,stages_to_apply,false)

				if(!stat_applied){

					sh_apply_staged_stat_boost(oid,oid, STAT_ATTACK_MULT,stages_to_apply,true)
					//sh_bleed_user(pTouched,oid, BLEED_BRIEF_CUT,gHeroID)

				}
			}
		}

	}
	if(dart_is_sil){
	
		static stages_to_apply = 1;


		stages_to_apply = 1

		if(the_hitpoint==MY_HIT_HEAD){

			stages_to_apply++

		}

		static bool:stat_applied = false

		stat_applied = sh_apply_staged_stat_boost(pTouched,oid, STAT_ATTACK_MULT,stages_to_apply,false)

		if(!stat_applied){

			sh_apply_staged_stat_boost(oid,oid, STAT_ATTACK_MULT,stages_to_apply,true)
			sh_sleep_user(pTouched,oid,6.0,_,_,gHeroID)

		}
	}
	
	
	remove_entity_safe(pToucher)

	return PLUGIN_CONTINUE
}
public plugin_precache()
{

	engfunc(EngFunc_PrecacheModel,"models/shell.mdl")
	engfunc(EngFunc_PrecacheSound, GLASS_BREAK_SFX)
	engfunc(EngFunc_PrecacheSound, SILENT_TRANQS_SFX)
	engfunc(EngFunc_PrecacheSound, UNSILENT_TRANQS_SFX)
	engfunc(EngFunc_PrecacheSound, GENERIC_WEAPON_MODE_CHANGE)
	
	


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


	if(!anyone_has_weapon(SH_TRANQ_DART_GUN)){
		
		return FMRES_IGNORED
	}

	if (!is_user_alive(invoker))
		return FMRES_IGNORED	
	
	if(!client_is_weapon_user(invoker, SH_TRANQ_DART_GUN)){
		return FMRES_IGNORED
	}
	
	return FMRES_SUPERCEDE
}