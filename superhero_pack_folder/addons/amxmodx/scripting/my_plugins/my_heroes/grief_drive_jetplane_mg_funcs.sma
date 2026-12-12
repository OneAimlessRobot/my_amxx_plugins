#define I_WANT_CONSTANTS
#define I_WANT_QUICK_CHECKS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_MISC_FUNCS_3
#include "../my_include/superheromod.inc"
#include "jetplane_inc/sh_jetplane_funcs.inc"
#include "jetplane_inc/sh_jetplane_mg_funcs.inc"
#include "jetplane_inc/sh_jetplane_rocket_funcs.inc"
#include "jetplane_inc/sh_grief_drive_get_set.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"


#define PLUGIN "Superhero grief_drive JETGATLING funcs"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"

#define LAUNCH_SAFETY_DIST 100

#define P_MACHINEGUN_MODEL "models/shmod/grief_drive/jetplane/gunz/mountgun/mountgun.mdl"
#define GUN_SHELL "models/shmod/grief_drive/jetplane/projectiles/rshell.mdl"
#define MACHINE_GUN_SOUND "shmod/grief_drive/jetsounds/weapons/mg/m60-1.wav"


#define MG_THINK_PERIOD 0.05


#define JETPLANE_MG_CLASSNAME "grief_drive_mg"

#define JETPLANE_SHELL_CLASSNAME "grief_drive_bullet"

#define MG_SHELL_PERIOD 0.05
#define MG_SHELL_THINK_PERIOD 0.05

#define MG_SHELL_LIFE 10.0


#define MG_SHELL_HEADSHOT_DIST_THRESHOLD 30.0

stock Float:jetplane_mg_min_dims[3]={-30.0,-30.0,-30.0}
stock Float:jetplane_mg_max_dims[3]={30.0,30.0,30.0}

stock const Float:jetplane_origin_mg_offsets[3]={0.0,0.0,10.0}

new user_mg[SH_MAXSLOTS+1]


new pcvar_jetplane_mg_dmg,
		pcvar_jetplane_mg_bulletspeed,
		pcvar_jetplane_mg_ammo,
		pcvar_fake_headshots_allowed_here,
		pcvar_armor_piercing,
		pcvar_armor_piercing_pct;

new const DEBUG = 0

new dmg_source_name_short_mg_gatling[SAFE_BUFFER_SIZE+1]="grief_drive_bullet"
new dmg_source_name_log_mg_gatling[SAFE_BUFFER_SIZE+1]="grief_drive_bullet"
new custom_dmg_id_mg_gatling

public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	pcvar_jetplane_mg_ammo = create_cvar("grief_drive_jetplane_mg_ammo", "5")
	pcvar_jetplane_mg_dmg = create_cvar("grief_drive_jetplane_mg_dmg", "5")
	pcvar_jetplane_mg_bulletspeed = create_cvar("grief_drive_jetplane_mg_bulletspeed", "5")
	pcvar_fake_headshots_allowed_here = create_cvar("grief_drive_jetplane_mg_fake_headshots_on", "1")
	pcvar_armor_piercing = create_cvar("grief_drive_jetplane_mg_shells_armor_piercing", "1")
	pcvar_armor_piercing_pct = create_cvar("grief_drive_jetplane_mg_shells_armor_piercing_pct", "0.5",_,_,true,0.1,true,0.9)
	
	register_forward(FM_CmdStart, "CmdStart");
	register_think(JETPLANE_MG_CLASSNAME, "mg_think")
	register_think(JETPLANE_SHELL_CLASSNAME, "shell_think")

	register_entity_as_wall_touchable(JETPLANE_SHELL_CLASSNAME,"shell_hit_wall")
	register_touch(JETPLANE_SHELL_CLASSNAME,JETPLANE_FUSELAGE_CLASSNAME,"shell_hit_jet")
	register_custom_touchable(JETPLANE_SHELL_CLASSNAME,"shell_hit_player",player_vector,1)
	
}

public plugin_natives(){

	register_native("mg_destroy","_mg_destroy");
	register_native("spawn_jetplane_mg","_spawn_jetplane_mg");
	register_native("get_user_jet_shells","_get_user_jet_shells");
	register_native("reset_jet_shells","_reset_jet_shells");
	
}
public plugin_cfg(){

	gHeroID = grief_drive_get_hero_id()

	custom_dmg_id_mg_gatling=sh_log_custom_damage_source(gHeroID,
				dmg_source_name_short_mg_gatling,
				dmg_source_name_log_mg_gatling,
				0)
}

