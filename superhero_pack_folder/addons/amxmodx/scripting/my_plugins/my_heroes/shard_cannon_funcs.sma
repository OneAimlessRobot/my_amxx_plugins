#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_CUSTOM_WEAPONS
#define I_WANT_PDATA_ALIASES
#define I_WANT_MATH_FUNCS
#include "../my_include/superheromod.inc"
#include "colt_inc/sh_shard_cannon.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"




#define Shard_Cannon_Sound  "weapons/shard_cannon-1.wav"

#define PLUGIN "Superhero adriano shard_cannon"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"



#define SHARD_CANNON_DAMAGE 62 // 122 for Zombie

#define SHARD_CANNON_CLIP 6
#define SHARD_CANNON_BPAMMO 80

#define SHARD_CANNON_SPEED 0.75

#define SHARD_CANNON_MODEL_V "models/shmod/adriano/shard_cannon/v_shard_cannon.mdl"
#define SHARD_CANNON_MODEL_P "models/shmod/adriano/shard_cannon/p_shard_cannon.mdl"
#define SHARD_CANNON_MODEL_W "models/shmod/adriano/shard_cannon/w_shard_cannon.mdl"


enum
{
	ANIME_IDLE = 0,
	ANIME_SHOOT,
	ANIME_SHOOT2,
	ANIME_SHOOT3,
	ANIME_SHOOT4,
	ANIME_SHOOT5,
	ANIM_INSERT,
	ANIM_AFTER_RELOAD,
	ANIM_START_RELOAD,
	ANIM_DRAW
}

enum
{
	EVENT_NONE = 0,
	EVENT_ATTACK1,
	EVENT_ATTACK2,
	EVENT_RELOAD
}


#define SHARD_CANNON_SECRETCODE 24062015
#define OLD_W_MODEL "models/w_deagle.mdl"
#define OLD_EVENT "events/deagle.sc"

// Main Vars
new g_Old_Weapon[33], Float:g_ShootDelay[33], Float:g_Recoil[33]
new g_Event_MS, g_SmokePuff_Id
new g_MsgCurWeapon
new wpn_name_for_future_lookup[50],
	wpn_events_file_for_future_lookup[50]

new weapon_secret_code = SHARD_CANNON_SECRETCODE

public plugin_init() 
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	
	register_event("CurWeapon", "Event_CurWeapon", "be", "1=1")
	
	register_forward(FM_SetModel, "fw_SetModel")
	register_forward(FM_CmdStart, "fw_CmdStart")
	register_forward(FM_UpdateClientData, "fw_UpdateClientData_Post", 1)	
	register_forward(FM_PlaybackEvent, "fw_PlaybackEvent")	
	
	
	RegisterHam(Ham_TraceAttack, "worldspawn", "fw_TraceAttack_World",_,true)
	RegisterHam(Ham_TraceAttack, "player", "fw_TraceAttack_Player",_,true)
	
	
	wlt_get_def_name(my_weapon_ids:CSW_SHARD_CANNON,wpn_name_for_future_lookup,charsmax(wpn_name_for_future_lookup))
	RegisterHam(Ham_Item_Deploy, wpn_name_for_future_lookup, "fw_Item_Deploy_Post", 1,true)
	RegisterHam(Ham_Item_AddToPlayer,  wpn_name_for_future_lookup, "fw_Item_AddToPlayer_Post", 1,true)
	RegisterHam(Ham_Weapon_Reload,  wpn_name_for_future_lookup, "fw_Weapon_Reload",_,true)
	RegisterHam(Ham_Item_PostFrame,  wpn_name_for_future_lookup, "fw_Item_PostFrame",_,true)
	RegisterHam(Ham_Weapon_PrimaryAttack,  wpn_name_for_future_lookup, "fw_Weapon_PrimaryAttack",_,true)
	RegisterHam(Ham_Weapon_PrimaryAttack,  wpn_name_for_future_lookup, "fw_Weapon_PrimaryAttack_Post", 1,true)
	
	weapon_secret_code = allocate_weapon_secret_code()

	g_MsgCurWeapon = get_user_msgid("CurWeapon")
	
}


