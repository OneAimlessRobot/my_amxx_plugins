

#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_PDATA_ALIASES
#define I_WANT_ENTITY_VECTORS
#define I_WANT_MISC_FUNCS_3
#define I_WANT_INIT_UTILITIES
#define I_WANT_QUICK_CHECKS

#define AUX_STUFF_GIVE_REAPI
#include "my_include/superheromod.inc"
#include "task_allocator_inc/task_allocator_aux_stuff.inc"
#include "my_heroes/jetplane_inc/sh_jetplane_funcs.inc"
#include "my_heroes/jetplane_inc/sh_grief_drive_get_set.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_inc.inc"
#include "my_heroes/track_fx_inc/track_fx.inc"
#include "my_heroes/sh_aux_stuff/sh_pokemon_dmg_framework.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"



#define PLUGIN "Superhero grief_drive jetty funcs"
#define VERSION "1.0.0"
#include "my_include/my_author_header.inc"



stock Float:jetplane_min_dims[3]={-22.88,-22.88,-6.933}
stock Float:jetplane_max_dims[3]={22.88,22.88, 6.933}

#define JETPLANE_GRAVITY_MULT 1.0
#define JETPLANE_PHYS_UPDATE_TIME 0.05

#define GIRL_ARM_STRENGTH_COEFF 1.0
#define JETPLANE_THRUST 160.0
#define JETPLANE_MAX_TURN_SPEED_THRESHOLD 1.0
#define JETPLANE_MAX_SPEED_BOUNCE_RATIO 50.0
#define JETPLANE_MIN_TURN_CONST 0.5
#define JETPLANE_MIN_CRASH_SPEED_COEFF 0.85
#define JETPLANE_MAX_BRAKE_SPEED_THRESHOLD 0.5
#define JETPLANE_MIN_BRAKE_CONST 0.0
#define JETPLANE_MASS 1.0
#define JETPLANE_CAR 0.040
#define JETPLANE_DIAMETER 16.666667
#define JETPLANE_AREA ((JETPLANE_DIAMETER*JETPLANE_DIAMETER)*M_PI)
#define JETPLANE_AIR_RESISTANCE 0.013
#define JETPLANE_DRAG_CONST (JETPLANE_AREA*JETPLANE_CAR*JETPLANE_AIR_RESISTANCE)

//bits: 00
//numbers: 0 through 3
//first bit: enable alternate stuff for movetype
//second: enable alternative stuff for solid type
//zero bits set: do neither
//


enum testing_flags_for_movement(<<=1){

	no_testing = 0,
	movetype_testing = 1,
	solid_testing



}
new testing_flags_for_movement:bitmask_for_testing = solid_testing

#define JETPLANE_FLY_SOUND "shmod/grief_drive/jetsounds/engine/idle-loop.wav"

#define JETPLANE_ACCEL_PER_SEC (JETPLANE_THRUST/JETPLANE_MASS)



#define JETPLANE_MODEL "models/shmod/grief_drive/jetplane/fuselage/airattack_plane.mdl"
#define JETPLANE_CAMERA_MODEL "models/shmod/camman/camera/camera.mdl"



// GLOBAL VARIABLES

#define JET_CHARGE_PERIOD 0.15
#define JET_HUD_PERIOD 0.1666667
#define JET_SOUND_PERIOD 0.166667

#define JET_FLY_THRESHOLD 250.0

#define JET_THINK_PERIOD 0.0333
#define JET_MINIMUM_SPEED 1.0
#define JET_MINIMUM_BOUNCE_SPEED 40.0
#define JET_RESTITUTION_COEFF 0.35
#define JET_TRAIL_LIFE_PERIOD 1.0
#define JET_TRAIL_LIFE_INPUT_VALUE (floatround(JET_TRAIL_LIFE_PERIOD*10.0)+1)

//Between 0.0 and 2.0
#define TURNING_SLOWDOWN_FACTOR 1.7

#define JET_AVG_SPEED_CALC_PERIOD 0.1666667
#define JET_CHARGE_RATE 1000.0

#define CAMERA_DIST 210.0
stock const jetplane_color[4]={100,100,100,50}



new dmg_source_name_short_grief_drive_mayday[SAFE_BUFFER_SIZE+1]="mayday"
new dmg_source_name_log_grief_drive_mayday[SAFE_BUFFER_SIZE+1]="mayday"
new custom_dmg_id_grief_drive_mayday

stock hud_sync_jetplane
stock ham_is_here=0
stock ham_is_on=0
stock HamHook:the_damage_ham_hook;

new g_jetplane_loaded_mask = 0xFFFF
new g_jetplane_armed_mask = 0
new g_jetplane_deployed_mask = 0
new g_jetplane_trail_engaged_mask = 0
new g_jetplane_sound_was_on_mask = 0
new g_jetplane_sound_is_on_mask = 0
new g_jetplane[SH_MAXSLOTS+1];
new Float:g_jetplane_turn_data[SH_MAXSLOTS+1][5];
new Float:g_jetplane_telemetry_data[SH_MAXSLOTS+1][4];
new camera[SH_MAXSLOTS+1]

new pcvar_jetplane_cooldown,
pcvar_jetplane_hp,
pcvar_jet_init_speed,
pcvar_jetplane_enable_gravity,
pcvar_jetplane_enable_air_drag,
pcvar_jetplane_enable_speed_limiter;


new pcvar_jetplane_speed,
pcvar_accelerate_const,
pcvar_brake_const,
pcvar_turn_inc_const,
pcvar_max_turn_const,
pcvar_stabilizer_mushyness

//cvar_val(float, pcvar_

stock JET_LOAD_TASKID,
		JET_CHARGE_TASKID

new buff_for_jetplane_sound_task_struct[init_timer_entity_struct] = {"Jetplane_global_sound_monitor","jet_sound_task",JET_HUD_PERIOD,-1,-1},
	buff_for_jetplane_hud_task_struct[init_timer_entity_struct] = {"Jetplane_global_hud_monitor","jet_hud_task",JET_HUD_PERIOD,-1,-1}


static const BBOX_DEBUG = 0

#include "my_heroes/grief_drive_jetplane_engine_funcs.inl"
#include "my_heroes/grief_drive_jetplane_bomb_funcs.inl"
#include "my_heroes/grief_drive_jetplane_mg_funcs.inl"
#include "my_heroes/grief_drive_jetplane_radio_funcs.inl"
#include "my_heroes/grief_drive_jetplane_rocket_funcs.inl"
#include "my_heroes/grief_drive_jetplane_main_forwards.inl"
#include "my_heroes/grief_drive_jetplane_controls.inl"


