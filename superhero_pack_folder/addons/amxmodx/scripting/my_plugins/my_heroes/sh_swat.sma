#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_CONSTANTS
#define I_WANT_QUICK_CHECKS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_PDATA_ALIASES
#define I_WANT_ENTITY_VECTORS
#define I_WANT_MISC_FUNCS_3

#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"
#include "custom_grenades/custom_grenades.inc"


#define SWAT_M4_P_MODEL "models/shmod/swatm4/p_m4a1.mdl"
#define SWAT_M4_V_MODEL "models/shmod/swatm4/v_m4a1.mdl"


new M4Swat_weapon_id
new dmg_source_name_short_M4Swat[SAFE_BUFFER_SIZE+1]="M4Swat"
new dmg_source_name_log_M4Swat[SAFE_BUFFER_SIZE+1]="M4Swat"

new tactical_knife_weapon_id
new dmg_source_name_short_tactical_knife[SAFE_BUFFER_SIZE+1]="tactical_knife"
new dmg_source_name_log_tactical_knife[SAFE_BUFFER_SIZE+1]="tactical_knife"


#define gHeroName "S.W.A.T."
new has_rocket[33]


//----------------------------------------------------------------------------------------------
public plugin_init()
{
	// Plugin Info
	register_plugin("SUPERHERO Swat", "1.0", "SRGrty")

	// FIRE THE EVENT TO CREATE THIS SUPERHERO!
	create_cvar("Swat_level", "7")
	create_cvar("Swat_cooldown", "20.0")
	create_cvar("Swat_damage", "40")
	create_cvar("swat_armor", "200")
	create_cvar("swat_m4a1mult", "1.5")
	create_cvar("swat_knifemult", "4.0")
	create_cvar("Swat_velocity", "2000")
	create_cvar("Swat_force", "500.0")		//cannot get this to function properly.
	create_cvar("Swat_radius", "400")
	create_cvar("Swat_obeygravity", "1")	
	create_cvar("Swat_effects", "4")

	gHeroID=shCreateHero(gHeroName, "Nuke", "Fires a (most of the time) 1 hit-ko I.C.B.M", true, "Swat_level")
	sh_register_superheromod_model(gHeroID,
								"models/player/swat/swat.mdl",
								"models/player/swat/swat.mdl",
								"swat",
								"",
								"")
	sh_register_superheromod_weapon_model(gHeroID,CSW_M4A1,SWAT_M4_V_MODEL,SWAT_M4_P_MODEL, "weapons/swatm4/m4a1_unsil-1.wav","weapons/swatm4/m4a1-1.wav")
	sh_register_superheromod_weapon_model(gHeroID,CSW_KNIFE,"models/shmod/swat_v_knife.mdl","models/shmod/swat_p_knife.mdl")
	
	register_event("CurWeapon", "weaponChange", "be", "1=1")
	RegisterHam(Ham_TakeDamage,"player","swat_damage",1,true)
	RegisterHam(Ham_TraceAttack,"player","swat_trace_attack",_,true)

	shSetMaxHealth(gHeroName, "swat_health")
	shSetMaxArmor(gHeroName, "swat_armor")
	shSetShieldRestrict(gHeroName)
	
	M4Swat_weapon_id=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_M4Swat,
								dmg_source_name_log_M4Swat,
								0)

	tactical_knife_weapon_id=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_tactical_knife,
								dmg_source_name_log_tactical_knife,
								1)
								
	register_entity_as_wall_touchable("ICBM_missile","nuke_hit")
	register_custom_touchable("ICBM_missile","nuke_hit",player_vector,1)
	register_touch("ICBM_missile","ICBM_missile","nuke_hit")

	register_think("ICBM_missile", "fm_Think")
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
	if ( sh_is_active() && sh_get_user_has_hero(id,gHeroID)  && is_user_alive(id) ) {
		swat_weapons(id)

	}
}
//-----------------------------------------------------------------------------------------------
public swat_weapons(id)
{
	if ( sh_is_active() && is_user_alive(id) ) {

		give_custom_grenades(id,GREN_SHOCK,10)
		sh_give_weapon(id,CSW_M4A1,true)
		sh_give_item(id,"item_thighpack")
	}
}
//----------------------------------------------------------------------------------------------
public weaponChange(id)
{
	if ( !sh_get_user_has_hero(id,gHeroID) || !sh_is_active() ) return

	new wpnid = read_data(2)
	new clip = read_data(3)

	if ( (wpnid != CSW_M4A1) && (wpnid != CSW_KNIFE)) return
	// Never Run Out of Ammo!
	if ( clip == 1 ) {
		sh_reload_ammo(id)
	}
}
public swat_trace_attack(this, attacker, Float:damage, Float:direction[3], Ptr, damagebits){

	if(damage<=0.0){
		return HAM_IGNORED
	}

	if ( !sh_is_active() || !is_user_alive(this) ) return HAM_IGNORED

	if ((attacker==this)||!is_user_alive(attacker)) return HAM_IGNORED

	new my_hitpoint_enum:the_hitpoint= my_hitpoint_enum:get_tr2(Ptr,TR_Hitgroup)



	if(Get_BitVar(hit_region_not_head,_:the_hitpoint)&&sh_get_user_has_hero(this,gHeroID) ){

		set_tr2(Ptr,TR_iHitgroup,_:MY_HIT_SHIELD)
		

		damage*=0.3		
		SetHamParamFloat(3,damage)
		the_hitpoint=MY_HIT_SHIELD

	}
	return HAM_IGNORED

}
//----------------------------------------------------------------------------------------------
public swat_damage(id, idinflictor, attacker, Float:damage, damagebits)
{
	if(damage <= 0.0){

		return HAM_IGNORED
	}

	if ( !sh_is_active() || !is_user_alive(id) ) return HAM_IGNORED

	if ((attacker==id)||!is_user_alive(attacker)) return HAM_IGNORED

	new weapon, my_hitpoint_enum:the_hitpoint = my_hitpoint_enum:get_pdata_int(id, m_iLastHitGroup, XO_PLAYER)
	weapon = get_user_weapon(attacker)
	pev(id, pev_dmg_take, damage)
	
	new bool:has_hero= bool:sh_get_user_has_hero(attacker,gHeroID) 


	if ( has_hero&& weapon == CSW_M4A1 ) {
		// do extra damage
		new Float:extraDamage = damage * get_cvar_float("swat_m4a1mult") - damage
		if (extraDamage > 0.0){
			
			sh_extra_damage(id, attacker, floatround(extraDamage),
											the_hitpoint,
											_,_,_,_,_,
											SH_NEW_DMG_SUPER_BULLET,
											M4Swat_weapon_id)
		}
	}

	else if(has_hero && weapon == CSW_KNIFE){
		new Float:extraDamage =  damage *  get_cvar_float("swat_knifemult") - damage
		if(extraDamage > 0.0){
			sh_extra_damage(id, attacker, floatround(extraDamage),
											the_hitpoint,
											_,_,_,_,_,
											SH_NEW_DMG_SUPER_MELEE,
											tactical_knife_weapon_id)
		}
	}

	return HAM_IGNORED
}
//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return

	if(sh_get_user_has_hero(id, gHeroID)){

		swat_weapons(id)
	}
	else {
		sh_drop_weapon(id,CSW_M4A1,true)
	}
}