public sh_round_end(){


	remove_entity_name(JETPLANE_SHELL_CLASSNAME)

}
get_jet_shells(jet_id){

	new num_shells=pev(jet_id,pev_iuser2)
	return num_shells;
	
}
set_jet_shells(jet_id, the_shells){

	set_pev(jet_id,pev_iuser2,the_shells)
}
public _reset_jet_shells(iPlugins,iParams){
	new jet_id=get_param(1)
	
	set_pev(jet_id,pev_iuser2,cvar_val(num, pcvar_jetplane_mg_ammo))
}
public _get_user_jet_shells(iPlugins,iParams){
	
	new id=get_param(1)
	return get_jet_shells(jet_get_user_jet(id))
	
}
set_user_jet_shells(id, the_shells){

	set_jet_shells(jet_get_user_jet(id),the_shells)
	
}
public _spawn_jetplane_mg(iPlugins,iParams){
	
	new id=get_param(1)
	new jetplane_id=jet_get_user_jet(id)
	
	
	new material[128]
	new health[128]	
	new Float:jetplane_orig[3]
	pev(jetplane_id,pev_origin,jetplane_orig)
	new mg_id = create_entity( "func_breakable" );
	if(!is_valid_ent(mg_id)||(mg_id <= 0)) {
		
		sh_chat_message(id,gHeroID,"Mg failed to spawn")
		return
	}
	user_mg[id]=mg_id
	set_pev(mg_id,pev_owner,id)
	set_pev(mg_id, pev_takedamage, DAMAGE_YES)
	set_pev(mg_id, pev_solid, SOLID_TRIGGER)
	set_pev(mg_id , pev_classname, JETPLANE_MG_CLASSNAME)
	engfunc(EngFunc_SetModel, mg_id , P_MACHINEGUN_MODEL)
	float_to_str(1250.0,health,127)
	num_to_str(2,material,127)
	DispatchKeyValue(  mg_id , "material", material );
	DispatchKeyValue(  mg_id , "health", health );
	set_pev(mg_id,pev_rendermode,kRenderTransAlpha)
	set_pev(mg_id,pev_renderfx,kRenderFxGlowShell)
	new alpha=255;
	set_pev(mg_id,pev_renderamt,float(alpha))
	entity_set_vector(mg_id, EV_VEC_mins,jetplane_mg_min_dims)
	entity_set_vector(mg_id, EV_VEC_maxs,jetplane_mg_max_dims)
	jetplane_orig[0]+=jetplane_origin_mg_offsets[0]
	jetplane_orig[1]+=jetplane_origin_mg_offsets[1]
	jetplane_orig[2]+=jetplane_origin_mg_offsets[2]
	set_pev(mg_id,pev_origin,jetplane_orig)
	set_pev(mg_id, pev_nextthink, get_gametime() + MG_THINK_PERIOD)
}
public CmdStart(id, uc_handle)
{
	
	
	if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
	if(!is_user_alive(id)){
			
		return FMRES_IGNORED
	}
	if(!jet_deployed(id)){
		return FMRES_IGNORED
	}
	if(sh_get_stun(id)) return FMRES_IGNORED

	new button = get_uc(uc_handle, UC_Buttons);
	new clip, ammo, weapon = get_user_weapon(id, clip, ammo);
	
	if((weapon==CSW_KNIFE)){
		if(user_mg[id]>0){
			if(button & IN_ATTACK)
			{
				button &= ~IN_ATTACK;
				set_uc(uc_handle, UC_Buttons, button);
				//retrieve gatling loaded
				new gatling_loaded=entity_get_int(user_mg[id],EV_INT_iuser1)
				if(!gatling_loaded) return FMRES_IGNORED
				if(!get_user_jet_shells(id))
				{
					client_print(id, print_center, "You are out of shells")
					return FMRES_IGNORED
				}
				launch_shell(id)
				
			}
		}
		else{
			
			client_print(id, print_center, "MG is unnavailable. Please try again later.")
			
		}
	}
	
	return FMRES_IGNORED;
}