public plugin_natives(){
	
	

	register_native("shard_cannon_set_shard_cannon","_shard_cannon_set_shard_cannon");
	register_native("shard_cannon_unset_shard_cannon","_shard_cannon_unset_shard_cannon");
	
	
}
public plugin_precache()
{
	precache_model(SHARD_CANNON_MODEL_V)
	precache_model(SHARD_CANNON_MODEL_P)
	precache_model(SHARD_CANNON_MODEL_W)
	
	engfunc(EngFunc_PrecacheSound, Shard_Cannon_Sound)

	
	wlt_get_events_file(my_weapon_ids:CSW_SHARD_CANNON, wpn_events_file_for_future_lookup, charsmax(wpn_events_file_for_future_lookup));


	register_forward(FM_PrecacheEvent, "fw_PrecacheEvent_Post", 1)	
	
	g_SmokePuff_Id = engfunc(EngFunc_PrecacheModel, "sprites/wall_puff1.spr")	
}

public fw_PrecacheEvent_Post(type, const name[])
{
	if(equal(wpn_events_file_for_future_lookup, name))
		g_Event_MS = get_orig_retval()
}


public _shard_cannon_set_shard_cannon(iPlugins,iParams){
	new id=get_param(1);
	Get_Shard_Cannon(id)
}
public _shard_cannon_unset_shard_cannon(iPlugins,iParams){
	new id=get_param(1);

	Remove_Shard_Cannon(id)
}

public Get_Shard_Cannon(id)
{
	Remove_Shard_Cannon(id)
	
	sh_assign_id_custom_weapon_bit(id, SH_SHARD_CANNON, true)
	
	sh_give_weapon(id,  CSW_SHARD_CANNON)
	cs_set_user_bpammo(id, CSW_SHARD_CANNON, SHARD_CANNON_BPAMMO)
	
	static Ent; Ent = get_weapon_ent_of_player(id, CSW_SHARD_CANNON)
	if(pev_valid(Ent)) cs_set_weapon_ammo(Ent, SHARD_CANNON_CLIP)
	
	engfunc(EngFunc_MessageBegin, MSG_ONE_UNRELIABLE, g_MsgCurWeapon, {0, 0, 0}, id)
	write_byte(1)
	write_byte(CSW_SHARD_CANNON)
	write_byte(SHARD_CANNON_CLIP)
	message_end()
}

public Remove_Shard_Cannon(id)
{
	sh_assign_id_custom_weapon_bit(id, SH_SHARD_CANNON, false)
}

public Event_CurWeapon(id)
{
	
	static CSWID; CSWID = read_data(2)
	
	if((CSWID == CSW_SHARD_CANNON && g_Old_Weapon[id] == CSW_SHARD_CANNON) && sh_get_id_custom_weapon_bit(id, SH_SHARD_CANNON)) 
	{
		static Ent; Ent = get_weapon_ent_of_player(id, CSW_SHARD_CANNON)
		if(pev_valid(Ent)!=PDATA_SAFE)
		{
			g_Old_Weapon[id] = get_user_weapon(id)
			return
		}
		
		if(cs_get_user_zoom(id) == 1)
		{
			set_pev(id, pev_viewmodel2, SHARD_CANNON_MODEL_V)
		} else if(cs_get_user_zoom(id) == 2 || cs_get_user_zoom(id) == 3) {
			set_pev(id, pev_viewmodel2, "")
		}
		
		//static Float:TargetTime; TargetTime = get_pdata_float(Ent, 46, 4) * SPEED
		
		//set_pdata_float(Ent, 46, TargetTime, 4)
		//set_pdata_float(id, 83, TargetTime, 5)
	}
	
	g_Old_Weapon[id] = get_user_weapon(id)
}

public fw_SetModel(entity, model[])
{
	
	ent_check(entity,FMRES_IGNORED)
	
	static Classname[64]
	pev(entity, pev_classname, Classname, sizeof(Classname))
	
	if(!equal(Classname, "weaponbox"))
		return FMRES_IGNORED
	
	static id
	id = pev(entity, pev_owner)
	
	if(equal(model, OLD_W_MODEL))
	{
		static weapon
		weapon = get_weapon_ent_of_player(id, CSW_SHARD_CANNON)
		
		
		ent_check(weapon,FMRES_IGNORED)
		
		if(sh_get_id_custom_weapon_bit(id, SH_SHARD_CANNON))
		{
			set_pev(weapon, pev_impulse, weapon_secret_code)
			engfunc(EngFunc_SetModel, entity, SHARD_CANNON_MODEL_W)
			
			Remove_Shard_Cannon(id)
			
			return FMRES_SUPERCEDE
		}
	}

	return FMRES_IGNORED;
}

