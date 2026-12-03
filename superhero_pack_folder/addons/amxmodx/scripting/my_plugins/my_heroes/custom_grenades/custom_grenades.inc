#if defined sh_custom_grenades_inc
  #endinput
#endif
#define sh_custom_grenades_inc




enum sh_grenade_type{

    GREN_NONE=0,
    GREN_MOLLY,
    GREN_CHAFF,
    GREN_SLEEP,
    GREN_CO2,
    GREN_SHOCK,
    GREN_FREEZE,
    GREN_DISRUPT,
    GREN_SHRAPNEL,
    GREN_MARKER,
    GREN_CONC,
    GREN_WET,
    GREN_RANDOM_FX,
    GREN_HAZE,
    GREN_TEST,
    GREN_TEST2,
    GREN_TEST3,
    GREN_TEST4,
    GREN_TEST5,
    GREN_TEST6

}
native get_custom_grenade_ammo(id, sh_grenade_type:gren_type)
native set_custom_grenade_ammo(id, sh_grenade_type:gren_type, value_of_ammo)
native give_custom_grenades(id, sh_grenade_type:gren_type, value_of_ammo)