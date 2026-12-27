#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_MATH_FUNCS
#define I_WANT_CUSTOM_WEAPONS
#define I_WANT_PDATA_ALIASES
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_CUSTOM_COLORS
#define I_WANT_ENTITY_VECTORS

#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "bleed_knife_inc/sh_bknife_fx.inc"
#include "special_fx_inc/sh_yakui_get_set.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt14.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt15.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "hallucinate_fx_inc/hallucinate_fx.inc"
#include "track_fx_inc/track_fx.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt4.inc"
#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "tranq_gun_inc/sh_tranq_fx.inc"

#define PLUGIN "Superhero yakui pt2 pt1"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


#define POISON_DMG_MULT 2.0
#define POISON_DAMAGE_PCT 0.05


#define MORPHINE_DMG_TANK 0.7


#define STUN_SPEED 70.0



#define MORPHINE_HP_ADD 50


#define WEED_GRAVITY 0.1

#define METYLPHENIDATE_RECOIL_COEFF 0.2


#define COCAINE_SPEED 1000.0
#define COCAINE_FIRE_RATE_MULT 3.0
#define COCAINE_RELOAD_RATE_MULT 3.0




#define FOCUS_XPMULT 4.0


#define LSD_DEGEN_DMG_PCT 0.15


new g_last_weapon[SH_MAXSLOTS+1]
enum fx_task_parameter_id{
	Float:fx_task_period,
	fx_rarity_weight,
	fx_task_apply_id,
	fx_task_apply_func_name[128],
	fx_task_remove_func_name[128],
	fx_name[128],
	fx_on_remove_string[128],
	fx_task_will_glow_user_screen,
	damage_icon_types:fx_task_status_icon,
	rendering_priority_consts:effect_render_priority,
	render_mode,
	render_ammount
}

stock fx_task_parameters[fx_id][fx_task_parameter_id]={	
	{-1.0,0,-1,"","","no drug","We have removed nothing!",0,damage_icon_types:-1,PRIO_RENDER_NONE, kRenderNormal,0},

	
	{-1.0,1,-1,"","","cyanide","We have removed nothing! You should be dead...",0,damage_icon_types:-1,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,0},
	
	{1.0,20,-1,"task_cycle","uneffect_task_generic","glowstick juice","Removed ur glow bro!",-1,damage_icon_types:-1,PRIO_RENDER_DELETE_INVISIBILITY, kRenderNormal,16},
	
	{0.5,30,-1,"poison_task","uneffect_task_generic","poison","Removed ur poisan!",1,DMG_ICON_POISON,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16},
	
	{0.5,40,-1,"task_cycle","uneffect_task_generic","stunner","Removed ur stun bro!",1,DMG_ICON_DROWN,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16},
	
	{1.0,50,-1,"radioactive_task","","uranium","Removed ur chernobyl!",1,damage_icon_types:-1,PRIO_RENDER_DELETE_INVISIBILITY, kRenderNormal,0},
	
	{1.0,60,-1,"morphine_task","uneffect_task_generic","morphine","Removed ur heals!",1,DMG_ICON_HEALTH,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16},
	
	{1.0,71,-1,"weed_task","unweed_task","weed","Removed ur weed!",0,DMG_ICON_LONGJUMP,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16},
	
	{1.0,79,-1,"cocaine_task","uncocaine_task","cocaine","Removed ur 80s!",1,DMG_ICON_POISON,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal},
	
	{0.5,85,-1,"blind_task","uneffect_task_generic","blindness","Removed ur blindess!",0,damage_icon_types:-1,PRIO_RENDER_DELETE_INVISIBILITY, kRenderNormal,255},
	
	{0.5,90,-1,"task_cycle","uneffect_task_generic","metylphenidate","Removed ur college pills!",0,DMG_ICON_SHOCK,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16},
	
	{0.5,95,-1,"task_cycle","uneffect_task_generic","bath salts","Removed ur spicy college pills!",0,DMG_ICON_ARMOR,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16},

	{0.5,100,-1,"lsd_task","","LSD","Removed ur hippie makeout candy!",0,DMG_ICON_HEALTH,PRIO_RENDER_EFFECT_ACTIVE, kRenderNormal,16}

}

new Float:myeloma_doenca_cancro_morte_demonio_recoil_vector[SH_MAXSLOTS+1][3]

