new const PARTICLE_DEBUG = 0

new g_times_player_spiked_player[SH_MAXSLOTS+1][SH_MAXSLOTS+1]
new g_times_player_spiked_by_player[SH_MAXSLOTS+1][SH_MAXSLOTS+1]

new dmg_source_name_short_spore[SAFE_BUFFER_SIZE+1]="ksun_spore"
new dmg_source_name_log_spore[SAFE_BUFFER_SIZE+1]="ksun_spore"
new spore_wpn_id

new dmg_source_name_short_slay[SAFE_BUFFER_SIZE+1]="dream_eater"
new dmg_source_name_log_slay[SAFE_BUFFER_SIZE+1]="dream_eater"
new slay_wpn_id


new pcvar_ksun_spore_damage,
		pcvar_ksun_spore_speed,
		pcvar_ksun_heal_coeff,
		pcvar_particle_follow_time,
		pcvar_ksun_spore_track_detect_distance,
		pcvar_ksun_spore_base_health;


stock ham_is_here_spore=0
stock ham_is_on_spore=0
stock HamHook:the_damage_ham_hook_spore;


particle_init()
{

	pcvar_ksun_spore_damage = create_cvar("ksun_spore_damage", "100.0" )
	pcvar_ksun_spore_speed = create_cvar("ksun_spore_speed", "900.0" )
	pcvar_particle_follow_time = create_cvar("ksun_follow_time", "5.0")
	pcvar_ksun_spore_track_detect_distance = create_cvar("ksun_spore_track_detect_dist", "500.0")
	pcvar_ksun_heal_coeff = create_cvar("ksun_heal_coeff", "0.5" )
	pcvar_ksun_spore_base_health = create_cvar("ksun_spore_health", "100.0" )
	
	register_entity_as_wall_touchable(SPORE_CLASSNAME,"touch_wall")
	register_custom_touchable(SPORE_CLASSNAME,"touch_player",player_vector,1)
	
	register_think(SPORE_CLASSNAME, "spore_think")

}

public spore_got_hurt_sfx(this, idinflictor, idattacker, Float:damage, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)<=0){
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
	if(!entity_is_of_classname(this, SPORE_CLASSNAME)){

		return HAM_IGNORED
	}

	emit_sound(this, CHAN_WEAPON,
					ksun_particle_sounds[generate_int(0, num_particle_sounds -1)],
					VOL_NORM, ATTN_NORM,
					0,
					generate_int(PITCH_LOW,PITCH_HIGH,40))
	
	static Float:origin[3]

	entity_get_vector(this, EV_VEC_origin,origin)
	
	blood_spray(origin,1,true)
	
	static Float:spore_hp;
	
	pev(this,pev_health,spore_hp)

	static spore_owner,
			spore_target
	
	spore_owner = entity_get_edict(this,EV_ENT_euser1),
	spore_target = entity_get_edict(this,EV_ENT_euser2)


	if ( (spore_hp<SPORE_DEAD_HP)|| !is_user_alive(spore_owner) ||
						!is_user_alive(spore_target)){
		
		untrack_spore(this)
		
	}
	return HAM_IGNORED;
}
particle_cfg(){


	spore_wpn_id=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_spore,
								dmg_source_name_log_spore,
								0)


	slay_wpn_id=sh_log_custom_damage_source(
								gHeroID,
								dmg_source_name_short_slay,
								dmg_source_name_log_slay,
								0)
}
//----------------------------------------------------------------------------------------------
untrack_spore(spore){
	if(pev_valid(spore)){
		new spore_owner= entity_get_edict(spore,EV_ENT_euser1)
		entity_set_float( spore, EV_FL_fuser1, 0.0);
		remove_entity_safe(spore)
		
		g_player_num_victims[spore_owner]= (g_player_num_victims[spore_owner]>0)? (g_player_num_victims[spore_owner]-1):0
		
		gMaxSporesUsable[spore_owner]-= (gMaxSporesUsable[spore_owner]>0)? 1:0
	}
	return 0

}

