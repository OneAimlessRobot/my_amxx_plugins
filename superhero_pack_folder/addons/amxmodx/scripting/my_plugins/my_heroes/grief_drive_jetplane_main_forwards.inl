


jetplane_cfg(){
	

	custom_dmg_id_grief_drive_mayday = sh_log_custom_damage_source(gHeroID,
				dmg_source_name_short_grief_drive_mayday,
				dmg_source_name_log_grief_drive_mayday,
				0)

	custom_dmg_id_mg_gatling=sh_log_custom_damage_source(gHeroID,
				dmg_source_name_short_mg_gatling,
				dmg_source_name_log_mg_gatling,
				0)
}

jetplane_precache(){


	engfunc(EngFunc_PrecacheModel, GUN_SHELL)
	engfunc(EngFunc_PrecacheModel, P_MACHINEGUN_MODEL)
	engfunc(EngFunc_PrecacheModel, JETPLANE_MODEL)
	engfunc(EngFunc_PrecacheModel, JETPLANE_CAMERA_MODEL)
	engfunc(EngFunc_PrecacheModel, BOMB_MODEL );
	engfunc(EngFunc_PrecacheModel, ROCKET_MODEL);
	engfunc(EngFunc_PrecacheModel, P_ROCKET_LAUNCHER_MODEL)

	engfunc(EngFunc_PrecacheSound, JETPLANE_CHARGING)

	engfunc(EngFunc_PrecacheSound,"ambience/particle_suck2.wav")
	engfunc(EngFunc_PrecacheSound, ENEMY_WAV);
	engfunc(EngFunc_PrecacheSound, FRIEND_WAV)
	engfunc(EngFunc_PrecacheSound, JETPLANE_FLY_SOUND );
	engfunc(EngFunc_PrecacheSound, GENERIC_GRAVITY_BOMB_DROP_SOUND)
	engfunc(EngFunc_PrecacheSound, BOMB_EXPLODE_SOUND)
	engfunc(EngFunc_PrecacheSound, MACHINE_GUN_SOUND)
	engfunc(EngFunc_PrecacheSound, ROCKET_EXPLODE_SOUND)
	engfunc(EngFunc_PrecacheSound, JETPLANE_LAW_FIRE_SOUND)
	engfunc(EngFunc_PrecacheSound, FIELD_JOIN_SFX)
	
	
	
	
}