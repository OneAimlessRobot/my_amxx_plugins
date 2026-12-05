#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_PDATA_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_MISC_FUNCS_3
#define I_WANT_INIT_UTILITIES
#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "laralel_spear_inc/sh_laralel_get_set.inc"
#include "laralel_spear_inc/sh_spear_funcs.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "bleed_knife_inc/sh_bknife_fx.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "../my_include/my_author_header.inc"

new const DEBUG = 0
new const H_E_A_V_Y__DEBUG = 0

#define NOSPEAR_V_MODEL "models/shmod/laralel/spear/v_nospear.mdl"
#define SPEAR_HIT_SFX  "shmod/laralel/spear/spear_hit.wav"
#define SPEAR_WINDUP_SOUND "shmod/generic_shero_sfx/stickybomblauncher_charge_up.wav"
#define SPEAR_DETONATE_SFX "shmod/generic_shero_sfx/pipe_bomb1.wav"

#define SPEAR_CLASSNAME "laralel_spear"

#define SPEAR_RETRIEVE true


#define SPEAR_W_MODEL "models/shmod/laralel/spear/w_spear.mdl"

#define SPEAR_SPEED 3000.0

#define SPEAR_DESTROY_DELAY 5.0

#define SPEAR_LAUNCH_DAMAGE 900.0
#define SPEAR_LAUNCH_FORCE 1600.0
#define SPEAR_LAUNCH_EXPLODE_RADIUS 140.0

#define SPEAR_SMASH_DAMAGE 600.0
#define SPEAR_SMASH_FORCE 3000.0
#define SPEAR_SMASH_EXPLODE_RADIUS 200.0

#define SPEAR_PROJECTILE_GRAVITY_MULT 1.0
#define SPEAR_PROJECTILE_PHYS_UPDATE_TIME 0.08

#define SPEAR_PROJECTILE_MASS 1.0
#define SPEAR_PROJECTILE_CAR 0.1073
#define SPEAR_PROJECTILE_DIAMETER 1.0
#define SPEAR_PROJECTILE_AREA ((SPEAR_PROJECTILE_DIAMETER*SPEAR_PROJECTILE_DIAMETER)*M_PI)
#define SPEAR_AIR_RESISTANCE 0.20
#define SPEAR_PROJECTILE_DRAG_CONST (SPEAR_PROJECTILE_AREA*SPEAR_PROJECTILE_CAR*SPEAR_AIR_RESISTANCE)

#define LARALE_SPEAR_MAX_COLLATERALS 3

#define SPEAR_CHARGE_PERIOD 0.6

new dmg_source_name_short_laralel_stab[SAFE_BUFFER_SIZE+1]="laralel_stab"
new dmg_source_name_log_laralel_stab[SAFE_BUFFER_SIZE+1]="laralel_stab"
new custom_dmg_id_laralel_stab

new dmg_source_name_short_laralel_spear[SAFE_BUFFER_SIZE+1]="laralel_spear"
new dmg_source_name_log_laralel_spear[SAFE_BUFFER_SIZE+1]="laralel_spear"
new custom_dmg_id_laralel_spear

new dmg_source_name_short_laralel_blast[SAFE_BUFFER_SIZE+1]="laralel_blast"
new dmg_source_name_log_laralel_blast[SAFE_BUFFER_SIZE+1]="laralel_blast"
new custom_dmg_id_laralel_blast

enum spear_mode{
	spear_mode_off=0,
	spear_mode_launch=1,
	spear_mode_blast=2,
  	spear_mode_max=3
};

stock const spear_mode_names[spear_mode_max][]={
        "No mode",
        "Launch",
        "Blast"
};

#define PLUGIN "Superhero lara mk2 pt2 (spear)"
#define VERSION "1.0.0"


new spear_mode:player_spear_mode[SH_MAXSLOTS+1]
new player_mode_button_pressed_mask = 0,
	player_projectile_mode_button_is_pressed_mask = 0,
	player_spears_should_explode_mask = 0


new Float:user_last_maxspeed[SH_MAXSLOTS+1],
	Float:user_cooldown[SH_MAXSLOTS+1]

new spear_armed_mask

new Float:curr_charge[SH_MAXSLOTS+1]


#define LARALEL_COOLDOWN_PERIOD 1.0

