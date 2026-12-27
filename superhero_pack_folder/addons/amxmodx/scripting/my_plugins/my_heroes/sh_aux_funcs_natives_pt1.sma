#include <xs>
#include <float>
#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#include "sh_aux_stuff/sh_aux_consts.inc"
#include "sh_aux_stuff/sh_aux_fx_natives_const_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_funcs_misc.inc"

#define ICON_HIDE 0
#define ICON_SHOW 1

new m_trail, white,g_msgFade,gSpriteLaser,gMsgID_Status_icon
new gSpriteSmoke,  gSpriteBurning, gSpriteLightning


new g_iFireSprite, g_iSmokeSprite[2];

#define PLUGIN "Superhero fx natives pt1"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"





new const damage_icon_strings_arr[damage_icon_types][]={
	"dmg_poison",
	"dmg_rad",
	"dmg_shock",
	"dmg_gas",
	"dmg_heat",
	"item_healthkit",
	"suit_full",
	"item_longjump",
	"dmg_bio",
	"dmg_chem",
	"dmg_drown",
	"item_battery"
}






new damage_icon_taskids_arr[damage_icon_types]={
	-1,
	-1,
	-1,
	-1,
	-1,
	-1,
	-1,
	-1,
	-1,
	-1,
	-1,
	-1

}



public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);
	g_msgFade = get_user_msgid("ScreenFade");

	
	gMsgID_Status_icon = get_user_msgid("StatusIcon")
	prepare_shero_aux_lib_pt1()

	for(new damage_icon_types:i = enum_zero; i < damage_icon_types; i++){

		damage_icon_taskids_arr[i] = allocate_typed_task_id(player_task)

	}
}
public plugin_precache(){

	precache_native_fx_pt1()

}
public plugin_natives(){


	register_native("trail_custom","_trail_custom");
	register_native("trail","_trail");
	register_native("make_sparks","_make_sparks")
	register_native("random_fire","_random_fire");
	register_native("make_fire","_make_fire");
	register_native("make_shockwave","_make_shockwave");
	register_native("heal_stream","_heal_stream");
	register_native("unfade_screen_user","_unfade_screen_user");
	register_native("fade_screen_user","_fade_screen_user");
	register_native("laser_line","_laser_line");
	register_native("draw_bbox","_draw_bbox");
	register_native("gun_shot_decal","_gun_shot_decal");
	register_native("directed_spark","_directed_spark");
	register_native("glow","_glow");
	register_native("suck_in_fx","_suck_in_fx");
	register_native("ammo_hud","_ammo_hud");
	register_native("create_fired_shot_disk","_create_fired_shot_disk");
	register_native("draw_aim_vector","_draw_aim_vector");
	register_native("big_gun_shot_decal","_big_gun_shot_decal")
	register_native("thunder_effects","_thunder_effects")
	register_native("set_damage_icon","_set_damage_icon")
	register_native("kill_trails_on_user", "_kill_trails_on_user")
}

public _kill_trails_on_user(iPlugins, iParams){

	new id = get_param(1)

	if(!is_user_connected(id)){

		return
	}
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(TE_KILLBEAM)	// TE_KILLBEAM
	write_short(id)
	message_end()

}

public _ammo_hud(iPlugins, iParams){

	new id=get_param(1),
		number=get_param(2),
		sw=get_param(3)

	new s_sprite[33]
	formatex(s_sprite,32,"number_%d",number)

	if(sw)
	{
		message_begin( MSG_ONE_UNRELIABLE, gMsgID_Status_icon, {0,0,0}, id )
		write_byte( ICON_SHOW ) // status
		write_string( s_sprite ) // sprite name
		write_byte( 0 ) // red
		write_byte( 160 ) // green
		write_byte( 0 ) // blue
		message_end()
	}
	else
	{
		message_begin( MSG_ONE_UNRELIABLE, gMsgID_Status_icon, {0,0,0}, id )
		write_byte( ICON_HIDE ) // status
		write_string( s_sprite ) // sprite name
		write_byte( 0 ) // red
		write_byte( 160 ) // green
		write_byte( 0 ) // blue
		message_end()
	}
}

