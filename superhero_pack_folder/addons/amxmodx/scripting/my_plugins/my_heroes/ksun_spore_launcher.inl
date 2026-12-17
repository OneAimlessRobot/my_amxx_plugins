

//----------------------------------------------------------------------------------------------
launcher_init()
{

	pcvar_ksun_hold_time = create_cvar("ksun_hold_time", "5.0")
	pcvar_ksun_launcher_base_health = create_cvar("ksun_launcher_health", "100.0" )
	
	register_think(LAUNCHER_CLASSNAME, "launcher_think")
}

spores_reset_user_primitive(id, bool:reset_spores=true){

	if(reset_spores){
		g_player_num_victims[id] = 0
	}
	destroy_player_launcher(id)
	destroy_player_scanner(id)
}
public launcher_think(ent){
	
	if ( pev_valid(ent)!=2) return
	
	
	new Float:launcher_hp

	pev(ent,pev_health,launcher_hp)

	
	new launcher_owner= entity_get_edict(ent,EV_ENT_euser1)
	
	
	if ( (launcher_hp<LAUNCHER_DEAD_HP) || !is_valid_ent(launcher_owner) ){
	
		destroy_player_launcher(launcher_owner)
		return
		
	}
	new Float: think_time
	switch(g_launcher_phase[launcher_owner]){
		case PHASE_IDLE:{
			
			g_launcher_timer[launcher_owner]=floatadd(g_launcher_timer[launcher_owner],LAUNCHER_THINK_PERIOD)
			if(g_launcher_timer[launcher_owner]>cvar_val(float, pcvar_ksun_hold_time)){
				
				g_launcher_phase[launcher_owner]=PHASE_SEND
				
			}
		
			think_time=LAUNCHER_THINK_PERIOD
			
			
		}
		case PHASE_DEPLOY:{
		
			if(num_deployed_spores[launcher_owner]<=0){
				
				g_launcher_phase[launcher_owner]=PHASE_HOLD
				
			}
			else{
				spore_launch(launcher_owner)
				num_deployed_spores[launcher_owner]= (num_deployed_spores[launcher_owner]>0)? (num_deployed_spores[launcher_owner]-1):0
			}
			think_time=DEPLOY_LOOP_PERIOD
		}
		case PHASE_HOLD:{
			g_launcher_timer[launcher_owner]=floatadd(g_launcher_timer[launcher_owner],LAUNCHER_THINK_PERIOD)
			if(g_launcher_timer[launcher_owner]>cvar_val(float, pcvar_ksun_hold_time)){
				
				g_launcher_phase[launcher_owner]=PHASE_SEND
				emit_sound(g_player_launcher[launcher_owner], CHAN_STATIC, SPORE_READY_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
				
			}
		
			think_time=LAUNCHER_THINK_PERIOD
		}
		case PHASE_SEND:{
		
			if(num_launched_spores[launcher_owner]<=0){
			
				g_launcher_phase[launcher_owner]=PHASE_DONE
			
			}
			else{
				spore_launch(launcher_owner)
				num_launched_spores[launcher_owner]= (num_launched_spores[launcher_owner]>0)? (num_launched_spores[launcher_owner]-1):0

			}
			think_time=SHOOT_LOOP_PERIOD
		}
		case PHASE_DONE:{
		
	
			destroy_player_launcher(launcher_owner)
			return
		}
		
	}
	
	entity_set_float( ent, EV_FL_nextthink, floatadd(get_gametime( ) ,think_time));

}
spores_launch(id){


	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
		
		return
	}
	spores_reset_user_primitive(id)
	spawn_scanner(id)
	
	
}


//----------------------------------------------------------------------------------------------
launcher_deploy(id)
{

if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
	
	return
}
static material[128]
static launcher;
launcher = create_entity( "func_breakable" );

if (!is_valid_ent(launcher)) {
	
	if(!is_user_bot(id)){
		client_print(id, print_chat, "[SH](ksun) Launcher Creation Failure")
	}
	return
}

g_player_launcher[id]=launcher

static Float:b_orig[3]

static originplayer[3], originlook[3], aimvec[3]

get_user_origin(id, originplayer)
get_user_origin(id, originlook, 2)


static distance[2]

distance[0] = originlook[0]-originplayer[0]
distance[1] = originlook[1]-originplayer[1]


static unitsinfront = 80

aimvec[0]=originplayer[0]+(unitsinfront*distance[0])/sqroot(distance[0]*distance[0]+distance[1]*distance[1])
aimvec[1]=originplayer[1]+(unitsinfront*distance[1])/sqroot(distance[0]*distance[0]+distance[1]*distance[1])
aimvec[2]=originplayer[2]+UNITS_ABOVE

b_orig[0] = float(aimvec[0]);
b_orig[1] = float(aimvec[1]);
b_orig[2] = float(aimvec[2]);

entity_set_string(launcher, EV_SZ_classname, LAUNCHER_CLASSNAME)


entity_set_model(launcher, KSUN_SPORE_MDL)

entity_set_float(launcher, EV_FL_takedamage, DAMAGE_YES)
entity_set_int(launcher, EV_INT_solid, SOLID_BBOX)
entity_set_int(launcher, EV_INT_movetype, MOVETYPE_FLY)

num_to_str(_:MAT_FLESH,material,charsmax(material))
DispatchKeyValue( launcher, "material", material );


set_pev(launcher, pev_health, LAUNCHER_DEAD_HP + cvar_val(float, pcvar_ksun_launcher_base_health))
engfunc(EngFunc_SetSize, launcher, Float:{-LAUNCHER_SIZE, -LAUNCHER_SIZE,-LAUNCHER_SIZE}, Float:{LAUNCHER_SIZE, LAUNCHER_SIZE, LAUNCHER_SIZE})

entity_set_origin(launcher, b_orig)

//Sets who the owner of the entity is
entity_set_edict(launcher, EV_ENT_euser1,id)
entity_set_edict(launcher, EV_ENT_owner,id)


if(!is_user_bot(id)){
	client_print(id, print_console, "[SH](ksun) Launcher deployed! Launcher id is: %d(%d)^n Launcher phase is: %d^n Launcher timer is: %0.2f^n",launcher,g_player_launcher[id],g_launcher_phase[id],g_launcher_timer[id])
}
g_launcher_phase[id]=PHASE_DEPLOY
entity_set_float( launcher, EV_FL_nextthink, floatadd(get_gametime( ) ,LAUNCHER_THINK_PERIOD));

}


destroy_player_launcher(id){
	
	if(!is_user_connected(id)||! sh_is_active() ) return PLUGIN_HANDLED
	
	if(sh_get_user_has_hero(id,gHeroID)){
		reset_player_targets(id)
		num_deployed_spores[id] = 0
		num_launched_spores[id] = 0
		g_launcher_phase[id]=0;
		g_launcher_timer[id]=0.0;
		
		if(is_valid_ent(g_player_launcher[id])){
			
			remove_entity_safe(g_player_launcher[id])
			g_player_launcher[id]=0
		
		
		}
	}
	return PLUGIN_HANDLED
	
	

}

//----------------------------------------------------------------------------------------------
launcher_precache()
{
	engfunc(EngFunc_PrecacheModel,KSUN_SPORE_MDL)
	engfunc(EngFunc_PrecacheSound, SPORE_READY_SFX)
	
}