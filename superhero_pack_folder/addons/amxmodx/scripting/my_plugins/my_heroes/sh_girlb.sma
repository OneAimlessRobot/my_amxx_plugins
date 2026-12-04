#define I_WANT_QUICK_CHECKS
#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#include "girlb_includes/girlb_get_set.inc"
#include "girlb_includes/girlb_ice_glob_funcs.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "../my_include/my_author_header.inc"
#include "freeze_fx/freeze_fx.inc"
#include "custom_grenades/custom_grenades.inc"

// GLOBAL VARIABLES

#define gHeroName "Girl B"
new girlb_held_down_mask = 0
new girlb_projectile_ammo_pcvar,
    girlb_projectile_cluster_pcvar,
    girlb_projectile_fire_period_pcvar,
    girlb_projectile_cluster_fire_period_pcvar,
    girlb_fast_regen_threshold_ammo_frac_pcvar,
    girlb_fast_regen_period_frac_pcvar,
    girlb_regen_period_pcvar

new SHOOT_GLOB_TASKID
new REGEN_GLOB_TASKID

new const DEBUG = 0
//----------------------------------------------------------------------------------------------
public plugin_init()
{
    // Plugin Info
    register_plugin("SUPERHERO GirlB","1.0",AUTHOR)

    create_cvar("girlb_level", "29" )
    girlb_projectile_ammo_pcvar = create_cvar("girlb_projectile_ammo","30")
    girlb_projectile_cluster_pcvar = create_cvar("girlb_projectile_cluster","3")
    girlb_projectile_fire_period_pcvar = create_cvar("girlb_projectile_fire_period","1.5")
    girlb_projectile_cluster_fire_period_pcvar = create_cvar("girlb_projectile_cluster_fire_period","0.1")
    girlb_fast_regen_threshold_ammo_frac_pcvar = create_cvar("girlb_fast_regen_threshold_ammo_frac","0.5")
    girlb_fast_regen_period_frac_pcvar = create_cvar("girlb_fast_regen_period_frac","0.5")
    girlb_regen_period_pcvar = create_cvar("girlb_regen_period","1.0")

    // FIRE THE EVENT TO CREATE THIS SUPERHERO!
    gHeroID=shCreateHero(gHeroName, "Ice skater!!", "Fire projectiles to freeze enemies! Skate on ice in the ground where they land (JUMP+FORWARD)!", true, "girlb_level" )

    SHOOT_GLOB_TASKID=allocate_typed_task_id(player_task)
    REGEN_GLOB_TASKID=allocate_typed_task_id(player_task)
}
public plugin_natives(){
	
	
	register_native("girlb_get_hero_id","_girlb_get_hero_id");
	
	
}


public _girlb_get_hero_id(iPlugin,iParams){
	return gHeroID
}
//appropriate checks assumed

intitialize_girlb(id){

    if(!is_user_alive(id)) return

    if ( sh_get_user_has_hero(id,gHeroID) ) {
        

        sh_set_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER, cvar_val(num,girlb_projectile_ammo_pcvar))

        set_task(cvar_val(float, girlb_regen_period_pcvar),
                    "regen_glob_task",id+REGEN_GLOB_TASKID)
        give_custom_grenades(id,GREN_FREEZE,2)

    }
}
//----------------------------------------------------------------------------------------------
public sh_round_start()
{      
    if(!sh_is_active()){
        
        return

    }

    for(new id=1;id<sh_maxplayers()+1;id++){
        
        intitialize_girlb(id)
        
    }
}

//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
    if(!sh_is_active()||!sh_is_inround()){
        
        return
    }
    intitialize_girlb(id)
}

//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
	if(heroID!=gHeroID) return

	if(sh_get_user_has_hero(id, gHeroID)){

        sh_set_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER, cvar_val(num,girlb_projectile_ammo_pcvar))
        
        set_task(cvar_val(float, girlb_regen_period_pcvar),
                        "regen_glob_task",id+REGEN_GLOB_TASKID)
    }
}

