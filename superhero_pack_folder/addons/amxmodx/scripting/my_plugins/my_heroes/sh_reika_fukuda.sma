#define I_WANT_QUICK_CHECKS
#define I_WANT_CONSTANTS
#define I_WANT_MISC_FUNCS
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_PDATA_ALIASES
#define I_WANT_ENTITY_VECTORS
#define I_WANT_INIT_UTILITIES
#include <amxconst>
#include <csx>
#include "../my_include/superheromod.inc"
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "../my_include/my_author_header.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt13.inc"
#include "custom_grenades/custom_grenades.inc"


#define reika_counter_successful_sfx "shmod/reika/counter_sfx.wav"
#define reika_counter_knife_blocked_sfx "shmod/reika/sword_break.wav"
#define reika_counter_equip_sfx "shmod/reika/counter_on_sound.wav"
#define reika_latch_on_sfx "shmod/pokemon_bide.wav"

// GLOBAL VARIABLES

#define gHeroName "Reika Fukuda"

new mode_change_button_pressed_mask = 0
/*
    reika_mode_blast=0,
    reika_mode_counter
*/
new mode_mask = 0
new Float:reika_stored_damage[SH_MAXSLOTS+1] = { 0.0, ...},
    Float:reika_counter_timer[SH_MAXSLOTS+1] = { 0.0, ...}

//Floats
new pcvar_reika_counter_mode_time
new pcvar_reika_post_explosion_cooldown
new pcvar_reika_post_counter_cooldown
new pcvar_reika_explosion_radius
new pcvar_reika_explosion_force
new pcvar_reika_explosion_damage
new pcvar_reika_hp
new pcvar_reika_ap
new pcvar_reika_speed
new pcvar_reika_max_melee_dmg_mult
new pcvar_reika_recharge_threshold_after_counter
new pcvar_reika_battery_saturation_value
new pcvar_reika_discharge_mult //how much damage gets multiplied before getting subtracted from battery
new pcvar_reika_charge_mult // how much damage gets multiplied before getting added into battery
new pcvar_reika_block_fraction


new const DEBUG = 0

//#define REIKA_KNIFE_ONLY


#define GLOW_PERIOD 0.33


#define DEBUG_HUD_PERIOD 0.1

#define COUNTER_COOLDOWN_MANAGER_PERIOD 1.0

new reika_glow_timer_struct[init_timer_entity_struct] 
			
			= {"reika_glow_timer","reika_latch_glow_task",GLOW_PERIOD,-1,-1},
			
	reika_debug_hud_timer_struct[init_timer_entity_struct] 

			= {"reika_hud_timer","reika_debug_hud_task",DEBUG_HUD_PERIOD,-1,-1},
			
	reika_cooldown_manager_timer_struct[init_timer_entity_struct] 

			= {"reika_cooldown_timer","reika_cooldown_manager_task",COUNTER_COOLDOWN_MANAGER_PERIOD,-1,-1}





new debug_hud_sync_obj

static const sh_custom_color:the_color_const_to_use_main = WHITE,
		sh_custom_color:the_color_const_to_use_fx = FX_NONE,
		Float:the_hud_sync_mode_fx_time = 0.0,
		Float:the_hud_sync_mode_xpos = 0.0125,
		Float:the_hud_sync_mode_ypos = 0.4,
		the_hud_sync_mode_fx_type = 0,
		the_hud_sync_mode_alpha = 255

