#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS

#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_MISC_FUNCS_3
#define I_WANT_MATH_FUNCS
#define I_WANT_PDATA_ALIASES
#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "mines_inc/sh_sapper_get_set.inc"
#include "mines_inc/sh_mine_funcs.inc"

#define PLUGIN "Superhero sapper mk2 pt2"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"



#define MINE_WORLD_MDL "models/shmod/sapper/mine/mine.mdl"

#define DETECT_RADIUS 500.0

#define EXPLODE_RADIUS 750.0

#define MINE_DAMAGE 200.0
#define MINE_PLANT_PERIOD 1.0

#define MINE_ARMING_TIME 4.0




#define MINE_WAIT_PERIOD 0.2

#define MINE_CHARGE_PERIOD 0.1
#define MINE_CHARGE_TIMES floatround(floatdiv(min_charge_time,MINE_CHARGE_PERIOD))


#define MINE_DISARM_PERIOD 0.1
#define MINE_DISARM_TIMES floatround(floatdiv(min_charge_time,MINE_DISARM_PERIOD))




new gNumMines[SH_MAXSLOTS+1]


new mine_armed_mask = 0
new disarmer_on_mask = 0
new Float:curr_charge[SH_MAXSLOTS+1]
new Float:curr_disarm_charge[SH_MAXSLOTS+1]

new Float:min_charge_time



stock MINE_CHARGE_TASKID,
		MINE_DISARM_TASKID


new pcvar_num_mines

public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);

	pcvar_num_mines = create_cvar("sapper_mines", "8")
	create_cvar("sapper_mine_min_charge_time", "1.0")
	register_think(MINE_CLASSNAME, "mine_think")


	MINE_CHARGE_TASKID=allocate_typed_task_id(player_task)
	MINE_DISARM_TASKID=allocate_typed_task_id(player_task)

}

public plugin_natives(){
	

	register_native( "mine_get_mine_armed","_mine_get_mine_armed")
	register_native("sapper_get_num_mines","_sapper_get_num_mines")
	register_native( "mine_set_mine_armed","_mine_set_mine_armed")
	register_native( "mine_uncharge_mine","_mine_uncharge_mine")
	register_native( "mine_charge_mine","_mine_charge_mine")
	register_native( "mine_disarm_mine","_mine_disarm_mine")
	register_native( "mine_undisarm_mine","_mine_undisarm_mine")
	register_native( "mine_get_mine_charging","_mine_get_mine_charging")
	register_native( "mine_get_mine_disarming","_mine_get_mine_disarming")
	register_native( "mine_get_mine_disarmer_on","_mine_get_mine_disarmer_on")
	
	
	
}

//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return
	
	reset_sapper_user(id)	
}

public reset_sapper_user(id){
	
	uncharge_user(id)
	Assign_BitVar(disarmer_on_mask,id,false_for_macro)
	
	gNumMines[id]= cvar_val(num, pcvar_num_mines)
	
	
}

public sh_client_spawn(id)
{
if ( sh_get_user_has_hero(id,gHeroID) ) {
	reset_sapper_user(id)
}

}

public sh_client_death(id){

	if(sh_get_user_has_hero(id,gHeroID) ){

		uncharge_user(id)
		Assign_BitVar(disarmer_on_mask,id,false_for_macro)
	}
}

public _mine_get_mine_charging(iPlugins,iParams){

	new id=get_param(1);
	return curr_charge[id]<min_charge_time;


}
public _mine_get_mine_disarming(iPlugins,iParams){

	new id=get_param(1);
	return curr_disarm_charge[id]<min_charge_time;


}
public _mine_get_mine_armed(iPlugins,iParams){

	new id=get_param(1);
	return Get_BitVar(mine_armed_mask, id)


}
public _mine_set_mine_armed(iPlugins,iParams){

	new id=get_param(1);
	new value_to_set=get_param(2)
	Assign_BitVar(mine_armed_mask, id,value_to_set)


}
public _mine_get_mine_disarmer_on(iPlugins,iParams){

	new id=get_param(1);
	return Get_BitVar(disarmer_on_mask, id)


}
public plant_mine(id){
	
	if ( !is_user_alive(id)) return
	if(!sh_get_user_has_hero(id,gHeroID))  return

	new Float:origin[3];
	entity_get_vector(id, EV_VEC_origin, origin);
	
	new ent = create_entity("info_target");
	if(!ent){
		return
	}
	entity_set_string(ent ,EV_SZ_classname, MINE_CLASSNAME);
	entity_set_edict(ent ,EV_ENT_owner, id);
	entity_set_int(ent, EV_INT_movetype, MOVETYPE_TOSS);
	entity_set_origin(ent, origin);
	entity_set_int(ent, EV_INT_solid, SOLID_BBOX);
	
	entity_set_model(ent, MINE_WORLD_MDL);
	entity_set_size(ent,Float:{-16.0,-16.0,0.0},Float:{16.0,16.0,2.0});
	

	glow(ent,1,1,1,120,1)
	drop_to_floor(ent);
	gNumMines[id]-= (gNumMines[id]>0)? 1:0;

	UnSet_BitVar(disarmer_on_mask,id)
	sh_chat_message(id,gHeroID,"You have %d mines left",gNumMines[id]);
	entity_set_float(ent,EV_FL_nextthink,get_gametime()+MINE_WAIT_PERIOD)
	
}

