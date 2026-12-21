
new num_sounds = 0
new ksun_ultimate_sounds[][]={

	"shmod/ksun/ultimate/cynthoni_-_ANNIHILATION.wav",
	"shmod/ksun/ultimate/cynthoni_-_lvstlove.wav",
	"shmod/ksun/ultimate/audiotech_passion_of_mind.wav",
	"shmod/ksun/ultimate/Cynthoni_-_Ekstaasi.wav",
	""

}

new g_played_sound_mask = 0

new dmg_source_name_short_r5[SAFE_BUFFER_SIZE+1]="r5_rifle"
new dmg_source_name_log_r5[SAFE_BUFFER_SIZE+1]="r5_rifle"
new custom_dmg_id_r5


stock curr_ultimate_sound[SH_MAXSLOTS+1],
		wpn_events_file_for_future_lookup[50]

new pcvar_ksun_supply_capacity;
new pcvar_ksun_health_to_supply_ratio
new pcvar_ksun_dmg_absorption_index

new pcvar_ksun_ultimate_fire_rate_mult
new pcvar_ksun_ultimate_reload_rate_mult
new pcvar_ksun_dmg_mult_super_weapon


new g_Event_Galil

new g_player_supply_amount[SH_MAXSLOTS+1]


stock const SOUND_DEBUG = 0

stock KSUN_ULTIMATE_TASKID


ultimate_init()
{
	pcvar_ksun_ultimate_fire_rate_mult = create_cvar("ksun_ultimate_fire_rate_mult", "3.0" )
	pcvar_ksun_ultimate_reload_rate_mult = create_cvar("ksun_ultimate_reload_rate_mult", "3.0" )
	pcvar_ksun_dmg_absorption_index = create_cvar("ksun_dmg_absorption_index", "1.0" )
	pcvar_ksun_supply_capacity = create_cvar("ksun_supply_capacity", "1000" )
	pcvar_ksun_health_to_supply_ratio = create_cvar("ksun_health_to_supply_ratio","0.25")
	pcvar_ksun_dmg_mult_super_weapon = create_cvar("ksun_dmg_mult_super_weapon","0.25")

	RegisterHam(Ham_TakeDamage, "player", "ksun_damage_pre",_,true)
	RegisterHam(Ham_TakeDamage, "player", "ksun_damage_post",1,true)
	
	register_forward(FM_PlaybackEvent, "fw_PlaybackEvent")
	register_ham_hook_multiple(Ham_TraceAttack,
						full_entity_array_for_trace_attack,
						length_of_trace_attack_entity_array,
						"ksun_rifle_laser",
						1,
						true)
	register_ham_for_weapon_bitsum(Ham_Weapon_PrimaryAttack,(1<<KSUN_WEAPON_ID),"ksun_rifle_fast_shot",_, true, true)

	
	register_ham_for_weapon_bitsum(Ham_Weapon_Reload,(1<<KSUN_WEAPON_ID),"fw_Weapon_Reload_Post",1, true, true)

	KSUN_ULTIMATE_TASKID=allocate_typed_task_id(generic_task)

	set_task(KSUN_ULTIMATE_LOOP_PERIOD,"ksun_ultimate_task",KSUN_ULTIMATE_TASKID,_,_,"b")
}

ultimate_precache()
{
	wlt_get_events_file(my_weapon_ids:KSUN_WEAPON_ID, wpn_events_file_for_future_lookup, charsmax(wpn_events_file_for_future_lookup));

	num_sounds = count_null_terminated_string_array(ksun_ultimate_sounds,
															"ksun ultimate sounds",
															"Filename",
															DEBUG)

	precache_null_terminated_resource_list(ksun_ultimate_sounds,PRECACHE_SOUNDS, DEBUG)


	engfunc(EngFunc_PrecacheSound, NULL_SOUND)

	register_forward(FM_PrecacheEvent, "fw_PrecacheEvent_Post", 1)

	engfunc(EngFunc_PrecacheSound, "shmod/frostnova.wav")
}


public fw_PrecacheEvent_Post(type, const name[])
{
	if(equal(wpn_events_file_for_future_lookup, name)) g_Event_Galil = get_orig_retval()		
}

