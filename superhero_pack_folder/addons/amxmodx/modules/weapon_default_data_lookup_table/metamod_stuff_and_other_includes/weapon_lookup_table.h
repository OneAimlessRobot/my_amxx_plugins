/*
(c) Copyright 2026, ThrashBrat

check pawn include for interface
  */

#ifndef __WEAPON_LOOKUP_TABLE_H__
#define __WEAPON_LOOKUP_TABLE_H__

#define min(a,b) ((a < b) ? a : b)
#define max(a,b) ((a > b) ? a : b)
#define clamp(v,m,M) ((m < M)?( ( v <= m) ? m : ( ( v >= M )? M : v) ) : ( ( v <= M) ? M : ( ( v >= m )? m : v) ) )

typedef uint32_t state_cell_type_t;

typedef enum {

    MY_SLOT_PRIMARY = 0,
    MY_SLOT_SECONDARY,
    MY_SLOT_KNIFE,
    MY_SLOT_GRENADE,
    MY_SLOT_C4

}my_weapon_slots;

typedef enum {
	
	CSW_NONE = 0,			//0
	CSW_P228,				//1
	CSW_GLOCK,				//2
	CSW_SCOUT,				//3
	CSW_HEGRENADE,			//4
	CSW_XM1014,				//5
	CSW_C4,					//6
	CSW_MAC10,				//7
	CSW_AUG,				//8
	CSW_SMOKEGRENADE,		//9
	CSW_ELITE,				//10
	CSW_FIVESEVEN,			//11
	CSW_UMP45,				//12
	CSW_SG550,				//13
	CSW_GALIL,				//14
	CSW_FAMAS,				//15
	CSW_USP,				//16
	CSW_GLOCK18,			//17
	CSW_AWP,				//18
	CSW_MP5NAVY,			//19
	CSW_M249,				//20
	CSW_M3,					//21
	CSW_M4A1,				//22
	CSW_TMP,				//23
	CSW_G3SG1,				//24
	CSW_FLASHBANG,			//25
	CSW_DEAGLE,				//26
	CSW_SG552,				//27
	CSW_AK47,				//28
	CSW_KNIFE,				//29
	CSW_P90					//30

}my_weapon_ids;

typedef enum{
	
	AMMOID_KNIFE = -1,		//-1
	AMMOID_NONE,			//0
	
	/*
	 * 
	 * One, two, three...
	 *
	*/
	
	AMMOID_338MAGNUM,  		//1
	AMMOID_762NATO,    		//2
	AMMOID_556NATOBOX, 		//3
	AMMOID_556NATO,    		//4
	AMMOID_BUCKSHOT,   		//5
	AMMOID_45ACP,	   		//6
	AMMOID_57,	       		//7
	AMMOID_50AE,	   		//8
	AMMOID_357SIG,	   		//9
	AMMOID_9MM,	   	   		//10
	AMMOID_FLASHBANG,  		//11
	AMMOID_HEGRENADE,  		//12
	AMMOID_SMOKEGRENADE,	//13
	AMMOID_C4				//14
	
	
	
}my_ammo_ids;


#define CSW_LAST_WEAPON     CSW_P90


#define is_valid_cs_weapon(a) ((a > CSW_NONE) && (a != CSW_GLOCK) && (a <= CSW_LAST_WEAPON))

typedef struct def_weapon_data_struct{
	
	char wpn_struct_fruity_name[100],
		wpn_struct_weapon_name[25];
	float wpn_struct_primary_attack_delay,
			wpn_struct_secondary_attack_delay,
			wpn_struct_reload_delay;
	uint16_t wpn_struct_max_clip;
	my_ammo_ids wpn_struct_ammo_id;
	uint8_t wpn_struct_wpn_position;
	uint16_t wpn_struct_max_bp_ammo;
	char wpn_struct_ammo_name[20];
    my_weapon_slots wpn_slot;
	char wpn_struct_events_file[32];
	float wpn_default_movespeed;
	char wpn_default_v_model_filepath[128];
	char wpn_default_p_model_filepath[128];
	char wpn_default_w_model_filepath[128];
	
}def_weapon_data_struct;

