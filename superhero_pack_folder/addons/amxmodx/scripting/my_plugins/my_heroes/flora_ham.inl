
public Field_got_hurt_sfx(this, idinflictor, idattacker, Float:damage, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)<=0){
		return HAM_IGNORED
	
	}
	
	if(pev_valid(idattacker)<=0){
		return HAM_IGNORED
	
	}
	if(!is_user_connected(idattacker)){
		return HAM_IGNORED
	
	}
	if(pev_valid(idinflictor)<=0){
		return HAM_IGNORED
	
	}
	if(!entity_is_of_classname(this, FLORA_FIELD_CLASSNAME)){

		return HAM_IGNORED
	}

	emit_sound(this,
				CHAN_WEAPON,
				GENERIC_PAIN_SOUND,
				VOL_NORM,
				ATTN_NORM,
				0,
				generate_int(PITCH_LOW,PITCH_HIGH,40))

	static Float:origin[3]

	entity_get_vector(this, EV_VEC_origin,origin)
	
	blood_spray(origin,4,true)
	
	return HAM_IGNORED;
}
public Field_gothealth_sfx(this, Float:health, damagebits){
	
	if(!sh_is_active()){
		return HAM_IGNORED
	}
	if(pev_valid(this)<=0){
		return HAM_IGNORED
	
	}
	
	if(!entity_is_of_classname(this, FLORA_FIELD_CLASSNAME)){

		return HAM_IGNORED
	}

	static owner;

	owner = entity_get_edict(this, EV_ENT_owner)

	if(!is_user_alive(owner)){

		return HAM_IGNORED
	}

	if(!sh_get_user_has_hero(owner,gHeroID)){


		return HAM_IGNORED
	}
	static Float:health,
			Float:max_health

	pev(this,pev_max_health,max_health)
	pev(this,pev_health,health)
	
	health -= FIELD_HEALTH_EXTRA_BUFF
	max_health -= FIELD_HEALTH_EXTRA_BUFF

	if(health<max_health){

		emit_sound(this, CHAN_WEAPON, FIELD_HEAL, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)


		if(HEAL_DEBUG){
			
			server_print("The field with id %d has %0.7f health and %0.7f max health!^n",this,health,max_health)

		}
	}
	else if(HEAL_DEBUG){
			
		server_print("The field was at max health!")

	}
	return HAM_IGNORED;
}