public _sapper_get_num_mines(iPlugin,iParams){


	new id= get_param(1)
	return gNumMines[id]

}

public sh_round_end(){

	remove_entity_name(MINE_CLASSNAME)

}
public mine_think(mine_id){

	if ( !is_valid_ent(mine_id) ){
		
	
			return
	
	}
	
	new attacker=entity_get_edict(mine_id,EV_ENT_owner)
	static entlist[33];
	new numfound = find_sphere_class(mine_id,"player", DETECT_RADIUS ,entlist, 32);
		
	for (new i=0; i < numfound; i++)
	{		
		new pid = entlist[i];
			
		
		if (!is_user_alive(pid) ||!is_user_alive(pid)){
			continue;
		}
		if((get_user_team(attacker) == get_user_team(pid))){
			continue;
		}
		if(!ExecuteHam( Ham_FVisible,mine_id,pid)){
			
			continue

		}
		if(!(entity_get_int( pid, EV_INT_flags ) & FL_ONGROUND  )){

			continue
		}
		blow_mine_up(mine_id,pid);
		return
	}

	entity_set_float(mine_id,EV_FL_nextthink,get_gametime()+MINE_WAIT_PERIOD)
}

public blow_mine_up(ent, id)
{
		if(!is_valid_ent(ent)){
		
			return;
		}
		new attacker = entity_get_edict(ent, EV_ENT_owner);
		if(!is_user_alive(attacker)||!sh_get_user_has_hero(attacker,gHeroID)){
		
			return
		}
		new Float:fOrigin[3];
		entity_get_vector( ent, EV_VEC_origin, fOrigin);
		
		explosion(gHeroID,ent,EXPLODE_RADIUS,MINE_DAMAGE,
		_,_,_,_,_,_,_,_,_,100,false)
		
		remove_entity_safe(ent)
}

//----------------------------------------------------------------------------------------------
public plugin_cfg()
{
	loadCVARS();
	
}
//----------------------------------------------------------------------------------------------
public loadCVARS()
{
	
	
	gHeroID = sapper_get_hero_id()
	min_charge_time=get_cvar_float("sapper_mine_min_charge_time")
}


public disarm_task(param[1],id){
	id-=MINE_DISARM_TASKID

	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
		
		return
	}
	
	curr_disarm_charge[id]=floatadd(curr_disarm_charge[id],MINE_DISARM_PERIOD)
	if(!is_user_bot(id)){
		static hud_msg[128];
		formatex(hud_msg,127,"[SH]: DISARMING MINE: %0.2f^n",
		100.0*(curr_disarm_charge[id]/min_charge_time)
		);
		client_print(id,print_center,"%s",hud_msg)
	}

	if(!Get_BitVar(disarmer_on_mask,id)){
		return
	}
	new bool:result=sapper_update_disarming(id)
	if((curr_disarm_charge[id]>=min_charge_time)){

		gNumMines[id]= (gNumMines[id]+1);
		remove_entity_safe(param[0]);
		
		if(!is_user_bot(id)){
			client_print(id,print_center,"You retrieved and disarmed 1 mine! %d mines left now!",gNumMines[id]);
		}
	}
	else if(result){
		set_task(MINE_DISARM_PERIOD,"disarm_task",id+MINE_DISARM_TASKID,param, 1)
	
	}
	
	
	
	
	
	
}