const def_weapon_data_struct weapon_data_structs_array[CSW_LAST_WEAPON+1] = {
	
	{ "", "", 0.000000f, 0.000000f, 0.000f, 0, AMMOID_NONE, 0, 0, "", (my_weapon_slots)0, "",0.0f ,"","",""},

	{ "SIG P228", "weapon_p228", 0.150000f, 0.150000f, 2.7000f, 13, AMMOID_357SIG, 3, 52, "357sig", MY_SLOT_SECONDARY, "events/p228.sc" , 250.0f, "models/v_p228.mdl", "models/p_p228.mdl", "models/w_p228.mdl"},

	{ "", "", 0.000000f, 0.00000f, 0.00f, 0, AMMOID_NONE, 0, 0, "", (my_weapon_slots)0, "", 0.0f,"","", ""},

	{ "Scout", "weapon_scout", 1.250000f, 0.30000f, 2.000f, 10, AMMOID_762NATO, 9, 90, "762nato", MY_SLOT_PRIMARY, "events/scout.sc",260.0f, "models/v_scout.mdl", "models/p_scout.mdl", "models/w_scout.mdl"},
	
	{ "HE Grenade", "weapon_hegrenade", 0.00000f, 0.00000f, 0.00f, 1,  AMMOID_HEGRENADE, 1, 1, "", MY_SLOT_GRENADE, "", 250.0f, "models/v_hegrenade.mdl", "models/p_hegrenade.mdl", "models/w_hegrenade.mdl"},

	{ "XM1014 Auto Shotgun", "weapon_xm1014", 0.25000f, 0.250000f, 0.5500f, 7,  AMMOID_BUCKSHOT, 12, 32, "buckshot", MY_SLOT_PRIMARY, "events/xm1014.sc",240.0f, "models/v_xm1014.mdl", "models/p_xm1014.mdl", "models/w_xm1014.mdl"},
	
	{ "C4", "weapon_c4", 0.00000f, 0.00000f, 0.00, 1,  AMMOID_C4, 3, 1, "", MY_SLOT_C4, "",250.0f, "models/v_c4.mdl", "models/p_c4.mdl", "models/w_c4.mdl"},
	
	{ "MAC-10", "weapon_mac10", 0.07000f, 0.07000f, 3.1500f, 30, AMMOID_45ACP, 13, 100, "45acp", MY_SLOT_PRIMARY, "events/mac10.sc", 250.0f, "models/v_mac10.mdl", "models/p_mac10.mdl", "models/w_mac10.mdl"},
	
	{ "AUG", "weapon_aug", 0.082500f, 0.30000f, 3.300f, 30, AMMOID_556NATO, 14, 90, "556nato", MY_SLOT_PRIMARY, "events/aug.sc",240.0f, "models/v_aug.mdl", "models/p_aug.mdl", "models/w_aug.mdl"},
	
	{ "Smokegrenade", "weapon_smokegrenade", 0.00000f, 0.000000f, 0.00f, 1,  AMMOID_SMOKEGRENADE, 3, 1, "", MY_SLOT_GRENADE, "", 250.0f, "models/v_ak47.mdl", "models/p_smokegrenade.mdl", "models/w_smokegrenade.mdl"},
	
	{ "Dual Elites", "weapon_elite", 0.12200000f, 0.12200000f, 4.5000f, 30, AMMOID_9MM, 5, 120, "9mm", MY_SLOT_SECONDARY, "", 250.0f, "models/v_elite.mdl", "models/p_elite.mdl", "models/w_elite.mdl"},
	
	{ "Five-Seven", "weapon_fiveseven", 0.15000000f, 0.15000000f, 2.7000f, 20, AMMOID_57, 6, 100, "57mm", MY_SLOT_SECONDARY, "events/fiveseven.sc", 250.0f, "models/v_fiveseven.mdl", "models/p_fiveseven.mdl", "models/w_fiveseven.mdl"},
	
	{ "UMP-45", "weapon_ump45", 0.10000000f, 0.10000000f, 3.5000f, 25, AMMOID_45ACP, 15, 100, "45acp", MY_SLOT_PRIMARY,"events/ump45.sc", 250.0f, "models/v_ump45.mdl", "models/p_ump45.mdl", "models/w_ump45.mdl"},

	{ "SIG SG-550", "weapon_sg550", 0.25000000f, 0.30000000f, 3.3500f, 30, AMMOID_556NATO, 16, 90, "556nato", MY_SLOT_PRIMARY, "events/sg550.sc", 210.0f, "models/v_sg550.mdl", "models/p_sg550.mdl", "models/w_sg550.mdl"},
	
	{ "Galil", "weapon_galil", 0.08749900f, 0.08749900f, 2.4500f, 35, AMMOID_556NATO, 17, 90, "556nato", MY_SLOT_PRIMARY, "events/galil.sc", 240.0f, "models/v_galil.mdl", "models/p_galil.mdl", "models/w_galil.mdl"},
	
	{ "Famas", "weapon_famas", 0.082500f, 0.300000f, 3.3000f, 25, AMMOID_556NATO, 18, 90, "556nato", MY_SLOT_PRIMARY, "events/famas.sc", 240.0f, "models/v_famas.mdl", "models/p_famas.mdl", "models/w_famas.mdl"},
	
	{ "HK USP", "weapon_usp", 0.14999900f, 3.13000000f, 2.7000f, 12, AMMOID_45ACP, 4, 100,"45acp", MY_SLOT_SECONDARY, "events/usp.sc", 250.0f, "models/v_usp.mdl", "models/p_usp.mdl", "models/w_usp.mdl"},
	
	{ "Glock-18", "weapon_glock18", 0.150000f, 0.30000000f, 2.2000f, 20, AMMOID_9MM, 2, 120, "9mm", MY_SLOT_SECONDARY, "events/glock18.sc", 250.0f, "models/v_glock18.mdl", "models/p_glock18.mdl", "models/w_glock18.mdl"},
	
	{ "AWP", "weapon_awp", 1.450000f, 0.300000f, 2.5000f, 10, AMMOID_338MAGNUM, 2, 30, "338magnum", MY_SLOT_PRIMARY, "events/awp.sc", 210.0f, "models/v_awp.mdl", "models/p_awp.mdl", "models/w_awp.mdl"},
	
	{ "HK MP5", "weapon_mp5navy", 0.07500000f, 0.07500000f, 2.6300f, 30, AMMOID_9MM, 7, 120, "9mm", MY_SLOT_PRIMARY, "events/mp5n.sc", 250.0f, "models/v_mp5.mdl", "models/p_mp5.mdl", "models/w_mp5.mdl"},
	
	{ "M249", "weapon_m249", 0.10000000f, 0.10000000f, 4.7000f, 100, AMMOID_556NATOBOX, 4, 200, "556natobox", MY_SLOT_PRIMARY, "events/m249.sc", 220.0f, "models/v_m249.mdl", "models/p_m249.mdl", "models/w_m249.mdl"},
	
	{ "M3 Pump Action", "weapon_m3", 0.87500000f, 0.87500000f, 0.5500f, 8,  AMMOID_BUCKSHOT, 5, 32, "buckshot", MY_SLOT_PRIMARY, "events/m3.sc", 230.0f, "models/v_m3.mdl", "models/p_m3.mdl", "models/w_m3.mdl"},
	
	{ "M4A1", "weapon_m4a1", 0.08749900f, 2.00000000f, 3.0500f, 30, AMMOID_556NATO, 6, 90, "556nato", MY_SLOT_PRIMARY, "events/m4a1.sc", 230.0f, "models/v_m4a1.mdl", "models/p_m4a1.mdl", "models/w_m4a1.mdl"},
	
	{ "TMP", "weapon_tmp", 0.07000000f, 0.07000000f, 2.1200f, 30, AMMOID_9MM, 11, 120, "9mm", MY_SLOT_PRIMARY, "events/tmp.sc", 250.0f, "models/v_tmp.mdl", "models/p_tmp.mdl", "models/w_tmp.mdl"},
	
	{ "G3-SG1", "weapon_g3sg1", 0.25000000f, 0.30000000f, 3.5000f, 20, AMMOID_762NATO, 3, 90, "762nato", MY_SLOT_PRIMARY, "events/g3sg1.sc", 210.0f, "models/v_g3sg1.mdl", "models/p_g3sg1.mdl", "models/w_g3sg1.mdl"},
	
	{ "Flashbang", "weapon_flashbang", 0.00000000f, 0.00000000f, 0.0000f, 2,  AMMOID_FLASHBANG, 2, 2, "", MY_SLOT_GRENADE, "", 250.0f, "models/v_flashbang.mdl", "models/p_flashbang.mdl", "models/w_flashbang.mdl"},

	{ "Desert Eagle", "weapon_deagle", 0.22500000f, 0.22500000f, 2.2000f, 7,  AMMOID_50AE, 1, 35, "50ae", MY_SLOT_SECONDARY, "events/deagle.sc", 250.0f, "models/v_deagle.mdl", "models/p_deagle.mdl", "models/w_deagle.mdl"},
	
	{ "SIG SG-552", "weapon_sg552", 0.08250000f, 0.30000000f, 3.0000f, 30, AMMOID_556NATO, 10, 90, "556nato", MY_SLOT_PRIMARY, "events/sg552.sc", 235.0f, "models/v_sg552.mdl", "models/p_sg552.mdl", "models/w_sg552.mdl"},
	
	{ "AK47", "weapon_ak47", 0.09549900f, 0.09549900f, 2.4500f, 30, AMMOID_762NATO, 1, 90, "762nato", MY_SLOT_PRIMARY, "events/ak47.sc", 221.0f, "models/v_ak47.mdl", "models/p_ak47.mdl", "models/w_ak47.mdl"},

	{ "Knife", "weapon_knife", 0.00000000f, 0.00000000f, 0.0000f, 1, AMMOID_KNIFE, 1, 0, "", MY_SLOT_KNIFE, "events/knife.sc", 250.0f, "models/v_knife.mdl", "models/p_knife.mdl", "models/w_knife.mdl"},

	{ "P90", "weapon_p90", 0.06599900f, 0.06599900f, 3.4000f, 50, AMMOID_57, 8, 100, "57mm", MY_SLOT_PRIMARY, "events/p90.sc", 245.0f, "models/v_p90.mdl", "models/p_p90.mdl", "models/w_p90.mdl"}

};
#endif