public shell_think(ent){


	if (!is_valid_ent(ent)) return
	
	new owner=entity_get_edict(ent, EV_ENT_owner)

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

	entity_set_float(ent, EV_FL_fuser2, life_time_curr_here- MG_SHELL_THINK_PERIOD)

	entity_set_float( ent, EV_FL_nextthink, floatadd(get_gametime( ) ,MG_SHELL_THINK_PERIOD));


}
//----------------------------------------------------------------------------------------------
public mg_think(ent)
{
	if ( !is_valid_ent(ent) ) return
	
	
	static Float:vEnd[3], Float:gametime,Float:Pos[3]
	pev(ent, pev_origin, Pos)
	pev(ent, pev_vuser1, vEnd)
	gametime = get_gametime()
	new owner=pev(ent,pev_owner)
	new bool:jet_deployed_here = bool:jet_deployed(owner)
	new Float:mg_health
	
	pev(ent,pev_health,mg_health)


	
	if ( (mg_health<1000.0)) {
		mg_destroy(owner)
		sh_chat_message(owner,gHeroID,"jet mg died!")

		return
	}
	if(jet_deployed_here){
		new user_jet=jet_get_user_jet(owner)
		static Float:vOrigin[3]
		entity_get_vector(user_jet, EV_VEC_origin, vOrigin)
		vOrigin[0]+=jetplane_origin_mg_offsets[0]
		vOrigin[1]+=jetplane_origin_mg_offsets[1]
		vOrigin[2]+=jetplane_origin_mg_offsets[2]
		entity_set_origin(ent, vOrigin)
		
		static Float:angles[3]
		entity_get_vector(user_jet, EV_VEC_v_angle, angles)
		entity_set_vector(ent, EV_VEC_v_angle, angles)
		entity_get_vector(user_jet, EV_VEC_angles, angles)
		entity_set_vector(ent, EV_VEC_angles, angles)
		entity_set_vector(ent, EV_VEC_velocity, NULL_VECTOR)
		new Float:current_mg_loading_time=entity_get_float(ent,EV_FL_fuser1)
		if(!entity_get_int(ent,EV_INT_iuser1)){
		
			if(current_mg_loading_time>0.0){
				entity_set_float(ent,EV_FL_fuser1,current_mg_loading_time-MG_THINK_PERIOD)
			}
			else{
				entity_set_int(ent,EV_INT_iuser1,1)
				entity_set_float(ent,EV_FL_fuser1,0.0)

			}
		}
	}
	set_pev(ent, pev_nextthink, gametime + MG_THINK_PERIOD)
}

