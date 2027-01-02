

#define LAUNCH_SAFETY_DIST 100.0

#define P_MACHINEGUN_MODEL "models/shmod/grief_drive/jetplane/gunz/mountgun/mountgun_3.mdl"
#define GUN_SHELL "models/shmod/grief_drive/jetplane/projectiles/rshell.mdl"
#define MACHINE_GUN_SOUND "shmod/grief_drive/jetsounds/weapons/mg/m60-1.wav"


#define MG_THINK_PERIOD 0.05


#define JETPLANE_MG_CLASSNAME "grief_drive_mg"

#define JETPLANE_SHELL_CLASSNAME "grief_drive_bullet"

#define MG_PROJECTILE_CAR 0.21
#define MG_PROJECTILE_DIAMETER 1.0
#define MG_PROJECTILE_AREA ((MG_PROJECTILE_DIAMETER*MG_PROJECTILE_DIAMETER)*M_PI)
#define MG_AIR_RESISTANCE 0.67
#define MG_PROJECTILE_DRAG_CONST (MG_PROJECTILE_AREA*MG_PROJECTILE_CAR*MG_AIR_RESISTANCE)


#define MG_SHELL_PERIOD 0.1
#define MG_SHELL_THINK_PERIOD 0.5

#define MG_SHELL_LIFE 10.0

#define MG_SIDE_OFFSET 25.0

stock Float:jetplane_mg_min_dims[3]={-5.0,-5.0,-5.0}
stock Float:jetplane_mg_max_dims[3]={5.0,5.0,5.0}


new user_mg[SH_MAXSLOTS+1][NUM_WEAPON_SLOTS_JETPLANE_IN_EACH_CATEGORY]


new pcvar_jetplane_mg_dmg,
		pcvar_jetplane_mg_bulletspeed,
		pcvar_jetplane_mg_ammo,
		pcvar_fake_headshots_allowed_here,
		pcvar_armor_piercing,
		pcvar_armor_piercing_pct;

new const DEBUG = 0

new dmg_source_name_short_mg_gatling[SAFE_BUFFER_SIZE+1]="grief_drive_bullet"
new dmg_source_name_log_mg_gatling[SAFE_BUFFER_SIZE+1]="grief_drive_bullet"
new custom_dmg_id_mg_gatling

jetplane_mg_init(){
	
	
	pcvar_jetplane_mg_ammo = create_cvar("grief_drive_jetplane_mg_ammo", "5")
	pcvar_jetplane_mg_dmg = create_cvar("grief_drive_jetplane_mg_dmg", "5")
	pcvar_jetplane_mg_bulletspeed = create_cvar("grief_drive_jetplane_mg_bulletspeed", "5")
	pcvar_fake_headshots_allowed_here = create_cvar("grief_drive_jetplane_mg_fake_headshots_on", "1")
	pcvar_armor_piercing = create_cvar("grief_drive_jetplane_mg_shells_armor_piercing", "1")
	pcvar_armor_piercing_pct = create_cvar("grief_drive_jetplane_mg_shells_armor_piercing_pct", "0.5",_,_,true,0.1,true,0.9)
	
	register_think(JETPLANE_MG_CLASSNAME, "mg_think")
	register_think(JETPLANE_SHELL_CLASSNAME, "shell_think")

	register_entity_as_wall_touchable(JETPLANE_SHELL_CLASSNAME,"shell_hit_wall")
	register_touch(JETPLANE_SHELL_CLASSNAME,JETPLANE_FUSELAGE_CLASSNAME,"shell_hit_jet")
	register_custom_touchable(JETPLANE_SHELL_CLASSNAME,"shell_hit_player",player_vector,1)
	
}