/**
 * 
 * 
 * 
 * I feel like I may need this stuff one day
 * 
enum sh_weapon_data_struct{

	wpn_struct_weapon_name[25],
	wpn_struct_ammo_name[20]


}
stock const weapon_data_structs_array[CSW_LAST_WEAPON+1][sh_weapon_data_struct] = {
	
	{ "", "" },

	{ "weapon_p228",  "357sig" },

	{ "",  ""},

	{ "weapon_scout", "762nato" },
	
	{ "weapon_hegrenade", ""},

	{ "weapon_xm1014","buckshot" },
	
	{ "weapon_c4","" },
	
	{ "weapon_mac10", "45acp" },
	
	{ "weapon_aug", "556nato" },
	
	{ "weapon_smokegrenade", "" },
	
	{ "weapon_elite", "9mm" },
	
	{ "weapon_fiveseven", "57mm" },
	
	{ "weapon_ump45", "45acp" },

	{ "weapon_sg550", "556nato" },
	
	{ "weapon_galil", "556nato" },
	
	{ "weapon_famas", "556nato" },
	
	{ "weapon_usp", "45acp" },
	
	{ "weapon_glock18", "9mm" },
	
	{ "weapon_awp", "338magnum" },
	
	{ "weapon_mp5navy", "9mm" },
	
	{ "weapon_m249", "556natobox" },
	
	{ "weapon_m3", "buckshot" },
	
	{ "weapon_m4a1", "556nato" },
	
	{ "weapon_tmp", "9mm"},
	
	{ "weapon_g3sg1", "762nato"},
	
	{ "weapon_flashbang", ""},

	{ "weapon_deagle", "50ae"},
	
	{ "weapon_sg552", "556nato"},
	
	{ "weapon_ak47", "762nato"},

	{ "weapon_knife", ""},

	{ "weapon_p90", "57mm"}

}



enum sh_weapon_strings_struct{

	wpn_struct_weapon_name[20],
	wpn_struct_ammo_name[11]


}
stock const weapon_data_strings_array[CSW_LAST_WEAPON+1][sh_weapon_strings_struct] = {
	
	{ "", "" },

	{ "weapon_p228",  "357sig" },

	{ "",  ""},

	{ "weapon_scout", "762nato" },
	
	{ "weapon_hegrenade", ""},

	{ "weapon_xm1014","buckshot" },
	
	{ "weapon_c4","" },
	
	{ "weapon_mac10", "45acp" },
	
	{ "weapon_aug", "556nato" },
	
	{ "weapon_smokegrenade", "" },
	
	{ "weapon_elite", "9mm" },
	
	{ "weapon_fiveseven", "57mm" },
	
	{ "weapon_ump45", "45acp" },

	{ "weapon_sg550", "556nato" },
	
	{ "weapon_galil", "556nato" },
	
	{ "weapon_famas", "556nato" },
	
	{ "weapon_usp", "45acp" },
	
	{ "weapon_glock18", "9mm" },
	
	{ "weapon_awp", "338magnum" },
	
	{ "weapon_mp5navy", "9mm" },
	
	{ "weapon_m249", "556natobox" },
	
	{ "weapon_m3", "buckshot" },
	
	{ "weapon_m4a1", "556nato" },
	
	{ "weapon_tmp", "9mm"},
	
	{ "weapon_g3sg1", "762nato"},
	
	{ "weapon_flashbang", ""},

	{ "weapon_deagle", "50ae"},
	
	{ "weapon_sg552", "556nato"},
	
	{ "weapon_ak47", "762nato"},

	{ "weapon_knife", ""},

	{ "weapon_p90", "57mm"}

}


enum sh_weapon_data_struct{

	wpn_struct_weapon_name[25],
	wpn_struct_ammo_name[20],
	Float:wpn_struct_primary_attack_delay,
	Float:wpn_struct_secondary_attack_delay,
	Float:wpn_struct_reload_delay,
	wpn_struct_max_clip,
	wpn_struct_ammo_id,
	wpn_struct_wpn_position,
	wpn_struct_max_bp_ammo,
    my_weapon_slots:wpn_slot


}
stock const weapon_data_structs_array[CSW_LAST_WEAPON+1][sh_weapon_data_struct] = {
	
	{ "", "", 0.000000, 0.000000, 0.00, -1, AMMOID_NONE, 0, -1, "", (my_weapon_ids)-1, "" },

	{ "SIG P228", "weapon_p228", 0.150000, 0.150000, 2.70, 13, AMMOID_357SIG, 3, 52, "357sig", MY_SLOT_SECONDARY, "events/p228.sc" },

	{ "", "", 0.000000, 0.000000, 0.00, -1, AMMOID_NONE, 0, 0, "", (my_weapon_ids)-1, ""},

	{ "Scout", "weapon_scout", 1.250000, 0.300000, 2.00, 10, AMMOID_762NATO, 9, 90, "762nato", MY_SLOT_PRIMARY, "events/scout.sc" },
	
	{ "HE Grenade", "weapon_hegrenade", 0.000000, 0.000000, 0.00, 1,  AMMOID_HEGRENADE, 1, 1, "", MY_SLOT_GRENADE, "" },

	{ "XM1014 Auto Shotgun", "weapon_xm1014", 0.250000, 0.250000, 0.55, 7,  AMMOID_BUCKSHOT, 12, 32, "buckshot", MY_SLOT_PRIMARY, "events/xm1014.sc" },
	
	{ "C4", "weapon_c4", 0.000000, 0.000000, 0.00, 1,  AMMOID_C4, 3, 1, "", MY_SLOT_C4, "" },
	
	{ "MAC-10", "weapon_mac10", 0.070000, 0.070000, 3.15, 30, AMMOID_45ACP, 13, 100, "45acp", MY_SLOT_PRIMARY, "events/mac10.sc" },
	
	{ "AUG", "weapon_aug", 0.082500, 0.300000, 3.30, 30, AMMOID_556NATO, 14, 90, "556nato", MY_SLOT_PRIMARY, "events/aug.sc" },
	
	{ "Smokegrenade", "weapon_smokegrenade", 0.000000, 0.000000, 0.00, 1,  AMMOID_SMOKEGRENADE, 3, 1, "", MY_SLOT_GRENADE, "" },
	
	{ "Dual Elites", "weapon_elite", 0.122000, 0.122000, 4.50, 30, AMMOID_9MM, 5, 120, "9mm", MY_SLOT_SECONDARY, "" },
	
	{ "Five-Seven", "weapon_fiveseven", 0.150000, 0.150000, 2.70, 20, AMMOID_57, 6, 100, "57mm", MY_SLOT_SECONDARY, "events/fiveseven.sc" },
	
	{ "UMP-45", "weapon_ump45", 0.100000, 0.100000, 3.50, 25, AMMOID_45ACP, 15, 100, "45acp", MY_SLOT_PRIMARY,"events/ump45.sc" },

	{ "SIG SG-550", "weapon_sg550", 0.250000, 0.300000, 3.35, 30, AMMOID_556NATO, 16, 90, "556nato", MY_SLOT_PRIMARY, "events/sg550.sc" },
	
	{ "Galil", "weapon_galil", 0.087499, 0.087499, 2.45, 35, AMMOID_556NATO, 17, 90, "556nato", MY_SLOT_PRIMARY, "events/galil.sc" },
	
	{ "Famas", "weapon_famas", 0.082500, 0.300000, 3.30, 25, AMMOID_556NATO, 18, 90, "556nato", MY_SLOT_PRIMARY, "events/famas.sc" },
	
	{ "HK USP", "weapon_usp", 0.149999, 3.130000, 2.70, 12, AMMOID_45ACP, 4, 100,"45acp", MY_SLOT_SECONDARY, "events/usp.sc" },
	
	{ "Glock-18", "weapon_glock18", 0.150000, 0.300000, 2.20, 20, AMMOID_9MM, 2, 120, "9mm", MY_SLOT_SECONDARY, "events/glock18.sc" },
	
	{ "AWP", "weapon_awp", 1.450000, 0.300000, 2.50, 10, AMMOID_338MAGNUM, 2, 30, "338magnum", MY_SLOT_PRIMARY, "events/awp.sc" },
	
	{ "HK MP5", "weapon_mp5navy", 0.075000, 0.075000, 2.63, 30, AMMOID_9MM, 7, 120, "9mm", MY_SLOT_PRIMARY, "events/mp5n.sc" },
	
	{ "M249", "weapon_m249", 0.100000, 0.100000, 4.70, 100, AMMOID_556NATOBOX, 4, 200, "556natobox", MY_SLOT_PRIMARY, "events/m249.sc" },
	
	{ "M3 Pump Action", "weapon_m3", 0.875000, 0.875000, 0.55, 8,  AMMOID_BUCKSHOT, 5, 32, "buckshot", MY_SLOT_PRIMARY, "events/m3.sc" },
	
	{ "M4A1", "weapon_m4a1", 0.087499, 2.000000, 3.05, 30, AMMOID_556NATO, 6, 90, "556nato", MY_SLOT_PRIMARY, "events/m4a1.sc" },
	
	{ "TMP", "weapon_tmp", 0.070000, 0.070000, 2.12, 30, AMMOID_9MM, 11, 120, "9mm", MY_SLOT_PRIMARY, "events/tmp.sc" },
	
	{ "G3-SG1", "weapon_g3sg1", 0.250000, 0.300000, 3.50, 20, AMMOID_762NATO, 3, 90, "762nato", MY_SLOT_PRIMARY, "events/g3sg1.sc" },
	
	{ "Flashbang", "weapon_flashbang", 0.000000, 0.000000, 0.00, 2,  AMMOID_FLASHBANG, 2, 2, "", MY_SLOT_GRENADE, "" },

	{ "Desert Eagle", "weapon_deagle", 0.225000, 0.225000, 2.20, 7,  AMMOID_50AE, 1, 35, "50ae", MY_SLOT_SECONDARY, "events/deagle.sc"},
	
	{ "SIG SG-552", "weapon_sg552", 0.082500, 0.300000, 3.00, 30, AMMOID_556NATO, 10, 90, "556nato", MY_SLOT_PRIMARY, "events/sg552.sc" },
	
	{ "AK47", "weapon_ak47", 0.095499, 0.095499, 2.45, 30, AMMOID_762NATO, 1, 90, "762nato", MY_SLOT_PRIMARY, "events/ak47.sc" },

	{ "Knife", "weapon_knife", 0.000000, 0.000000, 0.00, -1, AMMOID_KNIFE, 1, -1, "", MY_SLOT_KNIFE, "events/knife.sc" },

	{ "P90", "weapon_p90", 0.065999, 0.065999, 3.40, 50, AMMOID_57, 8, 100, "57mm", MY_SLOT_PRIMARY, "events/p90.sc" }

}
*/