new spaaawweeee_cooldown_timer_timerstruct[init_timer_entity_struct] 
			
			= {"spaaawweeee_cooldown_timer","spaaawweeee_cooldown_timer_timerstruct_task",LARALEL_COOLDOWN_PERIOD,-1,-1}

/*



laralel_level 38
laralel_num_spears 2
laralel_spear_max_charge_time 7.0
laralel_spear_min_charge_time 2.5
laralel_spear_cooldown 1.0
laralel_spear_bleed_on_hit 1
laralel_spear_projectile_explodes 0
laralel_spear_headshot_damage_mult 4.0 //it only matters when the previous convar is < 0!
laralel_spear_fake_headshots_alloed 1
laralel_spear_armor_piercing  1 //if the target gets hit by a projectile while in godmode,
                                //they will still get damaged.
                                //but the damage will be cut by the pct on the next cvar

laralel_spear_armor_piercing_pct  0.9 //if the target gets hit by a projectile while in godmode,
                                //they will still get damaged.
                                //but the damage will be cut by the pct on the next cvar


*/

#define SPEAR_STAB_DAMAGE 200
#define SPEAR_SLASH_DAMAGE 10


stock SPEAR_CHARGE_TASKID,
	UNSPEAR_CHARGE_TASKID

new PLUGIN_ID_HERE;

/*


	float pcvars!

*/

new pcvar_max_charge_time,
	pcvar_min_charge_time,
	pcvar_cooldown,
	pcvar_bleed_on_hit,
	pcvar_projectile_explodes,
	pcvar_headshot_damage_mult,
	pcvar_fake_headshots_allowed_here,
	pcvar_armor_piercing,
	pcvar_armor_piercing_pct;

	
public plugin_init(){


	PLUGIN_ID_HERE = register_plugin(PLUGIN, VERSION, AUTHOR);


	register_forward(FM_CmdStart, "CmdStart");
	register_think(SPEAR_CLASSNAME, "spaar_thaank");
	pcvar_max_charge_time = create_cvar("laralel_spear_max_charge_time", "5.0")
	pcvar_min_charge_time = create_cvar("laralel_spear_min_charge_time", "1.0")
	pcvar_cooldown = create_cvar("laralel_spear_cooldown", "5.0")
	pcvar_bleed_on_hit = create_cvar("laralel_spear_bleed_on_hit","0")
	pcvar_projectile_explodes = create_cvar("laralel_spear_projectile_explodes", "0")
	pcvar_headshot_damage_mult = create_cvar("laralel_spear_headshot_damage_mult", "4.0")
	pcvar_fake_headshots_allowed_here = create_cvar("laralel_spear_fake_headshots_alloed", "1")
	pcvar_armor_piercing = create_cvar("laralel_spear_armor_piercing", "1")
	pcvar_armor_piercing_pct = create_cvar("laralel_spear_armor_piercing_pct", "0.5",_,_,true,0.1,true,0.9)


	RegisterHam(Ham_Weapon_SecondaryAttack, "weapon_knife", "Ham_Weapon_Stab",_,true)
	
	register_forward(FM_UpdateClientData, "fm_UpdateClientDataPost", 1)

	SPEAR_CHARGE_TASKID=allocate_typed_task_id(player_task)

	register_event("CurWeapon", "weaponChange", "be", "1=1")

	init_progress_bar_msg_var()

	
	register_entity_as_wall_touchable(SPEAR_CLASSNAME,"FwdTouchWorld")
	register_custom_touchable(SPEAR_CLASSNAME,"spaaaaeer_touch_player",player_vector,1)
	RegisterHam(Ham_TakeDamage,"player","Laralel_ham_damage",1,true)
	
	init_gravity_pcvar()

	init_monitor_entity_based_global_struct(spaaawweeee_cooldown_timer_timerstruct)
		
}

public spaaawweeee_cooldown_timer_timerstruct_task(entity_id){

	if(!is_valid_ent(entity_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + LARALEL_COOLDOWN_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + LARALEL_COOLDOWN_PERIOD)
		return PLUGIN_CONTINUE
	}

	
	static the_players[SH_MAXSLOTS], pnum, id		
	
	get_players(the_players, pnum, "ah")
	
	for(new i = 0; i < pnum; i++){
		
		id = the_players[i]


		if(!client_is_weapon_user(id, SH_LARALEL_HARPOON_SPEAR)){

			continue
		}
		
		if(user_cooldown[id] > 0.0){

			static wpn_id;

			wpn_id = get_user_weapon(id)

			if(DEBUG||(CSW_KNIFE == wpn_id)){
			
				client_print(id, print_center,"Spear cooldown. %0.2f secs remain...",user_cooldown[id])
			
			}

			user_cooldown[id] =
							max_macro(0.0, user_cooldown[id] - LARALEL_COOLDOWN_PERIOD)
			
		}
	
	}
	

	entity_set_float(entity_id, EV_FL_nextthink, get_gametime() + LARALEL_COOLDOWN_PERIOD)


	return PLUGIN_CONTINUE


}

