#define I_WANT_CONSTANTS
#define I_WANT_PDATA_ALIASES
#define I_WANT_MISC_FUNCS_4
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "shinobu_knife/shinobu_general.inc"
#include "shinobu_knife/shinobu_usp_funcs.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"


#define SHINOBU_WEAPON_CLASSID CSW_USP

#define AMMO_TYPE_45ACP 6
#define START_MAX_AMMO 0

#define MAX_AMMO 16

#define PLUGIN "Shinobu usp funcs"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"

new SHINOBU_GLOBAL_SILENT_FOOTSTEPS_LOOP

new g_shinobu_curr_ammo[SH_MAXSLOTS+1]
new wpn_name_for_future_lookup[50]
new dmg_source_name_short_shinobu_pistol[SAFE_BUFFER_SIZE+1]="shinobu_usp"
new dmg_source_name_log_shinobu_pistol[SAFE_BUFFER_SIZE+1]="shinobu_usp"
new custom_weapon_shinobu_pistol

public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	register_forward(FM_CmdStart,"fw_Shut_Shinobu_Usp_Up")
	RegisterHam(Ham_TakeDamage, "player","damage_shinobu_usp",1,true)
	RegisterHam(Ham_TraceAttack, "player","trace_shinobu_usp",_,true)

	wlt_get_def_name(my_weapon_ids:SHINOBU_WEAPON_CLASSID,wpn_name_for_future_lookup,charsmax(wpn_name_for_future_lookup))
	RegisterHam(Ham_Weapon_Reload, wpn_name_for_future_lookup, "track_shinobu_usp_ammo",_,true)
	register_forward(FM_UpdateClientData, "fm_UpdateClientDataPost", 1)
	register_event("CurWeapon", "on_Usp_Weapon_Change", "be", "1=1")

	SHINOBU_GLOBAL_SILENT_FOOTSTEPS_LOOP=allocate_typed_task_id(generic_task)
	
    
	set_task(1.0,"shinobu_step_silent",SHINOBU_GLOBAL_SILENT_FOOTSTEPS_LOOP,_,_,"b")

}

//----------------------------------------------------------------------------------------------
public shinobu_step_silent(task_id)
{
	if (! sh_is_active()) return
	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new k = 0; k < pnum; k++) {
		
		id = the_players[k]
		if((entity_get_int(id,EV_INT_flags)& FL_ONGROUND)){
			if(sh_get_user_has_hero(id,gHeroID) ){
				static wpnid
				wpnid=get_user_weapon(id)
				if((wpnid==CSW_KNIFE)||(wpnid==SHINOBU_WEAPON_CLASSID)) {
					entity_set_int(id, EV_INT_flTimeStepSound, 2000)
				}
			}
		}
	}
}
public plugin_cfg(){

	gHeroID = shinobu_get_hero_id()

	custom_weapon_shinobu_pistol=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_shinobu_pistol,
								dmg_source_name_log_shinobu_pistol,
								0)
}
public fm_UpdateClientDataPost(player, sendWeapons, cd)
{
	if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){

		return FMRES_IGNORED

	}
	
	if(!is_user_alive(player)){
		return FMRES_IGNORED
	}

	if(!sh_get_user_has_hero(player,gHeroID)){

		return FMRES_IGNORED
	}
	static weapon,
			pEntity;
	
	weapon = experimental_get_user_weapon_id_with_ent(player,pEntity);
	if(weapon!=SHINOBU_WEAPON_CLASSID){
		return FMRES_IGNORED
	}

	if(pev_valid(pEntity)==PDATA_SAFE){

		static is_silenced;
		is_silenced = cs_get_weapon_silen(pEntity)
		if(!is_silenced){
			set_cd(cd, CD_flNextAttack, get_gametime()+1.0)
			return FMRES_HANDLED
		}
	}	
	return FMRES_IGNORED
}
public plugin_natives(){


	register_native("shinobu_unweapons","_shinobu_unweapons")
	register_native("shinobu_weapons","_shinobu_weapons")
}

public client_disconnected(id){

	g_shinobu_curr_ammo[id]=0

}
public _shinobu_weapons(iPlugins, iParam){

	new id=get_param(1)

	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}
	if(sh_get_user_has_hero(id,gHeroID)){

		if(!user_has_weapon(id,SHINOBU_WEAPON_CLASSID)){
			sh_give_weapon(id,SHINOBU_WEAPON_CLASSID,true)
		}
		g_shinobu_curr_ammo[id]=START_MAX_AMMO
	}
	

}
public _shinobu_unweapons(iPlugins, iParam){

	new id=get_param(1)
	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}
	if((cs_get_user_team(id)!=CS_TEAM_CT)&&user_has_weapon(id,SHINOBU_WEAPON_CLASSID)){

		sh_drop_weapon(id,SHINOBU_WEAPON_CLASSID,true)
	}
}

