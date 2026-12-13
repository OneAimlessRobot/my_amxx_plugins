#if defined sh_aux_consts_resource_aliases
  #endinput
#endif
#define sh_aux_consts_resource_aliases


#define THROWABLE_LAUNCH_SFX "shmod/laralel/spear/spear_throw.wav"
#define SMOKE_EXPLODE_SOUND "shmod/yakui/rocket.wav"
#define GLASS_VIAL_BREAK "shmod/larissa/molotov/molotov_crack.wav"
#define GLASS_BREAK_SFX "shmod/Teliko/counter.wav"
#define THUNDER_CRACK_SFX "shmod/zeus_lightningbolt.wav"
#define THUNDER_CRACK_AZTEC_SFX "ambience/thunder_clap.wav"
#define SLICERISTA_HIT_MEAT_SFX "shmod/Grimpt2/Stolen2.wav"
#define LASER_LINE_DEFAULT_SOUND "weapons/electro5.wav"
#define crush_stunned "shmod/Teliko/chaff/chaff_blow.wav"
#define SUCK_IN_SOUND_FILE_NAME "ambience/particle_suck2.wav"
#define NULL_SOUND "common/null.wav"
#define GENERIC_POWER_SHOT_SOUND "shmod/generic_shero_sfx/power_shot_sound.wav"
#define GENERIC_EXPLOSION_SFX "shmod/generic_shero_sfx/generic_sh_explosion.wav"
#define GENERIC_MENU_ITERATE_SFX "shmod/generic_shero_sfx/mga_menu_iterate.wav"
#define GENERIC_MENU_PROMPT_SFX "shmod/generic_shero_sfx/mga_menu_prompt.wav"
#define GENERIC_MENU_DISMISS_SFX "shmod/generic_shero_sfx/mga_menu_dismiss.wav"
#define EXPLOSION_TANK_SHOT_SOUND "shmod/a_exm2.wav"
#define GENERIC_EXPLOSIVE_PIPE_BOMB_SAMPLE_SOUND "shmod/generic_shero_sfx/pipe_bomb1.wav"
#define BULLET_HIT_RICOCHET_SOUND "weapons/ric_conc-1.wav"
#define GENERIC_PICKUP_AMMO_SOUND "shmod/generic_shero_sfx/default_reload.wav"
#define GENERIC_HEALTH_PICKUP_SOUND "shmod/generic_shero_sfx/health_pickup.wav"
#define GENERIC_FIRE_EXTINGUISH_SOUND "shmod/generic_shero_sfx/fire_extinguish.wav"
#define GENERIC_WEAPON_MODE_CHANGE "shmod/generic_shero_sfx/weapon_mode_change.wav"
#define GENERIC_PAIN_SOUND "player/pl_pain2.wav"


#define SPHERE_MODEL "models/shmod/jaqueo/shield/shield.mdl"


#define BLOOD_COLOR_RED		247
#define BLOOD_COLOR_YELLOW	195
#define BLOOD_STREAM_RED	70
#define BLOOD_STREAM_YELLOW	60
#define BLOOD_SM_NUM 8
#define BLOOD_LG_NUM 2


//Decal numbers

stock blood_large_red[BLOOD_LG_NUM] = {201,202},
	blood_small_red[BLOOD_SM_NUM] = {187,188,189,190,191,192,193,194}


stock const burn_decal[5] = {199,200,201,202,203}
stock const g_burnDecal[3] = {25, 26, 27}
stock const g_burnDecalBig[3] = {43, 44, 45}
stock const g_czero_burnDecal[5] = {53, 54, 55, 56, 57}
stock const g_gunshot_decals_bulletholes[5] = {38,39,40,41,42}

enum material_enum{

	MAT_GLASS = 0,
	MAT_WOOD,
	MAT_METAL,
	MAT_FLESH,
	MAT_CINDER_BLOCK,
	MAT_CEILING_TILE,
	MAT_COMPUTER,
	MAT_UNBREAKABLE_GLASS,
	MAT_ROCKS,
	MAT_NONE



}
#define IS_VALID_MATERIAL(%1) ((((%1) >=enum_zero)&&((%1)<material_enum)))

stock material_sound_counts[material_enum]

