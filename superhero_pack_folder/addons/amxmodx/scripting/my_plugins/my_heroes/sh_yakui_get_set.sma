#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_BASIC_MACROS
#define I_WANT_CUSTOM_COLORS

#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "special_fx_inc/sh_gatling_special_fx.inc"
#include "special_fx_inc/sh_yakui_get_set.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"



#define PLUGIN "Superhero yakui mk2 pt3"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"


new const DEBUG = 0

public plugin_init(){


register_plugin(PLUGIN, VERSION, AUTHOR);

sh_set_all_custom_weapon_ammo_ammounts(SH_YAKUI_PILLGATLING_FX_NUM)
}

public plugin_natives(){


	
	register_native( "make_effect","_make_effect")
	register_native( "sh_get_pill_color","_sh_get_pill_color")

}

public _make_effect(iPlugin,iParams){

	new vic= get_param(1)
	new attacker= get_param(2)
	new Float:the_time = get_param_f(3)
	new hero_id=get_param(4)
	new fx_id:fx_num= fx_id:get_param(5)
	new override=get_param(6)
	
	if(DEBUG){
	
		sh_chat_message(attacker,-1,"input fx id is: %d",fx_num)
	
	}

	static fx_id:true_fx_num;
	true_fx_num = ((fx_num<enum_zero)||!(FX_ID_IS_APPLIABLE(fx_num)||(fx_num==KILL)||(fx_num==FX_ID_NONE)))?sh_gen_effect():fx_num
	
	if(DEBUG){
	
		sh_chat_message(attacker,-1,"obtained fx id is: %d",true_fx_num)
	
	}

	if(!is_user_connected(vic)||!is_user_connected(attacker)){
		
		return
	}
	static fx_id:vic_fx_id;
	
	vic_fx_id = fx_id:(sh_get_id_custom_weapon_ammo_ammount(vic, SH_YAKUI_PILLGATLING_FX_NUM));
	if(FX_ID_IS_APPLIABLE(vic_fx_id)&&!override){

		return
	}
	sh_uneffect_user(vic)
	sh_effect_user_direct(vic,attacker,the_time,hero_id,true_fx_num)

}



public _sh_get_pill_color(iPlugin,iParams){
	new fx_num=get_param(1)
	new attacker=get_param(2)
	if(!is_user_connected(attacker)){
		
		return
	}	
	set_array(3,LineColors[FX_COLOR_OFFSET(fx_num)],3)




}