new dmg_source_name_short_poison_vuln[SAFE_BUFFER_SIZE+1]="poison_vuln"
new dmg_source_name_log_poison_vuln[SAFE_BUFFER_SIZE+1]="poison_vuln"
new custom_dmg_id_poison_vuln

new dmg_source_name_short_crackhead_rage[SAFE_BUFFER_SIZE+1]="crackhead_rage"
new dmg_source_name_log_crackhead_rage[SAFE_BUFFER_SIZE+1]="crackhead_rage"
new custom_dmg_id_crackhead_rage

new dmg_source_name_short_cyanide[SAFE_BUFFER_SIZE+1]="cyanide"
new dmg_source_name_log_cyanide[SAFE_BUFFER_SIZE+1]="cyanide"
new custom_dmg_id_cyanide

new generic_dmg_poison_id = -1

public plugin_init(){


register_plugin(PLUGIN, VERSION, AUTHOR);

register_ham_for_weapon_bitsum(Ham_Weapon_PrimaryAttack,NO_RECOIL_WEAPONS_BITSUM,"Ham_Weapon_PrimaryAttack_Post",1, true, false)

register_ham_hook_multiple(Ham_TraceAttack,
					full_entity_array_for_trace_attack,
					length_of_trace_attack_entity_array,
					"make_tracer",
					1,
					true)

register_ham_for_weapon_bitsum(Ham_Weapon_PrimaryAttack,NO_RECOIL_WEAPONS_BITSUM,"Ham_Weapon_PrimaryAttack_Pre",_, true, false)



register_ham_for_weapon_bitsum(Ham_Weapon_Reload,FAST_RELOAD_BITSUM,"fw_Weapon_Reload_Post",1, true, false)


for(new fx_id:i=GLOW;i<fx_id;i++){
	
	if(strlen(fx_task_parameters[i][fx_task_apply_func_name])){
		fx_task_parameters[i][fx_task_apply_id]=allocate_typed_task_id(player_task)
	}
}

custom_dmg_id_poison_vuln=sh_log_custom_damage_source(-1,
				dmg_source_name_short_poison_vuln,
				dmg_source_name_log_poison_vuln,
				0)

custom_dmg_id_crackhead_rage=sh_log_custom_damage_source(-1,
				dmg_source_name_short_crackhead_rage,
				dmg_source_name_log_crackhead_rage,
				0)
				
custom_dmg_id_cyanide=sh_log_custom_damage_source(-1,
				dmg_source_name_short_cyanide,
				dmg_source_name_log_cyanide,
				0)


RegisterHam(Ham_TakeDamage, "player", "fx_damage",1,true)

RegisterHam(Ham_TakeDamage, "player", "Player_TakeDamage_Pre", _,true) 
RegisterHam(Ham_TakeDamage, "player", "Player_TakeDamage_Post", 1,true)

register_event("CurWeapon", "weaponChange", "be", "1=1")

}
public plugin_cfg(){
	generic_dmg_poison_id = get_weapon_id_for_generic_dmg_source(SH_NEW_DMG_DRUG_POISON)
}
public plugin_natives(){


	register_native("sh_effect_user","_sh_effect_user");
	register_native("sh_gen_effect","_get_fx_num");
	register_native("sh_effect_user_direct","_sh_effect_user_direct");
	register_native("sh_uneffect_user","_sh_uneffect_user");
	register_native("sh_get_fx_color_name","_sh_get_fx_color_name");
}
public plugin_precache(){

	engfunc(EngFunc_PrecacheSound,PIERCE_WOUND_SFX)

}


public fw_Weapon_Reload_Post(iEnt)
{
	
	if(pev_valid(iEnt)!=2){
		return HAM_IGNORED
	}
	static id; id = get_pdata_cbase(iEnt, m_pPlayer, XO_WEAPON)
	if(!is_user_alive(id)){
		return HAM_IGNORED
	}
	if (!sh_is_active()||(fx_id:(sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM))!=COCAINE)){
		return HAM_IGNORED
	}
	static my_weapon_ids:weapon_class_id; weapon_class_id = my_weapon_ids:get_pdata_int(iEnt, m_iId, XO_WEAPON)
	
	
	do_fast_reload(id,iEnt,weapon_class_id,COCAINE_RELOAD_RATE_MULT)
	
	return HAM_HANDLED
}