public fw_CmdStart(id, uc_handle, seed)
{

	if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){
		
		return FMRES_IGNORED

	}

	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(id)){
		return FMRES_IGNORED
	}
	if((get_user_weapon(id) != CSW_SHARD_CANNON) || !sh_get_id_custom_weapon_bit(id, SH_SHARD_CANNON)){
		return FMRES_IGNORED
	}
	static iEnt; iEnt = get_weapon_ent_of_player(id, get_user_weapon(id))
	static PressButton; PressButton = get_uc(uc_handle, UC_Buttons)
	
	if(PressButton & IN_ATTACK)
	{
		PressButton &= ~IN_ATTACK
		set_uc(uc_handle, UC_Buttons, PressButton)
		
		if(cs_get_weapon_ammo(iEnt) <= 0)
			return FMRES_IGNORED
		
		if(get_gametime() - SHARD_CANNON_SPEED > g_ShootDelay[id])
		{
			cs_set_weapon_ammo(iEnt, cs_get_weapon_ammo(iEnt) + 6)
			
			for(new i = 0; i < 7; i++){
				ExecuteHamB(Ham_Weapon_PrimaryAttack, iEnt)
			}


			g_ShootDelay[id] = get_gametime()
		}
	}
	
	if((PressButton & IN_RELOAD) && cs_get_weapon_ammo(iEnt) < SHARD_CANNON_CLIP && cs_get_user_bpammo(id, CSW_SHARD_CANNON) > 0 && !get_pdata_int(iEnt, m_fInSpecialReload, XO_WEAPON))
	{
		set_uc(uc_handle, UC_Buttons, PressButton & ~IN_RELOAD)
		
		cs_set_user_zoom(id, CS_RESET_ZOOM, 1)
		
		set_pdata_int(iEnt, m_fInReload, 0, XO_WEAPON)
		set_pdata_int(iEnt, m_fInSpecialReload, 1, XO_WEAPON)
	}
	
	return FMRES_IGNORED
}
    
public fw_UpdateClientData_Post(id, sendweapons, cd_handle)
{
	if(!is_user_alive(id)){
		return FMRES_IGNORED
	}
	if((get_user_weapon(id) != CSW_SHARD_CANNON)||!sh_get_id_custom_weapon_bit(id, SH_SHARD_CANNON)){

		return FMRES_IGNORED

	}
	new pEntity = get_pdata_cbase(id, m_pActiveItem,XO_PLAYER)
	if(is_valid_ent(pEntity)){
		set_cd(cd_handle, CD_flNextAttack, get_gametime()+1.0)
		return FMRES_HANDLED
	}
	return FMRES_IGNORED
}