public fw_PlaybackEvent(flags, invoker, eventid, Float:delay, Float:origin[3], Float:angles[3], Float:fparam1, Float:fparam2, iParam1, iParam2, bParam1, bParam2)
{
	if (!is_user_connected(invoker)){
		return FMRES_IGNORED
	}

	if(get_user_weapon(invoker) != KSUN_WEAPON_ID || !sh_get_id_bit(invoker, SH_KSUN_IN_ULTIMATE)|| !sh_get_user_has_hero(invoker,gHeroID)){
		return FMRES_IGNORED
	}
	if(eventid != g_Event_Galil){
		return FMRES_IGNORED
	}

	engfunc(EngFunc_PlaybackEvent, flags | FEV_HOSTONLY, invoker, eventid, delay, origin, angles, fparam1, fparam2, iParam1, iParam2, bParam1, bParam2)

	return FMRES_SUPERCEDE
}
public ksun_ultimate_task(task_id){

	if ( !sh_is_active() || sh_is_freezetime() ) return
	
	static the_players[SH_MAXSLOTS], pnum, id		
	get_players(the_players, pnum, "ah")
	for (new i = 0; i < pnum; i++) {
		
		id = the_players[i]
		
		if(!sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)||!sh_get_user_has_hero(id,gHeroID)) continue


		static hud_msg[128];
		g_player_supply_amount[id]= max_macro(0,g_player_supply_amount[id]-KSUN_ULTIMATE_LOOP_DEC)
		set_render_with_color_const(id,PURPLE,1,25,100,1,0,KSUN_HEAL_GLOW_TIME,_,_, kRenderNormal,PRIO_RENDER_INFORMATIVE)
		
		if(!is_user_bot(id)){
			formatex(hud_msg,127,"[SH](ksun): Curr charge: %0.2f^n",
			100.0*(floatdiv(float(g_player_supply_amount[id]),
					float(cvar_val(num, pcvar_ksun_supply_capacity))))
			);
			client_print(id,print_center,"%s",hud_msg)

		}
		if(g_player_supply_amount[id]<=0){

			unultimate_user(id,1)

		}



	}


}
ultimate_cfg(){

	custom_dmg_id_r5=sh_log_custom_damage_source(gHeroID,dmg_source_name_short_r5,dmg_source_name_log_r5,0)
	
}

public fw_Weapon_Reload_Post(ent)
{
	
	if(pev_valid(ent)!=2){
		return HAM_IGNORED
	}
	static id; id = get_pdata_cbase(ent, m_pPlayer, XO_WEAPON)
	if(!is_user_alive(id)){
		return HAM_IGNORED
	}
	if (!sh_is_active()||!sh_get_user_has_hero(id,gHeroID)||!sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)){
		return HAM_IGNORED
	}


	do_fast_reload(id,ent,my_weapon_ids:KSUN_WEAPON_ID,cvar_val(float,pcvar_ksun_ultimate_reload_rate_mult))
	
	return HAM_HANDLED
}


public ksun_damage_pre(id, idinflictor, attacker, Float:damage, damagebits)
{
if(damage <= 0.0){

	return HAM_IGNORED
}
if ( !sh_is_active() || !is_user_alive(id) || !is_user_alive(attacker)) return HAM_IGNORED

new bool:victim_has_hero = bool:sh_get_user_has_hero(id,gHeroID)

if(!victim_has_hero) return HAM_IGNORED


if(!sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)) return HAM_IGNORED

new return_result= HAM_IGNORED

if(victim_has_hero){

	new Float:dmgSnatched= damage* cvar_val(float, pcvar_ksun_dmg_absorption_index)
	
	new Float:newDamage=damage- dmgSnatched
	SetHamParamFloat(4, newDamage);
	
	return_result=HAM_HANDLED

}

return return_result

}	

public ksun_damage_post(id, idinflictor, attacker, Float:damage, damagebits)
{
if(damage <= 0.0){

	return HAM_IGNORED
}
if ( !sh_is_active() || !is_user_alive(id) || !is_user_alive(attacker)) return HAM_IGNORED

new bool:attacker_has_hero = bool:sh_get_user_has_hero(attacker,gHeroID)

if(!attacker_has_hero) return HAM_IGNORED

if(!sh_get_id_bit(attacker, SH_KSUN_IN_ULTIMATE)) return HAM_IGNORED

new return_result= HAM_IGNORED

new weapon, my_hitpoint_enum:the_hitpoint = my_hitpoint_enum:get_pdata_int(id, m_iLastHitGroup, XO_PLAYER)

weapon = get_user_weapon(attacker)

pev(id, pev_dmg_take, damage)


if(weapon==KSUN_WEAPON_ID){
	new Float:newDamage= damage*cvar_val(float, pcvar_ksun_dmg_mult_super_weapon)
	new Float:dmgAdded= newDamage-damage
	if (floatround(dmgAdded) > 0){
		sh_extra_damage(id,attacker,floatround(dmgAdded),
			the_hitpoint,
			_,_,_,_,_,
			SH_NEW_DMG_DARK_ARTS,
			custom_dmg_id_r5)
	}
		
}
return return_result

}	