public on_Usp_Weapon_Change(id)
{
	if (!sh_is_active()) return
	if(!sh_get_user_has_hero(id,gHeroID)) return

	if(read_data(2)==SHINOBU_WEAPON_CLASSID){
		if(cs_get_user_bpammo(id,SHINOBU_WEAPON_CLASSID)>g_shinobu_curr_ammo[id]){
			cs_set_user_bpammo(id,SHINOBU_WEAPON_CLASSID,g_shinobu_curr_ammo[id])
		}
	}

}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	if(!is_user_alive(id)||!sh_is_active()){
		
		return
	}

	shinobu_weapons(id)
}
public track_shinobu_usp_ammo(ent)
{
	if(!is_valid_ent(ent)) return HAM_IGNORED

	static id; id = get_pdata_cbase(ent, m_pPlayer,XO_WEAPON)
	if(!is_user_alive(id)){
		
		return HAM_IGNORED
	}

	if( !sh_get_user_has_hero(id,gHeroID) ) return HAM_IGNORED

	g_shinobu_curr_ammo[id] = -1
		
	static BPAmmo; BPAmmo = cs_get_user_bpammo(id, SHINOBU_WEAPON_CLASSID)
		
	if(BPAmmo <= 0){
		return HAM_SUPERCEDE
	}

	g_shinobu_curr_ammo[id] = BPAmmo
	
	return HAM_HANDLED
}

public damage_shinobu_usp(id, idinflictor, attacker, Float:damage, damagebits)
{
	if(damage <= 0.0){

		return HAM_IGNORED
	}

	if(attacker == id) return HAM_IGNORED 

	if ( !sh_is_active()) return HAM_IGNORED
	
	if ( !is_user_alive(attacker)) {
		return HAM_IGNORED
	}
	if(!sh_get_user_has_hero(attacker,gHeroID)){

		return HAM_IGNORED
	}
	new weapon, my_hitpoint_enum:the_hitpoint = my_hitpoint_enum:get_pdata_int(id, m_iLastHitGroup, XO_PLAYER)
	
	weapon = get_user_weapon(attacker)
	
	pev(id, pev_dmg_take, damage)

	if(weapon==SHINOBU_WEAPON_CLASSID){
		new ammo;
		get_user_weapon(attacker,_,ammo)
		static Float:speed,Float:stun_time;
		damage *= ((the_hitpoint == MY_HIT_HEAD)?4.0:1.0)
		new is_headshot=(the_hitpoint==MY_HIT_HEAD)
		new target_is_marked_by_weapon_owner=(shinobu_get_user_tagged_player(attacker)==id)
		if(target_is_marked_by_weapon_owner){
			
			stun_time=(is_headshot?3.0:1.0)
			speed=(is_headshot?40.0:220.0)
			sh_set_stun(id,stun_time,speed)
			
			damage*=(is_headshot?5.5:3.5)
			ammo+=(is_headshot?5:3)
			g_shinobu_curr_ammo[attacker] = ammo
			g_shinobu_curr_ammo[attacker] = min(g_shinobu_curr_ammo[attacker],MAX_AMMO)
			cs_set_user_bpammo(attacker,SHINOBU_WEAPON_CLASSID,g_shinobu_curr_ammo[attacker])
			
			sh_extra_damage( id, attacker, floatround(damage),
								my_hitpoint_enum:the_hitpoint,
								_,_,_,_,_,
								SH_NEW_DMG_SUPER_BULLET,
								custom_weapon_shinobu_pistol)
			
		}
		else{
			damage=0.0
			SetHamParamFloat(4,damage)
		}
		return HAM_HANDLED
	}
	return HAM_IGNORED
}
public trace_shinobu_usp(this, attacker, Float:damage, Float:direction[3], Ptr, damagebits){

	if(damage<=0.0){
		return HAM_IGNORED
	}
	if ( !sh_is_active()) return HAM_IGNORED
	
	if ( !is_user_alive(attacker)) {
		return HAM_IGNORED
	}
	if(!sh_get_user_has_hero(attacker,gHeroID)){

		return HAM_IGNORED
	}

	new weapon, my_hitpoint_enum:the_hitpoint

	attacker = get_user_attacker(this, weapon, _:the_hitpoint)
	
	pev(this, pev_dmg_take, damage)

	if(weapon==SHINOBU_WEAPON_CLASSID){

		new target_is_marked_by_weapon_owner=(shinobu_get_user_tagged_player(attacker)==this)
		
		if(!target_is_marked_by_weapon_owner){
			damage=0.0
			SetHamParamFloat(4,damage)
		}
		return HAM_HANDLED
	}
	return HAM_IGNORED
}

public fw_Shut_Shinobu_Usp_Up(id, uc_handle)
{
	if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){

		return FMRES_IGNORED

	}

	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if (!is_user_alive(id)){
		return FMRES_IGNORED
	}
	if(get_user_weapon(id) != SHINOBU_WEAPON_CLASSID){
		return FMRES_IGNORED
	}
	if(!sh_get_user_has_hero(id,gHeroID)){

		return FMRES_IGNORED
	}
	static button;
	button = get_uc(uc_handle, UC_Buttons);
	if(button & IN_ATTACK)
	{
		static weapon_ent,
			is_silenced;
		weapon_ent = get_pdata_cbase(id, m_pActiveItem, XO_PLAYER)
		is_silenced = cs_get_weapon_silen(weapon_ent)
		if(!is_silenced){
			button &= ~IN_ATTACK;
			set_uc(uc_handle, UC_Buttons, button);
			return FMRES_SUPERCEDE
		}
		
	}
	return FMRES_IGNORED
}