public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,REGEN_GLOB_TASKID,SH_MAXSLOTS)
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,REGEN_GLOB_TASKID,SH_MAXSLOTS)
	
}
//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID) ) return

switch(key)
{
	case SH_KEYDOWN: {
		girlb_kd(id)
	}
	
	case SH_KEYUP: {
		
		girlb_ku(id)
	}
}
}
//----------------------------------------------------------------------------------------------
public girlb_kd(id)
{
    if(!sh_is_active()||!sh_is_inround()||sh_is_freezetime()) return PLUGIN_HANDLED

    if ( !is_user_alive(id) ) return PLUGIN_HANDLED

    if(!sh_get_user_has_hero(id,gHeroID) ){
        return PLUGIN_HANDLED;
    }
    if(task_exists(id+SHOOT_GLOB_TASKID)){
		
		return PLUGIN_HANDLED
		
	}
    if(sh_get_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER)<=0){
        
        client_print(id,print_center,"You ran out of ice globs")
        sh_sound_deny(id)
        return PLUGIN_HANDLED
        
    }
    Set_BitVar(girlb_held_down_mask,id);
    new param[1]
    param[0]=cvar_val(num,girlb_projectile_cluster_pcvar)
    shoot_glob_task(param,id+SHOOT_GLOB_TASKID)
    
    return PLUGIN_HANDLED
}
//----------------------------------------------------------------------------------------------
public girlb_ku(id)
{
    if(!sh_is_active()||!sh_is_inround()||sh_is_freezetime()) return PLUGIN_HANDLED


    if ( !is_user_alive(id) ) return PLUGIN_HANDLED

    if(!sh_get_user_has_hero(id,gHeroID) ) return PLUGIN_HANDLED;

    UnSet_BitVar(girlb_held_down_mask,id);

    return PLUGIN_HANDLED
}

public regen_glob_task(id){

    if(!sh_is_active()||!sh_is_inround()) return
    
    id-=REGEN_GLOB_TASKID


    if(!sh_get_user_has_hero(id,gHeroID) ) return

    if ( !is_user_alive(id) ) return 
    
    new Float: curr_ammo_frac =  (float(sh_get_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER))/float(cvar_val(num,girlb_projectile_ammo_pcvar)))
    new Float: delay = (curr_ammo_frac<=cvar_val(float,girlb_fast_regen_threshold_ammo_frac_pcvar))?
                                   cvar_val(float, girlb_fast_regen_period_frac_pcvar)*cvar_val(float, girlb_regen_period_pcvar):
                                   cvar_val(float, girlb_regen_period_pcvar)

    if(DEBUG){

        sh_chat_message(id,gHeroID,"Before regen, you have %d globs, the max capacity is: %d",
                                                                sh_get_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER),
                                                                cvar_val(num,girlb_projectile_ammo_pcvar))
    }
    sh_inc_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER, (sh_get_id_custom_weapon_ammo_ammount(id,SH_GIRLB_GLOB_LAUNCHER)
                                                                <
                                                                cvar_val(num,girlb_projectile_ammo_pcvar))?1:0)
                                                                

    set_task(delay,"regen_glob_task",id+REGEN_GLOB_TASKID)

}
public shoot_glob_task(param[1],id){

    if(!sh_is_active()||!sh_is_inround()) return
    
    id-=SHOOT_GLOB_TASKID


    if(!sh_get_user_has_hero(id,gHeroID) ) return

    if ( !is_user_alive(id) ) return 
    
    if(Get_BitVar(girlb_held_down_mask,id)&&param[0]>0){
        param[0]--
        launch_ice_glob(id)
        set_task(cvar_val(float,girlb_projectile_cluster_fire_period_pcvar), "shoot_glob_task",
                        id+SHOOT_GLOB_TASKID,param,sizeof(param))
    }
    else if(Get_BitVar(girlb_held_down_mask,id)){

        param[0]=cvar_val(num,girlb_projectile_cluster_pcvar)
        set_task(cvar_val(float,girlb_projectile_fire_period_pcvar),"shoot_glob_task",
                        id+SHOOT_GLOB_TASKID,param,sizeof(param))
    
    }

}