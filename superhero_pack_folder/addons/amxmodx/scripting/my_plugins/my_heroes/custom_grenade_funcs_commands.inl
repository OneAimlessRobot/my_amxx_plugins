
public print_grenades(id,level,cid){

	if (!cmd_access(id,level,cid,0)){
		return PLUGIN_HANDLED
	}
	console_print(id,"The grenades available on the server are: ^n^n")
	
	for(new sh_grenade_type:i = enum_one; i< sh_grenade_type;i++){

		console_print(id,"Grenade %d:^n",i)
		console_print(id,"Name - %s^n",sh_grenade_structs_arr[i][sh_grenade_name])
		console_print(id,"Description - %s^n",sh_grenade_structs_arr[i][description])
	
	

	}

	return PLUGIN_HANDLED
}
public give_grenades(id,level,cid){

	if (!cmd_access(id,level,cid,4)){
		return PLUGIN_HANDLED
	}
	new arg1[128],arg2[8],arg3[8], arg4[8]

	read_argv(1, arg1, charsmax(arg1))

	new player = cmd_target(id,arg1,2)

	if (!player) return PLUGIN_HANDLED

	read_argv(2, arg2, charsmax(arg2))


	new sh_grenade_type:grenade_type = sh_grenade_type:str_to_num(arg2)

	if((grenade_type<=enum_zero)||(grenade_type>=sh_grenade_type)){

		return PLUGIN_HANDLED

	}

	read_argv(3, arg3, charsmax(arg3))
	
	new num_of_nades = str_to_num(arg3)

	read_argv(4,arg4, charsmax(arg4))

	new heil_our_lord_lancriano = str_to_num(arg4)


	give_custom_grenades_aux(player,grenade_type, max_macro(num_of_nades,1))

	if(heil_our_lord_lancriano){
		
		set_user_lancirano_on_grenade(player,grenade_type,(heil_our_lord_lancriano),true)
	
	}
	return PLUGIN_HANDLED
}


give_custom_grenades_aux(id,sh_grenade_type:gren_type, grenade_ammount){

	if ( sh_is_active() && is_user_alive(id)){

		new ammo=cs_get_user_bpammo(id,
					sh_grenade_structs_arr[gren_type][sh_grenade_weapon_classid]);

		cs_set_user_bpammo(id,
					sh_grenade_structs_arr[gren_type][sh_grenade_weapon_classid],ammo+grenade_ammount);
		
		sh_give_weapon(id,sh_grenade_structs_arr[gren_type][sh_grenade_weapon_classid],false)
		
		emit_sound(id,CHAN_AUTO,GENERIC_PICKUP_AMMO_SOUND,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

		curr_grenade_ammo[id][gren_type]=grenade_ammount
	}

}