get_jet_shells(jet_id){

	return pev(jet_id,pev_iuser2)
	
}
set_jet_shells(jet_id, the_shells){

	set_pev(jet_id,pev_iuser2,the_shells)
}
reset_jet_shells(jet_id){

	set_pev(jet_id,pev_iuser2,cvar_val(num, pcvar_jetplane_mg_ammo))
}
get_user_jet_shells(id){
	
	return get_jet_shells(g_jetplane[id])
	
}
set_user_jet_shells(id, the_shells){

	set_jet_shells(g_jetplane[id],the_shells)
	
}
spawn_jetplane_mg(id,which_one = 0){
	

	static material[128],
			Float:jetplane_orig[3]
	pev(g_jetplane[id],pev_origin,jetplane_orig)
	static mg_id;

	mg_id = create_entity( "func_breakable" );
	
	if(!is_valid_ent(mg_id)||(mg_id <= 0)) {
		
		sh_chat_message(id,gHeroID,"Mg failed to spawn")
		return
	}
	user_mg[id][which_one]=mg_id
	set_pev(mg_id,pev_owner,id)
	set_pev(mg_id, pev_takedamage, DAMAGE_YES)
	set_pev(mg_id, pev_solid, SOLID_TRIGGER)
	set_pev(mg_id,pev_movetype, MOVETYPE_NONE)
	set_pev(mg_id , pev_classname, JETPLANE_MG_CLASSNAME)
	engfunc(EngFunc_SetModel, mg_id , P_MACHINEGUN_MODEL)
	
	set_pev(mg_id,pev_health,1250.0)
	num_to_str(MAT_METAL,material,charsmax(material))
	DispatchKeyValue(  mg_id , "material", material );

	/*
	
	set_pev(mg_id,pev_rendermode,kRenderTransAlpha)
	
	set_pev(mg_id,pev_renderfx,kRenderFxGlowShell)
		
	set_pev(mg_id,pev_renderamt,float(120))
	
	*/
	

	set_pev(mg_id, pev_effects, EF_NODRAW)


	

	entity_set_int(mg_id,EV_INT_iuser2,which_one)

	refresh_weapon_origin(id,mg_id,MG_SIDE_OFFSET)


	engfunc(EngFunc_SetSize,mg_id, jetplane_mg_min_dims,jetplane_mg_max_dims)
	

	set_pev(mg_id, pev_nextthink, get_gametime() + MG_THINK_PERIOD)
}
public shell_think(ent){


	if (!is_valid_ent(ent)) return
	
	static owner;
	owner = entity_get_edict(ent, EV_ENT_owner)

	if(!is_user_connected(owner)){

		remove_entity_safe(ent)	
		return
	}

	static Float:life_time_curr_here
	
	life_time_curr_here = entity_get_float(ent, EV_FL_fuser2)

	if(life_time_curr_here <= 0.0){

		remove_entity_safe(ent)
		return
	}

	orient_entity_with_move_vector(ent, EV_VEC_vuser2)

	projectile_air_drag_update_speed(ent,MG_PROJECTILE_DRAG_CONST, 1.0, MG_SHELL_THINK_PERIOD)

	entity_set_float(ent, EV_FL_fuser2, life_time_curr_here- MG_SHELL_THINK_PERIOD)

	entity_set_float( ent, EV_FL_nextthink, floatadd(get_gametime( ) ,MG_SHELL_THINK_PERIOD));


}
//----------------------------------------------------------------------------------------------
public mg_think(ent)
{
	if ( !is_valid_ent(ent) ) return
	
	
	static Float:Pos[3], Float:gametime
	pev(ent, pev_origin, Pos)
	set_pev(ent, pev_vuser1, Pos)
	gametime = get_gametime()
	static owner,
		bool:jet_deployed_here,
		Float:mg_hp
	
	
	owner = pev(ent,pev_owner)
	jet_deployed_here = bool:Get_BitVar(g_jetplane_deployed_mask, owner)

	pev(ent,pev_health,mg_hp)

	if ( (mg_hp<1000.0)) {

		destroy_one_weapon(user_mg[owner], entity_get_int(ent, EV_INT_iuser2))
		sh_chat_message(owner,gHeroID,"jet mg died!")

		return
	}
	if(jet_deployed_here){
		static Float:angles[3],
				user_jet;
		
		user_jet=g_jetplane[owner]

		refresh_weapon_origin(owner,ent,MG_SIDE_OFFSET)
		
		
		entity_get_vector(user_jet, EV_VEC_angles, angles)
		entity_set_vector(ent, EV_VEC_angles, angles)
		
		static Float:current_mg_loading_time;
		
		current_mg_loading_time = entity_get_float(ent,EV_FL_fuser1)
		if(!entity_get_int(ent,EV_INT_iuser1)){
		
			if(current_mg_loading_time>0.0){
				entity_set_float(ent,EV_FL_fuser1,current_mg_loading_time-MG_THINK_PERIOD)
			}
			else{
				entity_set_int(ent,EV_INT_iuser1,1)
				entity_set_float(ent,EV_FL_fuser1,0.0)

			}
		}

		if(BBOX_DEBUG){


			draw_bbox(ent,0)
		}
	}
	set_pev(ent, pev_nextthink, gametime + MG_THINK_PERIOD)
}

