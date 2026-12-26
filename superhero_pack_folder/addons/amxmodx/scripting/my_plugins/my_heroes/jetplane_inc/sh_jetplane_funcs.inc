#if defined sh_grief_drive_jet_funcs
  #endinput
#endif
#define sh_grief_drive_jet_funcs


#define JETPLANE_FUSELAGE_CLASSNAME "grief_drive_jet"

native jet_deployed(id)

native jet_loaded(id)
native jet_destroy(id,kill_pilot=false,inflictor=-1)
native grief_drive_jet_uncharge_user(id)
native grief_drive_jet_charge_user(id)

/*


native reset_jet_rockets(jet_id)
native get_user_jet_rockets(id)
native set_user_jet_rockets(id,num_rockets)
native law_destroy(id)
native spawn_jetplane_law(id)

native reset_jet_scans(jet_id)
native get_user_jet_scans(id)
native set_user_jet_scans(id,num_scans)
native reset_user_jet_scans(id)


native reset_jet_bombs(jet_id)
native get_user_jet_bombs(id)
native set_user_jet_bombs(id,num_bombs)

native reset_jet_shells(jet_id)
native get_user_jet_shells(id)
native mg_destroy(id)
native spawn_jetplane_mg(id)


*/

