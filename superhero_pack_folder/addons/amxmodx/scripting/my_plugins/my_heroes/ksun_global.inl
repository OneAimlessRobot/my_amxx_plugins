
enum ksun_reset_occasions{
	never_reset=0,
	reset_on_death=1,
	reset_on_new_round=2,
	always_reset=3
	
	
}

new gMaxSporesUsable[SH_MAXSLOTS+1]


new num_launched_spores[SH_MAXSLOTS+1]
new num_deployed_spores[SH_MAXSLOTS+1]
new g_player_num_victims[SH_MAXSLOTS+1]

new g_player_spores[SH_MAXSLOTS+1][SH_MAXSLOTS+2]
new g_player_targets[SH_MAXSLOTS+1][SH_MAXSLOTS+2]

new g_player_tracks_player[SH_MAXSLOTS+1][SH_MAXSLOTS+1]



new pcvar_ksun_hold_time,
	pcvar_ksun_launcher_base_health;



new g_launcher_phase[SH_MAXSLOTS+1]
new g_player_launcher[SH_MAXSLOTS+1]
new Float:g_launcher_timer[SH_MAXSLOTS+1]




new num_particle_sounds=0
new ksun_particle_sounds[][]={

	"squeek/sqk_die1.wav",
	"squeek/sqk_hunt1.wav",
	""
}


new pcvar_ksun_when_reset_spores;


new const DEBUG = 0