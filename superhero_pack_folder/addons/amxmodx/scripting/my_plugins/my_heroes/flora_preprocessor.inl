#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_MATH_VECTORS
#define I_WANT_INIT_UTILITIES
#define I_WANT_MISC_FUNCS_3
#define I_WANT_XS_FUNCS
#define I_WANT_BASIC_MACROS
#include "../my_include/superheromod.inc"
#include "flora_inc/flora_field.inc"
#include "flora_inc/flora_global.inc"
#include "wet_fx_inc/wet_fx.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "./superheromod_help_files_includes/superheromod_help_files.inc"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"



#define FLORA_PLAYER_MODEL "models/player/Flora/Flora.mdl"
#define FLORA_PLAYER_MODEL_T "models/player/Flora/FloraT.mdl"




#define FLORA_CHARGE_PERIOD 0.1
#define FLORA_THINK_PERIOD 0.33

#define FLORA_CHARGE_RATE 100.0
#define FIELD_ACTIVE_TIME_BUFFER 10.0

#define FIELD_DEPLOYED "shmod/flora/fields/flora_deployed.wav"
#define FIELD_HUM "shmod/flora/fields/flora_fieldambience.wav"
#define FIELD_HEAL "shmod/flora/fields/flora_heal.wav"
#define FIELD_DESTROYED "shmod/flora/fields/field_destroy.wav"
#define FIELD_CHARGING "shmod/flora/fields/field_charging.wav"
#define FIELD_TELEPORT "shmod/flora/fields/flora_teleport.wav"
#define FIELD_JOIN_SFX "shmod/flora/fields/dbz_fusion_sfx.wav"
#define FIELD_DIG_SOUND "ambience/port_suckin1.wav"
#define FLORA_FIELD_MODEL "models/shmod/flora/field/fungus_small.mdl"
#define FLORA_FIELD_MODEL_T "models/shmod/flora/field/fungus_smallT.mdl"
#define FLORA_FIELD_MODEL_LARGE "models/shmod/flora/field/fungus_large.mdl"
#define FLORA_FIELD_MODEL_LARGE_T "models/shmod/flora/field/fungus_largeT.mdl"
#define FLORA_FIELD_MODEL_LARGER "models/shmod/flora/field/fungus_larger.mdl"
#define FLORA_FIELD_MODEL_LARGER_T "models/shmod/flora/field/fungus_largerT.mdl"
#define FLORA_FIELD_MODEL_LARGEST "models/shmod/flora/field/fungus_largest.mdl"
#define FLORA_FIELD_MODEL_LARGEST_T "models/shmod/flora/field/fungus_largestT.mdl"

#define FLORA_FIELD_DURATION_MERGE_EXTRA_MULT 1.15
#define FLORA_FIELD_RADIUS_MERGE_EXTRA_MULT 1.15
#define FLORA_FIELD_HEALTH_MERGE_EXTRA_MULT 1.15

#define FLORA_FIELD_STARTING_BBOX_SIZE 10.0
#define FIELD_HEALTH_EXTRA_BUFF 100000.0
#define FLORA_HEAL_GLOW_TIME 3.0

#define BASE_FRAMERATE 3.0
#define MIN_FRAMERATE 1.0

#define FLORA_MONITOR_THINK_PERIOD 0.14
#define FLORA_MONITOR_THINKER_ENTITY_CLASSNAME "Flora_Monitor_Proximity_Entity"

#define FLORA_FIELD_MERGE_SIZE_RATIO 1.33333

#define FIELD_STARTING_HP 200.0