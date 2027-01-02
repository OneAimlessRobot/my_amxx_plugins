

new pcvar_ksun_track_max_radius,
	pcvar_ksun_track_min_radius,
	pcvar_ksun_track_traverse_time;


new g_player_scanner[SH_MAXSLOTS+1]


scanner_init()
{
	pcvar_ksun_track_max_radius = create_cvar("ksun_track_max_radius", "2000.0")
	pcvar_ksun_track_min_radius = create_cvar("ksun_track_min_radius", "500.0")
	pcvar_ksun_track_traverse_time = create_cvar("ksun_track_traverse_time", "2.0")
	
	register_think(SCANNER_CLASSNAME, "scanner_think")
}

reset_player_targets(id){
	
	arrayset(g_player_tracks_player[id],false,SH_MAXSLOTS+1)	
	arrayset(g_player_targets[id],0,SH_MAXSLOTS+1)
	arrayset(g_player_spores[id],0,SH_MAXSLOTS+1)

}
destroy_player_scanner(id){


	if(!is_user_connected(id)||! sh_is_active() ) return PLUGIN_HANDLED
	

	if(sh_get_user_has_hero(id,gHeroID)){
		if(is_valid_ent(g_player_scanner[id]) && (g_player_scanner[id]>0)){
			
			emit_sound(g_player_launcher[id], CHAN_STATIC, LAUNCHER_SCAN_SFX, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
			entity_set_float(g_player_scanner[id], EV_FL_fuser1, 0.0);
			entity_set_float(g_player_scanner[id], EV_FL_fuser2, 0.0);
			remove_entity_safe(g_player_scanner[id])
			g_player_scanner[id]=0
	
	
		}
	}
	return PLUGIN_HANDLED
}

spawn_scanner(id){


	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
		
		return
	}
	
	static Float:b_orig[3]


	my_get_head_pos(id, b_orig)

	new scanner = create_entity( "info_target" );
	if ( !is_valid_ent(scanner )) {
		
		if(!is_user_bot(id)){
			client_print(id, print_chat, "[SH](ksun) Scanner Creation Failure")
		}
		return
	}
	entity_set_string(scanner, EV_SZ_classname, SCANNER_CLASSNAME)
	entity_set_float(scanner, EV_FL_fuser1, 0.0);
	entity_set_float(scanner, EV_FL_fuser2, cvar_val(float, pcvar_ksun_track_min_radius));
	entity_set_edict(scanner, EV_ENT_owner, id)
	b_orig[2]+=UNITS_ABOVE
	entity_set_origin( scanner, b_orig)
	g_player_scanner[id]=scanner
	entity_set_float(scanner, EV_FL_nextthink, get_gametime()+SCAN_LOOP_PERIOD);
	emit_sound(id, CHAN_STATIC, LAUNCHER_SCAN_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)	
	
}

public scanner_think(scanner){
	
	if ( !is_valid_ent(scanner)) return
	
	
	new id= entity_get_edict(scanner,EV_ENT_owner)
	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)) return

	new Float:fOrigin[3];
	entity_get_vector( id, EV_VEC_origin, fOrigin);
	if(entity_get_float(scanner, EV_FL_fuser2)>=cvar_val(float, pcvar_ksun_track_max_radius)){
		
		show_targets(id)
		if(g_player_num_victims[id]>0){
			
			launcher_deploy(id)
		}
		destroy_player_scanner(id)
		return
		
	}
	
	arrayset(g_player_tracks_player[id],false,SH_MAXSLOTS+1)
	num_deployed_spores[id]=0
	num_launched_spores[id]=0
	arrayset(g_player_targets[id],0,SH_MAXSLOTS+1)
	g_player_num_victims[id]=0

	new obj_num_of_victims=gMaxSporesUsable[id]
	make_shockwave(fOrigin,entity_get_float(scanner, EV_FL_fuser2),{255, 0, 255},_,_,_,_,50)
	static entlist[33];

	new  numfound = find_sphere_class(id,"player", entity_get_float(scanner, EV_FL_fuser2) ,entlist, 32);
	for( new i= 0;(g_player_num_victims[id]<obj_num_of_victims)&&(i< numfound);i++){

			if(pev_valid(id)!=2){

				break;
			}

			new pid = entlist[i];
			if(!is_user_alive(pid)) continue

			if(pid==id) continue
			
			if(sh_clients_are_same_team(pid,id)){
				continue
			}

			if(!ExecuteHam( Ham_FVisible,id,pid)){
				
				continue

			}
			if(!g_player_tracks_player[id][pid]){

				g_player_tracks_player[id][pid]=true
				num_deployed_spores[id]++
				num_launched_spores[id]++
				g_player_targets[id][num_launched_spores[id]]=pid;
				g_player_num_victims[id]++
			}
		
	}
	
	entity_set_float( scanner, EV_FL_fuser2, floatadd(entity_get_float(scanner, EV_FL_fuser2) ,SCAN_DIST_INC));
	entity_set_float( scanner, EV_FL_fuser1, floatadd(entity_get_float(scanner, EV_FL_fuser1) ,SCAN_LOOP_PERIOD));
	entity_set_float( scanner, EV_FL_nextthink, floatadd(get_gametime( ) ,SCAN_LOOP_PERIOD));
}


show_targets(id){

	if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){
		
		return
	}
	new client_name[128];
	get_user_name(id,client_name,127)
	if(!g_player_num_victims[id]){
		
		
		if(!is_user_bot(id)){
			client_print(id,print_center,"[SH] ksun:^nNo victims were gathered...")
		}
	}
	else{
		
		if(!is_user_bot(id)){
			client_print(id,print_chat,"[SH] (ksun):Targets are:")
			
			static the_players[SH_MAXSLOTS], pnum, i		
			get_players(the_players, pnum, "ah")
			for (new k = 0; k < pnum; k++) {
				
				i = the_players[k]
		
				if(g_player_tracks_player[id][i]&&is_user_alive(i)){
					get_user_name(i,client_name,127)
					client_print(id,print_chat,"- %s",client_name);
				}
			}
		}
	}
}
//----------------------------------------------------------------------------------------------
scanner_precache()
{
	engfunc(EngFunc_PrecacheSound, LAUNCHER_SCAN_SFX)
	
}