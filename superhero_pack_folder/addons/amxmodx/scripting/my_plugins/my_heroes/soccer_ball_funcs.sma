#define I_WANT_CONSTANTS
#define I_WANT_MATH_FUNCS
#define I_WANT_MISC_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_MISC_FUNCS_3
#include "../my_include/superheromod.inc"
#include "soccer_ball_inc/sh_roberto_get_set.inc"
#include "soccer_ball_inc/sh_soccer_funcs.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"

#define PLUGIN "Superhero roberto mk2 pt2"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


stock const BALL_BOUNCE_GROUND[ ] = "shmod/roberto_carlos/kickball/bounce.wav";
stock const g_szBallModel[ ]     = "models/shmod/roberto_carlos/kickball/ball.mdl";

#define kicked  "shmod/roberto_carlos/kickball/superkick.wav"
#define gotball  "shmod/roberto_carlos/kickball/gotball.wav"

stock beamspr
stock ballbeam[3] = { 20,50,255 }


#define BALL_RETRIEVE true
#define BALL_CLASSNAME "soccer_ball"

#define BALL_SPEED 1600.0

#define BALL_DMG 100


#define BALL_KNOCKBACK 600.0

#define AVG_FACTOR 3

#define BALL_REM_TIME 20.0
#define BALL_THINK_TIME 0.05


#define CURVE_APEX_DIST 500


#define BALL_GRAVITY_MULT 0.3
#define BALL_PHYS_UPDATE_TIME 0.05

#define BALL_MASS 1.8
#define BALL_CAR 0.2146
#define BALL_DIAMETER 2.0
#define BALL_AREA ((BALL_DIAMETER*BALL_DIAMETER)*M_PI)
#define BALL_AIR_RESISTANCE 0.125
#define BALL_DRAG_CONST (BALL_AREA*BALL_CAR*BALL_AIR_RESISTANCE)



#define cheers  "shmod/roberto_carlos/cheers/big_goal.wav"

new pcvar_fake_headshots_allowed_here

new dmg_source_name_short_free_kick[SAFE_BUFFER_SIZE+1]="thunderous_free_kick"
new dmg_source_name_log_free_kick[SAFE_BUFFER_SIZE+1]="free_kick"
new custom_dmg_id_free_kick

public plugin_init(){
	register_plugin(PLUGIN, VERSION, AUTHOR);

	register_think(BALL_CLASSNAME, "ball_think")
	pcvar_fake_headshots_allowed_here = create_cvar("roberto_carlos_fake_headshots_on", "1")
	
	register_entity_as_wall_touchable(BALL_CLASSNAME,"FwdTouchWorld")
	

	register_forward(FM_ShouldCollide, "soccer_ball_should_collide")
	register_custom_touchable(BALL_CLASSNAME,"ball_touch_player",player_vector,1)

	init_gravity_pcvar()
}

public plugin_natives(){

	register_native( "kick_the_ball","kick_ball")
	
	
}



public plugin_cfg(){

	gHeroID = roberto_get_hero_id()
	custom_dmg_id_free_kick=sh_log_custom_damage_source(gHeroID,
					dmg_source_name_short_free_kick,
					dmg_source_name_log_free_kick,
					0)
}
public FwdTouchWorld( Ball, World ) {
	if(!is_valid_ent(Ball)) return

	static Float:vVelocity[ 3 ];
	entity_get_vector( Ball, EV_VEC_velocity, vVelocity );
	
	if( floatround( vector_length( vVelocity ) ) > 10 ) {
		vVelocity[ 0 ] *= 0.85;
		vVelocity[ 1 ] *= 0.85;
		vVelocity[ 2 ] *= 0.85;
		
		entity_set_vector( Ball, EV_VEC_velocity, vVelocity );
		
		emit_sound( Ball, CHAN_ITEM, BALL_BOUNCE_GROUND, 1.0, ATTN_NORM, 0, PITCH_NORM );
	}
	entity_set_int(Ball,EV_INT_iuser2,true)
	new pickability = entity_get_int(Ball,EV_INT_iuser2)
	
	if(!pickability){
		entity_set_int(Ball,EV_INT_iuser2,true)
	}
}
//