public jetgatling_post_launch_callback(Ent, id, Float:Velocity[3], &bool:modified_speed_flag){


	entity_set_vector(Ent, EV_VEC_vuser2, Velocity)


}

launch_shell(id,which_mg=0)
{

if(!is_valid_ent(user_mg[id][which_mg])) return

static func_id = -1;

if(func_id<0){

	func_id = get_func_id("jetrocket_post_launch_callback",PLUGIN_ID_HERE)
}

emit_sound(user_mg[id][which_mg], CHAN_WEAPON, MACHINE_GUN_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)


static Ent;
Ent = launch_projectile_native(id,user_mg[id][which_mg],user_mg[id][which_mg],
							cvar_val(float, pcvar_jetplane_mg_bulletspeed),
							MG_SHELL_THINK_PERIOD,
							JETPLANE_SHELL_CLASSNAME,
							GUN_SHELL,
							"info_target",
							Float:{-1.0, -1.0, -1.0},
							Float:{1.0, 1.0, 1.0},
							0.0,
							LAUNCH_SAFETY_DIST,
							true,
							SOLID_BBOX,
							MOVETYPE_TOSS,
							0,
							1.0,
							PLUGIN_ID_HERE,
							func_id)
							

if(!is_valid_ent(Ent)){

	return
}
set_user_jet_shells(id,get_user_jet_shells(id)-1)

//set gatling loaded
entity_set_int(user_mg[id][which_mg],EV_INT_iuser1,0)
//set gatling loading timeout
entity_set_float(user_mg[id][which_mg],EV_FL_fuser1,MG_SHELL_PERIOD)

//the life
entity_set_float(Ent,EV_FL_fuser2, MG_SHELL_LIFE)



trail(Ent,PINK,10,2)

}

public shell_hit_wall(pToucher, pTouched){


	if(!is_valid_ent(pToucher)) return


	static Float:origin[3]
	entity_get_vector(pToucher,EV_VEC_origin,origin);

	make_sparks(origin);
	gun_shot_decal(origin)

	if(!is_valid_ent(pTouched)){
		
		remove_entity_safe(pToucher)
		return
	}
	
	static szClassname[32]
	entity_get_string(pTouched,EV_SZ_classname,szClassname, charsmax(szClassname))
	if(equal(szClassname,"func_breakable")){
		static Float:bullet_launch_pos[3]
				
		entity_get_vector(pToucher,EV_VEC_vuser1,bullet_launch_pos)

		static owner;
		owner = entity_get_edict(pToucher,EV_ENT_owner)
		
		ExecuteHamB(Ham_TakeDamage, pTouched, pToucher, owner,
				cvar_val(float, pcvar_jetplane_mg_dmg),
				0);

	} 
	remove_entity_safe(pToucher)

}

