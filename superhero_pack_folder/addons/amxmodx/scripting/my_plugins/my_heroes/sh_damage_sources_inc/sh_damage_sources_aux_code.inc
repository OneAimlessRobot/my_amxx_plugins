#if defined sh_damage_sources_aux_code
  #endinput
#endif
#define sh_damage_sources_aux_code


#define MAX_SH_CUSTOM_DMG_LOG_NAME_LEN 31
#define MAX_SH_CUSTOM_DMG_SHORT_NAME_LEN 31
#define MAX_SH_CUSTOM_DMG_SOURCES 999

#define SAFE_BUFFER_SIZE (MAX_SH_CUSTOM_DMG_SHORT_NAME_LEN)



#define is_valid_custom_dmg_source(%1) (((%1) >0) && ((%1) < MAX_SH_CUSTOM_DMG_SOURCES))

#define is_generic_dmg_source(%1) ((%1)==-1)


enum sh_extra_damage_struct{

  short_dmg_name[SAFE_BUFFER_SIZE+1],
  long_dmg_name[SAFE_BUFFER_SIZE+1],
  the_wpn_id,
  bool:is_a_melee,
  gore_threshold


}

stock fill_up_dmg_struct(short_wpn_name[SAFE_BUFFER_SIZE+1],
          long_wpn_name[SAFE_BUFFER_SIZE+1],
          dmg_struct[sh_extra_damage_struct],
          bool:is_a_melee_here,
          wpn_id,
          gore_threshold_here){

            copy(dmg_struct[short_dmg_name],charsmax(dmg_struct[short_dmg_name]),short_wpn_name)
            
            copy(dmg_struct[long_dmg_name],charsmax(dmg_struct[long_dmg_name]),long_wpn_name)
            
            dmg_struct[the_wpn_id]=wpn_id

            dmg_struct[is_a_melee]=is_a_melee_here

            dmg_struct[gore_threshold] = gore_threshold_here
}

native sh_log_custom_damage_source(hero_id=-2,short_name[SAFE_BUFFER_SIZE+1]="",long_name[SAFE_BUFFER_SIZE+1]="",is_a_melee=1);
native sh_get_generic_dmg_source_wpn_id()