bool:ksun_heal(id, Float:damage, &actual_drain_result = 0){

	
	new Float: mate_health;
	pev(id,pev_health,mate_health)
	
	new max_hp_to_check = sh_get_max_hp(id)

	if(floatround(mate_health)>=(max_hp_to_check)){
		
		actual_drain_result= 0
	
		return false
	}
	damage*=cvar_val(float, pcvar_ksun_heal_coeff)
	new new_damage= min(floatround(damage), max(0,max_hp_to_check-floatround(mate_health)))

	actual_drain_result= new_damage
	
	set_render_with_color_const(id,PURPLE,1,25,100,1,0,KSUN_HEAL_GLOW_TIME,_,_, kRenderNormal,PRIO_RENDER_INFORMATIVE)
	ksun_inc_player_supply_points(id,new_damage)
	
	new Float: new_health=floatadd(mate_health,float(new_damage))
	set_user_health(id,min(max_hp_to_check,floatround(new_health)))
	return true

}

clean_ksun_spores_from_players(dying_or_new_round,everyone,player){
	
	new player_to_reset=everyone?-1:player
	if(any:cvar_val(num, pcvar_ksun_when_reset_spores)&(dying_or_new_round?reset_on_death:reset_on_new_round)){
		if(player<0){
			for(new i=0;i<sh_maxplayers()+1;i++){
				clear_spores_from_player(i)
			}
		}
		else{
			clear_spores_from_player(player_to_reset)
		}
	}
	
}
stock check_who_player_is_sporing(id){

	if(is_user_connected(id)){
		if(sh_get_user_has_hero(id,gHeroID)){
			
			static username[128];
			get_user_name(id,username,127);
			server_print("[SH] ksun: this ksun user named %s is sporing the following players...:^n",username)
			for(new i=0;i<sh_maxplayers()+1;i++){
				
				if(is_user_connected(i)){
					
					static tgname[128];
					get_user_name(i, tgname,127);
					server_print("[SH] ksun:... %s: %d times!^n",tgname,g_times_player_spiked_player[id][i])
				}
				
				
			}
		}
	}
}
stock check_by_whom_player_spored(id){
	
	if(is_user_connected(id)){
		static username[128];
		get_user_name(id,username,127);
		server_print("[SH] ksun: this player named %s is being spored by the following players...:^n",username)
		for(new i=0;i<sh_maxplayers()+1;i++){
			if(is_user_connected(i)){
				if(sh_get_user_has_hero(i,gHeroID)){
					
					static tgname[128];
					get_user_name(i, tgname,127);
					server_print("[SH] ksun:... ksun user %s: %d times!^n",tgname,g_times_player_spiked_by_player[id][i])
				}
			}
		}
	}
}