public fw_PlaybackEvent(flags, invoker, eventid, Float:delay, Float:origin[3], Float:angles[3], Float:fparam1, Float:fparam2, iParam1, iParam2, bParam1, bParam2)
{
	if (!is_user_connected(invoker))
		return FMRES_IGNORED		
	if(get_user_weapon(invoker) == CSW_SHARD_CANNON && sh_get_id_custom_weapon_bit(invoker, SH_SHARD_CANNON) && eventid == g_Event_MS)
	{
		engfunc(EngFunc_PlaybackEvent, flags | FEV_HOSTONLY, invoker, eventid, delay, origin, angles, fparam1, fparam2, iParam1, iParam2, bParam1, bParam2)	
		
	
		emit_sound(invoker, CHAN_WEAPON, Shard_Cannon_Sound, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

		native_playanim(invoker, ANIME_SHOOT)

		set_pdata_float(invoker, m_flEjectBrass, get_gametime() + 0.75, XO_PLAYER)
		
		static Ent; Ent = get_weapon_ent_of_player(invoker, CSW_SHARD_CANNON)
		set_pdata_int(Ent, m_fInSpecialReload, 0, XO_WEAPON)
		
		return FMRES_SUPERCEDE
	}
	
	return FMRES_HANDLED
}


public fw_TraceAttack_World(Victim, Attacker, Float:Damage, Float:Direction[3], Ptr, DamageBits)
{
	if(!is_user_connected(Attacker))
		return HAM_IGNORED	
	if(get_user_weapon(Attacker) != _:CSW_SHARD_CANNON || !sh_get_id_custom_weapon_bit(Attacker, SH_SHARD_CANNON)){
		return HAM_IGNORED
	}

	weapon_gating_macro_code_snippet(Attacker,CSW_SHARD_CANNON,return,HAM_IGNORED)
	
	static Float:flEnd[3]
		
	get_tr2(Ptr, TR_vecEndPos, flEnd)	
	
	if(is_entity_brush(Victim)){
		make_bullet(Attacker, flEnd,Damage)
	}
	fake_smoke(Attacker, Ptr, g_SmokePuff_Id)

		
	SetHamParamFloat(3, float(SHARD_CANNON_DAMAGE))
	
	return HAM_HANDLED
}

public fw_TraceAttack_Player(Victim, Attacker, Float:Damage, Float:Direction[3], Ptr, DamageBits)
{	
	if(Damage<=0.0){
		return HAM_IGNORED
	}

	if(!is_user_connected(Attacker))
		return HAM_IGNORED	
	if(get_user_weapon(Attacker) != _:CSW_SHARD_CANNON || !sh_get_id_custom_weapon_bit(Attacker, SH_SHARD_CANNON))
		return HAM_IGNORED
	
	weapon_gating_macro_code_snippet(Attacker,CSW_SHARD_CANNON,return,HAM_IGNORED)
	
		
	SetHamParamFloat(3, float(SHARD_CANNON_DAMAGE))
	
	return HAM_HANDLED
}

public fw_Item_Deploy_Post(Ent)
{
	if(pev_valid(Ent) != 2)
		return
	static Id; Id = get_pdata_cbase(Ent, m_pPlayer, XO_WEAPON)
	if(get_pdata_cbase(Id, m_pActiveItem, XO_PLAYER) != Ent)
		return
	if(!sh_get_id_custom_weapon_bit(Id, SH_SHARD_CANNON))
		return

	set_pev(Id, pev_viewmodel2, SHARD_CANNON_MODEL_V)
	set_pev(Id, pev_weaponmodel2, SHARD_CANNON_MODEL_P)
	
	native_playanim(Id, ANIM_DRAW)
	set_pdata_int(Ent, m_fInSpecialReload, 0, XO_WEAPON)
}

public fw_Weapon_PrimaryAttack(Ent)
{
	if(pev_valid(Ent) != 2)
		return
	static Id; Id = get_pdata_cbase(Ent, m_pPlayer, XO_WEAPON)
	if(get_pdata_cbase(Id,  m_pActiveItem, XO_PLAYER) != Ent)
		return
	if(!sh_get_id_custom_weapon_bit(Id, SH_SHARD_CANNON))
		return
		
	pev(Id, pev_punchangle, g_Recoil[Id])
	
	set_pdata_int(Ent, 64, -1, 4)
	//set_pdata_float(Ent, 62, 0.0, 4)
}

public fw_Weapon_PrimaryAttack_Post(Ent)
{
	if(pev_valid(Ent) != 2)
		return
	static Id; Id = get_pdata_cbase(Ent, m_pPlayer, XO_WEAPON)
	if(get_pdata_cbase(Id, 373) != Ent)
		return
	if(!sh_get_id_custom_weapon_bit(Id, SH_SHARD_CANNON))
		return
	

	static iClip;iClip = get_pdata_int(Ent, m_iClip, XO_WEAPON)
	if(iClip<=0){

		return
	}
	
	static Float:Push[3]
	
	pev(Id, pev_punchangle, Push)
	sub_3d_vectors(Push, g_Recoil[Id], Push)
	
	Push[0] *= random_float(-0.5, -2.0)
	Push[1] *= random_float(-2.0, 2.0)
	Push[2] *= random_float(-0.5, 2.0)
	
	multiply_3d_vector_by_scalar(Push, 0.25, Push)
	add_3d_vectors(Push, g_Recoil[Id], Push)
	
	set_pev(Id, pev_punchangle, Push)
}

public fw_Item_AddToPlayer_Post(ent, id)
{	
	if(pev_valid(ent) != 2){
		return
	}

	if(pev(ent, pev_impulse) == weapon_secret_code)
	{
		sh_assign_id_custom_weapon_bit(id, SH_SHARD_CANNON, true)
		set_pev(ent, pev_impulse, 0)
	}			
}

public fw_Weapon_Reload(iEnt)
{
	if(pev_valid(iEnt) != 2){
		return HAM_IGNORED
	}
	static id ; id = get_pdata_cbase(iEnt, m_pPlayer, XO_WEAPON)
	if(!is_user_alive(id))
		return HAM_IGNORED
	if(!sh_get_id_custom_weapon_bit(id, SH_SHARD_CANNON))
		return HAM_IGNORED	
	if(get_pdata_int(iEnt, m_fInSpecialReload, XO_WEAPON))
		return HAM_SUPERCEDE
	
	set_pdata_int(iEnt, m_fInReload, 0, 4)
	set_pdata_int(iEnt, m_fInSpecialReload, 1, XO_WEAPON)
	
	return HAM_SUPERCEDE
}

public fw_Item_PostFrame( iEnt )
{
	if(pev_valid(iEnt) != 2){
		return HAM_IGNORED
	}
	static id; id = get_pdata_cbase(iEnt, m_pPlayer, XO_WEAPON)	

	if(!is_user_alive(id)){
		
		return HAM_IGNORED
	}

	if(!sh_get_id_custom_weapon_bit(id, SH_SHARD_CANNON)){
		return HAM_IGNORED
	}

	static iBpAmmo ; iBpAmmo = cs_get_user_bpammo(id,CSW_SHARD_CANNON)
	static iClip ; iClip = get_pdata_int(iEnt, m_iClip, XO_WEAPON)

	if(get_pdata_int(id, m_flNextAttack, XO_PLAYER) > 0.0)
		return HAM_IGNORED

	switch(get_pdata_int(iEnt, m_fInSpecialReload, XO_WEAPON) )
	{
		case 1: // Check, Start
		{
			if(cs_get_weapon_ammo(iEnt) >= SHARD_CANNON_CLIP || cs_get_user_bpammo(id, CSW_SHARD_CANNON) <= 0)
			{
				set_pdata_int(iEnt, m_fInSpecialReload, 0, XO_WEAPON)
				return HAM_IGNORED
			}
			
			native_playanim(id, ANIM_START_RELOAD)
			
			set_pdata_float(id, m_flNextAttack, 0.75, XO_PLAYER)
			set_pdata_float(iEnt, m_flTimeWeaponIdle, 0.75, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextPrimaryAttack, 0.75, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextSecondaryAttack, 0.75, XO_WEAPON)
			
			set_pdata_int(iEnt, m_fInSpecialReload, 2, XO_WEAPON)
		}
		case 2: // Insert 
		{
			if(cs_get_weapon_ammo(iEnt) >= SHARD_CANNON_CLIP || cs_get_user_bpammo(id, CSW_SHARD_CANNON) <= 0)
			{
				set_pdata_int(iEnt, m_fInSpecialReload, 4, XO_WEAPON)
				return HAM_IGNORED
			} else {
				set_pdata_int(iEnt, m_fInSpecialReload, 3, XO_WEAPON)
			}
			
			native_playanim(id, ANIM_INSERT)

			set_pdata_float(iEnt, m_flTimeWeaponIdle, 0.25, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextPrimaryAttack, 0.25, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextSecondaryAttack, 0.25, XO_WEAPON)
			set_pdata_float(id, m_flNextAttack, 0.25, 5)
		}
		case 3: // Done Insert
		{
			set_pdata_int(iEnt, m_iClip, iClip + 1, XO_WEAPON)
			set_pdata_int(id, 381, iBpAmmo-1, XO_PLAYER)
			cs_set_user_bpammo(id, CSW_SHARD_CANNON, cs_get_user_bpammo(id, CSW_SHARD_CANNON) - 1)
			
			set_pdata_float(iEnt, m_flTimeWeaponIdle, 0.1, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextPrimaryAttack, 0.1, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextSecondaryAttack, 0.1, XO_WEAPON)
			set_pdata_float(id, m_flNextAttack, 0.1, 5)
			
			set_pdata_int(iEnt, m_fInSpecialReload, 2, XO_WEAPON)
		}
		case 4: // Stop Reload
		{
			native_playanim(id, ANIM_AFTER_RELOAD)

			set_pdata_int(iEnt, m_fInSpecialReload, 0, XO_WEAPON)
			set_pdata_float(iEnt, m_flTimeWeaponIdle, 1.5, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextPrimaryAttack, 1.5, XO_WEAPON)
			set_pdata_float(iEnt, m_flNextSecondaryAttack, 1.5, XO_WEAPON)
			set_pdata_float(id, m_flNextAttack, 1.5, XO_PLAYER)
		}
	}
	return HAM_IGNORED
}