public Laralel_ham_damage(id, idinflictor, attacker, Float:damage, damagebits)
{
	if(damage <= 0.0){

		return HAM_IGNORED
	}
	if ( !sh_is_active() || !is_user_alive(id)||!is_user_alive(attacker)){

		return HAM_IGNORED
	}

	if(attacker == id) return HAM_IGNORED

	if(!client_is_weapon_user(attacker, SH_LARALEL_HARPOON_SPEAR) ){

		return HAM_IGNORED

	}

	new my_hitpoint_enum:the_hitpoint = my_hitpoint_enum:get_pdata_int(id, m_iLastHitGroup, XO_PLAYER)
	
	pev(id, pev_dmg_take, damage)

	return do_bleed_knife_attack(id,attacker,gHeroID,SPEAR_SLASH_DAMAGE,SPEAR_STAB_DAMAGE,
						client_is_weapon_user(attacker, SH_LARALEL_HARPOON_SPEAR),
								custom_dmg_id_laralel_stab,_,_,the_hitpoint);
	
}
public plugin_natives(){


	
	register_native("spear_set_user_spear","_spear_set_user_spear")
	
	

}

public _spear_set_user_spear(iPlugin,iParams){
	
	new id = get_param(1),
		bool:value = bool:get_param(2),
		start_ammo = get_param(3)
	
	sh_set_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR)
	sh_assign_id_custom_weapon_bit(id, SH_LARALEL_HARPOON_SPEAR, value);
	if(value){
		
		sh_set_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR, max_macro(1,start_ammo))
		
	}
}
public sh_round_end(){

	remove_entity_name(SPEAR_CLASSNAME)

}

public sh_client_death(id)
{
	if(!is_user_connected(id)||!client_is_weapon_user(id, SH_LARALEL_HARPOON_SPEAR) ) return
	
	uncharge_user(id)
}

public weaponChange(id)
{
	if (!client_is_weapon_user(id, SH_LARALEL_HARPOON_SPEAR) ||!sh_is_active()) return PLUGIN_CONTINUE

	new wpnid = read_data(2)
	if (wpnid == CSW_KNIFE) {
		if(sh_get_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR)<=0){
			entity_set_string(id, EV_SZ_viewmodel, NOSPEAR_V_MODEL)
		}
	}
	return PLUGIN_CONTINUE

}
public plugin_precache()
{
	engfunc(EngFunc_PrecacheModel, SPEAR_W_MODEL)
	engfunc(EngFunc_PrecacheSound, SPEAR_HIT_SFX)
	engfunc(EngFunc_PrecacheSound, THROWABLE_LAUNCH_SFX)
	engfunc(EngFunc_PrecacheSound, PIERCE_WOUND_SFX)
	engfunc(EngFunc_PrecacheModel, NOSPEAR_V_MODEL)
	engfunc(EngFunc_PrecacheSound, GENERIC_PICKUP_AMMO_SOUND)
	engfunc(EngFunc_PrecacheSound, SPEAR_WINDUP_SOUND)
	engfunc(EngFunc_PrecacheSound, SPEAR_DETONATE_SFX)
	
		
}