//----------------------------------------------------------------------------------------------
public plugin_init()
{
    // Plugin Info
    register_plugin("SUPERHERO Reika Fukuda","1.0",AUTHOR)

    create_cvar("reika_level", "12" )
    pcvar_reika_post_explosion_cooldown = create_cvar("reika_post_explosion_cooldown","30.0")
    pcvar_reika_post_counter_cooldown = create_cvar("reika_post_counter_cooldown","10.0")
    pcvar_reika_explosion_radius = create_cvar("reika_explosion_radius","300.0")
    pcvar_reika_explosion_force = create_cvar("reika_explosion_force","250.0")
    pcvar_reika_explosion_damage = create_cvar("reika_explosion_damage","80.0")
    pcvar_reika_counter_mode_time = create_cvar("reika_counter_mode_time","20.0")
    pcvar_reika_battery_saturation_value = create_cvar("reika_battery_saturation_value","2000.0",_,_,true,500.0,true,5000.0)
    pcvar_reika_recharge_threshold_after_counter = create_cvar("reika_recharge_threshold_after_counter","0.0",_,_,true,0.0,true,800.0)
    pcvar_reika_discharge_mult = create_cvar("reika_discharge_mult","1.0",_,_,true,0.1,true,20.0)
    pcvar_reika_charge_mult = create_cvar("reika_charge_mult","3.0",_,_,true,0.1,true,20.0)
    pcvar_reika_block_fraction = create_cvar("reika_block_fraction", "0.76",_,_,true,0.1,true,0.99)


    pcvar_reika_max_melee_dmg_mult = create_cvar("reika_max_melee_dmg_mult","2.0",_,_,true,1.5,true,10.0)

    pcvar_reika_hp = create_cvar("reika_hp","300.0")
    pcvar_reika_ap = create_cvar("reika_ap","400.0")
    pcvar_reika_speed = create_cvar("reika_speed","400.0")



    // FIRE THE EVENT TO CREATE THIS SUPERHERO!
    gHeroID=shCreateHero(gHeroName, "Kinetic Demon!", "Release blasts or counter melee and retaliate n-fold! Switch between and trigger them with knife deployed", true, "reika_level" )
    
    sh_register_hero_with_demonic_prepackage(gHeroID,pcvar_reika_ap, pcvar_reika_hp, pcvar_reika_speed)

    sh_assign_hero_bit(gHeroID,SH_EXPLOSION_POWERS, true)
    #if defined REIKA_KNIFE_ONLY
    
        register_event("CurWeapon", "weaponChange", "be", "1=1")
    
    #endif

    RegisterHam(Ham_TakeDamage,"player","reika_counter_damage_timer_trigger",_,true)

    register_forward(FM_CmdStart, "reika_counter_switch_cmdstart_hook");

    init_monitor_entity_based_global_struct(reika_glow_timer_struct)

    init_monitor_entity_based_global_struct(reika_cooldown_manager_timer_struct)


    if(DEBUG){


        debug_hud_sync_obj = CreateHudSyncObj()


        init_monitor_entity_based_global_struct(reika_debug_hud_timer_struct)
    }

}
Float:get_reika_discharged_damage(Float:damage){


    return (damage * cvar_val(float,pcvar_reika_discharge_mult))
}
Float:get_reika_charged_damage(Float:damage){


    return (damage * cvar_val(float,pcvar_reika_charge_mult))
}
Float:get_reika_battery_space_left(id){

    return max_macro(0.0,cvar_val(float,pcvar_reika_battery_saturation_value)-reika_stored_damage[id])

}
#if defined REIKA_KNIFE_ONLY
    
//----------------------------------------------------------------------------------------------
public weaponChange(id)
{

    if(!sh_is_active()) return

    if(!sh_get_user_has_hero(id,gHeroID)) return

    if(!sh_get_id_bit(id, SH_REIKA_IS_LATCHED_ON)) return

    if(user_has_weapon(id,CSW_KNIFE)){
        
        sh_switch_weapon(id, CSW_KNIFE)

    }

}

