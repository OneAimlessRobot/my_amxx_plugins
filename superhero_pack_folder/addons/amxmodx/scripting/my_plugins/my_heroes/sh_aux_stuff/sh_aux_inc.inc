#if defined sh_aux_funcs
  #endinput
#endif
#define sh_aux_funcs
/**
DEFINES FOR COMPILE TIME OPTIMIZATION:

(#define I_WANT_FAKEMETA_UTIL) -> enables fakemeta util header

(#define I_WANT_CONSTANTS) -> enables constants

(#define I_WANT_QUICK_CHECKS) -> enables quick check stocks

(#define I_WANT_MATH_FUNCS) -> enables math stocks

(#define I_WANT_MISC_FUNCS) -> enables misc stocks

*/
#if defined I_WANT_FAKEMETA_UTIL
#include <fakemeta_util>
#endif

#if defined I_WANT_XS_FUNCS
#include <xs>
#include <float>
#endif

#if defined I_WANT_CONSTANTS
#include "sh_aux_consts.inc"
#endif

#if defined I_WANT_QUICK_CHECKS
#include "sh_aux_quick_checks.inc"
#endif

#if defined I_WANT_MATH_FUNCS
#include "sh_aux_math_funcs_pt1.inc"
#endif

#if defined I_WANT_MATH_FUNCS_PT2
#include "sh_aux_math_funcs_pt2.inc"
#endif

#if defined I_WANT_CUSTOM_WEAPONS
#include "sh_custom_weapons_logic.inc"
#endif

#if defined I_WANT_MISC_FUNCS
#include "sh_aux_funcs_misc.inc"
#endif

#if defined I_WANT_MISC_FUNCS_2
#include "sh_aux_funcs_misc_pt2.inc"
#endif

#if defined I_WANT_MISC_FUNCS_3
#include "sh_aux_funcs_misc_pt3.inc"
#endif

#if defined I_WANT_MISC_FUNCS_4
#include "sh_aux_funcs_misc_pt4.inc"
#endif

#if defined I_WANT_MISC_FUNCS_5
#include "sh_aux_funcs_misc_pt5.inc"
#endif

#if defined I_WANT_PRECACHE_UTILITIES
#include "sh_aux_precache_utilities.inc"
#endif

#if defined I_WANT_INIT_UTILITIES
#include "sh_aux_init_utilities.inc"
#endif



/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang2070\\ f0\\ fs16 \n\\ par }
*/