//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID) ) return

switch(key)
{
	case SH_KEYDOWN: {
		Swat_kd(id)
	}
}
}
//----------------------------------------------------------------------------------------------
// RESPOND TO KEYDOWN
public Swat_kd(id)
{
	if ( !sh_is_inround() ) return

	if ( !is_user_alive(id) || !sh_get_user_has_hero(id,gHeroID)  ) return

	if ( sh_get_cooldown_flag(id)) {
		
		if(!is_user_bot(id)){
			client_print(id,print_chat,"[SH](S.W.A.T.) Your next I.C.B.M. is not ready yet.")
			sh_sound_deny(id)
		}
		return
	}

	make_beam(id)
	sh_set_cooldown(id, get_cvar_float("Swat_cooldown") * 1.0 )
}
//----------------------------------------------------------------------------------------------
public plugin_precache()
{
	engfunc(EngFunc_PrecacheModel,"models/rpgrocket.mdl")
	engfunc(EngFunc_PrecacheSound,"weapons/rocketfire1.wav")
	engfunc(EngFunc_PrecacheSound,"weapons/rocket1.wav")
}
public nuke_hit(pToucher, pTouched) {

	if ( !is_valid_ent(pToucher) ) return

	new damradius = get_cvar_num("Swat_radius")
	new maxdamage = get_cvar_num("Swat_damage")

	if (damradius <= 0) {
		debugMessage("(S.W.A.T.) Damage Radius must be set higher than 0, defaulting to 240",0,0)
		damradius = 240
		set_cvar_num("Swat_radius",damradius)
	}
	if (maxdamage <= 0) {
		debugMessage("(S.W.A.T.) Max Damage must be set higher than 0, defaulting to 14",0,0)
		maxdamage = 14
		set_cvar_num("Swat_damage",maxdamage)
	}

	remove_task(pToucher)
	new Float:fl_vExplodeAt[3]
	entity_get_vector(pToucher, EV_VEC_origin, fl_vExplodeAt)
	new vExplodeAt[3]
	vExplodeAt[0] = floatround(fl_vExplodeAt[0])
	vExplodeAt[1] = floatround(fl_vExplodeAt[1])
	vExplodeAt[2] = floatround(fl_vExplodeAt[2])
	new id = entity_get_edict(pToucher, EV_ENT_owner)
	if(has_rocket[id] == pToucher)
	has_rocket[id] = 0

	explosion(gHeroID,pToucher,float(damradius),float(maxdamage),_,_,_,1,_,_,RED,
		_,_,_,100,false)
	

	emit_sound(pToucher, CHAN_WEAPON, "weapons/explode3.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	emit_sound(pToucher, CHAN_VOICE, "weapons/explode3.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	remove_entity_safe(pToucher)
}
//----------------------------------------------------------------------------------------------
public make_beam(id)
{
	new args[2]
	new Float:vOrigin[3]
	new Float:vAngles[3]
	entity_get_vector(id, EV_VEC_origin, vOrigin)
	entity_get_vector(id, EV_VEC_v_angle, vAngles)
	new NewEnt
	NewEnt = create_entity("info_target")
	if(NewEnt == 0) {
		
		if(!is_user_bot(id)){
			client_print(id,print_chat,"[SH](S.W.A.T.) Rocket Failure")
		}
		return PLUGIN_HANDLED
	}

	entity_set_string(NewEnt, EV_SZ_classname, "ICBM_missile")
	engfunc(EngFunc_SetModel,NewEnt, "models/rpgrocket.mdl")



	entity_set_origin( NewEnt, vOrigin)
	entity_set_vector(NewEnt, EV_VEC_angles, vAngles)	
	entity_set_int(NewEnt, EV_INT_solid, SOLID_BBOX)
	entity_set_int(NewEnt, EV_INT_effects, 64)

	new effects = get_cvar_num("Swat_effects")	

	if ( effects == 1 ){ // normal
		entity_set_int(NewEnt, EV_INT_effects, 2)
	}
	else if ( effects == 2 ){ // sprites (yellow) arround missile
		entity_set_int(NewEnt, EV_INT_effects, 4)
	}
	else if ( effects == 3 ){ // light around missile
		entity_set_int(NewEnt, EV_INT_effects, 1)
	}
	else if ( effects == 4 ){ // both light and sprites around missle (default)
		entity_set_int(NewEnt, EV_INT_effects, 7)
	}
	else {
		entity_set_int(NewEnt, EV_INT_effects, EF_LIGHT)
	}

	if(get_cvar_num("Swat_obeygravity")) {
		entity_set_int(NewEnt, EV_INT_movetype, 6)
	}
	else {
		entity_set_int(NewEnt, EV_INT_movetype, 5)
	}

	entity_set_edict(NewEnt, EV_ENT_owner, id)
	entity_set_float(NewEnt, EV_FL_health, 10000.0)
	entity_set_float(NewEnt, EV_FL_takedamage, 100.0)
	entity_set_float(NewEnt, EV_FL_dmg_take, 100.0)

	engfunc(EngFunc_SetSize,NewEnt, Float:{-1.0, -1.0, -1.0},Float:{1.0, 1.0, 1.0})


	new MissileVel = get_cvar_num("Swat_velocity")
	static Float:fl_iNewVelocity[3]
	//new iNewVelocity[3]
	my_velocity_by_aim(id, float(MissileVel), fl_iNewVelocity)
	entity_set_vector(NewEnt, EV_VEC_velocity, fl_iNewVelocity)

	emit_sound(NewEnt, CHAN_WEAPON, "weapons/rocketfire1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	emit_sound(NewEnt, CHAN_VOICE, "weapons/rocket1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	args[0] = id
	args[1] = NewEnt

	trail(NewEnt,RED,10,10)
	entity_set_float(NewEnt, EV_FL_gravity, 0.25)
	
	set_pev(NewEnt, pev_nextthink, get_gametime() + 0.1)

	return PLUGIN_HANDLED
}

//----------------------------------------------------------------------------------------------
public fm_Think(ent)
{
	if ( !pev_valid(ent) ) return
	
	new id = pev(ent, pev_owner)

	if ( !is_user_connected(id) ) {
		remove_missile(0,ent)
		return
	}

	new Float:fl_Origin[3], AimVec[3], Float:fl_EndOrigin[3], Float:fl_Velocity[3], Float:fl_OldVelocity[3]
	new avgFactor
	new Float:speed = 2000.0

	get_user_origin(id, AimVec, 3)
	IVecFVec(AimVec, fl_EndOrigin)
	pev(ent, pev_origin, fl_Origin)

	if ( speed < 1000.0 )
		avgFactor = 6
	else if ( speed < 1500.0 )
		avgFactor = 4
	else
		avgFactor = 2

	sh_get_velocity(fl_Origin, fl_EndOrigin, speed, fl_Velocity)

	pev(ent, pev_velocity, fl_OldVelocity)

	// Make it lag a bit, helps keep movement smooth else would be too erratic
	new oneless = avgFactor-1
	fl_Velocity[0] += fl_OldVelocity[0] * oneless
	fl_Velocity[1] += fl_OldVelocity[1] * oneless
	fl_Velocity[2] += fl_OldVelocity[2] * oneless

	fl_Velocity[0] /= avgFactor
	fl_Velocity[1] /= avgFactor
	fl_Velocity[2] /= avgFactor

	set_pev(ent, pev_velocity, fl_Velocity)

	set_pev(ent, pev_nextthink, get_gametime() + 0.1)

}
//----------------------------------------------------------------------------------------------
public sh_round_new(){

	new iCurrent
	while ((iCurrent = find_ent_by_class(-1, "ICBM_missile")) > 0) {
		new id = entity_get_edict(iCurrent, EV_ENT_owner)
		remove_missile(id,iCurrent,true)
	}
}
public sh_client_death(victim){
	
	remove_task(victim)
}
//----------------------------------------------------------------------------------------------
remove_missile(id,missile, bool:drastic_removal=false){

	new Float:fl_origin[3]
	entity_get_vector(missile, EV_VEC_origin, fl_origin)

	message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte(14)
	write_coord(floatround(fl_origin[0]))
	write_coord(floatround(fl_origin[1]))
	write_coord(floatround(fl_origin[2]))
	write_byte (200)
	write_byte (40)
	write_byte (45)
	message_end()

	emit_sound(missile, CHAN_WEAPON, "ambience/particle_suck2.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	emit_sound(missile, CHAN_VOICE, "ambience/particle_suck2.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	has_rocket[id] = 0;
	attach_view(id,id)
	drastic_removal?remove_entity(missile):remove_entity_safe(missile)
	return PLUGIN_CONTINUE
}
//----------------------------------------------------------------------------------------------
public sh_round_start(){

	new iCurrent
	while ((iCurrent = find_ent_by_class(-1, "ICBM_missile")) > 0) {
		new id = entity_get_edict(iCurrent, EV_ENT_owner)
		remove_missile(id,iCurrent)
	}
}
//----------------------------------------------------------------------------------------------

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
	
	if ( !sh_is_active() ||  !is_user_connected(victim)||!is_user_connected(attacker)||(victim==attacker)){
	
		return DMG_FWD_PASS
	}
	if(sh_get_user_has_hero(victim,gHeroID) ){
		if(sh_clients_are_same_team(victim,attacker)){
			return DMG_FWD_PASS
		
		}
		if(Get_BitVar(hit_region_not_head,_:bodypart)){
			new Float:damage_float=float(damage)
			damage_float *=0.3
			damage-=floatround(damage_float)
			bodypart=MY_HIT_SHIELD
			values_should_change = true
			return DMG_FWD_PASS
		
		}
	}
	return DMG_FWD_PASS
}