public fx_damage(id, idinflictor, attacker, Float:damage, damagebits)
{
	if(damage <= 0.0){

		return HAM_IGNORED
	}
	if ( !sh_is_active() || !is_user_alive(id) || !is_user_connected(attacker)) return HAM_IGNORED


	new return_result= HAM_IGNORED

	new my_hitpoint_enum:the_hitpoint = my_hitpoint_enum:get_pdata_int(id, m_iLastHitGroup, XO_PLAYER)

	pev(id, pev_dmg_take, damage)

	
	static fx_id:fx_num_att,
		fx_id:fx_num_vic
	fx_num_att = fx_id:(sh_get_id_custom_weapon_ammo_ammount(attacker, SH_YAKUI_PILLGATLING_FX_NUM));
	fx_num_vic = fx_id:(sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM));
	switch (fx_num_att){
		case POISON:{
			new Float:extraDamage = damage * POISON_DMG_MULT - damage
			if (floatround(extraDamage)>0){
				
				sh_extra_damage(id, attacker, floatround(extraDamage),
							the_hitpoint,
							_,_,_,_,_,
							SH_NEW_DMG_DRUG_POISON,
							custom_dmg_id_crackhead_rage)
			}	
		}
		case METYLPHENIDATE:{
			new gained_xp= floatround(FOCUS_XPMULT*damage);
			new current_xp= sh_get_user_xp(attacker)
			new new_xp= gained_xp+ current_xp;
			sh_set_user_xp(attacker,new_xp);
		}
	}
	switch(fx_num_vic){

		case POISON:{
			new Float:extraDamage = damage * POISON_DMG_MULT - damage
			extraDamage*=((sh_get_id_bit(id,SH_IS_BLEEDING)?2.0:1.0)*(sh_get_id_bit(id,SH_IS_FROZEN)?0.5:1.0))
			if (floatround(extraDamage)>0){
		
				sh_extra_damage(id, attacker, floatround(extraDamage),
							the_hitpoint,
							_,_,_,_,_,
							SH_NEW_DMG_DRUG_POISON,
							custom_dmg_id_poison_vuln)
			}	
		}
	}
	return return_result
}

public dmg_fwd_ret_id:sh_extra_damage_fwd_pre(&victim,
							&attacker,
							&damage,
							&my_hitpoint_enum:bodypart,
							&sh_damage_mode:dmgMode,
							&sh_extra_damage_flags:sh_extra_dmg_flags,
							const Float:dmgOrigin[3],
							&Float:punch_angle_multiplier,
							&dmg_type,
							const sh_thrash_brat_dmg_type:new_dmg_type,const custom_weapon_id,
							&bool:values_should_change){
	
	if(damage <= 0){
            
		return DMG_FWD_PASS
	}

	if (!sh_is_active() || !is_user_alive(victim) || !is_user_connected(attacker)) return DMG_FWD_PASS

	static fx_id:fx_num_att,
		fx_id:fx_num_vic,
				gained_xp,
				current_xp,
				new_xp,
				Float:extraDamage,
				Float:newDamage;
				
	fx_num_att = fx_id:(sh_get_id_custom_weapon_ammo_ammount(attacker, SH_YAKUI_PILLGATLING_FX_NUM));
	fx_num_vic = fx_id:(sh_get_id_custom_weapon_ammo_ammount(victim, SH_YAKUI_PILLGATLING_FX_NUM));

	switch (fx_num_att){
		case POISON:{
			extraDamage = float(damage) * POISON_DMG_MULT
			if (floatround(extraDamage)>0){
				damage+=floatround(extraDamage)
				values_should_change = true
			}	
		}
		case METYLPHENIDATE:{

			gained_xp = floatround(FOCUS_XPMULT*damage);
			current_xp = sh_get_user_xp(attacker)
			new_xp = gained_xp+ current_xp;
			sh_set_user_xp(attacker,new_xp);
		}
	}
	switch (fx_num_vic){
		case MORPHINE:{
			newDamage = float(damage) - (MORPHINE_DMG_TANK * float(damage))
			
			damage= max(0, floatround(newDamage))

			values_should_change = true
		}
	}
	return DMG_FWD_PASS
}