public fm_UpdateClientDataPost(player, sendWeapons, cd)
{
	
	if(!is_user_alive(player)){
		return FMRES_IGNORED
	}

	if(!client_is_weapon_user(player, SH_LARALEL_HARPOON_SPEAR)){

		return FMRES_IGNORED
	}
	static weapon;
	
	weapon = get_user_weapon(player);
	
	if(weapon!=CSW_KNIFE){
		return FMRES_IGNORED
	}

	if ( sh_get_id_custom_weapon_ammo_ammount(player,SH_LARALEL_HARPOON_SPEAR)<=0) {
		set_cd(cd, CD_flNextAttack, get_gametime()+1.0)
		return FMRES_HANDLED
	}	
	return FMRES_IGNORED
}
public FwdTouchWorld( Spaaaaeerr, World ) {

	if(!is_valid_ent(Spaaaaeerr)) return

	emit_sound(Spaaaaeerr, CHAN_WEAPON, SPEAR_HIT_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	
	entity_set_int(Spaaaaeerr, EV_INT_movetype, MOVETYPE_NONE)
	
	entity_set_int(Spaaaaeerr, EV_INT_solid, SOLID_TRIGGER)

	static Float:charge_index;
	
	charge_index = entity_get_float(Spaaaaeerr, EV_FL_fuser1)

	static Float:fl_vExplodeAt[3]
	pev(Spaaaaeerr, pev_origin, fl_vExplodeAt)


	//get spear explodability
	static bool:should_spear_explode_here = false;

	should_spear_explode_here = bool:entity_get_int(Spaaaaeerr,EV_INT_iuser1)

	(should_spear_explode_here)
							?
	big_gun_shot_decal(fl_vExplodeAt,floatround(SPEAR_LAUNCH_EXPLODE_RADIUS*charge_index))
							:
	gun_shot_decal(fl_vExplodeAt,true,Spaaaaeerr);make_sparks(fl_vExplodeAt);

	static effects_flags;

	effects_flags = entity_get_int(Spaaaaeerr,EV_INT_effects)
	if(effects_flags&EF_LIGHT){

		effects_flags &= (~EF_LIGHT)
		entity_set_int(Spaaaaeerr, EV_INT_effects,effects_flags)

	}


	//set pickability status
	new pickability = entity_get_int(Spaaaaeerr,EV_INT_iuser2)
	
	if(!pickability){
		entity_set_int(Spaaaaeerr,EV_INT_iuser2,true)
	}
}
public spaar_thaank(ent){


	if (!is_valid_ent(ent) ) return
	
	
	static owner,
			Float:life_time_curr_here = 0.0;
	
	owner = entity_get_edict(ent, EV_ENT_euser1)

	life_time_curr_here = 0.0

	if(!is_user_alive(owner)){

		remove_entity_safe(ent)	
		return
	}
	life_time_curr_here = entity_get_float(ent, EV_FL_fuser2)

	if(life_time_curr_here <= 0.0){

		remove_entity_safe(ent)
		return
	}
	if(entity_get_int(ent,EV_INT_movetype) != MOVETYPE_NONE){

		orient_entity_with_move_vector(ent,EV_VEC_vuser2)

		
		projectile_air_drag_update_speed(ent, SPEAR_PROJECTILE_DRAG_CONST, SPEAR_PROJECTILE_GRAVITY_MULT, SPEAR_PROJECTILE_PHYS_UPDATE_TIME)
		
		
	}

	if(H_E_A_V_Y__DEBUG){

		draw_bbox(ent,false)	
	}

	entity_set_float(ent, EV_FL_fuser2, life_time_curr_here- SPEAR_PROJECTILE_PHYS_UPDATE_TIME)

		

	entity_set_float( ent, EV_FL_nextthink, floatadd(get_gametime( ) , SPEAR_PROJECTILE_PHYS_UPDATE_TIME));

}
public sh_client_spawn(id){

	user_cooldown[id] = cvar_val(float, pcvar_cooldown)

	UnSet_BitVar(player_mode_button_pressed_mask,id);
	UnSet_BitVar(player_projectile_mode_button_is_pressed_mask,id);

}
Float:get_charge_index_from_id(id){

	return (curr_charge[id]/cvar_val(float, pcvar_max_charge_time))
}
//----------------------------------------------------------------------------------------------
public CmdStart(id, uc_handle)
{

	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if ( !is_user_alive(id)||!client_is_weapon_user(id, SH_LARALEL_HARPOON_SPEAR)) return FMRES_IGNORED;
	if(sh_is_freezetime()){
	
		uncharge_user(id)
		return FMRES_IGNORED
	
	}
	if(sh_get_stun(id)) return FMRES_IGNORED
	if(sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)) return FMRES_IGNORED
	new weapon = get_user_weapon(id);
	static button;
	button= get_uc(uc_handle, UC_Buttons);
	
	static prev_button;
	prev_button = entity_get_int(id, EV_INT_oldbuttons)
	if((button & IN_ALT1)&&!(prev_button & IN_ALT1)){

		
		if(weapon==CSW_KNIFE){
			if(!Get_BitVar(player_mode_button_pressed_mask,id)){
				Set_BitVar(player_mode_button_pressed_mask,id)
				player_spear_mode[id]=(player_spear_mode[id]+spear_mode_launch)%spear_mode_max
				sh_chat_message(id,gHeroID,"The spear mode has been changed to: ^"%s^"",spear_mode_names[player_spear_mode[id]])
				uncharge_user(id)
			}
		}
	}
	else{

		UnSet_BitVar(player_mode_button_pressed_mask,id)
	}
	if(weapon==CSW_KNIFE){
	
		

		if((button & IN_ATTACK2)&&((player_spear_mode[id]>enum_zero)||(sh_get_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR)<=0)||(user_cooldown[id]>0.0)))
		{
			if(!(prev_button&IN_ATTACK2)){

				if((player_spear_mode[id]==spear_mode_launch)){
					
					if(!Get_BitVar(player_projectile_mode_button_is_pressed_mask,id)){

						Set_BitVar(player_projectile_mode_button_is_pressed_mask,id);


						Assign_BitVar(player_spears_should_explode_mask,id,!Get_BitVar(player_spears_should_explode_mask,id))
						
						sh_chat_message(id,gHeroID,"You %s explode mode! Launched spears %s explode",
											Get_BitVar(player_spears_should_explode_mask,id)?"Enabled":"Disabled",
											Get_BitVar(player_spears_should_explode_mask,id)?"WILL":"no longer")

						uncharge_user(id)
					}
				}
			}

			button &= ~IN_ATTACK2;
			set_uc(uc_handle, UC_Buttons, button);
		}
		else{
			
			UnSet_BitVar(player_projectile_mode_button_is_pressed_mask,id)

		}

		if((button & IN_ATTACK))
		{
			button &= ~IN_ATTACK;
			set_uc(uc_handle, UC_Buttons, button);
			if(!player_spear_mode[id]) return FMRES_IGNORED
			
			if((user_cooldown[id]>0.0)||(sh_get_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR)<=0)){

				return FMRES_IGNORED
			
			}
			if(!Get_BitVar(spear_armed_mask,id)){
				charge_user(id)
				
			}
		}
		else if(Get_BitVar(spear_armed_mask,id)){
			if(curr_charge[id]>=cvar_val(float, pcvar_min_charge_time)){
				
				lara_spear_decide_func(id)
				
			}
			else if(curr_charge[id]>0.0){
				
				if(!is_user_bot(id)){
					sh_chat_message(id,gHeroID,"Spear not charged! Spear not launched...");
				}
			}
			uncharge_user(id)
		
		}
	}
	else if(Get_BitVar(spear_armed_mask,id)){
	
		uncharge_user(id)
	}
	
	return Get_BitVar(player_projectile_mode_button_is_pressed_mask,id)?FMRES_SUPERCEDE:FMRES_IGNORED;
}
//----------------------------------------------------------------------------------------------
public plugin_cfg()
{
	loadCVARS();
	
}
//----------------------------------------------------------------------------------------------
public loadCVARS()
{
	
	gHeroID = laralel_get_hero_id()
	
	custom_dmg_id_laralel_stab=sh_log_custom_damage_source(gHeroID,
		dmg_source_name_short_laralel_stab,
		dmg_source_name_log_laralel_stab,1)

	custom_dmg_id_laralel_spear=sh_log_custom_damage_source(gHeroID,
		dmg_source_name_short_laralel_spear,
		dmg_source_name_log_laralel_spear,0)

	custom_dmg_id_laralel_blast=sh_log_custom_damage_source(gHeroID,
		dmg_source_name_short_laralel_blast,
		dmg_source_name_log_laralel_blast,0)
}