#endif
public reika_latch_glow_task(ent_id){


    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }
    if(!sh_is_active()){

        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + GLOW_PERIOD)
        return PLUGIN_CONTINUE
    }

    static the_players[SH_MAXSLOTS], pnum, id		
    get_players(the_players, pnum, "ah")
    for (new i = 0; i < pnum; i++) {

        id = the_players[i]

        if(!sh_get_user_has_hero(id,gHeroID)) continue

        
        if(!sh_get_id_bit(id, SH_REIKA_IS_LATCHED_ON)) continue

        set_render_with_color_const(id,RED,1,INVISIBLE_MAN_GREY,_,0,_,GLOW_PERIOD,0,_,kRenderNormal,PRIO_RENDER_INFORMATIVE,gHeroID)



    }
    entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + GLOW_PERIOD)
    return PLUGIN_CONTINUE


}
public reika_cooldown_manager_task(ent_id){


    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }
    if(!sh_is_active()){

        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + COUNTER_COOLDOWN_MANAGER_PERIOD)
        return PLUGIN_CONTINUE
    }

    static the_players[SH_MAXSLOTS], pnum, id		
    get_players(the_players, pnum, "ah")
    for (new i = 0; i < pnum; i++) {

        id = the_players[i]

        if(!sh_get_user_has_hero(id,gHeroID)) continue

        if(!sh_get_id_bit(id, SH_REIKA_IS_STORING_ENERGY)) continue


        if(floatround(get_reika_battery_space_left(id))<=0){

            uncounter_user(id,false)

            continue

        }

        if((reika_counter_timer[id]<=0.0)){

            sh_chat_message(id,gHeroID,"Counter mode has ended!")

            uncounter_user(id,false)

            continue
        }

        reika_counter_timer[id] -= COUNTER_COOLDOWN_MANAGER_PERIOD


    }

    entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + COUNTER_COOLDOWN_MANAGER_PERIOD)
    return PLUGIN_CONTINUE


}
public reika_debug_hud_task(ent_id){

    if(!DEBUG){

        return PLUGIN_CONTINUE
    }
    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }
    if(!sh_is_active()){

        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + DEBUG_HUD_PERIOD)
        return PLUGIN_CONTINUE
    }

    static the_players[SH_MAXSLOTS], pnum, id		
    get_players(the_players, pnum, "ah")
    for (new i = 0; i < pnum; i++) {

        id = the_players[i]

        if(!sh_get_user_has_hero(id,gHeroID)) continue

        if(DEBUG&&!is_user_bot(id)){

            static hud_sync_msg_buff[1024]

            formatex(hud_sync_msg_buff,charsmax(hud_sync_msg_buff),
            
                    "[SH](%s)^nBattery ammount: %0.2f^nCurrent mode: %s^nIs this user Latched? %s^nIs this user storing energy? %s^nCounter timer: %0.2f^n",
                                                                        gHeroName,
                                                                        reika_stored_damage[id],
                                                                        Get_BitVar(mode_mask, id)?"Counter!":"Blast!",
                                                                        sh_get_id_bit(id, SH_REIKA_IS_LATCHED_ON)?"Yes!":"No...",
                                                                        sh_get_id_bit(id, SH_REIKA_IS_STORING_ENERGY)?"Yes!":"No...",
                                                                        reika_counter_timer[id])
            
            static the_color_for_fx[4]



            for(new i=0; i< ((sizeof the_color_for_fx)-1); i++){

                the_color_for_fx[i] = LineColors[the_color_const_to_use_fx][i]
            }
            the_color_for_fx[3] = 100


            set_hudmessage(LineColors[the_color_const_to_use_main][0],
                            LineColors[the_color_const_to_use_main][1],
                            LineColors[the_color_const_to_use_main][2],
                            the_hud_sync_mode_xpos,
                            the_hud_sync_mode_ypos,
                            the_hud_sync_mode_fx_type,
                            the_hud_sync_mode_fx_time,
                            GLOW_PERIOD,
                            _,_,_,
                            the_hud_sync_mode_alpha,
                            the_color_for_fx)

            ShowSyncHudMsg(id,debug_hud_sync_obj,"%s",hud_sync_msg_buff)


        }


    }

    entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + DEBUG_HUD_PERIOD)
    return PLUGIN_CONTINUE


}