//----------------------------------------------------------------------------------------------
public Ham_Weapon_PrimaryAttack_Pre(weapon_ent)
{
	if(pev_valid(weapon_ent)!=2){

		return HAM_IGNORED;
	}
	if ( !sh_is_active() ){
		return HAM_IGNORED
	}
	static owner; owner = get_pdata_cbase(weapon_ent,m_pPlayer,XO_WEAPON)
	if(!is_user_alive(owner)){
		return HAM_IGNORED
	}

	static my_weapon_ids:weapon_class_id; weapon_class_id = my_weapon_ids:get_pdata_int(weapon_ent, m_iId, XO_WEAPON)
	
	
	static fx_id:fx_num_of_owner;
	fx_num_of_owner = fx_id:(sh_get_id_custom_weapon_ammo_ammount(owner, SH_YAKUI_PILLGATLING_FX_NUM));
	switch(fx_num_of_owner){
		case METYLPHENIDATE:{

			entity_get_vector(owner, EV_VEC_punchangle,myeloma_doenca_cancro_morte_demonio_recoil_vector[owner])
		}
		case COCAINE:{
			
			return do_fast_shot(weapon_ent,weapon_class_id,COCAINE_FIRE_RATE_MULT,false,sh_get_player_has_hero_projectile_weapon(owner, weapon_class_id))
		}
		
		
	}
	return HAM_IGNORED
}
//----------------------------------------------------------------------------------------------
public Ham_Weapon_PrimaryAttack_Post(weapon_ent)
{
	if(pev_valid(weapon_ent)!=2){

		return
	}
	if ( !sh_is_active() ){
		return
	}
	static owner; owner = get_pdata_cbase(weapon_ent,m_pPlayer,XO_WEAPON)
	if(!is_user_alive(owner)){
		return
	}

	
	static iClip; iClip= get_pdata_int(weapon_ent,m_iClip,XO_WEAPON)
	
	if(iClip<=0){

		return

	}
	
	static fx_id:fx_num_of_owner;
	fx_num_of_owner = fx_id:(sh_get_id_custom_weapon_ammo_ammount(owner, SH_YAKUI_PILLGATLING_FX_NUM));

	switch(fx_num_of_owner){
		case METYLPHENIDATE:{

			static Float:Push[3]
			entity_get_vector(owner, EV_VEC_punchangle, Push)

			sub_3d_vectors(Push, myeloma_doenca_cancro_morte_demonio_recoil_vector[owner], Push)
			
			multiply_3d_vector_by_scalar(Push, METYLPHENIDATE_RECOIL_COEFF, Push)
			add_3d_vectors(Push, myeloma_doenca_cancro_morte_demonio_recoil_vector[owner], Push)
			entity_set_vector(owner, EV_VEC_punchangle, Push)
		
		}
	}
}

public make_tracer(Victim, Attacker, Float:Damage, Float:Direction[3], Ptr, DamageBits)
{
	
	if(!sh_is_active() ||  !is_user_alive(Attacker)){
		return
	}
	static fx_id:fx_num_of_owner;
	fx_num_of_owner = fx_id:(sh_get_id_custom_weapon_ammo_ammount(Attacker, SH_YAKUI_PILLGATLING_FX_NUM));
	
	static Float:flEnd[3]
		
	get_tr2(Ptr, TR_vecEndPos, flEnd)	

	generic_weapon_tracer_logic(Attacker,flEnd,((fx_num_of_owner==POISON)||(fx_num_of_owner==COCAINE)),
				-1,
				-1,
				(fx_num_of_owner==POISON)?
				(sh_custom_color:{GREEN,GREEN,GREEN}):
				(sh_custom_color:{PINK,PINK,PINK}))
}
public Player_TakeDamage_Post(id, idinflictor, idattacker, Float:damage, damagebits)
{
	if ( !sh_is_active() || !is_user_alive(id)){
		return
	}
	static fx_id:fx_num;
	fx_num = fx_id:sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM);

	switch(fx_num){

		case BATH:{

			set_pdata_float(id, fPainShock, 1.0, XO_PLAYER)
		}


	}
} 
public Player_TakeDamage_Pre(id, idinflictor, idattacker, Float:damage, damagebits)
{
	if ( !sh_is_active() || !is_user_alive(id)){
		return HAM_IGNORED
	}

	static fx_id:fx_num;
	fx_num = fx_id:(sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM));

	switch(fx_num){

		case MORPHINE:{

			SetHamParamFloat(4,damage - (damage*MORPHINE_DMG_TANK))
			return HAM_HANDLED
		}

	}
	return HAM_IGNORED
}