public charge_task(id){
	id-=SPEAR_CHARGE_TASKID
	

	if(Get_BitVar(spear_armed_mask,id)){
		curr_charge[id]=min_macro(cvar_val(float, pcvar_max_charge_time),floatadd(curr_charge[id],SPEAR_CHARGE_PERIOD))
		if((100.0*(curr_charge[id]/cvar_val(float, pcvar_max_charge_time)))==100.0){
				
				uncharge_user(id)
				lara_spear_decide_func(id)
		}
		else{	
			set_user_maxspeed_controlled(id, 100.0,true, false)
			set_task(SPEAR_CHARGE_PERIOD,"charge_task",id+SPEAR_CHARGE_TASKID)
		}
	}
	

	


}
charge_user(id){

	if(!client_is_within_range(id)){
		return
	}
	if(task_exists(id+SPEAR_CHARGE_TASKID)){
		
		return
		
	}

	user_last_maxspeed[id] = get_user_maxspeed(id)

	sh_assign_id_bit(id, SH_IS_CHARGING_HEAVY_ATTACK, true)

	progressBar(id,
		floatround(cvar_val(float, pcvar_max_charge_time)))

	emit_sound(id,CHAN_WEAPON,SPEAR_WINDUP_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

	curr_charge[id]=0.0;

	Set_BitVar(spear_armed_mask,id)
	charge_task(id+SPEAR_CHARGE_TASKID)


}

uncharge_user(id){

	if(!client_is_within_range(id)){
		return
	}
	if(Get_BitVar(spear_armed_mask,id)){
	
		set_user_maxspeed_controlled(id, user_last_maxspeed[id],true, true)

	
		sh_assign_id_bit(id, SH_IS_CHARGING_HEAVY_ATTACK, false)
	
		progressBar(id,0)
		emit_sound(id,CHAN_WEAPON,SPEAR_WINDUP_SOUND,VOL_NORM,ATTN_NORM,SND_STOP,PITCH_NORM)
		UnSet_BitVar(spear_armed_mask,id)
	
	}

}

public Ham_Weapon_Stab(weapon_ent)
{
	
	if(pev_valid(weapon_ent)!=2){

		server_print("lara spear hook to weapon faulty???");
		return HAM_IGNORED
	}
	if ( !sh_is_active() ) return HAM_IGNORED

	static owner; owner = get_pdata_cbase(weapon_ent, m_pPlayer,XO_WEAPON)
	if(!client_is_weapon_user(owner, SH_LARALEL_HARPOON_SPEAR)){
		
		return HAM_IGNORED
	}
	if ((user_cooldown[owner]>0.0)||(player_spear_mode[owner]>enum_zero)||( sh_get_id_custom_weapon_ammo_ammount(owner,SH_LARALEL_HARPOON_SPEAR)<=0)) {
		return HAM_SUPERCEDE
	}

	return HAM_IGNORED
}
public spear_post_launch_callback(Ent, id, Float:Velocity[3], &bool:modified_speed_flag){

	if(!is_valid_ent(Ent)){

		return
	}
	if(!is_user_alive(id)){

		return
		
	}

	user_cooldown[id] = cvar_val(float, pcvar_cooldown)



	entity_set_edict(Ent, EV_ENT_owner,id)
	entity_set_edict(Ent, EV_ENT_euser1, id)
	//which touched ENEMY player
	entity_set_edict(Ent, EV_ENT_euser2, 0)
	//player touched before this one is also set

	entity_set_edict(Ent, EV_ENT_euser3, 0)

	if(DEBUG){

		sh_chat_message(id,gHeroID,"Curr_launch charge here: %0.2f", curr_charge[id])
	}
	entity_set_float(Ent, EV_FL_fuser1, get_charge_index_from_id(id))
	entity_set_float(Ent, EV_FL_fuser2, SPEAR_DESTROY_DELAY)

	//should this one explode??
	static bool:want_explode = false;

	want_explode = ((cvar_val(num,pcvar_projectile_explodes)>0)&&(bool:Get_BitVar(player_spears_should_explode_mask,id)))
	
	entity_set_int(Ent,EV_INT_iuser1,want_explode)

	//max penetrations
	entity_set_int(Ent,EV_INT_iuser3,LARALE_SPEAR_MAX_COLLATERALS)

	//set_effect_accprdingly
	entity_set_int(Ent,EV_INT_effects, want_explode?EF_LIGHT:0 )

	//set pickability status
	entity_set_int(Ent,EV_INT_iuser2,false)
	emit_sound(id, CHAN_WEAPON, THROWABLE_LAUNCH_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	trail(Ent,WHITE,10,5)
	entity_set_string(id, EV_SZ_viewmodel, NOSPEAR_V_MODEL)

	sh_dec_id_custom_weapon_ammo_ammount(id, SH_LARALEL_HARPOON_SPEAR)

}
launch_spear(id)
{
	static func_id;
	func_id = get_func_id("spear_post_launch_callback",PLUGIN_ID_HERE)

	if(!is_user_alive(id)){

		return
	}


	launch_projectile_native(id,
		SPEAR_SPEED*(get_charge_index_from_id(id)),
		SPEAR_PROJECTILE_PHYS_UPDATE_TIME,
		SPEAR_CLASSNAME,
		SPEAR_W_MODEL,
		"info_target",
		Float:{-5.0,-5.0, 0.0},
		Float:{5.0,5.0,3.5},
		20.0,
		10.0,
		true,
		SOLID_TRIGGER,
		MOVETYPE_TOSS,
		0,
		1.0*SPEAR_PROJECTILE_GRAVITY_MULT,
		PLUGIN_ID_HERE,
		func_id)

}


public lara_spear_decide_func(id){

	if ( !is_user_alive(id)||!client_is_weapon_user(id, SH_LARALEL_HARPOON_SPEAR)) return ;

	new spear_mode:the_mode=player_spear_mode[id];

	new Float:charge_index = get_charge_index_from_id(id)
		
	switch(the_mode){
		case spear_mode_launch:{
			launch_spear(id)

			if(is_user_bot(id)){
				return

			}
			if(sh_get_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR)<=0)
			{
				
				client_print(id, print_center, "You are out of spears")

			}
			else{

				client_print(id,print_center,"You have %d spears left",
				sh_get_id_custom_weapon_ammo_ammount(id,SH_LARALEL_HARPOON_SPEAR)
				);
			}
		}
		case spear_mode_blast:{

			
			user_cooldown[id] = cvar_val(float, pcvar_cooldown)

			explosion(gHeroID,id,
						charge_index*SPEAR_SMASH_EXPLODE_RADIUS*2,
						charge_index*SPEAR_SMASH_DAMAGE,
						charge_index*SPEAR_SMASH_FORCE,
						1,1,_,DEFAULT_EXPLOSION_SFX_MASK|explosion_sfx_show_custom_sound,_,
									SPEAR_DETONATE_SFX,custom_dmg_id_laralel_blast,_,_,false)
		}
		default:{
			return
		}
	}

}


public spaaaaeer_touch_player(pToucher, pTouched)
{	
	
	if(!is_valid_ent(pToucher)) return PLUGIN_CONTINUE


	static oid,
		Float:charge_index,
		Float:damage_index = 1.0
		
	oid = entity_get_edict(pToucher, EV_ENT_euser1)

	charge_index = entity_get_float(pToucher, EV_FL_fuser1)

	static Float:speed[3]



	entity_get_vector(pToucher, EV_VEC_velocity, speed)

	damage_index = (charge_index * max_macro(0.1,vector_length(speed)/SPEAR_SPEED))


	
	if(is_user_alive(pTouched))
	{

		//get pickability status
		new is_pickable=entity_get_int(pToucher,EV_INT_iuser2)
		if(client_is_weapon_user(pTouched, SH_LARALEL_HARPOON_SPEAR)&&(pTouched==oid)&&is_pickable&& SPEAR_RETRIEVE){
			if(is_user_alive(oid)){
				sh_inc_id_custom_weapon_ammo_ammount(oid,SH_LARALEL_HARPOON_SPEAR)
				sh_chat_message(oid,gHeroID,"Youve picked up your spear back! You now have %d",sh_get_id_custom_weapon_ammo_ammount(oid,SH_LARALEL_HARPOON_SPEAR))
				if(DEBUG){

					sh_chat_message(oid,gHeroID,"The launching charge of this spear was: %0.2f",charge_index)

				}
				emit_sound(pToucher,CHAN_AUTO,GENERIC_PICKUP_AMMO_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
				remove_entity_safe(pToucher);
			}
			return PLUGIN_CONTINUE
		}
		
		//has touched ENEMY player
		
		static has_touched_enemy_player;
		
		has_touched_enemy_player = entity_get_edict(pToucher, EV_ENT_euser2)

		static num_collaterals_left;
		
		num_collaterals_left = entity_get_int(pToucher,EV_INT_iuser3)

		if(!sh_clients_are_same_team(pTouched,oid)&&(pTouched!=oid)&&(has_touched_enemy_player!=pTouched)&&(num_collaterals_left>0)){
			
			static Float:damage_to_really_do = 1.0,

					bool:they_are_in_godmode = false;


			they_are_in_godmode = my_get_user_godmode(pTouched)

			
			if((cvar_val(num, pcvar_armor_piercing)>0)&&they_are_in_godmode){



				if(DEBUG){

					static Float:damage_cut_portion = 0.0

					damage_cut_portion = (damage_index* SPEAR_LAUNCH_DAMAGE * cvar_val(float, pcvar_armor_piercing_pct))
					
					sh_chat_message(oid,gHeroID,"The spear pierces godmode! %0.7f out of %0.7f damage absorbed, though",
																								damage_cut_portion,
																								damage_index* SPEAR_LAUNCH_DAMAGE )
				}

				my_set_user_godmode(pTouched)
				damage_index *= (1.0 - cvar_val(float, pcvar_armor_piercing_pct))

			}

			damage_to_really_do = damage_index*SPEAR_LAUNCH_DAMAGE

			//has touched DIFFERENT enemy player
			//by making the "has..." variable an int with a player index, we can now do collaterals!
			//it wont spam when going through the same player
			//And we will also reduce the speed for realism

			entity_set_edict(pToucher, EV_ENT_euser2, pTouched)

			//player touched before this one is also set

			entity_set_edict(pToucher, EV_ENT_euser3, has_touched_enemy_player)
			

			if(cvar_val(num, pcvar_bleed_on_hit)>0){
			
				sh_bleed_user(pTouched,oid,they_are_in_godmode?BLEED_MINI:BLEED_NORMAL,gHeroID)
			
			}
			//get spear explodability
			static bool:should_spear_explode_here = false;

			should_spear_explode_here = bool:entity_get_int(pToucher,EV_INT_iuser1)

			//it should explode on first contact and then not anymore
			if(should_spear_explode_here){
				
				explosion(gHeroID,pToucher,damage_index*SPEAR_LAUNCH_EXPLODE_RADIUS*2.0,damage_to_really_do, damage_index*SPEAR_LAUNCH_FORCE,0,
									1,_,DEFAULT_EXPLOSION_SFX_MASK|explosion_sfx_show_custom_sound,_,
										SPEAR_DETONATE_SFX,custom_dmg_id_laralel_spear,_,_,false,EV_ENT_euser1)
			

			}
			else{
				
				
				static my_hitpoint_enum:the_hitpoint;
				
				static Float:hit_movedir[3]

				entity_get_vector(pToucher,EV_VEC_vuser2,hit_movedir)

				the_hitpoint = get_projectile_hit_hitpoint(pToucher,
													pTouched,
													hit_movedir,
													cvar_val(num, pcvar_fake_headshots_allowed_here)>0)
				
				if(the_hitpoint == MY_HIT_HEAD){

					damage_to_really_do *= cvar_val(float, pcvar_headshot_damage_mult)

				}
				static Float:origin[3]

				entity_get_vector(pTouched, EV_VEC_origin, origin)

				bleed_fx_for_projectile_funcs(pTouched,origin,the_hitpoint == MY_HIT_HEAD)

				sh_extra_damage(pTouched,oid,max_macro(1,floatround(damage_to_really_do)),
													the_hitpoint,
													SH_DMG_NORM,
													_,_,_,
													SH_NEW_DMG_SUPER_MELEE,
													custom_dmg_id_laralel_spear,
													-1)
			}
			if(!is_valid_ent(pToucher)){

				return PLUGIN_CONTINUE
			}
			//always set to false
			entity_set_int(pToucher,EV_INT_iuser1, false)
			if(is_user_connected(has_touched_enemy_player)){

				entity_set_int(pToucher, EV_INT_iuser3, max_macro(0,num_collaterals_left-1))

				if(DEBUG){
					sh_chat_message(oid,gHeroID,"You got a collateral!")
				}
			}
			static Float:the_speed = 1.0


			the_speed = vector_length_var(speed,3)


			if(the_speed > 100.0){

				//lets not allow any nan so we stay sane
				//its low enough to look visually "hampered" by the ammount of humans it goes through


				multiply_3d_vector_by_scalar(speed,they_are_in_godmode?0.78:0.4,speed)


				entity_set_vector(pToucher,EV_VEC_velocity,speed)
			
			}
			//set pickability status
			entity_set_int(pToucher,EV_INT_iuser2,true)
			return PLUGIN_HANDLED
		}
		return PLUGIN_CONTINUE
	}
	return PLUGIN_CONTINUE
}