//new const DEBUG = 0

//----------------------------------------------------------------------------------------------
public plugin_init()
{
	// Plugin Info
	register_plugin(PLUGIN, VERSION, AUTHOR)

	pcvar_jetplane_hp = create_cvar("grief_drive_jetplane_hp", "5")
	pcvar_jetplane_cooldown = create_cvar("grief_drive_jetplane_cooldown", "5")
	pcvar_jet_init_speed = create_cvar("grief_drive_jetplane_init_speed", "5")
	pcvar_jetplane_enable_gravity = create_cvar("grief_drive_jetplane_enable_gravity", "0")
	pcvar_jetplane_enable_air_drag = create_cvar("grief_drive_jetplane_enable_air_drag", "1")
	pcvar_jetplane_enable_speed_limiter = create_cvar("grief_drive_jetplane_enable_speed_limiter", "1")
	
	pcvar_jetplane_speed = create_cvar("grief_drive_jetplane_speed", "5")
	pcvar_accelerate_const = create_cvar("grief_drive_jetplane_accelerate_const", "5")
	pcvar_brake_const = create_cvar("grief_drive_jetplane_brake_const", "5")
	pcvar_turn_inc_const = create_cvar("grief_drive_jetplane_turn_inc_const","5")
	pcvar_max_turn_const = create_cvar("grief_drive_jetplane_max_turn_const","5")
	pcvar_stabilizer_mushyness = create_cvar("grief_drive_jetplane_stabilizer_mushyness","0.25");
	
	hud_sync_jetplane=CreateHudSyncObj()

	register_clcmd("nightvision","ToggleNVG")

	register_clcmd("kickstand","kickstand_trigger")



	register_forward(FM_CmdStart, "WeaponCMD");

	register_think(JETPLANE_FUSELAGE_CLASSNAME, "jet_think")
	RegisterHam(Ham_TakeDamage,"player","jet_Damage",_,true)
	
	register_entity_as_wall_touchable(JETPLANE_FUSELAGE_CLASSNAME,"FwdTouchWorld")
	register_touch(JETPLANE_FUSELAGE_CLASSNAME,JETPLANE_FUSELAGE_CLASSNAME,"FwdTouchWorld")
	hud_sync_jetplane=CreateHudSyncObj();

	JET_LOAD_TASKID=allocate_typed_task_id(player_task)
	JET_CHARGE_TASKID=allocate_typed_task_id(player_task)

	init_monitor_entity_based_global_struct(buff_for_jetplane_hud_task_struct)
	init_monitor_entity_based_global_struct(buff_for_jetplane_sound_task_struct)


	init_gravity_pcvar()

	engine_init()
	jetplane_rocket_init()
	jetplane_mg_init()
	jetplane_radio_init()
	jetplane_bomb_init()
}




explode_jet_entity(jet){
	explosion(gHeroID,jet,cvar_val(float, pcvar_jetplane_hp),cvar_val(float, pcvar_jetplane_hp)
								,_,-1.0,1,_,1.1,_,_,_,custom_dmg_id_grief_drive_mayday,_,100,true)

	explosion_custom_entity(jet,cvar_val(float, pcvar_jetplane_hp),cvar_val(float, pcvar_jetplane_hp),JETPLANE_FUSELAGE_CLASSNAME,
				_,
				explosion_sfx_show_nothing,_,_,true)

	explosion_custom_entity(jet,
		cvar_val(float, pcvar_jetplane_hp),
		cvar_val(float, pcvar_jetplane_hp),
		"func_breakable",
		_,
		explosion_sfx_show_nothing,_,_,false)
	
}
public _jet_get_user_jet(iPlugin,iParams){
	new id=get_param(1)
	
	return g_jetplane[id]
	
	
}

jet_hurt_user_jet(id,attacker,damage_entity,Float:damage_to_do){
	
	if(!sh_is_active()){
		return
	}
	if(pev_valid(damage_entity)!=2){
		return
	}
	if(!is_user_alive(id)||!is_user_connected(attacker)){
		return
	}
	if(!sh_get_user_has_hero(attacker,gHeroID)){
		return
	}
	if(pev_valid(g_jetplane[id])!=2){
		return
	}
	if(!Get_BitVar(g_jetplane_deployed_mask, id)){
		return
	}
	ExecuteHamB(Ham_TakeDamage, g_jetplane[id], damage_entity, attacker, damage_to_do, 0);
	
}
public _jet_loaded(iPlugin,iParams){
	new id=get_param(1)
	
	return Get_BitVar(g_jetplane_loaded_mask, id)
	
	
}
public _jet_deployed(iPlugin,iParams){
	new id=get_param(1)
	
	return Get_BitVar(g_jetplane_deployed_mask, id)
	
	
}
public _grief_drive_jet_charge_user(iPlugin, iParams){
	
	new id= get_param(1)



	if(!is_user_alive(id)) return

	if(!sh_get_user_has_hero(id,gHeroID)) return
	

	if(!Get_BitVar(g_jetplane_loaded_mask, id)){
		
		sh_chat_message(id,gHeroID,"Jet not loaded")
		return
	}

	if(task_exists(id+JET_CHARGE_TASKID)){
		return
	}
	static Float:Origin[3]
	
	entity_get_vector(id, EV_VEC_origin , Origin)

	UnSet_BitVar(g_jetplane_loaded_mask, id);
	UnSet_BitVar(g_jetplane_armed_mask, id);
	g_jetplane[id] = create_entity( "func_breakable" );
	static NewEnt;
	NewEnt = g_jetplane[id]
	if(!is_valid_ent(NewEnt)||(NewEnt <= 0)) {
		
		return
	}
	set_pev(NewEnt, pev_classname, JETPLANE_FUSELAGE_CLASSNAME)
	engfunc(EngFunc_SetModel, NewEnt, JETPLANE_MODEL)

	set_pev(NewEnt, pev_health, 0.0)
	set_pev(NewEnt, pev_movetype, MOVETYPE_NOCLIP) //5 = movetype_fly, No grav, but collides.
	set_pev(NewEnt, pev_solid, SOLID_NOT)
	set_pev(NewEnt, pev_takedamage, DAMAGE_NO)
	set_pev(NewEnt,pev_rendermode,kRenderTransAlpha)
	set_pev(NewEnt,pev_renderfx,kRenderFxGlowShell)
	
	set_pev(NewEnt,pev_renderamt,float(100))
	set_pev(NewEnt,pev_owner,id)
	entity_set_origin(NewEnt, Origin)
	charge_task(id+JET_CHARGE_TASKID)
	
}
public jet_Damage(this, idinflictor, idattacker, Float:damage, damagebits){
	
	if(!sh_is_active() || !is_user_connected(this)||!is_user_alive(this)||!sh_get_user_has_hero(this,gHeroID)) return HAM_IGNORED
	
	if(!Get_BitVar(g_jetplane_deployed_mask, this)) return HAM_IGNORED
	

	if(!is_valid_ent(g_jetplane[this])) return HAM_IGNORED

	if(entity_get_float(g_jetplane[this],EV_FL_health)<1000.0){
		return HAM_IGNORED
	}
	damage=0.0;
	return HAM_SUPERCEDE
	
	
	
}
public jet_itself_Damage(this, idinflictor, idattacker, Float:damage, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)!=2){
		return HAM_IGNORED
	
	}
	
	if(!entity_is_of_classname(this, JETPLANE_FUSELAGE_CLASSNAME)){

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
	
	static jet_owner;

	jet_owner = pev(this,pev_owner)
	
	if(sh_clients_are_same_team(idattacker,jet_owner)){

		return HAM_SUPERCEDE
	
	}
	
	if(pev_valid(this)){

		static owner_inflictor;
		
		owner_inflictor = pev(idinflictor, pev_owner)

		set_pev(this,pev_dmg_inflictor,!is_user_connected(idinflictor)?owner_inflictor:idinflictor)
			
			
		SetHamParamFloat(4,damage
								*
					(sh_get_id_bit(jet_owner,SH_IS_BURNING)?4.0:1.0)
								*
					(sh_get_id_bit(jet_owner,SH_IS_FROZEN)?4.0:1.0))

		
		
	}

	return HAM_IGNORED;
}