public _sh_get_fx_color_name(iPlugins,iParams){
	
	new fx_id:fx_num=fx_id:get_param(1)
	set_array(2,LineColors[FX_COLOR_OFFSET(fx_num)],3)
	set_array(3,fx_task_parameters[fx_num][fx_name],128)
	


}
fx_task_user(id,attacker,Float:the_time,fx_id:fx_num){
	if ( !sh_is_active() ||!is_user_alive(id)) return
	static any:array[3]
	array[0] = fx_num
	array[1] = attacker
	array[2] = floatround(floatdiv(the_time,fx_task_parameters[fx_num][fx_task_period]))
	new strlen_of_init_task_func_name=strlen(fx_task_parameters[fx_num][fx_task_apply_func_name])
	
	if(strlen_of_init_task_func_name>0){
		
		set_render_with_color_const(id,FX_COLOR_OFFSET(fx_num),_,
					fx_task_parameters[fx_num][render_ammount],_,
					fx_task_parameters[fx_num][fx_task_will_glow_user_screen],_,fx_task_parameters[fx_num][fx_task_period],0,_,
					fx_task_parameters[fx_num][render_mode],
					fx_task_parameters[fx_num][effect_render_priority])
		
	
		callfunc_begin_i(get_func_id(fx_task_parameters[fx_num][fx_task_apply_func_name]))
		callfunc_push_array(array,sizeof(array))
		callfunc_push_int(id+fx_task_parameters[fx_num][fx_task_apply_id])
		callfunc_end()
	}
}
public task_cycle(any:array[3],id){


	id-=fx_task_parameters[array[0]][fx_task_apply_id]



	if((array[2]>0)&&is_user_alive(id)&&sh_is_inround()&&(get_id_fx_num(id)==fx_id:array[0])){

		set_render_with_color_const(id,FX_COLOR_OFFSET(fx_id:array[0]),_,
						fx_task_parameters[fx_id:array[0]][render_ammount],_,fx_task_parameters[fx_id:array[0]][fx_task_will_glow_user_screen],_,
						fx_task_parameters[fx_id:array[0]][fx_task_period],0,_,
						fx_task_parameters[fx_id:array[0]][render_mode],
						fx_task_parameters[fx_id:array[0]][effect_render_priority])
		
		
		if(((fx_task_parameters[fx_id:array[0]][fx_task_status_icon])>=enum_zero)){
			
			set_damage_icon(id,dmg_icon_sfx_show,fx_task_parameters[fx_id:array[0]][fx_task_status_icon],LineColors[FX_COLOR_OFFSET(fx_id:array[0])],
					fx_task_parameters[fx_id:array[0]][fx_task_period])
		}
		
		array[2]--
		set_task(fx_task_parameters[fx_id:array[0]][fx_task_period],
						fx_task_parameters[fx_id:array[0]][fx_task_apply_func_name],
						id+fx_task_parameters[fx_id:array[0]][fx_task_apply_id],
						array,
						sizeof(array))

	}
	else if(strlen(fx_task_parameters[fx_id:array[0]][fx_task_remove_func_name])){
		
		callfunc_begin_i(get_func_id(fx_task_parameters[fx_id:array[0]][fx_task_remove_func_name]))
		callfunc_push_array(array,1)
		callfunc_push_int(id)
		callfunc_end()
	}
}
public _get_fx_num(iPlugin,iParams){


	return get_fx_num_aux()

}

