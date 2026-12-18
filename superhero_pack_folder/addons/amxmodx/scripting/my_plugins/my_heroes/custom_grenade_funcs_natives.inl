

public plugin_natives(){
	
	register_native( "set_custom_grenade_ammo","_set_custom_grenade_ammo")
	register_native( "get_custom_grenade_ammo","_get_custom_grenade_ammo")
	register_native( "give_custom_grenades","_give_custom_grenades")
	register_native( "give_player_a_lancirano","_give_player_a_lancirano")
	
	
}

public _set_custom_grenade_ammo(iPlugin,iParams){
	new id=get_param(1)
	new sh_grenade_type:gren_type= sh_grenade_type:get_param(2)
	new grenade_ammount= get_param(3)

	curr_grenade_ammo[id][gren_type]=grenade_ammount
	
	
}
public _get_custom_grenade_ammo(iPlugin,iParams){
	new id=get_param(1)
	new sh_grenade_type:gren_type= sh_grenade_type:get_param(2)

	return curr_grenade_ammo[id][gren_type]
	
	
}

public _give_player_a_lancirano(iPlugins, iParams){

	static id,
			sh_grenade_type:gren_type,
			value,
			bool:inc

	
	id = get_param(1)
	gren_type = sh_grenade_type:get_param(2)
	value = get_param(3)
	inc = bool:get_param(4)

	set_user_lancirano_on_grenade(id, gren_type, value,inc)


}

public _give_custom_grenades(iPlugin, iParams){
	new id=get_param(1)
	new sh_grenade_type:gren_type= sh_grenade_type:get_param(2)
	new grenade_ammount= get_param(3)

	give_custom_grenades_aux(id, gren_type, grenade_ammount)


}