public _grief_drive_jet_uncharge_user(iPlugin,iParams){
	new id=get_param(1)
	
	uncharge_user(id)
	
	
}
uncharge_user(id){
	
	if(!Get_BitVar(g_jetplane_armed_mask, id)){
		Set_BitVar(g_jetplane_loaded_mask, id)
	}
	if(pev_valid(g_jetplane[id])==2){
		jet_destroy_aux(id)
	}
	
	
}

jet_deploy(id, jetplane_id){

	if(!is_valid_ent(jetplane_id)){
		
		return;
	}
	if(!is_user_alive(id)){
		
		return
	}
	if(!sh_get_user_has_hero(id,gHeroID)){
		
		return
	}

	Set_BitVar(g_jetplane_deployed_mask,id);
	static Float:health_to_set;
	
	pev(g_jetplane[id],pev_health,health_to_set)
	set_pev(g_jetplane[id],pev_health,1000.0+health_to_set)

	static material[128]
	num_to_str(_:MAT_METAL,material,charsmax(material))
	DispatchKeyValue( g_jetplane[id], "material", material );
	DispatchSpawn(g_jetplane[id])

	

	set_pev(jetplane_id, pev_takedamage, DAMAGE_YES);

	Set_BitVar(g_jetplane_user_controls_mask[id],jetplane_on_the_ground);
	
	set_pev(jetplane_id, pev_movetype, (bitmask_for_testing&movetype_testing)?(Get_BitVar(g_jetplane_user_controls_mask[id],jetplane_on_the_ground)?(MOVETYPE_STEP):MOVETYPE_BOUNCEMISSILE):MOVETYPE_BOUNCEMISSILE) 
	
	set_pev(jetplane_id, pev_solid, (bitmask_for_testing&solid_testing)?(Get_BitVar(g_jetplane_user_controls_mask[id],jetplane_on_the_ground)?(SOLID_SLIDEBOX):SOLID_BBOX):SOLID_BBOX)

	
	set_pev(jetplane_id,pev_gravity, cvar_val(bool, pcvar_jetplane_enable_gravity)?JETPLANE_GRAVITY_MULT*0.15:0.0)
	
	engfunc(EngFunc_SetSize,jetplane_id, jetplane_min_dims,jetplane_max_dims)

	if(get_user_gravity(id)>0.0){
		set_user_gravity(id,0.0)
	
	}

	set_pev(jetplane_id,pev_renderamt,255.0)
	set_pev(id, pev_takedamage, DAMAGE_NO)
	set_pev(id, pev_solid, SOLID_NOT)
	set_pev(id, pev_movetype, MOVETYPE_NONE)
	set_pev(id, pev_effects, EF_NODRAW)

	reset_jet_fuel(jetplane_id)
	reset_jet_bombs(jetplane_id)
	reset_jet_shells(jetplane_id)
	reset_jet_rockets(jetplane_id)
	reset_jet_scans(jetplane_id)
	Set_BitVar(g_jetplane_armed_mask, id)
	sh_assign_id_bit(id,SH_CONTROLLING_VEHICLE,true)
	
	camera[id] = create_entity("info_target")
	static Float:origin[3],
			Float:init_speed[3],
			Float:angles[3],
			Float:v_angle[3]
		
	my_velocity_by_aim(id,cvar_val(float, pcvar_jet_init_speed),init_speed)
	pev(jetplane_id,pev_origin,origin)
	origin[2]+=jetplane_max_dims[2]+100.0
	set_pev(jetplane_id,pev_origin,origin)
	origin[0]+=jetplane_max_dims[0]
	entity_get_vector(id, EV_VEC_v_angle, v_angle)
	entity_get_vector(id, EV_VEC_angles, angles)
	entity_set_vector(jetplane_id, EV_VEC_angles, angles)
	entity_set_vector(jetplane_id, EV_VEC_v_angle, v_angle)
	v_angle[0] = - v_angle[0]
	if(camera[id] > 0)
	{
		entity_set_string(camera[id], EV_SZ_classname, "grief_drive_jetplane_camera")
		entity_set_int(camera[id], EV_INT_solid, SOLID_NOT)
		entity_set_int(camera[id], EV_INT_movetype, MOVETYPE_NOCLIP)
		engfunc(EngFunc_SetSize,camera[id], Float:{-1.0,-1.0,-1.0}, Float:{1.0,1.0,1.0})
		engfunc(EngFunc_SetModel,camera[id], JETPLANE_CAMERA_MODEL)
		set_rendering(camera[id], kRenderFxGlowShell, 0, 0, 0, kRenderTransColor, 0)
		
		
		entity_set_origin(camera[id], origin)
		entity_set_vector(camera[id], EV_VEC_angles, v_angle)
		
		attach_view(id, camera[id])
	}
	set_pev(jetplane_id,pev_velocity,init_speed)
	spawn_jetplane_mg(id)
	spawn_jetplane_law(id)
	if(!ham_is_here){
		the_damage_ham_hook=RegisterHam(Ham_TakeDamage,"func_breakable","jet_itself_Damage",_,true)
		ham_is_here=1;
	}
	if(!ham_is_on){
		EnableHamForward(the_damage_ham_hook)
		ham_is_on=1;
	}
	bzero_float_with_index(g_jetplane_telemetry_data, id);
	bzero_float_with_index(g_jetplane_turn_data, id);
	g_jetplane_user_controls_mask[id]=0;
	Set_BitVar(g_jetplane_user_controls_mask[id],jetplane_engine_is_on);
	UnSet_BitVar(g_jetplane_trail_engaged_mask, id);
	
	if(!task_exists(id+JET_LOAD_TASKID)){
		set_task(cvar_val(float, pcvar_jetplane_cooldown),"load_jet",id+JET_LOAD_TASKID)
	}

	sh_switch_weapon(id,CSW_KNIFE)

	set_pev(jetplane_id, pev_nextthink, get_gametime() + JET_THINK_PERIOD)
}
public load_jet(id){
	id-=JET_LOAD_TASKID;
	
	Set_BitVar(g_jetplane_loaded_mask,id);
	sh_chat_message(id,gHeroID,"JET loaded");
	
	
}

