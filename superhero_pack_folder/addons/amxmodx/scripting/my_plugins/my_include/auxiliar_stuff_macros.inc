#if defined auxiliar_stuff_macros_inc
  #endinput
#endif
#define auxiliar_stuff_macros_inc


#define enum_minus_one (any:-1)
#define enum_zero (any:0)
#define enum_one (any:1)


#define Get_BitVar(%1,%2) (%1 & (1 << (%2 & 31)))
#define Set_BitVar(%1,%2) (%1 |= (1 << (%2 & 31)))
#define UnSet_BitVar(%1,%2) (%1 &= ~(1 << (%2 & 31)))


#define Assign_BitVar(%1,%2,%3) ((%3) ? Set_BitVar(%1,%2) : UnSet_BitVar(%1,%2))

stock const bool:true_for_macro=true,
	bool:false_for_macro=false


#define cvar_val(%1,%2) get_pcvar_%1(%2)

#define ANTI_LAGG		7

#define SIZE_OF_BYTE 8

#define SIZE_OF_SHORT 16

#define SIZE_OF_INT 32


#define nth_power_of_two(%1) (1<<%1)

#define exhausted_bitsum (((nth_power_of_two(SIZE_OF_INT-1)-1))+nth_power_of_two(SIZE_OF_INT-1))

#define max_integer_limit (power(2,31)-1);

#define NAN_UNUSABLE_BITMASK (0x7FC00000)


#define float_is_unusable(%1) ((((_:(%1))&NAN_UNUSABLE_BITMASK))==(NAN_UNUSABLE_BITMASK))


#define closest_odd_up(%1) ((((%1)%(2))==0)?((%1)+1):(%1))

#define closest_odd_down(%1) ((((%1)%(2))==0)?((%1)-1):(%1))

#define closest_even_up(%1) ((((%1)%(2))==1)?((%1)+1):(%1))

#define closest_even_down(%1) ((((%1)%(2))==1)?((%1)-1):(%1))


/**

	#define CONTENTS_EMPTY                  -1
	#define CONTENTS_SOLID                  -2
	#define CONTENTS_WATER                  -3
	#define CONTENTS_SLIME                  -4
	#define CONTENTS_LAVA                   -5
	#define CONTENTS_SKY                    -6
	#define CONTENTS_ORIGIN                 -7          // Removed at csg time
	#define CONTENTS_CLIP                   -8          // Changed to contents_solid
	#define CONTENTS_CURRENT_0              -9
	#define CONTENTS_CURRENT_90             -10
	#define CONTENTS_CURRENT_180            -11
	#define CONTENTS_CURRENT_270            -12
	#define CONTENTS_CURRENT_UP             -13
	#define CONTENTS_CURRENT_DOWN           -14
	#define CONTENTS_TRANSLUCENT            -15
	#define CONTENTS_LADDER                 -16
	#define CONTENT_FLYFIELD                -17
	#define CONTENT_GRAVITY_FLYFIELD        -18
	#define CONTENT_FOG                     -19

**/

#define is_valid_fluid(%1) ( ( (%1)>=(-19))&&( (%1)<=(-1) ) )

#define my_entity_get_origin(%1,%2) (entity_get_vector((%1),EV_VEC_origin,(%2)))

#define MUL_TWO(%0,%1)                                                          \
    (                                                                           \
        (%0)                                                                    \
        *                                                                       \
        (%1)                                                                    \
    )


/**

amx errors to help me debug

out of bounds is 4


its all from 0
in err none

to whatever the last one is

1 by 1

err exit is 1

err assert is 2, etc.


enum {
  AMX_ERR_NONE,
  // reserve the first 15 error codes for exit codes of the abstract machine //
  AMX_ERR_EXIT,         // forced exit //
  AMX_ERR_ASSERT,       // assertion failed //
  AMX_ERR_STACKERR,     // stack/heap collision //
  AMX_ERR_BOUNDS,       // index out of bounds //
  AMX_ERR_MEMACCESS,    // invalid memory access //
  AMX_ERR_INVINSTR,     // invalid instruction //
  AMX_ERR_STACKLOW,     // stack underflow //
  AMX_ERR_HEAPLOW,      // heap underflow //
  AMX_ERR_CALLBACK,     // no callback, or invalid callback //
  AMX_ERR_NATIVE,       // native function failed //
  AMX_ERR_DIVIDE,       // divide by zero //
  AMX_ERR_SLEEP,        // go into sleepmode - code can be restarted //
  AMX_ERR_INVSTATE,     // invalid state for this access //
  AMX_ERR_INVNATIVE,    // invalid native was used //

  AMX_ERR_MEMORY = 16,  // out of memory //
  AMX_ERR_FORMAT,       // invalid file format //
  AMX_ERR_VERSION,      // file is for a newer version of the AMX //
  AMX_ERR_NOTFOUND,     // function not found //
  AMX_ERR_INDEX,        // invalid index parameter (bad entry point) //
  AMX_ERR_DEBUG,        // debugger cannot run //
  AMX_ERR_INIT,         // AMX not initialized (or doubly initialized) //
  AMX_ERR_USERDATA,     // unable to set user data field (table full) //
  AMX_ERR_INIT_JIT,     // cannot initialize the JIT //
  AMX_ERR_PARAMS,       // parameter error //
  AMX_ERR_DOMAIN,       // domain error, expression result does not fit in range //
  AMX_ERR_GENERAL,      // general error (unknown or unspecific error) 
};



 */