fx_id:get_fx_num_aux(){


	new chance=generate_int(0,(fx_task_parameters[fx_id-fx_id:1][fx_rarity_weight]))

	for(new fx_id:i=KILL;i<fx_id;i++){
		new compared=fx_task_parameters[i][fx_rarity_weight];
		if(chance<compared){

			return i;
		}

	}
	return FX_ID_NONE

}
public fx_id:_sh_effect_user_direct(iPlugin,iParams){

	new user=get_param(1)
	new attacker=get_param(2)
	new Float:the_time = floatmax(0.0,get_param_f(3))
	new heroID=get_param(4)
	new fx_id:fx_num=fx_id:get_param(5)

	return sh_effect_user_direct_aux(user,attacker,the_time,heroID,fx_num)




}
fx_id:sh_effect_user_direct_aux(user,attacker,Float:the_time,heroID,fx_id:fx_num){

	if(fx_num==KILL){

		if(user==attacker){
			static attacker_name[128]
			get_user_name(attacker,attacker_name,127)
			sh_chat_message(0,heroID,"%s: Dont worry guys! Momma Yakui has everything under control... what doesnt kill me can only... *thud*",attacker_name)
		
		}
		kill_user(user,attacker)

	}
	else if(fx_num){
		
		sh_set_id_custom_weapon_ammo_ammount(user, SH_YAKUI_PILLGATLING_FX_NUM,fx_num);
		fx_task_user(user,attacker, the_time,fx_id:fx_num)
		switch(fx_num){
			case STUN:{
				
				stun_user(user, the_time)
			
			}
			case COCAINE:{
				
				sh_bleed_user(user,attacker,BLEED_MINI,heroID,0)
			
			}


		}
	}

	return fx_num;




}
public fx_id:_sh_effect_user(iPlugin,iParams){

	new fx_id:fx_num=get_fx_num_aux()
	new user=get_param(1)
	new attacker=get_param(2)
	new Float:the_time = get_param_f(3)
	new heroID=get_param(4)
	return sh_effect_user_direct_aux(user,attacker,the_time,heroID,fx_num)
	




}



public _sh_uneffect_user(iPlugin,iParams){

	static user
	user = get_param(1)

	uneffect_user_particle_of_primitive(user)




}

uneffect_user_particle_of_primitive(id){


	static fx_id:the_fx;
	
	the_fx = get_id_fx_num(id)

	if(FX_ID_IS_APPLIABLE(the_fx)){
		uneffect_user_primitive(id)
	}
	
}
kill_user(id,attacker){
	
	
	if ( !sh_is_active() ||!is_user_alive(id)) return
	sh_screen_fade(id, 0.1, 0.9,
						LineColors[FX_COLOR_OFFSET(KILL)][0],
						LineColors[FX_COLOR_OFFSET(KILL)][1],
						LineColors[FX_COLOR_OFFSET(KILL)][2], 50)

	sh_extra_damage(id,attacker,1,
				_,
				SH_DMG_KILL,
				_,_,_,_,
				SH_NEW_DMG_DRUG_POISON,
				custom_dmg_id_cyanide)

	sh_set_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM);


}

stun_user(id,Float:the_time){

	
	if ( !sh_is_active() ||!is_user_alive(id)||!sh_is_inround()||sh_is_freezetime()) return
	set_render_with_color_const(id, FX_COLOR_OFFSET(STUN),_,
					fx_task_parameters[STUN][render_ammount],
					_,
					fx_task_parameters[STUN][fx_task_will_glow_user_screen],_,
					the_time,0,_,
					fx_task_parameters[STUN][render_mode],
					fx_task_parameters[STUN][effect_render_priority])

	sh_set_stun(id, the_time, STUN_SPEED)
	sh_screen_shake(id, 16.0, the_time, 2.0)



}
public blind_task(any:array[3],id){
	id-=fx_task_parameters[array[0]][fx_task_apply_id]
	if ( !sh_is_active() ||!is_user_alive(id)) return
	set_render_with_color_const(id,FX_COLOR_OFFSET(array[0]),0,_,
				255,1,_,
				fx_task_parameters[BLIND][fx_task_period],
				0,_,
				fx_task_parameters[BLIND][render_mode],
				fx_task_parameters[BLIND][effect_render_priority])
	
	
	task_cycle(array,id+fx_task_parameters[array[0]][fx_task_apply_id])
}

public poison_task(any:array[3],id){
	id-=fx_task_parameters[array[0]][fx_task_apply_id]

	if ( !sh_is_active() ||!is_user_alive(id)||!is_user_connected(array[1])) return
	if(sh_extra_damage(id,array[1],floatround(float(get_user_health(id))*
							(POISON_DAMAGE_PCT*(((sh_get_id_bit(id,SH_IS_BLEEDING)?2.0:1.0)*(sh_get_id_bit(id,SH_IS_FROZEN)?0.5:1.0))))),
							_,_,_,_,_,_,
							SH_NEW_DMG_DRUG_POISON,
							generic_dmg_poison_id)>enum_zero){
	
		sh_set_stun(id,0.33,140.0)
		emit_sound(id, CHAN_STATIC, PIERCE_WOUND_SFX, 1.0, ATTN_NORM, 0, PITCH_NORM)
	}
	
	task_cycle(array,id+fx_task_parameters[array[0]][fx_task_apply_id])
	
}