public FwdTouchWorld( jet, World ) {
	

	if(!is_valid_ent(jet)) return

	if(pev_valid(jet)!=2){

		return
	}
	static owner,
			world_classname[128],
			bool:world_exploded
	owner =pev(jet,pev_owner)
	
	world_exploded = false

	static Float:vector_velocity[3],
			Float:the_actual_speed;

	the_actual_speed = get_entity_velocity(jet,vector_velocity)
	
	if(is_user_alive(owner)||!sh_get_user_has_hero(owner,gHeroID)){
		
		if((the_actual_speed/cvar_val(float, pcvar_jetplane_speed))>JETPLANE_MIN_CRASH_SPEED_COEFF){
			
			
			if(is_valid_ent(World)&&(pev_valid(World)>0)){
				entity_get_string(World,EV_SZ_classname,world_classname, charsmax(world_classname))
				if(equali(world_classname,JETPLANE_FUSELAGE_CLASSNAME)){

					explode_jet_entity(World)
					world_exploded= true
				}
			}

			explode_jet_entity(jet)
			
			if(world_exploded){
				static world_owner;
				world_owner = entity_get_edict(World,EV_ENT_owner)
				jet_destroy_aux(world_owner,true,world_owner)
			}
			jet_destroy_aux(owner,true,owner)


			return
			
		}
		
		if(!Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_end)&&!Get_BitVar(g_jetplane_user_controls_mask[owner],jetplane_on_the_ground)){
			
			if(the_actual_speed > JET_MINIMUM_BOUNCE_SPEED*(1.0/JET_RESTITUTION_COEFF)){
				multiply_3d_vector_by_scalar(vector_velocity,JET_RESTITUTION_COEFF,vector_velocity)
				set_pev(jet,pev_velocity,vector_velocity)
			}
			Set_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_start)
		}

	}

}
//----------------------------------------------------------------------------------------------
public jet_think(ent)
{
	if ( !is_valid_ent(ent) ) return

	if(!g_jetplane_deployed_mask){ //no one uses the jet here. thats what this means

		return
	
	}

	static Float:gametime,
			Float:Pos[3],
				owner;
	gametime = get_gametime()
	pev(ent, pev_origin, Pos)
	
	owner = pev(ent,pev_owner)
	
	if(!is_user_alive(owner)){

		return
	}
	if(!sh_get_user_has_hero(owner,gHeroID)||!Get_BitVar(g_jetplane_deployed_mask,owner)){

		return
	}
		
	static Float:jet_health,
			Float:max_jet_speed;
			
	max_jet_speed = cvar_val(float, pcvar_jetplane_speed)

	pev(ent,pev_health,jet_health)
		
	if ( (jet_health<1000.0)) {
		if(g_jetplane[owner]){
			

			static last_inflictor;
			last_inflictor = pev(g_jetplane[owner],pev_dmg_inflictor)

			explode_jet_entity(g_jetplane[owner])

			jet_destroy_aux(owner,true,last_inflictor)
			sh_chat_message(owner,gHeroID,"Someone took you out!")
			uncharge_user(owner)
		}
		return 
	}
	if(Get_BitVar(g_jetplane_deployed_mask,owner)){

		static Float:vOrigin[3],
				Float:v_angle[3],
				Float:angles[3],
				Float:velocity[3],
				Float:accel_thingie=0.0,
				Float:brake_thingie=0.0,
				Float:turn_thingie=0.0,
				Float:updown_thingie=0.0,
				Float:rolly_thingie=0.0;

		accel_thingie=0.0;
		brake_thingie=0.0;
		turn_thingie=0.0;
		updown_thingie=0.0;
		rolly_thingie=0.0;

		static Float:curr_speed_stab_coeff,
				Float:curr_speed_dampening_coeff,
				Float:starting_speed[3],
				Float:starting_speed_val;

		entity_get_vector(ent, EV_VEC_angles, angles)
		entity_get_vector(ent, EV_VEC_v_angle, v_angle)

		set_pev(owner,pev_velocity,NULL_VECTOR)
		
		entity_get_vector(ent, EV_VEC_origin, vOrigin)

		starting_speed_val = get_entity_velocity(ent,starting_speed)
		
		my_velocity_by_aim(ent, CAMERA_DIST,velocity)
		static Float:length;
		
		length = vector_length_var(velocity)
		static Float:vOriginCameraFinal[3]

		if(pev_valid(camera[owner])==2){
			
			entity_set_vector(camera[owner], EV_VEC_angles, v_angle)
			
			vOriginCameraFinal[1] = vOrigin[1]-(velocity[1]*(CAMERA_DIST/length))
			vOriginCameraFinal[2] = vOrigin[2]-(velocity[2]*(CAMERA_DIST/length))
			vOriginCameraFinal[2] += 40.0
			vOriginCameraFinal[0] = vOrigin[0]-(velocity[0]*(CAMERA_DIST/length))


			static tr;
			tr = create_tr2()
			if(tr>0){

				engfunc(EngFunc_TraceLine, vOrigin, vOriginCameraFinal, 0, camera[owner], tr);
				
				get_tr2(tr, TR_vecEndPos, vOriginCameraFinal);
				
				free_tr2(tr)
			}
			

			entity_set_origin(camera[owner],  vOriginCameraFinal)
			
		}
		
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_start)){
			
			g_jetplane_user_controls_mask[owner] = 0

			orient_entity_with_move_vector(ent,_,_,_,_,true)
			
			UnSet_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_start);
			Set_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_end);

			set_pev(ent, pev_nextthink, gametime + JET_THINK_PERIOD*2.0)
			return

			
		}
		else if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_end)){

			UnSet_BitVar(g_jetplane_user_controls_mask[owner], jetplane_skip_think_end)

		}

		static Float:max_turn_const,
				Float:mushyness_to_use,
				Float:turn_inc_const,
				Float:girlmuscle_const,
				attack_stat

		attack_stat = sh_check_player_boost_stage(owner, STAT_ATTACK_MULT)

		attack_stat = (attack_stat>=0)?attack_stat+1:(attack_stat)

		girlmuscle_const = max_macro(0.1,GIRL_ARM_STRENGTH_COEFF*float(attack_stat))
		mushyness_to_use = girlmuscle_const/(cvar_val(float,pcvar_stabilizer_mushyness))
		turn_inc_const = cvar_val(float,pcvar_turn_inc_const)*girlmuscle_const
		max_turn_const=cvar_val(float,pcvar_max_turn_const)*0.5*girlmuscle_const


		curr_speed_stab_coeff = clamp_macro((starting_speed_val/(max_jet_speed*JETPLANE_MAX_TURN_SPEED_THRESHOLD)),JETPLANE_MIN_TURN_CONST,1.0)
		curr_speed_dampening_coeff= clamp_macro(((max_jet_speed*JETPLANE_MAX_TURN_SPEED_THRESHOLD)*starting_speed_val)/(max_jet_speed*JETPLANE_MAX_TURN_SPEED_THRESHOLD),JETPLANE_MIN_TURN_CONST,1.0)
		entity_set_int(owner, EV_INT_effects, EF_NODRAW);
		entity_set_origin(owner, vOrigin)
		

		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_up_flap)||Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_down_flap)){
			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_up_flap)){
		

				updown_thingie-=turn_inc_const*JET_THINK_PERIOD
				
			}
			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_down_flap)){

				

				updown_thingie+=turn_inc_const*JET_THINK_PERIOD
				
			}
		}
		else{
			
			updown_thingie-=((mushyness_to_use)*1.0*g_jetplane_turn_data[owner][0])
		}


		g_jetplane_turn_data[owner][0]=curr_speed_dampening_coeff*clamp_macro(g_jetplane_turn_data[owner][0]+updown_thingie,-max_turn_const,max_turn_const);
		
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_left_roll_flap)||Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_right_roll_flap)){
			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_left_roll_flap)){


				rolly_thingie+=turn_inc_const*JET_THINK_PERIOD
				
			}
			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_right_roll_flap)){

				

				rolly_thingie-=turn_inc_const*JET_THINK_PERIOD
				
			}
		}
		else{
	
			rolly_thingie-=((mushyness_to_use)*1.0*g_jetplane_turn_data[owner][2]);
		}
		g_jetplane_turn_data[owner][2]=curr_speed_dampening_coeff*clamp_macro(g_jetplane_turn_data[owner][2]+rolly_thingie,-max_turn_const, max_turn_const);
		
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_left_flap)||Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_right_flap)){
			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_left_flap)){


				turn_thingie+=turn_inc_const*JET_THINK_PERIOD
				
			}
			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_right_flap)){

				

				turn_thingie-=turn_inc_const*JET_THINK_PERIOD
				
			}
		}
		else{
			turn_thingie-=((mushyness_to_use)*1.0*g_jetplane_turn_data[owner][1])
		}
		g_jetplane_turn_data[owner][1]=(curr_speed_dampening_coeff*clamp_macro(g_jetplane_turn_data[owner][1]+turn_thingie,-max_turn_const,max_turn_const))+g_jetplane_turn_data[owner][2];
		
		v_angle[1]+=g_jetplane_turn_data[owner][1]
		angles[1]+=g_jetplane_turn_data[owner][1]

		v_angle[0]=clamp_macro(v_angle[0]+g_jetplane_turn_data[owner][0],-75.0,75.0)
		v_angle[0]-=(curr_speed_stab_coeff*((mushyness_to_use))*v_angle[0]*JET_THINK_PERIOD);

		angles[0]=clamp_macro(angles[0]-g_jetplane_turn_data[owner][0],-75.0,75.0)
		angles[0]-=(curr_speed_stab_coeff*((mushyness_to_use))*angles[0]*JET_THINK_PERIOD);
		
		v_angle[2]=clamp_macro(v_angle[2]-g_jetplane_turn_data[owner][2],-90.0,90.0)
		v_angle[2]-=(curr_speed_stab_coeff*v_angle[2]*JET_THINK_PERIOD);

		angles[2]=clamp_macro(angles[2]-g_jetplane_turn_data[owner][2],-90.0,90.0)
		angles[2]-=(curr_speed_stab_coeff*angles[2]*JET_THINK_PERIOD);
		entity_set_vector(owner, EV_VEC_v_angle, v_angle)
		entity_set_vector(owner, EV_VEC_angles, angles)
		entity_set_vector(ent, EV_VEC_v_angle, v_angle)
		entity_set_vector(ent, EV_VEC_angles, angles)
		

		g_jetplane_turn_data[owner][4] = (clamp_macro(float_abs_macro(g_jetplane_turn_data[owner][1]*0.5)+float_abs_macro(g_jetplane_turn_data[owner][0]),0.01,max_turn_const*2.0)/(max_turn_const*2.0))




		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_is_flying)&& Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_throttle)){


			accel_thingie= 1.0-max_macro(0.01,TURNING_SLOWDOWN_FACTOR*g_jetplane_turn_data[owner][4])
		}
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_airbrakes)){


			brake_thingie+=(clamp_macro((starting_speed_val/(max_jet_speed*JETPLANE_MAX_BRAKE_SPEED_THRESHOLD)),JETPLANE_MIN_BRAKE_CONST,1.0)*1.0)+max_macro(0.01,g_jetplane_turn_data[owner][4])
			
		}
		
		static Float:raw_velocity[3],
				Float:other_velocity[3],
				Float:airbrake_tmp_velocity[3],
				Float:throttle_tmp_velocity[3],
				Float:drag_tmp_velocity[3],
				Float:velocity_copy[3]

		static Float:accel_result,
				Float:brake_result;
		accel_result=accel_thingie*cvar_val(float, pcvar_accelerate_const)*JET_THINK_PERIOD;

		brake_result=brake_thingie*cvar_val(float, pcvar_brake_const)*JET_THINK_PERIOD;
		
		entity_get_vector(ent,EV_VEC_velocity,other_velocity);
		multiply_3d_vector_by_scalar(other_velocity,1.0,velocity_copy);
		multiply_3d_vector_by_scalar(other_velocity,1.0,airbrake_tmp_velocity);
		multiply_3d_vector_by_scalar(other_velocity,1.0,throttle_tmp_velocity);
		multiply_3d_vector_by_scalar(other_velocity,1.0,drag_tmp_velocity);
		multiply_3d_vector_by_scalar(other_velocity,1.0,raw_velocity);

		static Float:thrust_vector[3],
			Float:airbrake_vector[3],
			Float:drag_vector[3];
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_is_flying)){
			my_velocity_by_aim(ent, accel_result, thrust_vector)
		}
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_is_flying)){
			vector_norm(airbrake_tmp_velocity,airbrake_tmp_velocity)
			multiply_3d_vector_by_scalar(airbrake_tmp_velocity,-1.0*brake_result,airbrake_vector);
		}
		if(cvar_val(bool, pcvar_jetplane_enable_air_drag)){
			static Float:norm,
					Float:gravity_const;
			norm= vector_length_3d(velocity_copy);
			gravity_const=get_pcvar_float(sv_gravity_pcvar)*JETPLANE_GRAVITY_MULT
			drag_vector[0]=-((JETPLANE_DRAG_CONST*norm*velocity_copy[0])/gravity_const)*JET_THINK_PERIOD;
			drag_vector[1]=-((JETPLANE_DRAG_CONST*norm*velocity_copy[1])/gravity_const)*JET_THINK_PERIOD;
			drag_vector[2]=-((JETPLANE_DRAG_CONST*norm*velocity_copy[2])/gravity_const)*JET_THINK_PERIOD;
		}
		static Float:norm;
		norm= vector_length_var(raw_velocity);
		my_velocity_by_aim(ent,norm,raw_velocity);
		raw_velocity[2]=velocity_copy[2]
		for(new i=0;i<3;i++){
			raw_velocity[i]+=thrust_vector[i]+(cvar_val(bool, pcvar_jetplane_enable_air_drag)?drag_vector[i]:0.0)+airbrake_vector[i];
		}
		
		
		static Float:raw_speed;
		raw_speed = vector_length_3d(raw_velocity);
		
		if(cvar_val(bool, pcvar_jetplane_enable_speed_limiter)){
			static Float:speed_limit_thingie;
			speed_limit_thingie = (raw_speed>=max_jet_speed)?(raw_speed-max_jet_speed+((1.0/JETPLANE_MAX_SPEED_BOUNCE_RATIO)*max_jet_speed)):0.0
			if(speed_limit_thingie>0.0){
			
				vector_norm(raw_velocity, raw_velocity)
				static Float:new_speed;
				
				new_speed = raw_speed-speed_limit_thingie;
				
				multiply_3d_vector_by_scalar(raw_velocity,new_speed,raw_velocity)
			}
		}
		
		static Float:low_speed_capper_thingie;
		low_speed_capper_thingie = (raw_speed<JET_MINIMUM_SPEED)?(JET_MINIMUM_SPEED-raw_speed+((1.0/JETPLANE_MAX_SPEED_BOUNCE_RATIO)*max_jet_speed )):0.0
		if(low_speed_capper_thingie>0.1){
			vector_norm(raw_velocity, raw_velocity)
			
			static Float:new_speed;
			
			new_speed = raw_speed+low_speed_capper_thingie;
			
			multiply_3d_vector_by_scalar(raw_velocity,new_speed,raw_velocity)
		
		}
		if(user_has_weapon(owner, CSW_KNIFE)&&(get_user_weapon(owner)!=CSW_KNIFE)){
			sh_switch_weapon(owner,CSW_KNIFE)
		}
		static Float:last_valid_velocity[3],
				Float:speed_value,
				bool:previous_ground_value

		previous_ground_value = bool:Get_BitVar(g_jetplane_user_controls_mask[owner],jetplane_on_the_ground);
		if(is_float_vector_speed_valid(raw_velocity)){
			vector_copy_var(raw_velocity,last_valid_velocity)
			speed_value = vector_length_3d(raw_velocity)
			set_pev(ent, pev_velocity, raw_velocity)
			Assign_BitVar(g_jetplane_user_controls_mask[owner],jetplane_on_the_ground, speed_value<JET_FLY_THRESHOLD);
		}
		else{


			set_pev(ent, pev_velocity, last_valid_velocity)


		}

		if(previous_ground_value!=bool:Get_BitVar(g_jetplane_user_controls_mask[owner],jetplane_on_the_ground)){
			
			if(bitmask_for_testing&movetype_testing){
				set_pev(ent, pev_movetype, Get_BitVar(g_jetplane_user_controls_mask[owner],jetplane_on_the_ground)?MOVETYPE_STEP:MOVETYPE_BOUNCEMISSILE) 
			}
			if(bitmask_for_testing&solid_testing){
				set_pev(ent, pev_solid, Get_BitVar(g_jetplane_user_controls_mask[owner],jetplane_on_the_ground)?SOLID_SLIDEBOX:SOLID_BBOX)
			}
		}
		
		set_pev(ent, pev_nextthink, gametime + JET_THINK_PERIOD)
	}
}
public charge_task(id){

	id-=JET_CHARGE_TASKID

	
	if(!sh_is_active()){
	
		return
	
	}
	
	if(sh_is_freezetime()||!sh_is_inround()){

		if((!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID))){
		
			uncharge_user(id)
			return
		
		}
		return
	
	}
	if((!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID))){
	
		uncharge_user(id)
		return
	
	}
	
	
	static Float:vOrigin[3],Float:vAngles[3],Float:velocity[3]
	entity_get_vector(id, EV_VEC_origin, vOrigin)
	entity_get_vector(id, EV_VEC_v_angle, vAngles)
	
	if(!is_valid_ent(g_jetplane[id])||(g_jetplane[id] == 0)) {
		return
	}
	entity_set_origin(g_jetplane[id], vOrigin)
	entity_set_vector(g_jetplane[id], EV_VEC_angles, vAngles)
	entity_get_vector(id, EV_VEC_velocity, velocity)
	entity_set_vector(g_jetplane[id], EV_VEC_velocity,  velocity)
	static Float:the_hp
	pev(g_jetplane[id],pev_health,the_hp)
	set_pev(g_jetplane[id],pev_health,min_macro(cvar_val(float, pcvar_jetplane_hp),floatadd(the_hp,floatmul(JET_CHARGE_PERIOD,JET_CHARGE_RATE))))
	if(!is_user_bot(id)){
		static hud_msg[128];
		pev(g_jetplane[id],pev_health,the_hp)
		formatex(hud_msg,127,"[SH]: Curr build pct: %0.2f^n",the_hp);
		client_print(id,print_center,"%s",hud_msg)
	}
	if((pev(g_jetplane[id],pev_health))>=floatround(cvar_val(float, pcvar_jetplane_hp))){
		
		jet_deploy(id,g_jetplane[id])
		return
	}
	
	set_task(JET_CHARGE_PERIOD,"charge_task",id+JET_CHARGE_TASKID)
	
	
	
	
	
}

