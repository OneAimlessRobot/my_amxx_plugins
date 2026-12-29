
#define I_WANT_MISC_FUNCS_3
#define I_WANT_MISC_FUNCS_4
#define I_WANT_MISC_FUNCS_5
#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_QUICK_CHECKS
#define I_WANT_ENTITY_VECTORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_BASIC_MACROS
#define I_WANT_MATH_FUNCS
#define I_WANT_PDATA_ALIASES
#define I_WANT_INIT_UTILITIES


#include "../include/amxmisc.inc"
#include "../include/amxconst.inc"
#include "../my_include/superheromod.inc"
#include "custom_grenades/custom_grenades.inc"

#include "chaff_fx_inc/chaff_fx.inc"

#include "disrupt_fx_inc/disrupt_fx.inc"

#include "tranq_gun_inc/sh_molotov_fx.inc"


#include "tranq_gun_inc/sh_tranq_fx.inc"

#include "freeze_fx/freeze_fx.inc"

#include "hallucinate_fx_inc/hallucinate_fx.inc"
#include "co2_fx_inc/co2_fx.inc"

#include "shock_fx_inc/shock_fx.inc"

#include "wet_fx_inc/wet_fx.inc"

#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "sh_aux_stuff/sh_pokemon_dmg_framework.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"

#include "track_fx_inc/track_fx.inc"

#include "bleed_knife_inc/sh_bknife_fx.inc"

#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt2.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "flora_inc/flora_field.inc"
#include "../my_include/stripweapons.inc"

#define PLUGIN "Superhero custom grenades module"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"

#define SH_CUSTOM_GRENADE_CLASSNAME "sh_custom_grenade"

#define CUSTOM_GRENADE_BOUNCE_SOUND "shmod/custom_grenades/grenade_bounce_sound.wav"


#define LANCIRANO_V_MODEL "models/shmod/heil_lancirano/v_lancirano.mdl"
#define LANCIRANO_P_MODEL "models/shmod/heil_lancirano/p_lancirano.mdl"
#define FIELD_JOIN_SFX "shmod/flora/fields/dbz_fusion_sfx.wav"

#define LANCIRANO_COCK_SOUND "weapons/lancirano/lancirano_cockback.wav"
#define LANCIRANO_SOUND "weapons/lancirano/lancirano_fire.wav"
#define LANCIRANO_PILL_MODEL "models/grenade.mdl"

#define EFFECT_FIELD_CLASSNAME "sh_grenade_effect_field_class"



#define GRENADE_TYPE_IS_VALID(%1) (((%1)>enum_zero)&&((%1)<sh_grenade_type))

#define PLAYER_GRENADE_IS_READY(%1,%2) (((grenade_curr_cooldown[%1][%2]<=0.0)))

#define BOT_PLAYER_IS_GRENADE_READY(%1) ((EVERY_USER_IS_BOT||is_user_bot(%1))&&(custom_grenade_cooldown[%1]<=0.0))


#define NUM_ENTITIES 1500


#define LANCIRANO_CHARGE_BONUS_ON_NADE 3.0


#define GRENADE_BOUNCE_MAX_TIMES 5

#define GRENADE_PROJECTILE_GRAVITY_MULT 1.0
#define GRENADE_PROJECTILE_PHYS_UPDATE_TIME 0.1

#define GRENADE_PROJECTILE_MASS 1.0
#define GRENADE_PROJECTILE_CAR 0.3073
#define GRENADE_PROJECTILE_DIAMETER 2.0
#define GRENADE_PROJECTILE_AREA ((GRENADE_PROJECTILE_DIAMETER*GRENADE_PROJECTILE_DIAMETER)*M_PI)
#define GRENADE_AIR_RESISTANCE 0.3
#define GRENADE_PROJECTILE_DRAG_CONST (GRENADE_PROJECTILE_AREA*GRENADE_PROJECTILE_CAR*GRENADE_AIR_RESISTANCE)

#define USER_IS_LANCIRANO_ON_CURRENT_NADE(%1)  (user_lancirano_nades_count[(%1)][curr_user_grenade[(%1)]]>0)

#define USER_IS_LANCIRANO_ON_THIS_NADE(%1,%2)  (user_lancirano_nades_count[(%1)][(%2)]>0)

#define GRENADE_FIELD_DURATION_MERGE_EXTRA_MULT 1.15
#define GRENADE_FIELD_RADIUS_MERGE_EXTRA_MULT 1.15
#define GRENADE_FIELD_HEALTH_MERGE_EXTRA_MULT 1.15
#define GRENADE_FIELD_RADIUS_MERGE_EXTRA_MULT 1.15
#define GRENADE_MAX_FIELD_SIZE 7


#define FIELD_BBOX_SIZE 30.0

#define GRENADE_FIELD_HEALTH_BUFF 10000.0
#define DEFAULT_FIELD_HP 1000.0

#define GRENADE_REAL_THINK_TIME (((AIR_DRAG_FOR_NADES_ENABLED>0)?(GRENADE_PROJECTILE_PHYS_UPDATE_TIME):(0.1)))

#define GLOBAL_CHARGE_PERIOD 0.1

#define CUSTOM_GRENADE_COOLDOWN_TIME 5.0
#define GLOBAL_COOLDOWN_PERIOD 1.0