//----------------------------------------------------------------------------------------------
public _thunder_effects(iPlugins,iParams)
{

	new Float:fl_Origin[3]

	get_array_f(1,fl_Origin,3)

	new Float:fX = fl_Origin[0], Float:fY = fl_Origin[1], Float:fZ = fl_Origin[2]

	// Thunder sound
	emit_sound(0, CHAN_ITEM, THUNDER_CRACK_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	// Beam effect between two points
	engfunc(EngFunc_MessageBegin, MSG_BROADCAST, SVC_TEMPENTITY, fl_Origin, 0)
	write_byte(TE_BEAMPOINTS)		// 0
	engfunc(EngFunc_WriteCoord, fX + 150.0)	// start position
	engfunc(EngFunc_WriteCoord, fY + 150.0)
	engfunc(EngFunc_WriteCoord, fZ + 800.0)
	engfunc(EngFunc_WriteCoord, fX)	// end position
	engfunc(EngFunc_WriteCoord, fY)
	engfunc(EngFunc_WriteCoord, fZ)
	write_short(gSpriteLightning)	// sprite index
	write_byte(1)					// starting frame
	write_byte(15)					// frame rate in 0.1's
	write_byte(10)					// life in 0.1's
	write_byte(80)					// line width in 0.1's
	write_byte(30)					// noise amplitude in 0.01's
	write_byte(255)					// red
	write_byte(255)					// green
	write_byte(255)					// blue
	write_byte(255)					// brightness
	write_byte(200)					// scroll speed in 0.1's
	message_end()

	// Sparks
	message_begin(MSG_PVS, SVC_TEMPENTITY)
	write_byte(TE_SPARKS)			// 9
	engfunc(EngFunc_WriteCoord, fX)	// position
	engfunc(EngFunc_WriteCoord, fY)
	engfunc(EngFunc_WriteCoord, fZ + 10.0)
	message_end()

	// Smoke
	engfunc(EngFunc_MessageBegin, MSG_BROADCAST, SVC_TEMPENTITY, fl_Origin, 0)
	write_byte(TE_SMOKE)			// 5
	engfunc(EngFunc_WriteCoord, fX)	// position
	engfunc(EngFunc_WriteCoord, fY)
	engfunc(EngFunc_WriteCoord, fZ + 10.0)
	write_short(gSpriteSmoke)		// sprite index
	write_byte(10)					// scale in 0.1's
	write_byte(10)					// framerate
	message_end()
	
	// Blood
	engfunc(EngFunc_MessageBegin, MSG_BROADCAST, SVC_TEMPENTITY, fl_Origin, 0)
	write_byte(TE_LAVASPLASH)		// 10
	engfunc(EngFunc_WriteCoord, fX)	// position
	engfunc(EngFunc_WriteCoord, fY)
	engfunc(EngFunc_WriteCoord, fZ + 12.0)
	message_end()

	// Burn decal
	engfunc(EngFunc_MessageBegin, MSG_BROADCAST, SVC_TEMPENTITY, fl_Origin, 0)
	write_byte(TE_GUNSHOTDECAL)		// 109
	engfunc(EngFunc_WriteCoord, fX)	// position
	engfunc(EngFunc_WriteCoord, fY)
	engfunc(EngFunc_WriteCoord, fZ)
	write_short(0)
	write_byte(g_burnDecalBig[generate_int(0, 2)] )	// decal
	message_end()
}
//----------------------------------------------------------------------------------------------
prepare_shero_aux_lib_pt1(){

	server_print("%s innited!^n",PLUGIN)

}
precache_native_fx_pt1(){

	white = engfunc(EngFunc_PrecacheModel,"sprites/shockwave.spr")
	m_trail = engfunc(EngFunc_PrecacheModel,"sprites/smoke.spr")
	gSpriteSmoke = engfunc(EngFunc_PrecacheModel,"sprites/steam1.spr")
	gSpriteLightning = engfunc(EngFunc_PrecacheModel,"sprites/lgtning.spr")
	gSpriteBurning = engfunc(EngFunc_PrecacheModel,"sprites/xfire.spr")
	g_iSmokeSprite[0] = engfunc(EngFunc_PrecacheModel,"sprites/black_smoke3.spr");
	g_iSmokeSprite[1] = engfunc(EngFunc_PrecacheModel,"sprites/steam1.spr");
	g_iFireSprite = engfunc(EngFunc_PrecacheModel,"sprites/flame.spr");
	gSpriteLaser = engfunc(EngFunc_PrecacheModel,"sprites/laserbeam.spr")

	engfunc(EngFunc_PrecacheSound, THUNDER_CRACK_SFX)
	engfunc(EngFunc_PrecacheSound, THUNDER_CRACK_AZTEC_SFX)
	engfunc(EngFunc_PrecacheSound, LASER_LINE_DEFAULT_SOUND)
	engfunc(EngFunc_PrecacheSound, SUCK_IN_SOUND_FILE_NAME)
	engfunc(EngFunc_PrecacheSound, BULLET_HIT_RICOCHET_SOUND)

}
public _trail_custom(iPlugins, iParams){

		new ent_id=get_param(1)

		if(!is_valid_ent(ent_id)) return 
		new color[3]

		get_array(2,color,3)

		new life = get_param(3)
		new width = get_param(4)
		new alpha= get_param(5)

		if(pev_valid(ent_id)!=2){
		
			return
		}
		message_begin( MSG_BROADCAST, SVC_TEMPENTITY )
		write_byte( TE_BEAMFOLLOW )
		write_short(ent_id) // entity
		write_short(m_trail)  // model
		write_byte( life )       // life
		write_byte( width )        // width
		write_byte(color[0])			// r, g, b
		write_byte(color[1])		// r, g, b
		write_byte(color[2])			// r, g, b
		write_byte(alpha) // brightness
		message_end()
}
public _trail(iPlugins, iParams){

		new ent_id=get_param(1)

		if(!is_valid_ent(ent_id)) return 
		new sh_custom_color:color_const= sh_custom_color:get_param(2)

		new life = get_param(3)
		new width = get_param(4)
		new alpha = get_param(5)

		message_begin( MSG_BROADCAST, SVC_TEMPENTITY )
		write_byte( TE_BEAMFOLLOW )
		write_short(ent_id) // entity
		write_short(m_trail)  // model
		write_byte( life )       // life
		write_byte( width )        // width
		write_byte(LineColors[color_const][0])			// r, g, b
		write_byte(LineColors[color_const][1])		// r, g, b
		write_byte(LineColors[color_const][2])			// r, g, b
		write_byte(alpha) // brightness
		message_end()
}
public _make_sparks(iPlugins, iParams){

	static Float:the_pos[3]

	get_array_f(1,the_pos,3)

	message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
	write_byte(TE_SPARKS);
	engfunc(EngFunc_WriteCoord, the_pos[0])
	engfunc(EngFunc_WriteCoord, the_pos[1])
	engfunc(EngFunc_WriteCoord, the_pos[2])
	message_end();	
	
}

//(Origin[3], ent, Float:radius)
public _random_fire(iPlugins, iParams){
	
	new Origin[3]
	
	get_array(1,Origin,3)
	
	new ent = get_param(2)

	if(!is_valid_ent(ent)) return 
	new Float:radius = get_param_f(3)

	static iRange, iOrigin[3], g_g, i;

	iRange = floatround(radius);

	for (i = 1; i <= 5; i++) {

		g_g = 1;

		iOrigin[0] = Origin[0] + generate_int(-iRange, iRange);
		iOrigin[1] = Origin[1] + generate_int(-iRange, iRange);
		iOrigin[2] = Origin[2];
		iOrigin[2] = ground_z(iOrigin, ent);

		while (get_distance(iOrigin, Origin) > iRange) {		// If iOrigin is too far away, recalculate its position

			iOrigin[0] = Origin[0] + generate_int(-iRange, iRange);
			iOrigin[1] = Origin[1] + generate_int(-iRange, iRange);
			iOrigin[2] = Origin[2];

			if (++g_g >= ANTI_LAGG) {
				iOrigin[2] = ground_z(iOrigin, ent, 1);
			} else {
				iOrigin[2] = ground_z(iOrigin, ent);
			}
		}

		new rand = generate_int(5, 15);

		message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
		write_byte(TE_SPRITE);
		write_coord(iOrigin[0]);	// Position
		write_coord(iOrigin[1]);
		write_coord(iOrigin[2] + rand * 5);
		write_short(g_iFireSprite);	// Sprite index
		write_byte(rand);		// Scale
		write_byte(100);		// Brightness
		message_end();
	}

	// One smoke puff for each call to random_fire, regardless of number of flames
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
	write_byte(TE_SMOKE);
	write_coord(iOrigin[0]);			// Position
	write_coord(iOrigin[1]);
	write_coord(iOrigin[2] + 120);
	write_short(g_iSmokeSprite[generate_int(0, 1)]);	// Sprite index
	write_byte(generate_int(10, 30));			// Scale
	write_byte(generate_int(10, 20));			// Framerate
	message_end();

}
public _make_fire(iPlugins, iParams){

	new id= get_param(1)
	new Float:rad= get_param_f(2)
	new mess_with_coordinate_mask = get_param(3)

	static radius,
			Float:rx,
			Float:ry,
			Float:rz,
			Float:forigin[3]
	
	radius=floatround(rad)
	
	rx = (mess_with_coordinate_mask&1)?float(generate_int(-radius, radius)):0.0

	ry = (mess_with_coordinate_mask&2)?float(generate_int(-radius, radius)):0.0

	rz = (mess_with_coordinate_mask&4)?float(generate_int(-radius, radius)):0.0

	
	if(!is_valid_ent(id)) return 
	
	pev(id, pev_origin, forigin)

	// Additive sprite, plays 1 cycle
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(TE_SPRITE)		// 17
	write_coord_f( forigin[0] + rx)	// coord, coord, coord (position)
	write_coord_f( forigin[1] + ry)
	write_coord_f( forigin[2] + 10.0 + rz)
	write_short(gSpriteBurning)	// short (sprite index)
	write_byte(30)		// byte (scale in 0.1's)
	write_byte(200)		// byte (brightness)
	message_end()

	// Smoke
	message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte(TE_SMOKE)		// 5
	write_coord_f( forigin[0] + rx)	// coord, coord, coord (position)
	write_coord_f( forigin[1] + ry)
	write_coord_f( forigin[2] + 100.0 + rz)
	write_short(gSpriteSmoke)	// short (sprite index)
	write_byte(60)		// byte (scale in 0.1's)
	write_byte(15)		// byte (framerate)
	message_end()



}
public _make_shockwave(iPlugins, iParams){

	static Float:point[3],
			Float:radius,
			color[3],
			shockwave_frame_rate,
			shockwave_life,
			shockwave_line_width,
			shockwave_amplitude,
			alpha

	radius=get_param_f(2)
	shockwave_frame_rate=get_param(4)
	shockwave_life=get_param(5)
	shockwave_line_width=get_param(6)
	shockwave_amplitude=get_param(7)
	alpha=get_param(8)

	get_array_f(1,point,3)
	get_array(3,color,3)


	message_begin( MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte( TE_BEAMCYLINDER)
	write_coord_f(point[0])
	write_coord_f(point[1])
	write_coord_f(point[2] + 16.0)
	write_coord_f(point[0])
	write_coord_f(point[1])
	write_coord_f(point[2] + radius)
	write_short( white )
	write_byte( 0 )
	write_byte(shockwave_frame_rate)		// frame rate in 0.1's
	write_byte(shockwave_life)		// life in 0.1's
	write_byte(shockwave_line_width)		// line width
	write_byte(shockwave_amplitude)		// noise amplitude in 0.01's
	write_byte( color[0])
	write_byte( color[1] )
	write_byte( color[2] )
	write_byte(alpha )
	write_byte(0)
	message_end()

}

public _heal_stream(iPlugins, iParams){

	new id=get_param(1)

	new x=get_param(2)
	new sh_custom_color:color_index=sh_custom_color:get_param(3)

	new alpha= get_param(4)
	new origin[3]

	get_user_origin(id, origin, 1)

	message_begin( MSG_BROADCAST, SVC_TEMPENTITY )
	write_byte( 8 )
	write_short(id)				// start entity
	write_short(x)				// entity
	write_short(white)		// model
	write_byte( 0 ) 				// starting frame
	write_byte( 30 )  			// frame rate
	write_byte( 1)  			// life
	write_byte( 45)  		// line width
	write_byte( 0 )  			// noise amplitude
	write_byte( LineColors[color_index][0] )				// r, g, b
	write_byte( LineColors[color_index][1] )				// r, g, b
	write_byte( LineColors[color_index][2] )				// r, g, b
	write_byte(alpha)				// brightness
	write_byte( 8 )				// scroll speed
	message_end()
	
}

public _fade_screen_user(iPlugins, iParams){

	new id=get_param(1)

	message_begin(MSG_ONE_UNRELIABLE, g_msgFade, {0,0,0}, id); // use the magic #1 for "one client" 
	write_short(0); // fade lasts this long duration 
	write_short(0); // fade lasts this long hold time 
	write_short(SH_FFADE_IN); // fade type 
	write_byte(0); // fade red 
	write_byte(0); // fade green 
	write_byte(0); // fade blue  
	write_byte(255); // fade alpha  
	message_end(); 

}
public _unfade_screen_user(iPlugins, iParams){

	new id=get_param(1)

	message_begin(MSG_ONE_UNRELIABLE, g_msgFade, {0,0,0}, id); // use the magic #1 for "one client"  
	write_short(1<<12); // fade lasts this long duration  
	write_short(1<<8); // fade lasts this long hold time  
	write_short(SH_FFADE_MODULATE); // fade type
	write_byte(0); // fade red  
	write_byte(0); // fade green  
	write_byte(0); // fade blue	 
	write_byte(255); // fade alpha	 
	message_end();	
	
}
//(ent_id,Float:Pos[3], Float:vEnd[3],killbeam,color_constants[3]={RED,BLUE,CUSTOM},bool:for_one=false);

laser_line_aux(ent_id,Float:Pos[3], Float:vEnd[3],killbeam,
      sh_custom_color:color_constants[3]={RED,BLUE,CUSTOM},
      bool:for_one=false,
	  bool:reliable=false,
      bool:make_sound=false,
      default_sound_sample[]=LASER_LINE_DEFAULT_SOUND){



	if(!is_valid_ent(ent_id)) return
	
	static  colors[3]
	static owner;
	owner= entity_get_edict(ent_id,EV_ENT_owner)
	if(is_user_alive(owner)){
	
		switch ( cs_get_user_team(owner) )
		{
			case CS_TEAM_T: colors = LineColors[color_constants[0]]
				case CS_TEAM_CT: colors = LineColors[color_constants[1]]
					default: colors = LineColors[color_constants[2]]
		}
	}
	else if(is_user_alive(ent_id)){
		switch ( cs_get_user_team(ent_id) )
		{
			case CS_TEAM_T: colors = LineColors[color_constants[0]]
				case CS_TEAM_CT: colors = LineColors[color_constants[1]]
					default: colors = LineColors[color_constants[2]]
		}
	}
	else{
		colors=LineColors[color_constants[2]]
	}
	//This is a little cleaner but not much
	if ( killbeam ) {
		//Kill the Beams
		message_begin((reliable)?(for_one?MSG_ONE:MSG_ALL):(for_one?MSG_ONE_UNRELIABLE:MSG_BROADCAST), SVC_TEMPENTITY,_,for_one?ent_id:0) //message begin
		write_byte(TE_KILLBEAM)
		write_short(ent_id) // entity
		message_end()
	}
	if(make_sound){
		emit_sound(ent_id,CHAN_ITEM, default_sound_sample, 1.0, ATTN_NORM, 0, PITCH_NORM)
	}
	message_begin((reliable)?(for_one?MSG_ONE:MSG_ALL):(for_one?MSG_ONE_UNRELIABLE:MSG_BROADCAST), SVC_TEMPENTITY,_,for_one?ent_id:0) //message begin
	write_byte(TE_BEAMPOINTS)   //TE_BEAMPOINTS 0
	write_coord_f(Pos[0])
	write_coord_f(Pos[1])
	write_coord_f(Pos[2])		// start entity
	write_coord_f(vEnd[0])	// end position
	write_coord_f( vEnd[1])
	write_coord_f(vEnd[2])
	write_short(gSpriteLaser)// sprite index
	write_byte(0)		// starting frame
	write_byte(0)		// frame rate in 0.1's
	write_byte(1)		// life in 0.1's
	write_byte(5)		// line width in 0.1's
	write_byte(0)		// noise amplitude in 0.01's
	write_byte(colors[0])	// Red
	write_byte(colors[1])	// Green
	write_byte(colors[2])	// Blue
	write_byte(255)	// brightness
	write_byte(0)		// scroll speed in 0.1's
	message_end()

	
}
//----------------------------------------------------------------------------------------------
public _laser_line(iPlugins, iParams){

	static ent_id,
			Float:Pos[3],
			Float:vEnd[3],
			killbeam,
			sh_custom_color:color_constants[3],
			bool:for_one,
			bool:reliable,
			bool:make_sound

 	ent_id=get_param(1),
	killbeam=get_param(4),
	for_one=bool:get_param(6),
	reliable=bool:get_param(7),
	make_sound= bool:get_param(8)


	static sound_sample[128]

	
	get_array_f(2,Pos,3)
	get_array_f(3,vEnd,3)
	get_array(5,color_constants,3)
	get_string(9,sound_sample,charsmax(sound_sample))
	
	laser_line_aux(ent_id,Pos,vEnd,killbeam,
					color_constants,
					for_one,
					reliable,
					make_sound,
					sound_sample)
}
//(ent_id,killbeam)
public _draw_bbox(iPlugins, iParams){

	new ent_id=get_param(1),
		killbeam=get_param(2)
	if(!is_valid_ent(ent_id)) return
	static Float:bbox_mins[3],Float:bbox_maxs[3],Float:ent_orig[3]
		
	//Example: vex_rld = vex rear left down (z, y, x)
	//left= min
	//right= max

	entity_get_vector(ent_id, EV_VEC_mins,bbox_mins)
	entity_get_vector(ent_id, EV_VEC_maxs,bbox_maxs)
	pev(ent_id,pev_origin,ent_orig)
	static Float:vex_rld[3],Float:vex_rlu[3],Float:vex_rrd[3],Float:vex_rru[3],
	
		Float:vex_fld[3],Float:vex_flu[3],Float:vex_frd[3],Float:vex_fru[3];
	
	// Rear left down
	vex_rld[0] = ent_orig[0] + bbox_mins[0];
	vex_rld[1] = ent_orig[1] + bbox_mins[1];
	vex_rld[2] = ent_orig[2] + bbox_mins[2];
	
	// Rear left up
	vex_rlu[0] = ent_orig[0] + bbox_mins[0];
	vex_rlu[1] = ent_orig[1] + bbox_mins[1];
	vex_rlu[2] = ent_orig[2] + bbox_maxs[2];
	
	// Rear right down
	vex_rrd[0] = ent_orig[0] + bbox_maxs[0];
	vex_rrd[1] = ent_orig[1] + bbox_mins[1];
	vex_rrd[2] = ent_orig[2] + bbox_mins[2];
	
	// Rear right up
	vex_rru[0] = ent_orig[0] + bbox_maxs[0];
	vex_rru[1] = ent_orig[1] + bbox_mins[1];
	vex_rru[2] = ent_orig[2] + bbox_maxs[2];
	
	// Front left down
	vex_fld[0] = ent_orig[0] + bbox_mins[0];
	vex_fld[1] = ent_orig[1] + bbox_maxs[1];
	vex_fld[2] = ent_orig[2] + bbox_mins[2];
	
	// Front left up
	vex_flu[0] = ent_orig[0] + bbox_mins[0];
	vex_flu[1] = ent_orig[1] + bbox_maxs[1];
	vex_flu[2] = ent_orig[2] + bbox_maxs[2];
	
	// Front right down
	vex_frd[0] = ent_orig[0] + bbox_maxs[0];
	vex_frd[1] = ent_orig[1] + bbox_maxs[1];
	vex_frd[2] = ent_orig[2] + bbox_mins[2];
	
	// Front right up
	vex_fru[0] = ent_orig[0] + bbox_maxs[0];
	vex_fru[1] = ent_orig[1] + bbox_maxs[1];
	vex_fru[2] = ent_orig[2] + bbox_maxs[2];
	
	//draw lines
	
	laser_line_aux(ent_id, vex_rld, vex_rrd, killbeam);
	laser_line_aux(ent_id, vex_rld, vex_rlu, killbeam);
	laser_line_aux(ent_id, vex_rrd, vex_rru, killbeam);
	laser_line_aux(ent_id, vex_rlu, vex_rru, killbeam);
	
	// Front face
	laser_line_aux(ent_id, vex_fld, vex_frd, killbeam);
	laser_line_aux(ent_id, vex_fld, vex_flu, killbeam);
	laser_line_aux(ent_id, vex_frd, vex_fru, killbeam);
	laser_line_aux(ent_id, vex_flu, vex_fru, killbeam);
	
	// Connecting lines
	laser_line_aux(ent_id, vex_rld, vex_fld, killbeam);
	laser_line_aux(ent_id, vex_rlu, vex_flu, killbeam);
	laser_line_aux(ent_id, vex_rrd, vex_frd, killbeam);
	laser_line_aux(ent_id, vex_rru, vex_fru, killbeam);
	
	


}
public _big_gun_shot_decal(iPlugins, iParams){

		static Float:origin[3]

		get_array_f(1,origin,3)
		new radius=get_param(2)
	
		new decal_id
		if ( radius <= 18 ) {

			decal_id = g_burnDecal[generate_int(0,sizeof(g_burnDecal)-1)]
		}
		else {
			decal_id = g_burnDecalBig[generate_int(0,sizeof(g_burnDecalBig)-1)]
		}

		// Create the burn decal
		message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
		write_byte(TE_GUNSHOTDECAL)		//TE_GUNSHOTDECAL
		write_coord_f(origin[0])
		write_coord_f(origin[1])
		write_coord_f(origin[2])
		write_short(0)			//?
		write_byte(decal_id)	//decal
		message_end()


}
public _gun_shot_decal(iPlugins, iParams){

	static Float:vec[3]

	get_array_f(1,vec,3)

	new bool:make_sound = bool:get_param(2),
		ent_origin_for_sound = get_param(3)
	

	if(is_valid_ent(ent_origin_for_sound)&&make_sound){


		emit_sound(ent_origin_for_sound, CHAN_WEAPON,
							BULLET_HIT_RICOCHET_SOUND,
							VOL_NORM, ATTN_NORM, 0, PITCH_NORM)

	}


	new decal_id = g_gunshot_decals_bulletholes[generate_int(0,sizeof(g_gunshot_decals_bulletholes)-1)]
	message_begin( MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte( TE_GUNSHOTDECAL ) // decal and ricochet sound
	write_coord_f( vec[0] ) //pos
	write_coord_f( vec[1] )
	write_coord_f( vec[2] )
	write_short (0) // I have no idea what thats supposed to be
	write_byte (decal_id) //decal
	message_end()	
}
//(init_id, end_id,girth=10,veins=10,glowing=255,ramming_pace=8,color_constant=GREEN)
public _directed_spark(iPlugins, iParams){

	new init_id=get_param(1),
		end_id=get_param(2),
		girth=get_param(3),
		veins=get_param(4),
		glowing=get_param(5),
		ramming_pace=get_param(6),
		sh_custom_color:color_constant = sh_custom_color:get_param(7),
		life=get_param(8),
		make_sound=get_param(9)

	if(!is_valid_ent(init_id)||!is_valid_ent(end_id)) return

	if(make_sound){
		emit_sound(init_id, CHAN_ITEM, "weapons/electro5.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
	}
	
	message_begin( MSG_BROADCAST, SVC_TEMPENTITY )
	write_byte( 8 )
	write_short(init_id)				// start entity
	write_short(end_id)				// entity
	write_short(gSpriteLightning)		// model
	write_byte( 0 ) 				// starting frame
	write_byte( 30 )  			// frame rate
	write_byte( life)  			// life
	write_byte(girth)  		// line width
	write_byte(veins)  			// noise amplitude
	write_byte(LineColors[color_constant][0])				// r, g, b
	write_byte(LineColors[color_constant][1])				// r, g, b
	write_byte(LineColors[color_constant][2])				// r, g, b
	write_byte( glowing)				// brightness
	write_byte( ramming_pace )				// scroll speed
	message_end()

}
public _create_fired_shot_disk(iPlugin,iParms){
	new Float:Pos[3]

	get_array_f(1,Pos,3)
	new ent=get_param(2)
	if(!is_valid_ent(ent)) return 
	new torus_or_disk=get_param(3)

	torus_or_disk=clamp(torus_or_disk,0,1)

	new Float:vOrigin[3]
	pev(ent, pev_origin, vOrigin)
	
	new Float:vTraceDirection[3], Float:vTraceEnd[3],Float:vNormal[3]
	
	velocity_by_aim(ent, 64, vTraceDirection)
	vTraceEnd[0] = vTraceDirection[0] + vOrigin[0]
	vTraceEnd[1] = vTraceDirection[1] + vOrigin[1]
	vTraceEnd[2] = vTraceDirection[2] + vOrigin[2]
	
	new tr = 0
	engfunc(EngFunc_TraceLine, vOrigin, vTraceEnd, 0, ent, tr)
	get_tr2(tr, TR_vecPlaneNormal, vNormal)
	
	message_begin(MSG_BROADCAST,SVC_TEMPENTITY);
	write_byte(torus_or_disk?TE_BEAMTORUS:TE_BEAMDISK)
	write_coord_f(vOrigin[0])
	write_coord_f(vOrigin[1])
	write_coord_f(vOrigin[2])
	switch(torus_or_disk){
		case 0:{
			write_coord_f(vNormal[0])
			write_coord_f(vNormal[1])
			write_coord_f(vNormal[2])
		}
		case 1:{

			write_coord_f(vTraceDirection[0])
			write_coord_f(vTraceDirection[1])
			write_coord_f(vTraceDirection[2])

		}
	}
	write_short(white)
	write_byte(1)
	write_byte(5)
	write_byte(5)
	write_byte(14)
	write_byte(1)
	write_byte(255)
	write_byte(255)
	write_byte(255)
	write_byte(255)
	write_byte(1)
	message_end()

}

public _glow(iPlugins, iParams){

	new id=get_param(1),
		r=get_param(2),
		g=get_param(3),
		b=get_param(4),
		a=get_param(5),
		on=get_param(6)

	if(on) {
		return sh_set_rendering(id, r, g, b, a, kRenderFxGlowShell, kRenderTransColor )
	}
	else{
		return sh_set_rendering(id, r, g, b, a, kRenderFxNone, kRenderTransColor )
	}
}

public _suck_in_fx(iPlugins, iParams){
	new ent_id=get_param(1),
		make_sound=get_param(2)

	if(!is_valid_ent(ent_id)) return PLUGIN_CONTINUE
	
	static Float:fl_origin[3]
	entity_get_vector(ent_id, EV_VEC_origin, fl_origin)

	message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte(14)
	write_coord(floatround(fl_origin[0]))
	write_coord(floatround(fl_origin[1]))
	write_coord(floatround(fl_origin[2]))
	write_byte (200)
	write_byte (40)
	write_byte (45)
	message_end()
	if(make_sound){
		emit_sound(ent_id, CHAN_WEAPON, SUCK_IN_SOUND_FILE_NAME, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		emit_sound(ent_id, CHAN_VOICE, SUCK_IN_SOUND_FILE_NAME, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
	}
	
	return PLUGIN_CONTINUE
}


public _set_damage_icon(iPlugins, iParams){

	new id= get_param(1)
	if ( !is_user_connected(id) ) return


	
	new damage_icon_sfx:hide_show_or_flash= damage_icon_sfx:get_param(2)

	new damage_icon_types:the_icon_type_to_show = damage_icon_types:get_param(3)

	static color[3]

	get_array(4,color,3)

	new Float:the_remove_timer=get_param_f(5)

	message_begin(MSG_ONE_UNRELIABLE, gMsgID_Status_icon, {0,0,0}, id)
	write_byte(hide_show_or_flash)				// status (0=hide, 1=show, 2=flash)
	write_string(damage_icon_strings_arr[the_icon_type_to_show])	// sprite name
	write_byte(color[0])		// red
	write_byte(color[1])	// green
	write_byte(color[2])		// blue
	message_end()
	
	if((the_remove_timer>0.1)&&(hide_show_or_flash>enum_zero)){
		
		if(task_exists(id+damage_icon_taskids_arr[the_icon_type_to_show])){

			remove_task(id+damage_icon_taskids_arr[the_icon_type_to_show])
		}
		
		unset_damage_icon(id,the_icon_type_to_show,the_remove_timer)
	}
}

public _draw_aim_vector(iPlugin,iParams){
	new id=get_param(1)

	if(!is_valid_ent(id)) return 
	
	new sh_custom_color:color_vector_indices[3]
	get_array(2,color_vector_indices,3)

	static Float:fvec1[3], Float:fvec2[3]

	entity_get_vector(id,EV_VEC_origin, fvec1)
	my_get_aim_origin(id, fvec2)
	laser_line_aux(id,fvec1, fvec2,true,color_vector_indices,false)

}
unset_damage_icon(id, damage_icon_types:the_icon_to_remove, Float:delay=1.0){

	if(!is_user_connected(id)) return

	new parm[1]
	parm[0]=damage_icon_types:the_icon_to_remove
	set_task(delay,"remove_damage_icon_task",id+damage_icon_taskids_arr[the_icon_to_remove],
				parm,
				sizeof(parm))

}
public remove_damage_icon_task(array[],id){

	new damage_icon_types:the_icon_to_remove = damage_icon_types:array[0]

	id-=damage_icon_taskids_arr[the_icon_to_remove]
	
	if(!is_user_connected(id)) return

	message_begin(MSG_ONE_UNRELIABLE, gMsgID_Status_icon, {0,0,0}, id)
	write_byte(0)				// status (0=hide, 1=show, 2=flash)
	write_string(damage_icon_strings_arr[the_icon_to_remove])	// sprite name
	write_byte(0)		// red
	write_byte(0)	// green
	write_byte(0)		// blue
	message_end()


}