/*

#define wlt_get_fruity_name(%1) (weapon_data_structs_array[%1][wpn_struct_fruity_name])

#define wlt_get_def_name(%1) (weapon_data_structs_array[%1][wpn_struct_weapon_name])

#define wlt_get_def_clip(%1) (weapon_data_structs_array[%1][wpn_struct_max_clip])

#define wlt_get_def_bp_ammo(%1) (weapon_data_structs_array[%1][wpn_struct_max_bp_ammo])

#define wlt_get_def_ammo_id(%1) (weapon_data_structs_array[%1][wpn_struct_ammo_id])

#define wlt_get_def_pos(%1) (weapon_data_structs_array[%1][wpn_struct_wpn_position])

#define wlt_get_def_slot(%1) (weapon_data_structs_array[%1][wpn_struct_wpn_slot])

#define wlt_get_def_prim_atk_delay(%1) (weapon_data_structs_array[%1][wpn_struct_primary_attack_delay])

#define wlt_get_def_scnd_atk_delay(%1) (weapon_data_structs_array[%1][wpn_struct_secondary_attack_delay])

#define wlt_get_def_rld_delay(%1) (weapon_data_structs_array[%1][wpn_struct_reload_delay])

	
native wlt_get_def_name(wpn_id, wpn_name[], len)

native wlt_get_fruity_name(wpn_id, wpn_name[], len);

native wlt_get_ammo_name(wpn_id, wpn_name[], len)

native wlt_get_events_file(wpn_id, wpn_name[], len);

native wlt_get_def_clip(wpn_id);

native wlt_get_def_bp_ammo(wpn_id);

native wlt_get_def_ammo_id(wpn_id);

native wlt_get_def_pos(wpn_id);

native wlt_get_def_slot(wpn_id);

native Float:wlt_get_def_prim_atk_delay(wpn_id);

native Float:wlt_get_def_scnd_atk_delay(wpn_id);

native Float:wlt_get_def_rld_delay(wpn_id);*/