Float:absorb_user(id, Float:damage_input, tg){

    if(!is_user_connected(id)) return -1.0

    if(!sh_get_user_has_hero(id,gHeroID)) return -1.0
    
    static Float:damage_to_absorb,
            Float:battery_left_to_fill_up,
            Float:ammount_to_actually_fill_up_battery_with = 0.0,
            Float:the_damage_we_block = 0.0
    
    the_damage_we_block = (cvar_val(float, pcvar_reika_block_fraction)*damage_input)

    battery_left_to_fill_up = max_macro(0.0,cvar_val(float,pcvar_reika_battery_saturation_value)-reika_stored_damage[id])
    
    damage_to_absorb = clamp_macro(the_damage_we_block,0.0,battery_left_to_fill_up)

    ammount_to_actually_fill_up_battery_with = clamp_macro(get_reika_charged_damage(the_damage_we_block),0.0,battery_left_to_fill_up)

    if(floatround(battery_left_to_fill_up)<=0){

        sh_chat_message(id,gHeroID,
                        "Your battery is fulll!")

        return -1.0

    }
    if(floatround(damage_to_absorb)<=0){

        sh_chat_message(id,gHeroID,
                        "Your battery is saturated at %0.2f damage! No absorption happens!",
                        reika_stored_damage[id])
        return -1.0
    }
    reika_stored_damage[id]+=ammount_to_actually_fill_up_battery_with


    sh_chat_message(id,gHeroID,
                        "You absorbed their melee strike and stored %0.2f damage!",
                        damage_to_absorb)
    
    sh_chat_message(id,gHeroID,
                        "You now have %0.2f damage stored on your battery!",

                        reika_stored_damage[id])

    sh_chat_message(id,gHeroID,
                        "You added %0.2f multiplied damage points into the battery!",
                        ammount_to_actually_fill_up_battery_with)

    emit_sound(id,CHAN_WEAPON,reika_counter_successful_sfx,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

    if(DEBUG){
        sh_chat_message(tg,gHeroID,
                            "Your melee attack got absorbed! %0.2f damage was blocked",
                            damage_to_absorb)
    }
    emit_sound(tg,CHAN_WEAPON,reika_counter_knife_blocked_sfx,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
    
    return damage_to_absorb

}

Float:reika_spend_energy_primitive(id, Float:spent){

    static Float:damage_to_actually_do,
        Float:previous_battery = 0.0,
        Float:damage_to_actually_discharge = 0.0,
        Float:raw_value = 0.0


    previous_battery = reika_stored_damage[id]
    
    raw_value = (cvar_val(float, pcvar_reika_max_melee_dmg_mult)*spent)-spent


    damage_to_actually_do = clamp_macro(raw_value,0.0,reika_stored_damage[id])
    
    damage_to_actually_discharge = clamp_macro(get_reika_discharged_damage(raw_value),0.0,reika_stored_damage[id])


    if(floatround(damage_to_actually_do)>0){

        reika_stored_damage[id]-=damage_to_actually_discharge
        
        if(reika_stored_damage[id]<=cvar_val(float, pcvar_reika_recharge_threshold_after_counter)){


            sh_assign_id_bit(id, SH_REIKA_IS_LATCHED_ON, false)

        }
        
        if(DEBUG){
            sh_chat_message(id,gHeroID,"The multiplied damage was: %0.2f",
                            (cvar_val(float, pcvar_reika_max_melee_dmg_mult)*spent))

            sh_chat_message(id,gHeroID,"The raw damage was: %0.2f",
                            spent)

            sh_chat_message(id,gHeroID,"The extra damage delivered was: %0.2f",
                            (cvar_val(float, pcvar_reika_max_melee_dmg_mult)*spent)-spent)


            sh_chat_message(id,gHeroID,"Your current battery is: %0.2f",reika_stored_damage[id])

            sh_chat_message(id,gHeroID,"You discharged %0.2f damage from battery!", damage_to_actually_discharge)

            sh_chat_message(id,gHeroID,"Your previous battery was: %0.2f",previous_battery)
        }
        return damage_to_actually_do
    }
    return -1.0

}
//----------------------------------------------------------------------------------------------
public reika_counter_switch_cmdstart_hook(id, uc_handle)
{   

    if(!sh_is_active()||sh_is_freezetime()){
		return FMRES_IGNORED
	}
    if ( !is_user_alive(id) || !sh_get_user_has_hero(id,gHeroID) ) return FMRES_IGNORED;

    if(sh_get_id_bit(id, SH_CONTROLLING_VEHICLE)) return FMRES_IGNORED

    static button;
    button= get_uc(uc_handle, UC_Buttons);
    static prev_button; prev_button = entity_get_int(id, EV_INT_oldbuttons)
    if((button & IN_ALT1)&&!(prev_button & IN_ALT1)){

        if(!Get_BitVar(mode_change_button_pressed_mask,id)){

            new wpnid=get_user_weapon(id)
            if(wpnid==CSW_KNIFE){
                Set_BitVar(mode_change_button_pressed_mask,id)
                static bool:prev_mode_value,
                            bool:new_mode_value
                
                prev_mode_value= bool:Get_BitVar(mode_mask,id)
                if(prev_mode_value){
                    
                    UnSet_BitVar(mode_mask,id)

                }
                else{

                    Set_BitVar(mode_mask,id)

                }
                new_mode_value= bool:Get_BitVar(mode_mask,id)
                sh_chat_message(id,gHeroID,"Mode changed from %s to %s!",
                                prev_mode_value?"Counter":"Blast",
                                new_mode_value?"Counter":"Blast")
            }
        }
    }
    else{

        UnSet_BitVar(mode_change_button_pressed_mask,id)
    }
    return FMRES_IGNORED;
}

prepare_counter(id){

    if(!is_user_connected(id)) return

    if(!sh_get_user_has_hero(id,gHeroID)) return

    if(!sh_get_id_bit(id, SH_REIKA_IS_STORING_ENERGY)){
        
        sh_chat_message(id,gHeroID,"Counter engaged! Absorbing melee damage for %0.2f secs!",cvar_val(float, pcvar_reika_counter_mode_time))
        emit_sound(id,CHAN_WEAPON,reika_counter_equip_sfx,VOL_NORM,ATTN_NORM,0,PITCH_NORM)
        
        sh_assign_id_bit(id, SH_REIKA_IS_STORING_ENERGY,true)

        reika_counter_timer[id] = cvar_val(float, pcvar_reika_counter_mode_time)
    
    }
    
}

public client_disconnected(id){

    uncounter_user(id)
    UnSet_BitVar(mode_change_button_pressed_mask, id);
	
}
public client_connect(id){


    uncounter_user(id)
    UnSet_BitVar(mode_change_button_pressed_mask, id);
}
uncounter_user(id, bool:delete_battery = true){

    if(!is_user_connected(id)) return
    
    reika_counter_timer[id] = 0.0
    
    sh_assign_id_bit(id,SH_REIKA_IS_STORING_ENERGY,false);
    if(delete_battery){
        reika_stored_damage[id]=0.0
        sh_assign_id_bit(id,SH_REIKA_IS_LATCHED_ON,false);
    }
}

public reika_counter_damage_timer_trigger(id, idinflictor, attacker, Float:damage, damagebits)
{
    if(damage <= 0.0){

        return HAM_IGNORED
    }


    if ( !sh_is_active() || !is_user_alive(id)||!is_user_alive(attacker)){

    return HAM_IGNORED
    }
    if(!sh_get_user_has_hero(id,gHeroID)&&!sh_get_user_has_hero(attacker,gHeroID)) return HAM_IGNORED

    if((sh_clients_are_same_team(id,attacker))||(attacker==id)) return HAM_IGNORED

    new result= HAM_IGNORED

    static weapon;
    
    weapon = get_user_weapon(attacker)
    
    if(sh_get_user_has_hero(id,gHeroID)){

        if(sh_get_id_bit(id, SH_REIKA_IS_STORING_ENERGY)){

            if(weapon==CSW_KNIFE){
                
                static Float:actual_absorption = 0.0;
                
                actual_absorption = 0.0
                
                actual_absorption = absorb_user(id, damage, attacker)
                if(floatround(actual_absorption)>0){

                    damage-=actual_absorption // keep this reduction in the code until the very end

                    SetHamParamFloat(4,damage)
                    
                    result=HAM_HANDLED
                }
            }
        }
    }


    if ( sh_get_user_has_hero(attacker,gHeroID) && (weapon==CSW_KNIFE) &&((floatround(reika_stored_damage[attacker])>0)) && sh_get_id_bit(attacker, SH_REIKA_IS_LATCHED_ON)) {
        
            static Float:damage_consumed;

            damage_consumed = reika_spend_energy_primitive(attacker, damage)
            if(floatround(damage_consumed)>0){

                SetHamParamFloat(4,damage+damage_consumed)

                result=HAM_HANDLED
            }
    }
    return result
   
}
//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{
    if(!is_user_alive(id)||!sh_is_active()){
        
        return
    }
    if ( sh_get_user_has_hero(id,gHeroID) ) {
        
        give_custom_grenades(id,GREN_CONC,5)
        
        uncounter_user(id)
        UnSet_BitVar(mode_change_button_pressed_mask, id);

    }
	
}

//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
    if(heroID!=gHeroID) return

    uncounter_user(id)
    UnSet_BitVar(mode_change_button_pressed_mask, id);

}