public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,JET_LOAD_TASKID,SH_MAXSLOTS)
	remove_task(id+BOMB_RELOAD_TASKID)
	remove_task(id+RADIO_RELOAD_TASKID)
	scan_loaded[id] = true
	has_bomb[id] = 1
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,JET_LOAD_TASKID,SH_MAXSLOTS)
	remove_task(id+BOMB_RELOAD_TASKID)
	remove_task(id+RADIO_RELOAD_TASKID)
	scan_loaded[id] = true
	has_bomb[id] = 1
}
public sh_round_end(){

	for (new id=1; id < sh_maxplayers()+1; id++) {
		if ( is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)) {
			uncharge_user(id)
			g_jetplane_loaded_mask=0xFFFF
		}
	}

}

public sh_round_new(){


	remove_entity_name(JETPLANE_SHELL_CLASSNAME)
	remove_entity_name(JETPLANE_BOMB_CLASSNAME)
	remove_entity_name(JETPLANE_ROCKET_CLASSNAME)

}
//-----------------------------------------------------------------------------------------------
public jet_hud_task(ent_id){
	
	if(!is_valid_ent(ent_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_HUD_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_HUD_PERIOD)
		return PLUGIN_CONTINUE
	}

	if(!has_map_ent_class(JETPLANE_FUSELAGE_CLASSNAME)){

		entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_HUD_PERIOD)
		return PLUGIN_CONTINUE
		
	}
	if(!g_jetplane_deployed_mask){ //no one uses the jet here. thats what this means

		entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_HUD_PERIOD)
		return PLUGIN_CONTINUE
	
	}
	static the_players[SH_MAXSLOTS], pnum, owner		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		owner = the_players[i]

		if(!is_user_connected(owner)){
			continue
		}
		if((pev_valid(g_jetplane[owner])<=0)||!is_valid_ent(g_jetplane[owner])){
			continue
		}
		if(!is_user_alive(owner)){
			
			continue
		}
		if(!Get_BitVar(g_jetplane_deployed_mask,owner)){
			
			continue
		}
		static Float:abs_velocity;
		abs_velocity=get_entity_velocity(g_jetplane[owner])
		if(g_jetplane_telemetry_data[owner][0]>JET_AVG_SPEED_CALC_PERIOD){
			g_jetplane_telemetry_data[owner][2]=g_jetplane_telemetry_data[owner][1]/(g_jetplane_telemetry_data[owner][0]/JET_HUD_PERIOD)
			g_jetplane_telemetry_data[owner][0]=0.0
			g_jetplane_telemetry_data[owner][1]=0.0
			

			if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_stealth_camo_on)){


				set_pev(g_jetplane[owner], pev_renderamt, 255.0*max_macro(0.01,g_jetplane_telemetry_data[owner][2]/cvar_val(float, pcvar_jetplane_speed)) )
				
			}
			
		}
		static Float:the_hp,
				bitmask_string_for_controls[256];
		
		the_hp = 0.0;

		bzero(bitmask_string_for_controls);
		print_bitmask_onto_string(g_jetplane_user_controls_mask[owner],bitmask_string_for_controls)

		pev(g_jetplane[owner],pev_health, the_hp)
		static hud_msg[300]
		formatex(hud_msg,charsmax(hud_msg),"jetplane hp: %0.2f^njetplane fuel: %0.2f^njetplane AVG SPEED (hu/s): %0.2f^njetplane BOMBS: %d^njetplane JETGATLING rounds: %d^njetplane roquetos: %d^nGround scans left: %d^nPropulsion Ratio: %0.7f^nPropulsion Ratio result: %0.7f^nControls Bitmask: %s^n",
			the_hp-1000.0,
			get_user_fuel_ammount(owner),
			g_jetplane_telemetry_data[owner][2],
			get_user_jet_bombs(owner),
			get_user_jet_shells(owner),
			get_user_jet_rockets(owner),
			get_user_jet_scans(owner),
			g_jetplane_turn_data[owner][1]+g_jetplane_turn_data[owner][0],
			g_jetplane_turn_data[owner][4],
			bitmask_string_for_controls);
		set_hudmessage(jetplane_color[0], jetplane_color[1], jetplane_color[2], 0.15, 1.9, 1, 0.0,JET_HUD_PERIOD,0.0,0.0)
		ShowSyncHudMsg(owner,hud_sync_jetplane, "%s", hud_msg)
		
		
		g_jetplane_telemetry_data[owner][0]+=JET_HUD_PERIOD
		g_jetplane_telemetry_data[owner][1]+=abs_velocity
		
	

		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_fov_viewer_on)){


			draw_view_cone(g_jetplane[owner], owner,70.0,1000.0)
			
		}

		

		if(BBOX_DEBUG){


			draw_bbox(g_jetplane[owner],0)
		}
	}
	entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_HUD_PERIOD)
	return PLUGIN_CONTINUE
}
public jet_sound_task(ent_id)
{

	if(!is_valid_ent(ent_id)){

		return PLUGIN_CONTINUE
	}
	if(!sh_is_active()){

		entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_SOUND_PERIOD)
		return PLUGIN_CONTINUE
	}
	if(sh_is_freezetime()){
		
		entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_SOUND_PERIOD)
		return PLUGIN_CONTINUE
	}

	static the_players[SH_MAXSLOTS], pnum, owner		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		owner = the_players[i]

		if(!is_user_alive(owner)){
			
			continue
		}
		if(!Get_BitVar(g_jetplane_deployed_mask,owner)){
			
			continue
		}
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_throttle)){
			
			if(!Get_BitVar(g_jetplane_sound_is_on_mask,owner)&&!Get_BitVar(g_jetplane_sound_was_on_mask,owner)){

				Set_BitVar(g_jetplane_sound_is_on_mask,owner);
				emit_sound(g_jetplane[owner], CHAN_WEAPON, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
				emit_sound(g_jetplane[owner], CHAN_ITEM, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
				emit_sound(g_jetplane[owner], CHAN_BODY, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM);



			}
		}
		else{
			if(Get_BitVar(g_jetplane_sound_is_on_mask,owner)){
			
				UnSet_BitVar(g_jetplane_sound_is_on_mask,owner);
				emit_sound(g_jetplane[owner], CHAN_WEAPON, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);
				emit_sound(g_jetplane[owner], CHAN_ITEM, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);
				emit_sound(g_jetplane[owner], CHAN_BODY, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);

			}
		}
		if(Get_BitVar(g_jetplane_sound_is_on_mask,owner)&&Get_BitVar(g_jetplane_sound_was_on_mask,owner)){
			static Float:this_jet_speed,
					pitch_to_use;


			this_jet_speed = get_entity_velocity(g_jetplane[owner])

			pitch_to_use = floatround(float(PITCH_HIGH-PITCH_LOW)*(this_jet_speed/cvar_val(float, pcvar_jetplane_speed)))
			
			emit_sound(g_jetplane[owner], CHAN_WEAPON, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_CHANGE_PITCH, PITCH_LOW+pitch_to_use);
			emit_sound(g_jetplane[owner], CHAN_ITEM, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_CHANGE_PITCH, PITCH_NORM);
			emit_sound(g_jetplane[owner], CHAN_BODY, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_CHANGE_PITCH, PITCH_NORM);

		}
		if(Get_BitVar(g_jetplane_user_controls_mask[owner], jetplane_throttle)){
			engage_user_jet_throttle(owner)
		}
		else{
			disengage_user_jet_throttle(owner)
		}
	}

	Assign_BitVar(g_jetplane_sound_was_on_mask,owner,Get_BitVar(g_jetplane_sound_is_on_mask,owner))

	entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + JET_SOUND_PERIOD)
	return PLUGIN_CONTINUE
}
//-----------------------------------------------------------------------------------------------
engage_user_jet_throttle(owner){
	if(!Get_BitVar(g_jetplane_trail_engaged_mask,owner)){
		Set_BitVar(g_jetplane_trail_engaged_mask,owner)
		trail(g_jetplane[owner],PINK,JET_TRAIL_LIFE_INPUT_VALUE,15)
	}
}
disengage_user_jet_throttle(owner){
	if(Get_BitVar(g_jetplane_trail_engaged_mask,owner)){
		UnSet_BitVar(g_jetplane_trail_engaged_mask,owner)
		kill_all_entity_beams(g_jetplane[owner])
	}
}
public _jet_destroy(iPlugin,iParams){
	
	new id= get_param(1),
		bool:kill_user= bool:get_param(2),
		inflictor= get_param(3)

	if(!client_is_within_range(id)){
		return
	}

	jet_destroy_aux(id, kill_user, inflictor)

	
}