public sh_round_end(){
	
	remove_entity_name(BALL_CLASSNAME)
	
}
public ball_touch_player(Ball, Player ) {

	if(!is_valid_ent(Ball))
	{
		return PLUGIN_CONTINUE

	}

	if(!is_user_alive(Player))
	{
		return PLUGIN_CONTINUE

	}
	//get pickability status
	static ball_pickable;
	
	ball_pickable = entity_get_int(Ball,EV_INT_iuser2)
	
	static oid;
	
	oid = entity_get_edict(Ball, EV_ENT_euser1)

	if(!is_user_connected(oid)){

		return PLUGIN_CONTINUE

	}
	if(!sh_get_user_has_hero(Player,gHeroID)||(Player!=oid)||!ball_pickable)
	{
		return PLUGIN_CONTINUE

	}

	sh_inc_id_custom_weapon_ammo_ammount(oid, SH_ROBERTO_CARLOS_SOCCER_BALL_KICK)
	sh_chat_message(oid,gHeroID,"Youve picked up your ball back! You now have %d",
									sh_get_id_custom_weapon_ammo_ammount(oid, SH_ROBERTO_CARLOS_SOCCER_BALL_KICK))
	
	emit_sound(Ball,CHAN_AUTO,GENERIC_PICKUP_AMMO_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
	
	remove_entity_safe(Ball);

	return PLUGIN_CONTINUE

}
public soccer_ball_should_collide(Player,Ball ) {

	if(!pev_valid(Ball)){

		return FMRES_IGNORED

	}
	static classname[128]

	pev(Ball, pev_classname, classname, charsmax(classname))

	if(!equal(BALL_CLASSNAME,classname)){


		return FMRES_IGNORED
		
	}

	if(!is_user_alive(Player)){

		return FMRES_IGNORED

	}
	static oid;
	
	oid = entity_get_edict(Ball, EV_ENT_euser1)

	if(!is_user_connected(oid)){
		return FMRES_IGNORED
	}
	//get pickability status
	new ball_pickable=entity_get_int(Ball,EV_INT_iuser2)
	if(sh_clients_are_same_team(Player,oid)||(Player==oid)||ball_pickable){

		return FMRES_IGNORED

	}

	static Float:origin[3]
	entity_get_vector(Ball,EV_VEC_origin,origin)

	/*
	
		get "touched someone" bitmask

	*/
	static touched_someone;
	
	touched_someone = entity_get_int(Ball,EV_INT_iuser3)

	if(Get_BitVar(touched_someone,Player)){

		return FMRES_IGNORED
	}
	//set pickability status
	static Float:velocity[3],
			my_hitpoint_enum:the_hitpoint,
			damage
	

	entity_get_vector(Ball,EV_VEC_velocity,velocity)
	entity_set_int(Ball,EV_INT_iuser2,true)

	Set_BitVar(touched_someone,Player)
	entity_set_int(Ball,EV_INT_iuser3,touched_someone)


	the_hitpoint= get_projectile_hit_hitpoint(Ball,
							Player,
							velocity,
							cvar_val(num, pcvar_fake_headshots_allowed_here)>0)
	
	damage=BALL_DMG
	if(the_hitpoint==MY_HIT_HEAD){

		damage*=4;
	}
	else if((the_hitpoint==MY_HIT_LEFTARM)||(the_hitpoint==MY_HIT_RIGHTARM)){


		sh_chat_message(oid,gHeroID,"EIO PANELEIRO! FOI MAO, CARALHO");
	}

	static sh_extra_damage_result:the_extra_damage_result;
		
	the_extra_damage_result = sh_extra_damage(Player,oid,damage,
					the_hitpoint
					,_,_,_,_,_,
					SH_NEW_DMG_BLUNT_FORCE_TRAUMA,
					custom_dmg_id_free_kick)

	if((the_extra_damage_result>enum_zero)||(the_extra_damage_result ==SH_DMG_RESULT_DMG_KILLED_OPPONENT)){
					
		set_velocity_from_origin(Player,origin,BALL_KNOCKBACK)
		sh_set_stun(Player,3.0)
		emit_sound(0, CHAN_AUTO, cheers, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		sh_chat_message(oid,gHeroID,"*WWWWWWWWHHHHHHOOOOOAAAAAAAHHHHHHH!!!!*");
	}
	return FMRES_IGNORED
}
public bool:kick_ball(iPlugin,iParams)
{
	
	new id= get_param(1)
	
	if(!sh_get_user_has_hero(id,gHeroID)||!is_user_alive(id)||!is_user_connected(id)) return false
	
	if(sh_get_id_custom_weapon_ammo_ammount(id, SH_ROBERTO_CARLOS_SOCCER_BALL_KICK)<=0){
		
		client_print(id,print_center,"You ran out of balls")
		return false
		
	}
	static Float:Origin[3], Float:Velocity[3], Float:vAngle[3], Ent
	
	entity_get_vector(id, EV_VEC_origin , Origin)
	entity_get_vector(id, EV_VEC_v_angle, vAngle)
	

	Ent = create_entity("info_target")
	
	if (!Ent){
		sh_chat_message(id,gHeroID,"Ball failure!");
		return false
	}
	
	entity_set_string(  Ent, EV_SZ_classname, BALL_CLASSNAME );
	entity_set_int(  Ent , EV_INT_solid, SOLID_BBOX);
	entity_set_int( Ent, EV_INT_movetype, MOVETYPE_BOUNCE );
	entity_set_model(  Ent , g_szBallModel );
	entity_set_size(  Ent, Float:{ -15.0, -15.0, 0.0 }, Float:{ 15.0, 15.0, 12.0 } );
	
	entity_set_float(  Ent, EV_FL_framerate, 0.0 );
	entity_set_int(  Ent , EV_INT_sequence, 0 );
	
	
	entity_set_vector(Ent, EV_VEC_angles, vAngle)
	
	entity_set_edict(Ent, EV_ENT_euser1, id)
	drop_to_floor(Ent)
	velocity_by_aim(id, floatround(BALL_SPEED) , Velocity)

	static Float:mini_Velocity[3];
	multiply_3d_vector_by_scalar(Velocity,1.0/BALL_SPEED,mini_Velocity);
	multiply_3d_vector_by_scalar(mini_Velocity,50.0,mini_Velocity);
	Origin[2]+=10.0
	add_3d_vectors(Origin,mini_Velocity,Origin);
	entity_set_origin(Ent, Origin)
	entity_set_vector(Ent, EV_VEC_velocity ,Velocity)
	
	set_pev(Ent, pev_vuser1, Velocity)
	
	static balls_left;
	balls_left = sh_dec_id_custom_weapon_ammo_ammount(id, SH_ROBERTO_CARLOS_SOCCER_BALL_KICK)

	if(!is_user_bot(id)){
		client_print(id,print_center,"You have %d balls left!",balls_left)
	}
	
	//set removal timer
	entity_set_float( Ent, EV_FL_fuser1, BALL_REM_TIME);
	//set pickability status
	entity_set_int( Ent, EV_INT_iuser2, false);
	//set the enemy hit bitmask to zero
	entity_set_int( Ent, EV_INT_iuser3, 0);

						
	emit_sound(id, CHAN_WEAPON, kicked, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	glow(Ent,LineColors[GREEN][0],LineColors[GREEN][1],LineColors[GREEN][2],255,10)
	create_fired_shot_disk(Origin,id,false)
	entity_set_float( Ent, EV_FL_nextthink, get_gametime( ) + BALL_THINK_TIME );
	trail(Ent,GREEN,10,5)
	
	
	return true
}


//----------------------------------------------------------------------------------------------
public ball_think(ent)
{	
	
	if(!is_valid_ent(ent)){
		
		return
		
	}

	new id=entity_get_edict(ent, EV_ENT_euser1)
	if ( !is_user_connected(id)){
		
		remove_entity_safe(ent)
		return
	}

	if(!sh_get_user_has_hero(id,gHeroID)) {


		remove_entity_safe(ent)
		return

	}
	//get removal timer
	new Float:removal_timer=entity_get_float( ent, EV_FL_fuser1);
	if(removal_timer>=0.0){
		entity_set_float( ent, EV_FL_fuser1, removal_timer-BALL_THINK_TIME);

	}
	else{

		remove_entity_safe(ent)
		return

	}
	
	if(!entity_get_int(ent,EV_INT_iuser3)&&!entity_get_int(ent,EV_INT_iuser2)){

		static Float:newVelocity[3],Float:velocityVec[ 3 ],Float:fl_origin[3],iAimVec[3],iPos[3],Float:Pos[3],Float:AimVec[3]
		entity_get_vector( ent, EV_VEC_velocity, velocityVec );
		entity_get_vector( ent, EV_VEC_velocity, newVelocity );
		entity_get_vector( ent, EV_VEC_origin, fl_origin );
		get_user_origin(id,iAimVec,3)
		get_user_origin(id, iPos)
		
		
		IVecFVec(iPos,Pos)
		
		IVecFVec(iAimVec,AimVec)
		
		static Float:AimDirVector[3];
		
		AimDirVector[0]=AimVec[0]-Pos[0]
		AimDirVector[1]=AimVec[1]-Pos[1]
		AimDirVector[2]=AimVec[2]-Pos[2]
		
		
		new  Float:length
		length = vector_length(AimDirVector)
		
		AimDirVector[0]*=(CURVE_APEX_DIST/(length))
		AimDirVector[1]*=(CURVE_APEX_DIST/(length))
		AimDirVector[2]*=(CURVE_APEX_DIST/(length))
		
		static Float:end_point[3]
		
		end_point[0]=Pos[0]+AimDirVector[0]
		end_point[1]=Pos[1]+AimDirVector[1]
		end_point[2]=Pos[2]+AimDirVector[2]
		
		velocityVec[0] = velocityVec[0]+((AimDirVector[0])/BALL_MASS)
		velocityVec[1] = velocityVec[1]+((AimDirVector[1])/BALL_MASS)
		
		length = vector_length(velocityVec)
		// Stupid Check but lets make sure you don't devide by 0
		if ( !length ) length = 1.0
		
		newVelocity[0]= velocityVec[0]*(min_macro(BALL_SPEED,length))/length
		newVelocity[1] = velocityVec[1]*(min_macro(BALL_SPEED,length))/length
		newVelocity[2]= velocityVec[2]
		
		
		entity_set_vector(ent, EV_VEC_velocity ,newVelocity)
		set_pev(ent, pev_vuser1, newVelocity)
	}

	orient_entity_with_move_vector(ent)


	projectile_air_drag_update_speed(ent,BALL_DRAG_CONST,BALL_GRAVITY_MULT,BALL_PHYS_UPDATE_TIME)

	entity_set_float( ent, EV_FL_nextthink, get_gametime( ) + BALL_THINK_TIME );
}
public plugin_precache()
{
	engfunc(EngFunc_PrecacheModel, g_szBallModel );
	engfunc(EngFunc_PrecacheSound, BALL_BOUNCE_GROUND );
	
	engfunc(EngFunc_PrecacheSound,kicked)
	engfunc(EngFunc_PrecacheSound, gotball)
	engfunc(EngFunc_PrecacheSound, cheers)
	engfunc(EngFunc_PrecacheSound, GENERIC_PICKUP_AMMO_SOUND)
	
	
	
}