//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID) ) return

switch(key)
{
	case SH_KEYDOWN: {
		reika_kd(id)
	}
}
}
//----------------------------------------------------------------------------------------------
public reika_kd(id)
{
    if(!sh_is_active()||!sh_is_inround()||sh_is_freezetime()) return

    if ( !is_user_alive(id) ) return

    if(!sh_get_user_has_hero(id,gHeroID) ) return

    if(sh_get_cooldown_flag(id)){

        sh_sound_deny(id)
        return
    }
    if(get_user_weapon(id)!=CSW_KNIFE){

        sh_sound_deny(id)
        return

    }
    new bool:curr_mode = bool:Get_BitVar(mode_mask, id)
    static pcvar_to_use;
    pcvar_to_use = pcvar_reika_post_explosion_cooldown

    if(!curr_mode){
        if(!sh_get_id_bit(id, SH_REIKA_IS_LATCHED_ON)){


            sh_chat_message(id,gHeroID,"Get your battery saturated and activate counter mode before using explosions!")
            sh_sound_deny(id)
            return


        }
        if((floatround(reika_stored_damage[id])>0)&&floatround(reika_stored_damage[id])<floatround(get_reika_discharged_damage((cvar_val(float, pcvar_reika_explosion_damage))))){

            sh_chat_message(id,gHeroID,"There is not enough damage points in the battery for a full explosion!")
            sh_sound_deny(id)
            return


        }

        static Float:damage_consumed;

        damage_consumed = reika_spend_energy_primitive(id, cvar_val(float, pcvar_reika_explosion_damage))
        
        if(floatround(damage_consumed)>0){
        
            explosion(gHeroID,id,
                            cvar_val(float, pcvar_reika_explosion_radius),
                            damage_consumed,
                            cvar_val(float, pcvar_reika_explosion_force)
                            ,1,1)
            
        }
        else{
            
            sh_chat_message(id,gHeroID,"There is no damage in the battery! You can't explode")
            sh_sound_deny(id)
            return
        }
        
        pcvar_to_use = pcvar_reika_post_explosion_cooldown
    
    }
    else if(!sh_get_id_bit(id, SH_REIKA_IS_STORING_ENERGY)){
        if(sh_get_id_bit(id, SH_REIKA_IS_LATCHED_ON)){

            sh_chat_message(id,gHeroID,"You now cannot use this mode! Unload some battery first!")
            sh_sound_deny(id)
            return


        }
        if(floatround(cvar_val(float, pcvar_reika_battery_saturation_value))<=floatround(reika_stored_damage[id])){

            sh_chat_message(id,gHeroID,"Latch on!")
            sh_assign_id_bit(id, SH_REIKA_IS_LATCHED_ON, true)
            emit_sound(id,CHAN_WEAPON, reika_latch_on_sfx,VOL_NORM,ATTN_NORM,0,PITCH_NORM)

            
            #if defined REIKA_KNIFE_ONLY
            
                sh_switch_weapon(id, CSW_KNIFE)
            
            #endif

            return


        }
        prepare_counter(id)
        pcvar_to_use = pcvar_reika_post_counter_cooldown
        
    }
    else{
            
        sh_chat_message(id,gHeroID,"Counter mode is already active! Wait until it ends")
        sh_sound_deny(id)
        return


    }
    sh_set_cooldown(id,cvar_val(float, pcvar_to_use))

}
public plugin_precache(){

    engfunc(EngFunc_PrecacheSound, reika_counter_successful_sfx)
    
    engfunc(EngFunc_PrecacheSound, reika_counter_knife_blocked_sfx)
    
    engfunc(EngFunc_PrecacheSound, reika_counter_equip_sfx)
    
    engfunc(EngFunc_PrecacheSound, reika_latch_on_sfx)

}
public dmg_fwd_ret_id:sh_extra_damage_fwd_pre(&victim, &attacker, &damage,  &my_hitpoint_enum:bodypart,&sh_damage_mode:dmgMode, &sh_extra_damage_flags:sh_extra_dmg_flags, const Float:dmgOrigin[3],&dmg_type,const sh_thrash_brat_dmg_type:new_dmg_type,const custom_weapon_id, &bool:values_should_change){


    if(damage <= 0){
            
        return DMG_FWD_PASS
    }


    if ( !sh_is_active() || !is_user_alive(victim) || !is_user_alive(attacker)){

        return DMG_FWD_PASS
    }
    if(new_dmg_type==SH_NEW_DMG_IVE_STUDIED_THE_BLADE){
        if(sh_get_user_has_hero(victim,gHeroID) ){
            return DMG_FWD_BLOCK
        }
    }

    if(!sh_get_user_has_hero(victim,gHeroID)&&!sh_get_user_has_hero(attacker,gHeroID)) return DMG_FWD_PASS

    if((sh_clients_are_same_team(victim,attacker))||(attacker==victim)) return DMG_FWD_PASS

    new bool:is_melee=false;

    if(new_dmg_type!=SH_NEW_DMG_DARK_ARTS){

        if(is_valid_custom_dmg_source(custom_weapon_id)){
            is_melee = (bool:xmod_is_melee_wpn(custom_weapon_id))
        }
    }

    new dmg_fwd_ret_id:return_result = DMG_FWD_PASS

    if(sh_get_user_has_hero(victim,gHeroID)){
        
        if(sh_get_id_bit(victim, SH_REIKA_IS_STORING_ENERGY)){

            if(is_melee){
                
                static Float:absorb_result = 0.0;
                
                absorb_result = absorb_user(victim, float(damage), attacker)

                if(floatround(absorb_result)>0){

                    damage-=floatround(absorb_result)
                    values_should_change = true
                    return_result = DMG_FWD_PASS
                }
            }
        }
    }
    if(sh_get_user_has_hero(attacker,gHeroID)){


        if(is_melee &&((floatround(reika_stored_damage[attacker])>0))&& sh_get_id_bit(attacker, SH_REIKA_IS_LATCHED_ON)){

                static Float:damage_consumed;

                damage_consumed = reika_spend_energy_primitive(attacker, float(damage))
                if(floatround(damage_consumed)>0){
                    damage+=floatround(damage_consumed)
                    values_should_change = true
                    return_result = DMG_FWD_PASS
                }
            
        }
    }
    return return_result
}