enum server_slot_idx
{
  SERVER_SLOT=0,
  PLAYER_1_SLOT,
  PLAYER_2_SLOT,
  PLAYER_3_SLOT,
  PLAYER_4_SLOT,
  PLAYER_5_SLOT,
  PLAYER_6_SLOT,
  PLAYER_7_SLOT,
  PLAYER_8_SLOT,
  PLAYER_9_SLOT,
  PLAYER_10_SLOT,
  PLAYER_11_SLOT,
  PLAYER_12_SLOT,
  PLAYER_13_SLOT,
  PLAYER_14_SLOT,
  PLAYER_15_SLOT,
  PLAYER_16_SLOT,
  PLAYER_17_SLOT,
  PLAYER_18_SLOT,
  PLAYER_19_SLOT,
  PLAYER_20_SLOT,
  PLAYER_21_SLOT,
  PLAYER_22_SLOT,
  PLAYER_23_SLOT,
  PLAYER_24_SLOT,
  PLAYER_25_SLOT,
  PLAYER_26_SLOT,
  PLAYER_27_SLOT,
  PLAYER_28_SLOT,
  PLAYER_29_SLOT,
  PLAYER_30_SLOT,
  PLAYER_31_SLOT,
  PLAYER_32_SLOT,
  PLAYER_33_SLOT

}
//entity constants

#define PDATA_SAFE  2

#define client_is_within_custom_range(%1,%2) ((((%1)>0)&&((%1)<=(%2))))

#define client_is_within_range(%1) client_is_within_custom_range(%1,SH_MAXSLOTS)



#define ent_check(%1,%2) if(pev_valid(%1)!=PDATA_SAFE) return %2

#define create_entity(%1) engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, %1))

#define my_find_ent_by_class(%1,%2) engfunc(EngFunc_FindEntityByString, %1, "classname", %2)

#define my_get_gametime() get_gametime()

#define my_entity_set_model(%1,%2) engfunc(EngFunc_SetModel, %1, %2)

#define my_entity_set_size(%1,%2,%3) (engfunc(EngFunc_SetSize, %1,%2,%3))

#define my_entity_set_origin(%1,%2) engfunc(EngFunc_SetOrigin, %1,%2)

#define clamp_macro(%1,%2,%3) ((%2 < %3)?( ( %1 <= %2) ? %2 : ( ( %1 >= %3 )? %3 : %1) ) : ( ( %1 <= %3) ? %3 : ( ( %1 >= %2 )? %2 : %1) ) )

#define max_macro(%1,%2) ((%1>%2)?%1:%2)

#define min_macro(%1,%2) ((%1<%2)?%1:%2)

#define abs_macro(%1) (((%1)<0)? (-%1):(%1))

#define float_abs_macro(%1) (((%1)<(0.0))? ((-1.0)*(%1)):(%1))

#define bzero(%1) (arrayset(%1,any:0,sizeof(%1)))

#define bzero_with_index(%1,%2) (arrayset(%1[%2],0,sizeof(%1[])))

#define bzero_float(%1) (arrayset(%1,0.0,sizeof(%1)))

#define bzero_float_with_index(%1,%2) (arrayset(%1[%2],0.0,sizeof(%1[])))


#define vector_length_3d(%1) floatsqroot(((%1)[0])*((%1)[0]) + ((%1)[1])*((%1)[1]) + ((%1)[2])*((%1)[2]))

#define vector_distance_3d(%1,%2) floatsqroot( (((%2)[0])-((%1)[0]))*(((%2)[0])-((%1)[0])) + (((%2)[1])-((%1)[1]))*(((%2)[1])-((%1)[1]))   +  (((%2)[2])-((%1)[2]))*(((%2)[2])-((%1)[2])))


/**

-> entity_set_"..."(ent, ..., ...)

entity_set_(.*)\((.*), EV_(.*)_(.*), (.*)\)
->
set_pev($2, pev_$4, $5)


//USE THESE ONES FIRST!
-> entity_get_int(ent, ..., ...)

(.*)=(.*)entity_get_int\((.*), EV_INT_(.*)\)
->
$1 = pev($3, pev_$4)


-> entity_get_float(ent, ..., ...)

(.*)=(.*)entity_get_float\((.*),(.*)EV_FL_(.*)\)
->
pev($3, pev_$5, $1)

//And then use this one


-> entity_get_...(ent, ..., ...)

entity_get_(.*)\((.*), EV_(.*)_(.*),(.*)(.*)\)
->
pev($2, pev_$4, $5)

 */