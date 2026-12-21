#define I_WANT_QUICK_CHECKS
#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_CUSTOM_WEAPONS
#define I_WANT_PDATA_ALIASES
#define I_WANT_MISC_FUNCS_3
#define I_WANT_BASIC_MACROS
#define I_WANT_PRECACHE_UTILITIES
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_XS_FUNCS
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_pokemon_dmg_framework.inc"
#include "./superheromod_help_files_includes/superheromod_help_files.inc"
#include "chikoi_inc/chikoi_inc.inc"
#include "ksun_inc/ksun_global.inc"
#include "bleed_knife_inc/sh_bknife_fx.inc"
#include "custom_grenades/custom_grenades.inc"
#include "tranq_gun_inc/sh_tranq_fx.inc"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt14.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"


#define KSUN_WEAPON_ID CSW_GALIL
#define SCANNER_CLASSNAME "ksun_launcher_scanner"
#define LAUNCHER_SCAN_SFX "shmod/ksun/launcher/scanner_wash.wav"

#define SCAN_LOOP_PERIOD 0.2
#define SCAN_DIST_INC floatmul(floatsub(cvar_val(float, pcvar_ksun_track_max_radius),cvar_val(float, pcvar_ksun_track_min_radius)),floatdiv(SCAN_LOOP_PERIOD,cvar_val(float, pcvar_ksun_track_traverse_time)))



#define KSUN_SPORE_MDL "models/shmod/ksun/launcher/spores/spore_particle.mdl"
#define MIN_KSUN_PAYCUT 0.01
#define MAX_KSUN_PAYCUT 0.6

#define KSUN_WPN_MODEL_V "models/shmod/ksun/ksun_rifle/v_r5rifle.mdl"
#define KSUN_WPN_MODEL_P "models/shmod/ksun/ksun_rifle/p_r5rifle.mdl"

#define KSUN_PLAYER_MODEL "models/player/ksun/ksun.mdl"





#define SEARCH_MSG "loading targets!"


#define BUSY_MSG "Some launched spores still busy!"



#define LAUNCHER_CLASSNAME "ksun_launcher"

#define KSUN_LAUNCHER_MDL "models/shmod/ksun/launcher/launcher/launcher.mdl"


#define LAUNCHER_DEAD_HP 1000.0

#define LAUNCHER_SIZE 15.0

#define LAUNCHER_THINK_PERIOD 0.25


#define PHASE_IDLE 0
#define PHASE_DEPLOY 1
#define PHASE_HOLD 2
#define PHASE_SEND 3
#define PHASE_DONE 4

#define SPORE_READY_SFX "shmod/ksun/launcher/spore_notification.wav"

#define SHOOT_LOOP_PERIOD 0.2

#define DEPLOY_LOOP_PERIOD 0.2


#define UNITS_ABOVE 80.0


#define SPORE_PREPARE_SFX "shmod/ksun/launcher/eject_prepare.wav"

#define SPORE_TRAVEL_SFX "roach/rch_smash.wav"




#define SPORE_THINK_PERIOD 0.2

#define KSUN_HEAL_GLOW_TIME 0.2

#define SPORE_CLASSNAME "ksun_spore"

#define SPORE_SIZE 10.0
#define SPORE_RADIUS (5.0)

#define WALL_BUMP_LENGTH ((CENTER_CUBE_VEX_DISTANCE(SPORE_RADIUS)))

#define SPORE_SEND_SFX "shmod/ksun/launcher/eject_send.wav"

#define SPORE_DEAD_HP 1000.0



#define KSUN_ULTIMATE_LOOP_PERIOD 0.4
#define KSUN_ULTIMATE_LOOP_DEC 15


#define KSUN_HEAL_GLOW_TIME 0.2