sound_fiscalization(id){
	if((g_player_supply_amount[id]==cvar_val(num, pcvar_ksun_supply_capacity))){
		
		
		if(!Get_BitVar(g_played_sound_mask, id)){
			if(!is_user_bot(id)){

				client_print(id,print_center,"The ultimate is ready.")
			}
			emit_sound(id,CHAN_WEAPON,"shmod/frostnova.wav",VOL_NORM,ATTN_NORM,0,PITCH_NORM)
		
			Assign_BitVar(g_played_sound_mask, id, true_for_macro)
		}
		
	}	
	else if(Get_BitVar(g_played_sound_mask, id)){
		Assign_BitVar(g_played_sound_mask, id, false_for_macro)
	}
}
calculate_untaxed_health_to_filtered_supply(supply_parcel){

	return max(0,floatround(floatmul(float(supply_parcel),cvar_val(float, pcvar_ksun_health_to_supply_ratio))))
	
}

ksun_dec_player_supply_points(id, value){

	g_player_supply_amount[id]= max(0,g_player_supply_amount[id]-value)
	sound_fiscalization(id)
}
ksun_inc_player_supply_points(id, value){

	
	g_player_supply_amount[id]= max(0,
									min(cvar_val(num, pcvar_ksun_supply_capacity),
									g_player_supply_amount[id]+
									calculate_untaxed_health_to_filtered_supply(value)))
	if(!is_user_bot(id)&&(g_player_supply_amount[id]<cvar_val(num,pcvar_ksun_supply_capacity))){

		client_print(id,print_center,"You now have %d supply points",g_player_supply_amount[id])
	}
	sound_fiscalization(id)
}


ksun_player_engage_ultimate(id){
	
	
	if(!is_user_alive(id)) return
	if(!sh_get_user_has_hero(id,gHeroID)) return
	sh_assign_id_bit(id, SH_KSUN_IN_ULTIMATE, true)

	curr_ultimate_sound[id] = generate_int(0, num_sounds-1,40)

	sh_apply_staged_stat_boost(id, id, STAT_ACCURACY_MULT, 2, true )

	emit_sound(id, CHAN_AUTO, ksun_ultimate_sounds[curr_ultimate_sound[id]], VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
}

ksun_unultimate_user(id,dying_or_new_round=1,force_take=1){

	new should_i_remove_points=(force_take||( any:cvar_val(num, pcvar_ksun_when_reset_spores)&(dying_or_new_round?reset_on_death:reset_on_new_round)))
	unultimate_user(id,should_i_remove_points)
	
	
}
unultimate_user(id,take_away_supply=1){
	
	emit_sound(id, CHAN_AUTO, ksun_ultimate_sounds[curr_ultimate_sound[id]], VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
	
	sh_assign_id_bit(id, SH_KSUN_IN_ULTIMATE, false)
	Assign_BitVar(g_played_sound_mask, id, false_for_macro);
	g_player_supply_amount[id]=take_away_supply?0:g_player_supply_amount[id]
	
	
	
}

public ksun_rifle_laser(Victim, Attacker, Float:Damage, Float:Direction[3], Ptr, DamageBits)
{

	if(!sh_is_active() ||  !is_user_alive(Attacker)){
		return
	}
	
	new bool:the_bool_to_use=bool:sh_get_id_bit(Attacker, SH_KSUN_IN_ULTIMATE)
		
	generic_weapon_tracer_logic(Attacker,the_bool_to_use,KSUN_WEAPON_ID,gHeroID,sh_custom_color:{PURPLE,PURPLE,PURPLE},tracer_sfx_show_laser_line|tracer_sfx_show_glow_aura)

}
public ksun_rifle_fast_shot(entity)
{

	if(pev_valid(entity)!=2)
		return HAM_IGNORED


	static id; id = get_pdata_cbase(entity, m_pPlayer, XO_WEAPON)

	if(!client_is_hero_user(id, gHeroID)){
		return HAM_IGNORED
	}
	if(!sh_get_id_bit(id, SH_KSUN_IN_ULTIMATE)){
		return HAM_IGNORED
	}
	return do_fast_shot(entity,my_weapon_ids:KSUN_WEAPON_ID,cvar_val(float, pcvar_ksun_ultimate_fire_rate_mult),false,
			sh_get_player_has_hero_projectile_weapon(id,my_weapon_ids:KSUN_WEAPON_ID))

}