stock const material_names[material_enum][] = {


  "mat_glass",
  "mat_wood",
  "mat_metal",
  "mat_flesh",
  "mat_cinder_block",
  "mat_ceiling_plate",
  "mat_computer",
  "mat_unbreakable_glass",
  "mat_rocks",
  "mat_none"

}
stock const material_sounds[material_enum][][] = {

	{

    "debris/glass1.wav",
    "debris/glass3.wav",
    "debris/glass2.wav",
    "debris/glass4.wav",
    "debris/bustglass3.wav",
    "debris/bustglass2.wav",
    "debris/bustglass1.wav",
	  ""
	},
	{

    "debris/wood1.wav",
    "debris/wood2.wav",
    "debris/wood3.wav",
    "debris/wood4.wav",
    "debris/bustcrate1.wav",
    "debris/bustcrate2.wav",
    "debris/bustcrate3.wav",
	  ""
	},
	{

    "debris/metal1.wav",
    "debris/metal2.wav",
    "debris/metal3.wav",
    "debris/metal4.wav",
    "debris/metal5.wav",
    "debris/metal6.wav",
    "debris/bustmetal1.wav",
    ""
	},
	{

    "debris/concrete1.wav",
    "debris/concrete2.wav",
    "debris/concrete3.wav",
    "debris/bustconcrete1.wav",
    "debris/bustconcrete2.wav",
	  ""
	},
	{


    "debris/bustceiling.wav",
	  ""
	},
	{



	""
	},
	{



	""
	},
	{



	""
	},
	{



	""
	}




}
stock precache_material(material_enum:the_mat, bool:debug_value=false){

    static bool:is_valid_material_here;

    is_valid_material_here = IS_VALID_MATERIAL(the_mat)


    if(debug_value){

      is_valid_material_here
                  ?
        
        server_print("We are precaching the material: %s^n",material_names[the_mat])
                  :

        server_print("Invalid material (%d) at material precaching function! Wont precache...",_:the_mat)
          

    }

    if(!is_valid_material_here){

      return
    }


    static material_buff[128]


    static dummy;

    num_to_str(_:the_mat,material_buff,charsmax(material_buff))

    dummy = create_entity("func_breakable")

    if (pev_valid(dummy))
    {
        set_kvd(0, KV_ClassName, "func_breakable");
        set_kvd(0, KV_KeyName, "material");
        set_kvd(0, KV_Value, material_buff);
        set_kvd(0, KV_fHandled, 0);
        dllfunc(DLLFunc_KeyValue, dummy, 0);
        
        dllfunc(DLLFunc_Spawn, dummy);
        engfunc(EngFunc_RemoveEntity, dummy);
    }
}
enum team_model_index_ct{

  SAS = 0,
  GSG9,
  URBAN,
  GIGN


}

enum team_model_index_t{

  ARCTIC = 0,
  LEET,
  GUERILLA,
  TERROR


}

stock const CTSkins[team_model_index_ct][10] = {"sas", "gsg9", "urban", "gign"}
stock const TSkins[team_model_index_t][10] = {"arctic", "leet", "guerilla", "terror"}

#define NUM_SEQUENCES_VANILLA_PLAYER_MODELS 102

stock model_filename_arrays_ct[team_model_index_ct][128]
stock model_filename_arrays_t[team_model_index_t][128]


stock precache_player_models(bool:debug_value = false){

  for(new team_model_index_ct:i = enum_zero; i < team_model_index_ct ; i++){

      formatex(model_filename_arrays_ct[i],charsmax(model_filename_arrays_ct[]),"models/player/%s/%s.mdl",

                CTSkins[i], CTSkins[i])

      if(debug_value){
        
        server_print("Attempting to precache model ^"%s^"!^n",model_filename_arrays_ct[i])

      }
      
      engfunc(EngFunc_PrecacheModel, model_filename_arrays_ct[i])
      
      if(debug_value){
        
        server_print("Success!")

      }


  }

  for(new team_model_index_t:i = enum_zero; i < team_model_index_t ; i++){

      formatex(model_filename_arrays_t[i],charsmax(model_filename_arrays_t[]),"models/player/%s/%s.mdl",

                TSkins[i], TSkins[i])

      if(debug_value){
        
        server_print("Attempting to precache model ^"%s^"!^n",model_filename_arrays_t[i])

      }
      
      engfunc(EngFunc_PrecacheModel, model_filename_arrays_t[i])
      
      if(debug_value){
        
        server_print("Success!")

      }
  }



}