launch_shell(id)
{
	
	if(!is_valid_ent(user_mg[id])) return PLUGIN_HANDLED

	static Float:Origin[3], Float:vAngle[3], Ent

	entity_get_vector(user_mg[id], EV_VEC_origin , Origin)
	entity_get_vector(id, EV_VEC_v_angle, vAngle)
	
	Origin[2]+=(jetplane_mg_max_dims[2]+10.0)
	
	Ent = create_entity("info_target")
	
	if (!Ent){
		sh_chat_message(id,gHeroID,"shell failed!");
		return PLUGIN_HANDLED
	}
	entity_set_string(Ent, EV_SZ_classname, JETPLANE_SHELL_CLASSNAME)
	entity_set_model(Ent, GUN_SHELL)
	
	static Float:MinBox[3] = {-1.0, -1.0, -1.0},
		Float:MaxBox[3] = {1.0, 1.0, 1.0}
	entity_set_vector(Ent, EV_VEC_mins, MinBox)
	entity_set_vector(Ent, EV_VEC_maxs, MaxBox)
	
	
	entity_set_origin(Ent, Origin)
	entity_set_vector(Ent, EV_VEC_angles, vAngle)
	
	entity_set_int(Ent, EV_INT_solid, SOLID_BBOX)
	entity_set_int(Ent, EV_INT_movetype, MOVETYPE_BOUNCEMISSILE)
	entity_set_edict(Ent, EV_ENT_owner, id)
	
	static Float:bullet_place_dir_vec[3],
			Float:Velocity[3],
			Float:dest_origin[3]
	new user_jet=jet_get_user_jet(id)
	velocity_by_aim(user_jet, LAUNCH_SAFETY_DIST, bullet_place_dir_vec)
	
	add_3d_vectors(Origin,bullet_place_dir_vec,dest_origin)

	entity_set_origin(Ent, dest_origin)

	velocity_by_aim(user_jet, floatround(cvar_val(float, pcvar_jetplane_mg_bulletspeed)), Velocity)
	

	entity_set_vector(Ent, EV_VEC_velocity ,Velocity)
	
	set_user_jet_shells(id,get_user_jet_shells(id)-1)

	//set gatling loaded
	entity_set_int(user_mg[id],EV_INT_iuser1,0)
	//set gatling loading timeout
	entity_set_float(user_mg[id],EV_FL_fuser1,MG_SHELL_PERIOD)
	
	//the life
	entity_set_float(Ent,EV_FL_fuser2, MG_SHELL_LIFE)



	emit_sound(id, CHAN_WEAPON, MACHINE_GUN_SOUND , VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	trail(Ent,PINK,10,2)
	
	entity_set_float( Ent, EV_FL_nextthink, floatadd(get_gametime( ) ,MG_SHELL_THINK_PERIOD));
	return PLUGIN_CONTINUE
}

public shell_hit_wall(pToucher, pTouched){


	if(!is_valid_ent(pToucher)) return


	static Float:origin[3]
	entity_get_vector(pToucher,EV_VEC_origin,origin);

	make_sparks(origin);
	gun_shot_decal(origin)

	if(!is_valid_ent(pTouched)){
		
		remove_entity_safe(pToucher)
		return
	}
	
	static szClassname[32]
	entity_get_string(pTouched,EV_SZ_classname,szClassname, charsmax(szClassname))
	if(equal(szClassname,"func_breakable")){
		static Float:bullet_launch_pos[3]
				
		entity_get_vector(pToucher,EV_VEC_vuser1,bullet_launch_pos)

		new owner=entity_get_edict(pToucher,EV_ENT_owner)
		
		ExecuteHamB(Ham_TakeDamage, pTouched, pToucher, owner,
				cvar_val(float, pcvar_jetplane_mg_dmg),
				0);

	} 
	remove_entity_safe(pToucher)

}

public shell_hit_player(pToucher, pTouched){


	if(!is_valid_ent(pToucher)){
		
		return PLUGIN_CONTINUE

	}

	
	if(!is_user_alive(pTouched)){

		return PLUGIN_CONTINUE

	}

	static oid;
	oid = entity_get_edict(pToucher, EV_ENT_owner)
	
	if(!is_user_connected(oid)){

		return PLUGIN_CONTINUE
	}

	if(sh_clients_are_same_team(pTouched,oid)||(pTouched==oid)){

		return PLUGIN_CONTINUE

	}


	static Float:origin[3],
		Float:velocity[3],
		my_hitpoint_enum:the_hitpoint,
		bool:headshot=false
	

	headshot = false;
	

	entity_get_vector(pToucher,EV_VEC_vuser2,velocity)
	

	static Float:damage;
	
	damage = cvar_val(float, pcvar_jetplane_mg_dmg);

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


	the_hitpoint= get_projectile_hit_hitpoint(pToucher,
										pTouched,
										velocity,
										cvar_val(num, pcvar_fake_headshots_allowed_here)>0)
	if(the_hitpoint==MY_HIT_HEAD){
		
		headshot=true;
		damage*=4;
	}


	static sh_extra_damage_result:the_extra_damage_result;
	
	the_extra_damage_result = sh_extra_damage(pTouched,oid,floatround(damage),
																		the_hitpoint,
																		SH_DMG_NORM,
																		_,_,_,
																		DMG_BULLET,
																		SH_NEW_DMG_SUPER_BULLET,
																		custom_dmg_id_mg_gatling,100);

	if((the_extra_damage_result>enum_zero)||(the_extra_damage_result ==SH_DMG_RESULT_DMG_KILLED_OPPONENT)){
			
		entity_get_vector(pToucher,EV_VEC_origin,origin);

		bleed_fx_for_projectile_funcs(pTouched,origin,headshot)

	}
	
	remove_entity_safe(pToucher)
	
	return PLUGIN_CONTINUE

}

public shell_hit_jet(pToucher, pTouched)
{

	if(!is_valid_ent(pToucher)) return

	new the_owner=entity_get_edict(pToucher,EV_ENT_owner)
	if((pTouched==jet_get_user_jet(the_owner))){

		remove_entity_safe(pToucher)
		return

	}

	new jet_owner=entity_get_edict(pTouched,EV_ENT_owner)

	if(is_user_alive(jet_owner)){
		new CsTeams:att_team=cs_get_user_team(the_owner),
			CsTeams:vic_team=cs_get_user_team(jet_owner);
		if(att_team!=vic_team){
			jet_hurt_user_jet(jet_owner,the_owner,pToucher,cvar_val(float, pcvar_jetplane_mg_dmg))
		}
	}
	remove_entity_safe(pToucher)
}
public plugin_precache()
{
	engfunc(EngFunc_PrecacheModel,GUN_SHELL)
	engfunc(EngFunc_PrecacheModel,P_MACHINEGUN_MODEL)
	engfunc(EngFunc_PrecacheSound, MACHINE_GUN_SOUND)
	
}

public _mg_destroy(iPlugin,iParams){
	
	new id= get_param(1)
	
	if(is_valid_ent(user_mg[id])){
		remove_entity_safe(user_mg[id]);
	}
	user_mg[id]=-1;
}