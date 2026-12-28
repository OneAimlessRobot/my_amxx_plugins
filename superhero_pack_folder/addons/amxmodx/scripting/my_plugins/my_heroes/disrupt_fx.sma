#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#include "../my_include/superheromod.inc"
#include "disrupt_fx_inc/disrupt_fx.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"


#define PLUGIN "Superhero disrupt fx"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


#define CAN_SELF_DISRUPT 1


#define DISRUPT_PERIOD 1.0
#define DISRUPT_TIMES floatround(floatdiv(the_time,DISRUPT_PERIOD))


#define DISRUPT_AIM_RANDOMNESS 45.0
#define DISRUPT_MOVE_RANDOMNESS 1.0
#define DISORIENT_PERIOD 0.25
#define DISORIENT_TIME DISRUPT_TIME
#define DISORIENT_TIMES floatround(floatdiv(the_time,DISORIENT_PERIOD))
stock const disrupt_color[4]={255, 255, 255,200}

new DISRUPT_TASKID
new DISORIENT_TASKID
public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	DISRUPT_TASKID=allocate_typed_task_id(player_task)
	DISORIENT_TASKID=allocate_typed_task_id(player_task)

}

//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{	
	undisrupt_user(id)
	
}

public plugin_natives(){
	
	
	register_native("sh_disrupt_user","_sh_disrupt_user");
	register_native("sh_undisrupt_user","_sh_undisrupt_user");
}
public disorient_user(array[1],id)
{
	id-=DISORIENT_TASKID

	static Float:xAngles[3],
		Float:xMoveDir[3]
	set_pev( id, pev_fixangle, 0 );
	pev(id, pev_angles, xAngles)
	pev(id, pev_velocity, xMoveDir)
	new Float:velocity=vector_length_3d(xMoveDir)
	xAngles[0]-=generate_float(-DISRUPT_AIM_RANDOMNESS,DISRUPT_AIM_RANDOMNESS)
	xAngles[1]-=generate_float(-DISRUPT_AIM_RANDOMNESS,DISRUPT_AIM_RANDOMNESS)
	xMoveDir[0]=clamp_macro(generate_float(-DISRUPT_MOVE_RANDOMNESS,DISRUPT_MOVE_RANDOMNESS)*xMoveDir[0],-floatmul(velocity,floatsqroot(2.0)/2.0),floatmul(velocity,floatsqroot(2.0)/2.0))
	xMoveDir[1]=clamp_macro(generate_float(-DISRUPT_MOVE_RANDOMNESS,DISRUPT_MOVE_RANDOMNESS)*xMoveDir[1],-floatmul(velocity,floatsqroot(2.0)/2.0),floatmul(velocity,floatsqroot(2.0)/2.0))
	set_pev(id, pev_velocity, xMoveDir)
	set_pev(id, pev_angles, xAngles)
	entity_set_int( id, EV_INT_fixangle, 1 );
	if(array[0]>0){
		array[0]--
		set_task(DISORIENT_PERIOD,"disorient_user",id+DISORIENT_TASKID,array, sizeof(array))
	}
	return PLUGIN_CONTINUE
}
public _sh_disrupt_user(iPlugin,iParams){
	
	new user=get_param(1)
	if(!sh_get_id_bit(user,SH_IS_DISRUPT)){
		new attacker=get_param(2)
		new Float:the_time = get_param_f(3)
		new heroID=get_param(4)
		new attacker_name[128]
		get_user_name(attacker,attacker_name,127)
		new user_name[128]
		get_user_name(user,user_name,127)
		if((user==attacker)){
			if(CAN_SELF_DISRUPT&&user){
				
				if(!is_user_bot(user)){
					sh_chat_message(user,heroID,"%s has disrupted you!!!",attacker_name)
				}
				
				if(!is_user_bot(attacker)){
					sh_chat_message(attacker,heroID,"You disrupted %s!!!",user_name)
				}
				disrupt_user(user, the_time)
			}
		}
		else{

			if(!is_user_bot(user)){
				sh_chat_message(user,heroID,"%s has disrupted you!!!",attacker_name)
			}
			
			if(!is_user_bot(attacker)){
				sh_chat_message(attacker,heroID,"You disrupted %s!!!",user_name)
			}
			disrupt_user(user, the_time)
		}
	}
	
	
	
}

public _sh_undisrupt_user(iPlugin,iParams){
	
	new user=get_param(1)
	undisrupt_user(user)
	
	
	
	
}
public disrupt_task(array[1],id){
	id-=DISRUPT_TASKID
	
	if(!sh_is_active()||!is_user_alive(id)){
		
		undisrupt_user(id)
		return
	}
	
	set_render_with_color_const(id,WHITE,1,200,_,0,_,DISRUPT_PERIOD,0,_,kRenderNormal,PRIO_RENDER_EFFECT_ACTIVE)
	
	if(sh_get_id_bit(id,SH_IS_DISRUPT)&&(array[0]>0)){
		array[0]--
		set_task(DISRUPT_PERIOD,"disrupt_task",id+DISRUPT_TASKID,array, sizeof(array))
	}
	else{

		undisrupt_user(id)
	}
	
}
disrupt_user(id, Float:the_time){
	if(!sh_is_active()||!is_user_alive(id)) return
	new array[1]
	array[0] = DISRUPT_TIMES
	sh_screen_shake(id,10.0,floatmul(DISRUPT_PERIOD,float(DISRUPT_TIMES)),10.0)
	sh_set_stun(id,floatmul(DISRUPT_PERIOD,float(DISRUPT_TIMES)))
	sh_assign_id_bit(id,SH_IS_DISRUPT, true)
	set_damage_icon(id,dmg_icon_sfx_flash,DMG_ICON_SHOCK,LineColors[LTBLUE])
	disrupt_task(array,id+DISRUPT_TASKID)
	disorient_user(array,id+DISORIENT_TASKID)
	
	
	
}
undisrupt_user(id){
	
	if(!sh_is_active()||!is_user_connected(id)) return


	if(sh_get_id_bit(id,SH_IS_DISRUPT)){
		remove_glow_user(id,PRIO_RENDER_EFFECT_ACTIVE,_,kRenderNormal)
		sh_assign_id_bit(id,SH_IS_DISRUPT, false)
		set_damage_icon(id,dmg_icon_sfx_hide,DMG_ICON_SHOCK)
		entity_set_int( id, EV_INT_fixangle, 0 );
	}
	
	
}

public sh_client_death(id)
{
	undisrupt_user(id)
	
}