public shell_hit_player(pToucher, pTouched){


	if(!is_valid_ent(pToucher)){
		
		return PLUGIN_CONTINUE

	}

	
	if(!is_user_alive(pTouched)){

		return PLUGIN_CONTINUE

	}

	static oid;
	oid = entity_get_edict(pToucher, EV_ENT_owner)
	
	if(!is_user_connected(oid)){

		return PLUGIN_CONTINUE
	}

	if(sh_clients_are_same_team(pTouched,oid)||(pTouched==oid)){

		return PLUGIN_CONTINUE

	}


	static Float:origin[3],
		Float:velocity[3],
		my_hitpoint_enum:the_hitpoint,
		bool:headshot=false
	

	headshot = false;
	

	entity_get_vector(pToucher,EV_VEC_vuser2,velocity)
	

	static Float:damage;
	
	damage = cvar_val(float, pcvar_jetplane_mg_dmg);

	static bool:they_are_in_godmode = false;


	they_are_in_godmode = my_get_user_godmode(pTouched)

	
	if((cvar_val(num, pcvar_armor_piercing)>0)&&they_are_in_godmode){


		static Float:damage_cut_portion = 0.0

		damage_cut_portion = (damage * cvar_val(float, pcvar_armor_piercing_pct))

		if(DEBUG){


			
			sh_chat_message(oid,gHeroID,"The bullet pierces godmode! %0.7f out of %0.7f damage absorbed, though",
																						damage_cut_portion,
																						damage)
		}

		my_set_user_godmode(pTouched)
		damage-=damage_cut_portion

	}


	the_hitpoint= get_projectile_hit_hitpoint(pToucher,
										pTouched,
										velocity,
										cvar_val(num, pcvar_fake_headshots_allowed_here)>0)
	if(the_hitpoint==MY_HIT_HEAD){
		
		headshot=true;
		damage*=4;
	}


	static sh_extra_damage_result:the_extra_damage_result;
	
	the_extra_damage_result = sh_extra_damage(pTouched,oid,floatround(damage),
																		the_hitpoint,
																		SH_DMG_NORM,
																		_,_,_,
																		DMG_BULLET,
																		SH_NEW_DMG_SUPER_BULLET,
																		custom_dmg_id_mg_gatling,100);

	if((the_extra_damage_result>enum_zero)||(the_extra_damage_result ==SH_DMG_RESULT_DMG_KILLED_OPPONENT)){
			
		entity_get_vector(pToucher,EV_VEC_origin,origin);

		bleed_fx_for_projectile_funcs(pTouched,origin,headshot)

	}
	
	remove_entity_safe(pToucher)
	
	return PLUGIN_CONTINUE

}

public shell_hit_jet(pToucher, pTouched)
{

	if(!is_valid_ent(pToucher)) return

	static CsTeams:att_team,
				CsTeams:vic_team,
				the_owner,
				jet_owner;

	the_owner = entity_get_edict(pToucher,EV_ENT_owner)
	
	if((pTouched==g_jetplane[the_owner])){

		remove_entity_safe(pToucher)
		return

	}

	jet_owner = entity_get_edict(pTouched,EV_ENT_owner)

	if(is_user_alive(jet_owner)){

		att_team=cs_get_user_team(the_owner),
		vic_team=cs_get_user_team(jet_owner);
		
		if(att_team!=vic_team){
			jet_hurt_user_jet(jet_owner,the_owner,pToucher,cvar_val(float, pcvar_jetplane_mg_dmg))
		}
	}
	remove_entity_safe(pToucher)
}

fire_mgs(id){

	for(new i=0;i<sizeof user_mg[];i++){
		if(user_mg[id][i]>0){
			//retrieve law loaded
			if(entity_get_int(user_mg[id][i],EV_INT_iuser1)){
				
				if(!get_user_jet_shells(id))
				{
					client_print(id, print_center, "You are out of shells")
					break;
				}
				else{
					launch_shell(id,i)
				}
			}
		}
	}
}