public radioactive_task(array[3],id){
	id-=fx_task_parameters[fx_id:array[0]][fx_task_apply_id]
	new attacker=array[1]
	track_user(id,attacker,
						1,
						RADIOACTIVE_DAMAGE_HEALTH_PCT,
						fx_task_parameters[fx_id:array[0]][fx_task_period],
						float(array[2]) * fx_task_parameters[fx_id:array[0]][fx_task_period],
						FX_COLOR_OFFSET(fx_id:array[0]),true)
}
public lsd_task(array[3],id){
	id-=fx_task_parameters[fx_id:array[0]][fx_task_apply_id]
	new attacker=array[1]
	sh_hallucinate_user(id,attacker,
						float(array[2]) * fx_task_parameters[fx_id:array[0]][fx_task_period],
						LSD_DEGEN_DMG_PCT,-1)
}
public morphine_task(any:array[3],id){
	id-=fx_task_parameters[array[0]][fx_task_apply_id]
	if ( !sh_is_active() ||!is_user_alive(id)) return
	generic_heal(id,
					float(MORPHINE_HP_ADD),
					_,FX_COLOR_OFFSET(array[0]),_,_,_,0)
	
	task_cycle(array,id+fx_task_parameters[array[0]][fx_task_apply_id])
}
public weed_task(any:array[3],id){
	id-=fx_task_parameters[array[0]][fx_task_apply_id]
	if ( !sh_is_active() ||!is_user_alive(id)) return
	set_user_gravity(id,WEED_GRAVITY)
	task_cycle(array,id+fx_task_parameters[array[0]][fx_task_apply_id])
}
public cocaine_task(any:array[3],id){
	id-=fx_task_parameters[array[0]][fx_task_apply_id]
	if ( !sh_is_active() ||!is_user_alive(id)) return
	set_user_maxspeed_controlled(id,COCAINE_SPEED,false,true)
	task_cycle(array,id+fx_task_parameters[array[0]][fx_task_apply_id])
}

public uneffect_task_generic(array[3],id){

	uneffect_user_primitive(id)
}


public unweed_task(array[3],id){
	uneffect_task_generic(array,id)
	sh_reset_min_gravity(id)

}
public uncocaine_task(array[3],id){
	uneffect_task_generic(array,id)
	sh_reset_max_speed(id)

}




uneffect_user_primitive(id){
	if ( !sh_is_active() ||!is_user_connected(id)) return
	
	static fx_id:the_fx_id;
	
	the_fx_id = fx_id:sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM);
	
	remove_glow_user(id,fx_task_parameters[the_fx_id][effect_render_priority],
				fx_task_parameters[the_fx_id][render_ammount],
				fx_task_parameters[the_fx_id][render_mode]);
	
	static bool:will_remove_task;


	will_remove_task =
				bool:task_exists(id+fx_task_parameters[the_fx_id][fx_task_apply_id])

	if(will_remove_task){
		
		remove_task(id+fx_task_parameters[the_fx_id][fx_task_apply_id])
	}
	sh_set_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM);
	

}

public sh_client_death(id)
{
	if(is_user_connected(id)&&sh_is_active()){
		
		
		uneffect_user_particle_of_primitive(id)
	}
	
}
public sh_client_spawn(id)
{
	if(is_user_connected(id)&&sh_is_active()){
		
		uneffect_user_particle_of_primitive(id)
	}
	
}
//----------------------------------------------------------------------------------------------

public weaponChange(id)
{
	if ( (fx_id:sh_get_id_custom_weapon_ammo_ammount(id, SH_YAKUI_PILLGATLING_FX_NUM)!=COCAINE)||!sh_is_active()) return

	static wpnid;
	
	wpnid = read_data(2)

	if ( g_last_weapon[id] != wpnid ) {
		
		set_user_maxspeed_controlled(id,COCAINE_SPEED,false,true)
	}
	g_last_weapon[id]=wpnid;
}