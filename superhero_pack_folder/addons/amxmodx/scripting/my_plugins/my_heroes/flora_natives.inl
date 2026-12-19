

public plugin_natives(){



	register_native("flora_get_hero_id", "_flora_get_hero_id")

	
}


public _flora_get_hero_id(iPlugin,iParams){
	
	return gHeroID

}