public _mine_undisarm_mine(iPlugin,iParams){
	new id=get_param(1)
	Assign_BitVar(disarmer_on_mask,id,false_for_macro)
	
	
}
public _mine_disarm_mine(iPlugins,iParams){

	new id=get_param(1);

	if(task_exists(id+MINE_DISARM_TASKID)){
		
		return
		
	}

	new mine_id=get_param(2)
	Assign_BitVar(disarmer_on_mask,id, true_for_macro)
	curr_disarm_charge[id]=0.0
	new param[1];
	param[0]=mine_id


	disarm_task(param,id+MINE_DISARM_TASKID)
	
	
	
	
}
public _mine_charge_mine(iPlugins,iParams){

	new id=get_param(1);
	if(task_exists(id+MINE_CHARGE_TASKID)){
		
		return
		
	}
	
	Assign_BitVar(mine_armed_mask,id, true_for_macro)
	curr_charge[id]=0.0

	charge_task(id+MINE_CHARGE_TASKID)
	
	
	
}

bool:sapper_update_planting(id){
new butnprs

butnprs = entity_get_int(id, EV_INT_button)

if (butnprs&IN_ATTACK || butnprs&IN_ATTACK2 || butnprs&IN_RELOAD||butnprs&IN_USE){

	
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while planting, so your action was canceled");
	}
	return false
}
if (butnprs&IN_JUMP){


	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while planting, so your action was canceled");
	}
	return false

}
if (butnprs&IN_FORWARD || butnprs&IN_BACK || butnprs&IN_LEFT || butnprs&IN_RIGHT){
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while planting, so your action was canceled");
	}
	return false


}
if (butnprs&IN_MOVELEFT || butnprs&IN_MOVERIGHT){
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while planting, so your action was canceled");
	}
	return false
}
if(!(butnprs&IN_DUCK)){
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You werent ducked while planting, so your action was canceled");
	}
	return false
}
return true



}
bool:sapper_update_disarming(id){
new butnprs

butnprs = entity_get_int(id, EV_INT_button)

if (butnprs&IN_ATTACK || butnprs&IN_ATTACK2 || butnprs&IN_RELOAD){

	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while disarming, so your action was canceled");
	}
	return false
}
if (butnprs&IN_JUMP){


	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while disarming, so your action was canceled");
	}
	return false

}
if (butnprs&IN_FORWARD || butnprs&IN_BACK || butnprs&IN_LEFT || butnprs&IN_RIGHT){
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while disarming, so your action was canceled");
	}
	return false


}
if (butnprs&IN_MOVELEFT || butnprs&IN_MOVERIGHT){
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You moved while disarming, so your action was canceled");
	}
	return false
}
if(!(butnprs&IN_DUCK)){
	if(!is_user_bot(id)){
		sh_chat_message(id,gHeroID,"You werent ducked while disarming, so your action was canceled");
	}
	return false
}
return true


}
public charge_task(id){

	if(!sh_is_active()||sh_is_freezetime()){

		return
	
	}

	id-=MINE_CHARGE_TASKID
	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
	
		uncharge_user(id)
		return
	
	}
	if(!Get_BitVar(mine_armed_mask,id)){
		return
	}
	curr_charge[id]=floatadd(curr_charge[id],MINE_CHARGE_PERIOD)
	if(!is_user_bot(id)){
		static hud_msg[128];
		formatex(hud_msg,127,"[SH]: Curr mine charge: %0.2f^n",
		100.0*(curr_charge[id]/min_charge_time)
		);
		client_print(id,print_center,"%s",hud_msg)
	}
	new bool:result=sapper_update_planting(id)
	if(curr_charge[id]>=min_charge_time){
		plant_mine(id)
		uncharge_user(id)
		if(!is_user_bot(id)){
			client_print(id,print_center,"You have %d mines left",
			gNumMines[id]);
		}
	}
	else if(result){
		set_task(MINE_CHARGE_PERIOD,"charge_task",id+MINE_CHARGE_TASKID)
	
	}
	else{

		uncharge_user(id)
	}
	
	
	
	
	
	
}
public _mine_uncharge_mine(iPlugin,iParams){
	new id=get_param(1)
	uncharge_user(id)
	
	
}

uncharge_user(id){
	Assign_BitVar(mine_armed_mask,id, false_for_macro)
	
	
}
public plugin_precache()
{

engfunc(EngFunc_PrecacheModel,MINE_WORLD_MDL );

}