stock clear_spores_from_player(id){
	
	if(is_user_connected(id)){
		arrayset(g_times_player_spiked_player[id],0,SH_MAXSLOTS+1)
		for(new i=0;i<sh_maxplayers()+1;i++){
			if(is_user_connected(i)){
				g_times_player_spiked_by_player[i][id]=0;
			}
		}
	}
}
public sh_round_new(){
	
	remove_entity_name(LAUNCHER_CLASSNAME)
	remove_entity_name(SCANNER_CLASSNAME)
	remove_entity_name(SPORE_CLASSNAME)
	if(!sh_is_active()) return PLUGIN_CONTINUE
	clean_ksun_spores_from_players(false,1,0);
	return PLUGIN_CONTINUE
}
public spawn_spore(id){


	if(!sh_get_user_has_hero(id,gHeroID)||!is_user_alive(id)){
	
		return 0
	}
	if(!is_valid_ent(g_player_launcher[id])){

		return 0
	}
	static material[128]
	new spore = create_entity( "func_breakable" );

	if (!is_valid_ent(spore)) {
		client_print(id, print_chat, "[SH](ksun) Spore Creation Failure")
		return 0
	}

	static Float:b_orig[3],
			Float:advance_vec[2],
			bool:vector_is_initialised


	vector_is_initialised = bool:entity_get_int(g_player_launcher[id],EV_INT_iuser1)

	b_orig[2] += 20.0

	entity_get_vector(g_player_launcher[id], EV_VEC_origin, b_orig)

	if(!vector_is_initialised){

		make_random_unit_vec(advance_vec,2)

		multiply_3d_vector_by_scalar(advance_vec,3.0*LAUNCHER_SIZE,advance_vec,2)

		add_3d_vectors(b_orig,advance_vec,b_orig,2)


		vector_is_initialised = true

	
		entity_set_int(g_player_launcher[id],EV_INT_iuser1,_:vector_is_initialised)

	
		static Float:vector_dest[3]

		vector_dest[0] = advance_vec[0]
		vector_dest[1] = advance_vec[1]
		vector_dest[2] = 0.0

		entity_set_vector(g_player_launcher[id], EV_VEC_vuser1, vector_dest)

	}

	else{


		static Float:vector_dest[3],
				Float:vector_result[3],
			Float:how_many_victims

		how_many_victims = float(entity_get_int(g_player_launcher[id],EV_INT_iuser2))

		entity_get_vector(g_player_launcher[id], EV_VEC_vuser1, vector_dest)

		rotate_vector3(vector_result, vector_dest, (2.0*M_PI)/how_many_victims)
		if(PARTICLE_DEBUG){

			server_print("How many victims? %0.7f^n", how_many_victims)

			server_print("Calculated angle to add: %0.7f^n", (2.0*M_PI)/how_many_victims)

			server_print("Initial vector:^n")

			print_vector(vector_dest,0)

			server_print("Final vector:^n")

			print_vector(vector_result,0)

		}
		add_3d_vectors(b_orig,vector_result,b_orig,2)

		entity_set_vector(g_player_launcher[id], EV_VEC_vuser1, vector_result)


	}



	entity_set_string(spore, EV_SZ_classname, SPORE_CLASSNAME)


	engfunc(EngFunc_SetModel,spore, KSUN_SPORE_MDL)

	num_to_str(_:MAT_FLESH,material,charsmax(material))
	DispatchKeyValue( spore, "material", material );

	if(!ham_is_here_spore){
		the_damage_ham_hook_spore=RegisterHam(Ham_TakeDamage,"func_breakable","spore_got_hurt_sfx",_,true)
		ham_is_here_spore=1;
	}
	if(!ham_is_on_spore){
		EnableHamForward(the_damage_ham_hook_spore)
		ham_is_on_spore=1;
	}

	set_pev(spore, pev_health, SPORE_DEAD_HP+cvar_val(float, pcvar_ksun_spore_base_health))
	
	entity_set_float( spore, EV_FL_fuser1, 0.0);
	entity_set_float( spore, EV_FL_framerate, 1.0);

	set_pev(spore, pev_takedamage, DAMAGE_YES)
	set_pev(spore, pev_solid, SOLID_BBOX)
	entity_set_int(spore,EV_INT_movetype, MOVETYPE_FLY)
	entity_set_origin(spore, b_orig)

	engfunc(EngFunc_SetSize, spore, Float:{-SPORE_RADIUS, -SPORE_RADIUS,-SPORE_RADIUS}, Float:{SPORE_RADIUS, SPORE_RADIUS, SPORE_RADIUS})


	//Sets who the owner of the entity is
	entity_set_edict(spore, EV_ENT_euser1,id)
	entity_set_edict(spore, EV_ENT_owner,g_player_launcher[id])

	return spore
}
//----------------------------------------------------------------------------------------------
spore_launch(id)
{
if(!sh_get_user_has_hero(id,gHeroID)||!is_user_alive(id)){
	
	return
}
static spore
switch(g_launcher_phase[id]){
	case PHASE_DEPLOY:{
		spore= spawn_spore(id)
		if(!is_valid_ent(spore)){
			
			return
		}

		emit_sound(spore, CHAN_STATIC, SPORE_SEND_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		
		g_player_spores[id][num_deployed_spores[id]] = spore
		
	}
	case PHASE_SEND:{
		
		spore=g_player_spores[id][num_launched_spores[id]]

		if(!is_valid_ent(spore)){
			
			return
		}

		entity_set_edict(spore,EV_ENT_euser2,
						 g_player_targets[id][num_launched_spores[id]])
		//bumped status. lets set it to off upon launch
		entity_set_int(spore,EV_INT_iuser1,0)
		trail(spore,PURPLE,20,3)
		entity_set_float(spore, EV_FL_nextthink, floatadd(get_gametime() ,SPORE_THINK_PERIOD));
	}
}
}


public spore_think(spore){

	if ( !is_valid_ent(spore) ) return


	static Float:spore_hp;
	
	pev(spore,pev_health,spore_hp)

	static spore_owner,
			spore_target
	
	spore_owner = entity_get_edict(spore,EV_ENT_euser1),
	spore_target = entity_get_edict(spore,EV_ENT_euser2)


	static Float:current_track_time;

	current_track_time = entity_get_float(spore, EV_FL_fuser1)

	if ( (spore_hp<SPORE_DEAD_HP)|| !is_user_alive(spore_owner) ||
						!is_user_alive(spore_target)){
		
		untrack_spore(spore)
		return;
		
	}
	else if(current_track_time>cvar_val(float, pcvar_particle_follow_time)){
		untrack_spore(spore)
		return
	}

	static trackresult;
	trackresult=entity_set_follow(spore, spore_target,spore_owner)

	if(trackresult){

		if(trackresult<0){
			untrack_spore(spore)
			g_player_tracks_player[spore_owner][spore_target]=0
			return
		}
		else{
			emit_sound(spore, CHAN_STATIC, SPORE_TRAVEL_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			entity_set_float(spore, EV_FL_fuser1, floatadd(current_track_time,SPORE_THINK_PERIOD));
		}
	}
	else{

		entity_set_float(spore, EV_FL_fuser1, max_macro(0.0,floatsub(current_track_time,SPORE_THINK_PERIOD)));
			
	}
	static bool:had_trail,
			bool:has_trail
	
	had_trail=bool:entity_get_int(spore,EV_INT_iuser2)

	has_trail=(!(bool:entity_get_int(spore,EV_INT_iuser1)))&&trackresult
	
	entity_set_int(spore,EV_INT_iuser2,has_trail)

	if(!had_trail){
		
		if(has_trail){

			trail(spore,PURPLE,20,3)
			glow(spore,LineColors[PURPLE][0],
							LineColors[PURPLE][1],
							LineColors[PURPLE][2],
							100,1)
		}
	}
	else if(!has_trail){
		sh_set_rendering(spore)

	}
	
	entity_set_float( spore, EV_FL_nextthink, floatadd(get_gametime( ) ,SPORE_THINK_PERIOD));
}
bump_spore(spore){

//We bumped into a wall.
entity_set_int(spore,EV_INT_iuser1,1)

static Float:velocity[3],
		Float:bump_reverse[3],
		Float:origin[3],
		Float:new_origin[3]

entity_get_vector(spore,EV_VEC_velocity,velocity)
entity_get_vector(spore,EV_VEC_origin,origin)

multiply_3d_vector_by_scalar(velocity,
				-1.0*(WALL_BUMP_LENGTH/max_macro(0.001,vector_length_3d(velocity))),
				bump_reverse)

add_3d_vectors(origin,bump_reverse,new_origin)

entity_set_origin(spore,new_origin)

}
//----------------------------------------------------------------------------------------------
stock entity_set_follow(entity, target,spore_owner)
{
	if ( !is_valid_ent(entity) || !is_user_alive(target) ||!is_user_alive(spore_owner)) return -1


	static Float:fl_Origin[3], Float:fl_EntOrigin[3], Float:entity_in_the_way_origin[3],
	Float:in_the_way_vector[3]
	entity_get_vector(target, EV_VEC_origin, fl_Origin)
	entity_get_vector(entity, EV_VEC_origin, fl_EntOrigin)
	static Float:distance;
	distance = vector_distance(fl_Origin, fl_EntOrigin)
	
	static Float:fl_InvTime;
	
	fl_InvTime = (cvar_val(float, pcvar_ksun_spore_speed) / distance)

	static Float:fl_Distance[3]
	fl_Distance[0] = fl_Origin[0] - fl_EntOrigin[0]
	fl_Distance[1] = fl_Origin[1] - fl_EntOrigin[1]
	fl_Distance[2] = fl_Origin[2] - fl_EntOrigin[2]

	static Float:fl_Velocity[3]
	fl_Velocity[0] = fl_Distance[0] * fl_InvTime
	fl_Velocity[1] = fl_Distance[1] * fl_InvTime
	fl_Velocity[2] = fl_Distance[2] * fl_InvTime

	static Float:fl_NewAngle[3]
	vector_to_angle(fl_Velocity, fl_NewAngle)
	fl_NewAngle[0]*=-1.0
	entity_set_vector(entity, EV_VEC_angles, fl_NewAngle)
	entity_set_vector(entity, EV_VEC_v_angle, fl_NewAngle)
	
	if(distance> cvar_val(float, pcvar_ksun_spore_track_detect_distance)){

		return 0
	}

	sub_3d_vectors(fl_Origin,fl_EntOrigin,in_the_way_vector)

	//and "WALLBUMP LENGTH AS WELL"
	multiply_3d_vector_by_scalar(in_the_way_vector,(1.0/distance)*WALL_BUMP_LENGTH*7.0,in_the_way_vector)
	add_3d_vectors(fl_EntOrigin,in_the_way_vector,entity_in_the_way_origin)
	static Float:hit_end[3]
	static Float:the_fraction;
	the_fraction=0.0
	static wall_in_the_way;
	wall_in_the_way=is_wall_between_points(fl_EntOrigin, entity_in_the_way_origin, hit_end,the_fraction, entity)
	if(wall_in_the_way&&bool:entity_get_int(entity,EV_INT_iuser1)){
		return 0
	}

	entity_set_vector(entity, EV_VEC_velocity, fl_Velocity)

	entity_set_int(entity,EV_INT_iuser1,0)

	return 1
}
//----------------------------------------------------------------------------------------------
public touch_player(pToucher, pTouched)  //This is triggered when two entites touch
{
if(!is_valid_ent(pToucher)) return

if(!is_user_alive(pTouched)){
	return
}

new killer = entity_get_edict(pToucher, EV_ENT_euser1)

if(!is_user_alive(killer)) return

new victim = pTouched
new ffOn = get_cvar_num("mp_friendlyfire")
if ( (get_user_team(victim) != get_user_team(killer)) || ffOn )
{
	static tger_name[128], vic_name[128]
	get_user_name(victim,vic_name,127)
	get_user_name(killer,tger_name,127)

	new bool:remove_godmode=sh_get_id_bit(pTouched, SH_IS_SLEEPING)

	new damage_to_do=remove_godmode?get_user_health(pTouched)*10:
						floatround(cvar_val(float, pcvar_ksun_spore_damage))
	
	if(my_get_user_godmode(pTouched)&&remove_godmode){
		
		my_set_user_godmode(pTouched,!remove_godmode);
		sh_chat_message(killer,gHeroID,"You removed the godmode of your tg named %s!",tger_name);
	}

	sh_bleed_user(victim,killer,BLEED_NORMAL,gHeroID)
	ksun_inc_player_supply_points(killer,damage_to_do)
	emit_sound(victim, CHAN_STATIC, PIERCE_WOUND_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	g_player_tracks_player[killer][victim]=0

	g_times_player_spiked_player[killer][victim]++
	g_times_player_spiked_by_player[victim][killer]++
	untrack_spore(pToucher)

	sh_extra_damage(victim, killer, damage_to_do,
					remove_godmode?MY_HIT_HEAD:MY_HIT_GENERIC,
					_,_,_,_,_,
					SH_NEW_DMG_DRAIN,
					remove_godmode?slay_wpn_id:spore_wpn_id)
}
}//----------------------------------------------------------------------------------------------
public touch_wall(pToucher, pTouched)
{
if(!is_valid_ent(pToucher)) return

bump_spore(pToucher)

}

//----------------------------------------------------------------------------------------------
particle_precache()
{	
	engfunc(EngFunc_PrecacheModel,KSUN_SPORE_MDL)
	engfunc(EngFunc_PrecacheSound, SPORE_SEND_SFX)
	engfunc(EngFunc_PrecacheSound, SPORE_TRAVEL_SFX)
	
}