jet_destroy_aux(id,kill_user=false,inflictor=-1){


	emit_sound(g_jetplane[id], CHAN_WEAPON, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);
	emit_sound(g_jetplane[id], CHAN_ITEM, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);
	emit_sound(g_jetplane[id], CHAN_BODY, JETPLANE_FLY_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM);

	
	if(is_valid_ent(g_jetplane[id])){


		if(is_user_connected(id)){
			set_pev(id, pev_takedamage, DAMAGE_YES)
			set_pev(id, pev_solid, SOLID_SLIDEBOX)
			static Float:origin[3],
					Float:plane_orig[3]
			pev(id,pev_origin,origin)
			pev(g_jetplane[id],pev_origin,plane_orig)
			origin[2]=plane_orig[2]+10.0
			set_pev(id,pev_origin,origin)
			UnSet_BitVar(g_jetplane_deployed_mask,id)
			sh_assign_id_bit(id,SH_CONTROLLING_VEHICLE,false)
			set_pev(id,pev_effects,0)
			if(is_user_alive(id)){
				if(kill_user){

					if(is_user_connected(inflictor)){

						sh_extra_damage(id,!sh_clients_are_same_team(id,inflictor)?inflictor:id, floatround(cvar_val(float,pcvar_jetplane_hp)),MY_HIT_HEAD,SH_DMG_KILL,
									_,_,_,_,
									SH_NEW_DMG_HEALTH_SET,custom_dmg_id_grief_drive_mayday)
					
					}
				}
			}
		}

		mg_destroy(id)
		law_destroy(id)
		remove_entity_safe(g_jetplane[id]);
		g_jetplane[id]=-1;
	}
	
	if(camera[id] > 0)
	{
		attach_view(id, id)
		remove_entity_safe(camera[id])
		camera[id] = 0
	}
}
public sh_client_spawn(id){

	remove_task(id+RADIO_RELOAD_TASKID)
	remove_task(id+BOMB_RELOAD_TASKID)
	has_bomb[id] = 1
	scan_loaded[id] = true

}
