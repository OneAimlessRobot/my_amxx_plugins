
#define I_WANT_MISC_FUNCS
#define I_WANT_CONSTANTS
#define I_WANT_QUICK_CHECKS
#define I_WANT_MATH_FUNCS
#include "../my_include/superheromod.inc"
#include "../task_allocator_inc/task_allocator_aux_stuff.inc"
#define I_WANT_CUSTOM_COLORS
#define I_WANT_RESOURCE_ALIASES
#define I_WANT_BASIC_MACROS
#define I_WANT_PDATA_ALIASES
#define I_WANT_MATH_VECTORS
#define I_WANT_MISC_FUNCS_3
#define I_WANT_INIT_UTILITIES
#define I_WANT_ENTITY_VECTORS
#include "sh_aux_stuff/sh_aux_inc.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt1.inc"
#include "wet_fx_inc/wet_fx.inc"
#include "sequoia_inc/sequoia.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt3.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt5.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt9.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt16.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt13.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt12.inc"
#include "sh_aux_stuff/sh_aux_stuff_natives_pt11.inc"

#include "../my_include/my_author_header.inc"

#define PLUGIN_NAME "Superhero Sequoia"
#define PLUGIN_VERSION "1.0release"


#define terminal_model "models/shmod/sequoia/beam_terminal/terminal0-24.mdl"

#define SEQUOIA_START_ANGLE ((45.0))
#define SEQUOIA_BEAM_THINK_PERIOD 0.025
#define SEQUOIA_ACTIVE_TASK_TIME_PERIOD 0.08444
#define SEQUOIA_PASSIVE_TASK_TIME_PERIOD 0.333
#define SEQUOIA_SWEEP_TIME 6.0
#define SPAM_TIME 2.0
#define SPAM_PERIOD 0.1
#define SPAM_NUM_TIMES (SPAM_TIME/SPAM_PERIOD)
#define SPAM_SUBLOOP_TIMES 9
#define SPAM_LINGER 1.0

#define SEQUOIA_ANGLE_LINEAR_INC ((SEQUOIA_START_ANGLE/SEQUOIA_SWEEP_TIME)*SEQUOIA_BEAM_THINK_PERIOD)

#define SEQUOIA_BEAM_TERMINAL_ENT_CLASS "sequoia_terminal"

#define SEQUOIA_HEALTHCAP 30.0
#define SEQUOIA_HEALTHCAP_INT_VERSION 30



enum attack_phase{

    none,
    select,
    aim,
    COAGULATION,
    ANNIHILATION

}

new HYDROCVTTR_wpn_id
new dmg_source_name_short_HYDROCVTTR[SAFE_BUFFER_SIZE+1]="HYDROCVTTR"
new dmg_source_name_log_HYDROCVTTR[SAFE_BUFFER_SIZE+1]="HYDROCVTTR"

new ANNIHILATION_wpn_id
new dmg_source_name_short_ANNIHILATION[SAFE_BUFFER_SIZE+1]="ANNIHILATION"
new dmg_source_name_log_ANNIHILATION[SAFE_BUFFER_SIZE+1]="ANNIHILATION"

#define gHeroName "Sequoia"

static const DEBUG = 0

new user_is_keydown_mask = 0,
    user_is_inattack = 0,
    user_attack_ready = 0,
    user_floating_mode_on = 0,
    user_is_mouse_one = 0,
    user_is_mouse_two = 0


new const attack_phase_names[attack_phase][128]={
    "N/A",
    "Select",
    "AIM",
    "COAGULATION",
    "ANNIHILATION"

}

#define SEQUOIA_SOUND "shmod/zatana/ghostly_acknowledgement.wav"

new Float:g_sequoia_look_direction[SH_MAXSLOTS+1][3],
        g_sequoia_current_aimed_at_player[SH_MAXSLOTS+1],
        g_sequoia_spamming_left[SH_MAXSLOTS+1]

new attack_phase:g_sequoia_attack_phase[SH_MAXSLOTS+1],
    attack_phase:g_last_sequoia_attack_phase[SH_MAXSLOTS+1]

new Float:g_sequoia_damage_battery[SH_MAXSLOTS+1]
new Float:g_sequoia_damage_stamina[SH_MAXSLOTS+1]
new Float:g_sequoia_last_gravity[SH_MAXSLOTS+1]
new Float:g_sequoia_display_cooldown[SH_MAXSLOTS+1]
new Float:g_sequoia_last_max_speed[SH_MAXSLOTS+1]
new Float:g_sequoia_charging_origin[SH_MAXSLOTS+1][3]



//floats
new pcvar_sequoia_gravity,
    pcvar_sequoia_base_cooldown,
    pcvar_min_alpha,
    pcvar_max_alpha,
    pcvar_min_damage_battery,
    pcvar_max_damage_battery,
    pcvar_sweep_min_damage,
    pcvar_sweep_max_damage,
    pcvar_max_stamina,
    pcvar_stamina_persec_min,
    pcvar_stamina_persec_max,
    pcvar_min_charge_rate,
    pcvar_max_charge_rate,
    pcvar_sweep_min_radius,
    pcvar_sweep_max_radius,
    pcvar_post_attack_stun_time,
    pcvar_post_attack_stun_movespeed

    

new Sequoia_hudsync

new SEQUOIA_SPAM_TASKID = -1

#define SEQUOIA_PASSIVE_ENTITY_CLASSNAME "SABLINA_PASSIVE"
#define SEQUOIA_ACTIVE_ENTITY_CLASSNAME "SABLINA_ACTIVE"

public plugin_init(){

    register_plugin(PLUGIN_NAME, PLUGIN_VERSION, AUTHOR)

    create_cvar("sequoia_level", "14")

    pcvar_sequoia_gravity = create_cvar("sequoia_gravity", "0.25")

    pcvar_sequoia_base_cooldown = create_cvar("sequoia_base_cooldown", "10.0")

    pcvar_min_alpha = create_cvar("sequoia_min_alpha", "10.0")

    pcvar_max_alpha = create_cvar("sequoia_max_alpha", "200.0")

    pcvar_min_damage_battery = create_cvar("sequoia_min_damage_battery", "500.0")

    pcvar_max_damage_battery = create_cvar("sequoia_max_damage_battery", "2000.0")

    pcvar_min_charge_rate = create_cvar("sequoia_min_charge_rate", "500.0")

    pcvar_max_charge_rate = create_cvar("sequoia_max_charge_rate", "2000.0")

    pcvar_max_stamina = create_cvar("sequoia_max_stamina", "2000.0")

    pcvar_stamina_persec_min = create_cvar("sequoia_stamina_persec_min", "600.0")

    pcvar_stamina_persec_max = create_cvar("sequoia_stamina_persec_max", "1200.0")

    pcvar_sweep_min_damage = create_cvar("sequoia_sweep_min_damage", "50.0")

    pcvar_sweep_max_damage = create_cvar("sequoia_sweep_max_damage", "250.0")

    pcvar_sweep_min_radius = create_cvar("sequoia_sweep_mix_radius", "250.0")

    pcvar_sweep_max_radius = create_cvar("sequoia_sweep_max_radius", "700.0")

    pcvar_post_attack_stun_time = create_cvar("sequoia_post_attack_stun_time", "10.0")

    pcvar_post_attack_stun_movespeed = create_cvar("sequoia_post_attack_stun_movespeed", "100.0")

    gHeroID=shCreateHero(gHeroName, "Water probe!", "Summon HYDROCVTTR! A devastating water attack. Become ethereal as well...", true, "sequoia_level" )

    sh_register_admin_only_hero(gHeroID,ADMIN_IMMUNITY,1,
                    "Do you know what happens to very experimental, hard to explain or just overall unfinished heroes? Take a guess")

    sh_register_elemental_probe_hero(gHeroID, SEQUOIA_HEALTHCAP, pcvar_sequoia_gravity)



    sh_register_superheromod_model(gHeroID,
                                "models/player/sablina/sablina.mdl",
                                "models/player/sablina/sablina.mdl",
                                "sablina",
                                "Between heaven and hell is the sea of doubt",
                                "The waters have parted. My fate has been sealed")

                                

    register_think(SEQUOIA_BEAM_TERMINAL_ENT_CLASS,"sequoia_beam_terminal_think")

    register_custom_touchable(SEQUOIA_BEAM_TERMINAL_ENT_CLASS,"sequoia_beam_terminal_touch",player_vector,1)


    register_forward(FM_CmdStart,"fw_Sequoia_aim_button")

    init_progress_bar_msg_var()

    HYDROCVTTR_wpn_id=sh_log_custom_damage_source(
                                gHeroID,
                                dmg_source_name_short_HYDROCVTTR,
                                dmg_source_name_log_HYDROCVTTR,
                                0)

    ANNIHILATION_wpn_id=sh_log_custom_damage_source(
                                gHeroID,
                                dmg_source_name_short_ANNIHILATION,
                                dmg_source_name_log_ANNIHILATION,
                                0)



    SEQUOIA_SPAM_TASKID = allocate_typed_task_id(player_task)



    init_monitor_entity_based_global(SEQUOIA_PASSIVE_ENTITY_CLASSNAME, "sequoia_passive_loop", SEQUOIA_PASSIVE_TASK_TIME_PERIOD)




    init_monitor_entity_based_global(SEQUOIA_ACTIVE_ENTITY_CLASSNAME, "sequoia_active_loop", SEQUOIA_ACTIVE_TASK_TIME_PERIOD)


    Sequoia_hudsync = CreateHudSyncObj()
}
bool:sequoia_user_target_is_valid(id,the_player_to_evaluate){


    if(is_user_alive(the_player_to_evaluate)){
        
        if(!sh_clients_are_same_team(the_player_to_evaluate,id)&&can_see_fm(id, the_player_to_evaluate)&&(the_player_to_evaluate!=id)){

            return true
        }

    }
    return false
}
Float:get_ratio(Float:the_current, Float:the_max){

	return clamp_macro(( the_current/ the_max),0.1,0.99)

}
Float:get_user_charge_inc(owner){
    

      return  cvar_val(float, pcvar_min_charge_rate)
                                        
                                        +

                ((cvar_val(float, pcvar_max_charge_rate) - cvar_val(float, pcvar_min_charge_rate))
                    
                                    *
                    (1.0 - ( get_ratio(g_sequoia_damage_stamina[owner] ,cvar_val(float, pcvar_max_stamina)))))


}
Float:get_user_stamina_inc(owner){
    
    static Float:nontimed_charge_rate; nontimed_charge_rate = cvar_val(float, pcvar_stamina_persec_min)
                                        
                                        +

                ((cvar_val(float, pcvar_stamina_persec_max) - cvar_val(float, pcvar_stamina_persec_min))
                    
                                    *
                    (1.0 - ( get_ratio(g_sequoia_damage_stamina[owner] ,cvar_val(float, pcvar_max_stamina)))))
                    

    return nontimed_charge_rate*SEQUOIA_ACTIVE_TASK_TIME_PERIOD


}
Float:get_user_charge_dec(owner){
    

      return  cvar_val(float, pcvar_min_charge_rate)
                                        
                                        +

                ((cvar_val(float, pcvar_max_charge_rate) - cvar_val(float, pcvar_min_charge_rate))
                    
                                    *
                    get_ratio(g_sequoia_damage_stamina[owner] ,cvar_val(float, pcvar_max_stamina)))


}
Float:get_user_stamina_dec(owner){
    

    static Float:nontimed_charge_rate; nontimed_charge_rate = cvar_val(float, pcvar_stamina_persec_min)
                                        
                                        +

                ((cvar_val(float, pcvar_stamina_persec_max) - cvar_val(float, pcvar_stamina_persec_min))
                    
                                    *
                    get_ratio(g_sequoia_damage_stamina[owner] ,cvar_val(float, pcvar_max_stamina)))
                    
    return nontimed_charge_rate*SEQUOIA_ACTIVE_TASK_TIME_PERIOD


}
Float:get_user_sweep_damage(owner){
    

      return cvar_val(float, pcvar_sweep_min_damage)
                                        
                                        +

                ((cvar_val(float, pcvar_sweep_max_damage) - cvar_val(float, pcvar_sweep_min_damage))
                    
                                    *
                    get_ratio(g_sequoia_damage_battery[owner] ,cvar_val(float, pcvar_max_damage_battery)))


}


Float:get_user_sweep_radius(owner){
    

      return  cvar_val(float, pcvar_sweep_min_radius)
                                        
                                        +

                ((cvar_val(float, pcvar_sweep_max_radius) - cvar_val(float, pcvar_sweep_min_radius))
                    
                                    *
                   (1.0- get_ratio(g_sequoia_damage_battery[owner] ,cvar_val(float, pcvar_max_damage_battery))))


}
regulate_user_float(id){

    if(Get_BitVar(user_floating_mode_on,id)){

        entity_set_vector( id, EV_VEC_velocity, NULL_VECTOR )

        entity_set_origin(id,g_sequoia_charging_origin[id])

        set_user_gravity(id,0.01)

        set_user_maxspeed_controlled(id, 0.3,true, false)
        return
    }
}
remove_user_float(id){

    if(is_user_alive(id)&&Get_BitVar(user_floating_mode_on,id)){

        sh_reset_min_gravity(id)
        if(!sh_get_stun(id)){
            sh_reset_max_speed(id)
        }
        Assign_BitVar(user_floating_mode_on,id, false_for_macro)
    }
}
set_user_spam(id){

    g_sequoia_spamming_left[id]=floatround(SPAM_NUM_TIMES)
    sequoia_spam_task(id+SEQUOIA_SPAM_TASKID)
}

stop_user_spam(id){

    if(client_is_within_range(id)){
        
        if(task_exists(id+SEQUOIA_SPAM_TASKID)){
            
            g_sequoia_spamming_left[id] = 0
            remove_task(id+SEQUOIA_SPAM_TASKID)
        }

    }
}
//----------------------------------------------------------------------------------------------
public sequoia_active_loop(ent_id)
{	
    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }
    if(!sh_is_active()){

        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + SEQUOIA_ACTIVE_TASK_TIME_PERIOD)
        return PLUGIN_CONTINUE
    }
    if(sh_is_freezetime()){
        
        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + SEQUOIA_ACTIVE_TASK_TIME_PERIOD)
        return PLUGIN_CONTINUE
    }
    if(!sh_is_inround()){
        
        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + SEQUOIA_ACTIVE_TASK_TIME_PERIOD)
        return PLUGIN_CONTINUE
    }

    static the_players[SH_MAXSLOTS], pnum, id		
    get_players(the_players, pnum, "ah")
    for (new i = 0; i < pnum; i++) {
        
        id = the_players[i]

        if ( !sh_get_user_has_hero(id,gHeroID)){
            
            continue

        }

        regulate_user_float(id)

        static Float:max_charge; max_charge=  cvar_val(float, pcvar_max_damage_battery)


        static Float:stamina_inc_to_use; stamina_inc_to_use= min_macro(get_user_stamina_inc(id),cvar_val(float, pcvar_max_stamina)-g_sequoia_damage_stamina[id])


        if((g_sequoia_attack_phase[id]<COAGULATION)){
            
            if(!sh_get_stun(id)&&!Get_BitVar(user_is_inattack,id)){
                if(floatround(stamina_inc_to_use)>0){

                    g_sequoia_damage_stamina[id] += stamina_inc_to_use
                
                }
                else{
                    
                
                    Assign_BitVar(user_attack_ready,id, true_for_macro)
                
                }
            }

            if(g_sequoia_attack_phase[id]<=none){
                continue
            }
            
            if(!sequoia_user_target_is_valid(id,g_sequoia_current_aimed_at_player[id])){
                new bool:result = do_player_iteration(id);
                
                if(!result){
                    
                    g_sequoia_attack_phase[id] = none
                    continue

                }
            
            }
            point_player_towards_other_player(id,g_sequoia_current_aimed_at_player[id])
        }
        
        entity_set_vector( id, EV_VEC_angles, g_sequoia_look_direction[id] )
        entity_set_vector( id, EV_VEC_v_angle, g_sequoia_look_direction[id] )
        entity_set_int( id, EV_INT_fixangle, 1 )


        if(g_sequoia_attack_phase[id]<=select){

            continue
        }

        
        if((g_sequoia_attack_phase[id]!=COAGULATION)){
            if(g_sequoia_attack_phase[id]==ANNIHILATION){
                
                if(!Get_BitVar(user_is_inattack,id)){
                    Assign_BitVar(user_is_inattack,id,true_for_macro)
                    if(!sh_get_cooldown_flag(id)){
                        set_sequoia_user_cooldown(id)
                    }
                }
            }
            continue
        }

        if((g_sequoia_damage_battery[id]< max_charge)&&(g_sequoia_damage_stamina[id]>0.0)){


            static Float:inc_to_use; inc_to_use=  min_macro(get_user_charge_inc(id), cvar_val(float,pcvar_max_damage_battery)-g_sequoia_damage_battery[id])*SEQUOIA_ACTIVE_TASK_TIME_PERIOD
            
            
            g_sequoia_damage_battery[id] += inc_to_use
            g_sequoia_damage_stamina[id] -= min_macro(g_sequoia_damage_stamina[id],get_user_stamina_dec(id))
        
            
        }






    }
    entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + SEQUOIA_ACTIVE_TASK_TIME_PERIOD)
    return PLUGIN_CONTINUE
}

public sequoia_spam_task(taskid){

    new id = taskid - SEQUOIA_SPAM_TASKID

    if(!is_user_alive(id)||!sh_get_user_has_hero(id,gHeroID)){

        return
    }

    if(g_sequoia_spamming_left[id]<=0){

        return
    }

    for(new i = 0; i< SPAM_SUBLOOP_TIMES; i++){
        
        set_dhudmessage(LineColors[RED][0],LineColors[RED][1],LineColors[RED][2],generate_float(0.1,0.99),generate_float(0.1,0.99),
                        1,SPAM_LINGER,SPAM_LINGER,0.1,SPAM_LINGER)
                        
        show_dhudmessage(id, "%s",attack_phase_names[ANNIHILATION])

    }
    g_sequoia_spamming_left[id]--
    set_task(SPAM_PERIOD,"sequoia_spam_task",taskid)

}
public client_disconnected(id){

	task_safeguard_macro_for_player_task(id,SEQUOIA_SPAM_TASKID,SH_MAXSLOTS)
	
}
public client_connect(id){


	task_safeguard_macro_for_player_task(id,SEQUOIA_SPAM_TASKID,SH_MAXSLOTS)
	
}
//----------------------------------------------------------------------------------------------
public sequoia_passive_loop(ent_id)
{	
    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }
    if(!sh_is_active()){

        entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + SEQUOIA_PASSIVE_TASK_TIME_PERIOD)
        return PLUGIN_CONTINUE
    }
    static the_players[SH_MAXSLOTS], pnum, id
    get_players(the_players, pnum, "ah")
    for (new i = 0; i < pnum; i++) {
        
        id = the_players[i]


        static Float:the_alpha_floated = 0.0,
        the_actual_alpha = 0;
                
                
        the_alpha_floated = 0.0
        the_actual_alpha = 0

        if ( sh_get_user_has_hero(id,gHeroID)){
            
            static Float:max_stamina; max_stamina=  cvar_val(float, pcvar_max_stamina)

            the_alpha_floated = 
                            
                            cvar_val(float, pcvar_min_alpha)
                                            
                                            +

                    ((cvar_val(float, pcvar_max_alpha) - cvar_val(float, pcvar_min_alpha))
                        
                                        *
                        get_ratio(g_sequoia_damage_stamina[id] ,max_stamina))





            the_actual_alpha = floatround( the_alpha_floated, floatround_round)

            set_render_with_color_const(id,FX_NONE,1,the_actual_alpha,
                                _,0,_,
                                SEQUOIA_PASSIVE_TASK_TIME_PERIOD,0,_,kRenderTransAlpha,PRIO_RENDER_INVISIBILITY,gHeroID)


        }
        else{
            continue
        }

        static alive = 0, dead = 0;
        
        sh_get_player_counts(id,2, alive, dead)

        if((alive<=0)&&Get_BitVar(user_is_keydown_mask,id)){
            
            sh_chat_message(id,gHeroID,"No enemies were detected. Your powers have been taken away")
            reset_sequoia(id)

        }
        
        if(!is_user_bot(id)){
            static print_buff[512]
            
            if(g_sequoia_display_cooldown[id] > 0.0){
                g_sequoia_display_cooldown[id] -= min_macro(SEQUOIA_PASSIVE_TASK_TIME_PERIOD,g_sequoia_display_cooldown[id])
            }

            (DEBUG?
                    (formatex(print_buff,charsmax(print_buff),"[SH] %s info hud:^nAttack phase: %s^nCurrent cooldown: %0.2f^nCurrent charge: %0.2f^nCurrent stamina: %0.2f^nAttack ready? %s^nIn attack? %s^nFloating mode: %s^n",
                                            gHeroName,
                                            attack_phase_names[g_sequoia_attack_phase[id]],
                                            g_sequoia_display_cooldown[id],
                                            g_sequoia_damage_battery[id],
                                            g_sequoia_damage_stamina[id],
                                            Get_BitVar(user_attack_ready,id)?"Yes!":"No...",
                                            Get_BitVar(user_is_inattack,id)?"Yes!":"No...",
                                            Get_BitVar(user_floating_mode_on, id)?"Yes!":"No..."))

                                        :

                    (formatex(print_buff,charsmax(print_buff),"[SH] %s info hud:^nAttack phase: %s^nCurrent cooldown: %0.2f^nAttack ready? %s^n",
                                            gHeroName,
                                            attack_phase_names[g_sequoia_attack_phase[id]],
                                            g_sequoia_display_cooldown[id],
                                            Get_BitVar(user_attack_ready,id)?"Yes!":"No...")))


            set_hudmessage(LineColors[CHUCKY_BLUE][0],LineColors[CHUCKY_BLUE][1],LineColors[CHUCKY_BLUE][2],0.0,0.35,0,0.0,SEQUOIA_PASSIVE_TASK_TIME_PERIOD,0.0,0.0,-1,255)

            ShowSyncHudMsg(id,Sequoia_hudsync, "%s", print_buff)

            static Float:max_charge; max_charge=  cvar_val(float, pcvar_max_damage_battery)

            if((g_sequoia_attack_phase[id] ==COAGULATION) || (g_sequoia_attack_phase[id] ==ANNIHILATION)){


                client_print(id,print_center,"[SH] %s: %s charge: %0.2f",
                                gHeroName,
                                dmg_source_name_short_HYDROCVTTR,
                                (g_sequoia_damage_battery[id]/max_charge)*100.0)

            }

        }



    }
    entity_set_float(ent_id, EV_FL_nextthink, get_gametime() + SEQUOIA_PASSIVE_TASK_TIME_PERIOD)
    return PLUGIN_CONTINUE
}
public plugin_natives(){

    register_native("sequoia_get_hero_id","_sequoia_get_hero_id")

}


public _sequoia_get_hero_id(iPlugins, iParams){


    return gHeroID

}
public fw_Sequoia_aim_button(id, uc_handle)
{

    if(!sh_get_hero_ownership_bitmask_direct(gHeroID)){
        
        return FMRES_IGNORED

    }

    if(!sh_is_active()||sh_is_freezetime()){
        return FMRES_IGNORED
    }
    if (!is_user_alive(id)){
        return FMRES_IGNORED
    }

    if(!sh_get_user_has_hero(id,gHeroID)){

        return FMRES_IGNORED
    }

    static button; button = get_uc(uc_handle, UC_Buttons);
    static bool:remove_buttons_from_mask; remove_buttons_from_mask = false

    if(!Get_BitVar(user_is_keydown_mask,id)){

        return FMRES_IGNORED


    }

    static alive = 0, dead = 0;
    
    sh_get_player_counts(id,2, alive, dead)

    if(alive <=0){

        return FMRES_IGNORED

    }

    static prev_button; prev_button = entity_get_int(id, EV_INT_oldbuttons)
    static mask_to_take_off = 0 ; mask_to_take_off = 0
    if((button & IN_ATTACK) && (!(prev_button & IN_ATTACK)) && (g_sequoia_attack_phase[id]==select))
    {   
        mask_to_take_off |= (IN_ATTACK)
        remove_buttons_from_mask = true
        if(!Get_BitVar(user_is_mouse_one,id)){
            Assign_BitVar(user_is_mouse_one,id,true_for_macro)
            do_player_iteration(id)
        }
    }
    else{


        Assign_BitVar(user_is_mouse_one, id, false_for_macro)
    }
    if((button & IN_ATTACK2) && (!(prev_button & IN_ATTACK2)))
    {

        mask_to_take_off |= (IN_ATTACK2)
        remove_buttons_from_mask = true

        if(!Get_BitVar(user_is_mouse_two,id)){

            Assign_BitVar(user_is_mouse_two,id, true_for_macro)

            switch(g_sequoia_attack_phase[id]){
                case(select):{
                    if(sequoia_user_target_is_valid(id,g_sequoia_current_aimed_at_player[id])){
                        g_sequoia_attack_phase[id]=aim

                        emit_sound(id, CHAN_ITEM, SEQUOIA_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
                    }
                }
                case(aim):{



                    emit_sound(id, CHAN_ITEM,GENERIC_ENERY_BEAM_RAMPUP_SOUND, VOL_NORM, 0.0, 0, PITCH_NORM)
                    
                    g_last_sequoia_attack_phase[id]=COAGULATION

                    g_sequoia_attack_phase[id]=COAGULATION


                    sequoia_summon_beam(id)


                }
                default:{
                    
                    if(g_sequoia_damage_battery[id] >= cvar_val(float, pcvar_min_damage_battery)){
                    
                        
                        sequoia_delete_charging_sound(id)
                        g_sequoia_attack_phase[id]=ANNIHILATION
                    
                    }

                }
            }
        }
        
    }
    else{


        Assign_BitVar(user_is_mouse_two, id, false_for_macro)
    }
    if(remove_buttons_from_mask){
        
        button &= (~(mask_to_take_off))

        set_uc(uc_handle,UC_Buttons,button)
        return FMRES_SUPERCEDE
    }
    return FMRES_IGNORED
}
player_iterator_next(owner_id,curr_iter_player=-1){
	
    curr_iter_player = find_ent_by_class(curr_iter_player, "player")
    while(curr_iter_player) {

        if(is_valid_ent(curr_iter_player)){

            if(sequoia_user_target_is_valid(owner_id,curr_iter_player)){

                return curr_iter_player

            }
        }
        curr_iter_player = find_ent_by_class(curr_iter_player, "player")
    }
    return -1;
	
}

bool:do_player_iteration(id){


    g_sequoia_current_aimed_at_player[id] = player_iterator_next(id,g_sequoia_current_aimed_at_player[id])
    
    new bool:result = sequoia_user_target_is_valid(id,g_sequoia_current_aimed_at_player[id])
    if(result){
        emit_sound(id, CHAN_ITEM, GENERIC_MENU_PROMPT_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
    }
    return result
}
point_player_towards_other_player(handled_player, target_player){
    static Float:the_raw_carthesian_vector_to_store[3]

    //the output of this is a carthesian vector!
    get_entity_direction_vector_raw(handled_player,target_player, the_raw_carthesian_vector_to_store)

    //Normalize it!
    vector_norm(the_raw_carthesian_vector_to_store,the_raw_carthesian_vector_to_store)

    vector_to_angle(the_raw_carthesian_vector_to_store,g_sequoia_look_direction[handled_player])


    g_sequoia_look_direction[handled_player][0] = -g_sequoia_look_direction[handled_player][0]


}

//----------------------------------------------------------------------------------------------
public sh_hero_init(id, heroID, sh_init_mode:mode){
    if(heroID!=gHeroID) return

    reset_sequoia(id)

}

//----------------------------------------------------------------------------------------------
public sh_hero_key(id, heroID, sh_key_mode:key)
{
	if ( gHeroID != heroID ||!sh_get_user_has_hero(id,gHeroID)|| sh_is_freezetime() ||!sh_is_inround()|| !is_user_alive(id) ) return

	switch(key)
	{
		case SH_KEYDOWN: {
			sequoia_kd(id)
		}
	}
}

sequoia_delete_charging_sound(id){

	if(is_user_connected(id)){
		emit_sound(id, CHAN_ITEM, NULL_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		emit_sound(id, CHAN_ITEM, GENERIC_ENERY_BEAM_RAMPUP_SOUND, VOL_NORM, ATTN_NORM, SND_STOP, PITCH_NORM)
	}
}

public plugin_precache(){

    engfunc(EngFunc_PrecacheModel, terminal_model)

    engfunc(EngFunc_PrecacheSound, SEQUOIA_SOUND)

    engfunc(EngFunc_PrecacheSound, GENERIC_ENERY_BEAM_RAMPUP_SOUND)

    engfunc(EngFunc_PrecacheSound, GENERIC_MENU_PROMPT_SFX)

    engfunc(EngFunc_PrecacheSound, GENERIC_MENU_DISMISS_SFX)

    engfunc(EngFunc_PrecacheSound, GENERIC_MENU_DISMISS_SFX)

    engfunc(EngFunc_PrecacheSound, GENERIC_ENERY_BEAM_DRONE_SOUND_LOOP_2)

    engfunc(EngFunc_PrecacheSound, GENERIC_ENERY_BEAM_UNLEASH_SOUND)



}
sequoia_summon_beam(id){

    if(!is_user_alive(id)){
        return;
    }

    if(!sh_get_user_has_hero(id,gHeroID) ){

        return

    }

    new ent_id = create_entity("info_target")
    if (!is_valid_ent(ent_id)){
        console_print(id,"Error while creating hitter entity!^n")
        return    
    }

    entity_set_string(ent_id, EV_SZ_classname, SEQUOIA_BEAM_TERMINAL_ENT_CLASS)


        
    engfunc(EngFunc_SetModel,ent_id,terminal_model)



    glow(ent_id, 40,40,130,60,1)

    entity_set_int(ent_id, EV_INT_solid, SOLID_NOT)



    engfunc(EngFunc_SetSize,ent_id, Float:{-6.0, -6.0, -6.0},Float:{6.0, 6.0, 6.0})



    entity_set_edict(ent_id,EV_ENT_owner,id)

    static Float:owner_origin[3],
        Float:terminal_advance[3]

    entity_get_vector(id, EV_VEC_origin, owner_origin)


    my_velocity_by_aim(id,40.0,terminal_advance)

    add_3d_vectors(owner_origin,terminal_advance,owner_origin)


    entity_set_origin(ent_id, owner_origin)

    //make "touched player bitmask" be exhausted at the start!
    entity_set_int(ent_id,EV_INT_iuser1,exhausted_bitsum)

    //Has it been initialized yet?
    entity_set_int(ent_id, EV_INT_iuser2, 0)

    entity_set_int(ent_id, EV_INT_effects, EF_LIGHT)


    g_sequoia_look_direction[id][0] = SEQUOIA_START_ANGLE;

    entity_set_vector( id, EV_VEC_angles, g_sequoia_look_direction[id] )
    entity_set_vector( id, EV_VEC_v_angle, g_sequoia_look_direction[id] )
    entity_set_int( id, EV_INT_fixangle, 1 )

    entity_set_float(ent_id,EV_FL_nextthink,get_gametime()+SEQUOIA_BEAM_THINK_PERIOD)

}
public sequoia_beam_terminal_think(ent_id){


    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }
    
    static owner;

    owner= entity_get_edict(ent_id,EV_ENT_owner)

    if(!is_user_alive(owner)){
    
        suck_in_fx(ent_id,1)
        remove_entity_safe(ent_id);
        reset_sequoia(owner)
        return PLUGIN_CONTINUE
    
    
    }
    if(!sh_get_user_has_hero(owner,gHeroID) ){

        suck_in_fx(ent_id,1)
        remove_entity_safe(ent_id);
        reset_sequoia(owner)
        return PLUGIN_CONTINUE

    }

    if( (g_last_sequoia_attack_phase[owner]<COAGULATION)){



        suck_in_fx(ent_id,1)
        remove_entity_safe(ent_id);
        reset_sequoia(owner)
        return PLUGIN_CONTINUE


    }
    static Float:gametime;
    
    gametime=get_gametime()

    
    
    if( (g_last_sequoia_attack_phase[owner]==COAGULATION)){
        
        static bool:is_charged;

        is_charged = ((g_sequoia_attack_phase[owner]>COAGULATION))
        g_last_sequoia_attack_phase[owner] = g_sequoia_attack_phase[owner]
        if(is_charged){

            entity_set_float(ent_id,EV_FL_renderamt,0.0)

            entity_set_int(ent_id, EV_INT_solid, SOLID_BBOX)

            entity_set_int(ent_id, EV_INT_effects, 0)



            
        }
        else{
            
            static Float:origin_here[3]


            entity_get_vector(ent_id, EV_VEC_origin, origin_here)

            make_shockwave(origin_here,250.0,LineColors[CHUCKY_BLUE],60,10,6,255)


        }
        suck_in_fx(ent_id,is_charged)

        entity_set_float(ent_id,EV_FL_nextthink, gametime + (is_charged?12.0:1.0)*SEQUOIA_PASSIVE_TASK_TIME_PERIOD)
        return PLUGIN_CONTINUE

    }
    else if(!entity_get_int(ent_id, EV_INT_iuser2)){
        
        entity_set_int(ent_id, EV_INT_iuser2,1)

        emit_sound(owner,CHAN_ITEM,GENERIC_ENERY_BEAM_DRONE_SOUND_LOOP_2, VOL_NORM,ATTN_NONE,0, PITCH_NORM)
            
        set_user_spam(owner)
        
    }


    static Float:aim_dest_coords[3],
            Float:curr_charging_inc

    my_get_aim_origin(owner,aim_dest_coords)

    entity_set_origin(ent_id,aim_dest_coords)
    static bool:is_held; is_held= bool:((Get_BitVar(user_is_keydown_mask,owner))&&(g_sequoia_look_direction[owner][0]>=0.0)&&(floatround(g_sequoia_damage_battery[owner])>0))&&sh_is_inround();
    

    curr_charging_inc = get_user_charge_dec(owner)*(SEQUOIA_BEAM_THINK_PERIOD)

    
    static Float:the_damage,Float:dumped_battery, Float:the_radius

    the_damage = min_macro(get_user_sweep_damage(owner), g_sequoia_damage_battery[owner] )*(SEQUOIA_BEAM_THINK_PERIOD)

    the_radius = get_user_sweep_radius(owner)

    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }

    if(is_held){

        //Reset every think to allow multiple touches per player
        entity_set_int(ent_id,EV_INT_iuser1,0)
        static iorigin[3]

        FVecIVec(aim_dest_coords,iorigin)
        explode_fx(iorigin, max_macro(1,floatround(the_radius)),CHUCKY_BLUE, _,(explosion_sfx_show_shockwave))
    }
    else{
        explosion(gHeroID,ent_id,the_radius,the_damage,_,10.0,1,1,_,
                        /*(explosion_sfx_show_shockwave|explosion_sfx_show_burn_decal|explosion_sfx_show_shockwave|explosion_sfx_show_fireball),*/
                        (explosion_sfx_show_shockwave|explosion_sfx_show_fireball),
                        CHUCKY_BLUE,_,HYDROCVTTR_wpn_id,_,_,true)
        explosion_custom_entity_with_origin(owner,aim_dest_coords,the_radius,the_damage,"func_breakable",10.0,enum_zero)

        if(!is_valid_ent(ent_id)){

            return PLUGIN_CONTINUE
        }
        static entlist[33];
        new numfound = find_sphere_class(ent_id,"player",
                        the_radius,
                        entlist,
                        charsmax(entlist));

        for( new i= 0;(i< numfound);i++){

            new pid = entlist[i];
            //oh my days...
            if(pev_valid(ent_id)!=2){

                return PLUGIN_CONTINUE

            }

            if( !is_user_alive(pid) ) continue

            if( pid == owner ) continue

            if(!ExecuteHam( Ham_FVisible,ent_id,pid)){

                continue

            }
            sh_wet_user(pid,owner)
        }
    }


    
//native directed_spark(init_id, end_id,girth=10,veins=10,glowing=255,ramming_pace=8,color_constant=GREEN, life=1, make_sound=1)
    
    if(!is_valid_ent(ent_id)){

        return PLUGIN_CONTINUE
    }

    dumped_battery = entity_get_float(ent_id,EV_FL_fuser1)

    if(is_held){

        g_sequoia_look_direction[owner][0] -=  SEQUOIA_ANGLE_LINEAR_INC

        g_sequoia_damage_battery[owner] -= (curr_charging_inc)

        //lets store the damage we output before the beam ends
        entity_set_float(ent_id,EV_FL_fuser1, dumped_battery + (curr_charging_inc))

        directed_spark(ent_id, owner,160,1,255,30,CHUCKY_BLUE,1,0)
        entity_set_float(ent_id,EV_FL_nextthink, gametime + SEQUOIA_BEAM_THINK_PERIOD)
        
    }
    else{

        static Float:the_percentage,
                the_health_to_take_away;
        
        the_percentage = max_macro(0.1,(dumped_battery/cvar_val(float, pcvar_max_damage_battery)))

        the_health_to_take_away = max_macro(1, floatround(entity_get_float(owner,EV_FL_health) * clamp_macro(the_percentage, 0.2, 0.78)))

        if(DEBUG){

            sh_chat_message(owner,gHeroID,"Dumped battery: %0.2f", dumped_battery)
        }
        sh_extra_damage(owner,owner,the_health_to_take_away,
                        _,_,_,_,_,_,
                        SH_NEW_DMG_DRAIN,
                        ANNIHILATION_wpn_id)

        suck_in_fx(ent_id,1)
        remove_entity_safe(ent_id)
        reset_sequoia(owner,true,_,true)
    }
    return PLUGIN_CONTINUE;

}

public sequoia_beam_terminal_touch(Beam, Player ) {

    if(!is_valid_ent(Beam))
    {
        return PLUGIN_CONTINUE

    }

    if(!is_user_alive(Player))
    {
        return PLUGIN_CONTINUE

    }
    /*

        owner

    */

    static oid;

    oid = entity_get_edict(Beam, EV_ENT_owner)

    if(!is_user_connected(oid)){

        return PLUGIN_CONTINUE

    }


    /*

        get "touched someone" bitmask

    */
    static touched_someone;

    touched_someone = entity_get_int(Beam,EV_INT_iuser1)

    if(Get_BitVar(touched_someone,Player)){

        return FMRES_IGNORED
    }

    Set_BitVar(touched_someone,Player)
    entity_set_int(Beam,EV_INT_iuser1,touched_someone)

    static Float:the_damage

    the_damage = min_macro(get_user_sweep_damage(oid), g_sequoia_damage_battery[oid] )*(SEQUOIA_BEAM_THINK_PERIOD)


    static sh_extra_damage_result:the_extra_damage_result;
        
    the_extra_damage_result = sh_extra_damage(Player,oid,

                    max_macro(1,floatround(the_damage)),
                    _,_,_,_,_,_,
                    SH_NEW_DMG_WATER_BLAST,
                    HYDROCVTTR_wpn_id)

    if((the_extra_damage_result>enum_zero)){
                    
        sh_set_stun(Player,3.0)
        sh_wet_user(Player,oid)

    }



    return PLUGIN_CONTINUE
    
}
set_sequoia_user_cooldown(id){

    static Float:the_cooldown;

    the_cooldown = cvar_val(float, pcvar_sequoia_base_cooldown)
    sh_set_cooldown(id,the_cooldown)
    g_sequoia_display_cooldown[id] = the_cooldown

}

public sequoia_kd(id){


    if ( sh_get_cooldown_flag(id)||!Get_BitVar(user_attack_ready,id)) {
        
        if(!is_user_bot(id)){

            sh_sound_deny(id)
        }
        return
    }

    static alive = 0, dead = 0;
    
    sh_get_player_counts(id,2, alive, dead)

    if(alive <=0){

        sh_chat_message(id,gHeroID,"No enemies were detected. Nothing to do")
        return

    }

    static flags = 0; flags = entity_get_int(id, EV_INT_flags);

    if((flags & FL_INGROUND2)){

        sh_chat_message(id,gHeroID,"You must not be in the ground when using your powers!")
        return


    }
    if(!Get_BitVar(user_is_keydown_mask,id)){

        Assign_BitVar(user_floating_mode_on, id, true_for_macro);



        g_sequoia_last_gravity[id]=get_user_gravity(id)
        g_sequoia_last_max_speed[id]=get_user_maxspeed(id)
        entity_get_vector(id, EV_VEC_origin,g_sequoia_charging_origin[id])
        
        Assign_BitVar(user_is_keydown_mask,id, true_for_macro);

        Assign_BitVar(user_is_inattack,id,false_for_macro)

        g_sequoia_current_aimed_at_player[id] = -1
        g_sequoia_attack_phase[id] = select

        do_player_iteration(id)
    }
    else{

        emit_sound(id, CHAN_ITEM, GENERIC_MENU_DISMISS_SFX, VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
        reset_sequoia(id,false,true)
    }
}
clean_sequoia_slate(){

    arrayset(g_sequoia_attack_phase,none,sizeof(g_sequoia_attack_phase))
    arrayset(g_sequoia_current_aimed_at_player,-1,sizeof(g_sequoia_current_aimed_at_player))
    arrayset(g_sequoia_damage_battery,0.0,sizeof(g_sequoia_damage_battery))
    arrayset(g_sequoia_spamming_left,0,sizeof(g_sequoia_spamming_left))

    user_is_keydown_mask = 0

    user_attack_ready = 0
    
    user_is_inattack = 0
    
    user_floating_mode_on = 0

    remove_entity_name(SEQUOIA_BEAM_TERMINAL_ENT_CLASS)
}

public sh_round_new(){


    clean_sequoia_slate()

}

//----------------------------------------------------------------------------------------------
public sh_client_spawn(id)
{	
    if(sh_is_active()){
        if ( sh_get_user_has_hero(id,gHeroID) ) {
            
            g_sequoia_display_cooldown[id] = 0.0
            reset_sequoia(id,true)
        }
	}
	
}
//----------------------------------------------------------------------------------------------
public sh_client_death(id)
{	
    if(sh_is_active()){
        if ( sh_get_user_has_hero(id,gHeroID) ) {
            
            reset_sequoia(id,true)
        }
    }
	
}

reset_sequoia(id,bool:reset_stamina=false, bool:reset_floating_mode=true, bool:stun_user=false){
    if(!client_is_within_range(id)){
        return
    }
    if(DEBUG){

        sh_chat_message(id,gHeroID,"Reset function called on you with parameters:")
        sh_chat_message(id,gHeroID,"Reset stamina? %s",reset_stamina?"Yes!":"No...")
        sh_chat_message(id,gHeroID,"Reset floating mode? %s",reset_floating_mode?"Yes!":"No...")
    }
    Assign_BitVar(user_is_inattack,id,false_for_macro);
    Assign_BitVar(user_attack_ready,id, false_for_macro);
    Assign_BitVar(user_is_keydown_mask,id, false_for_macro);
    if(reset_floating_mode){
        remove_user_float(id)
    }
    g_sequoia_current_aimed_at_player[id] = -1

    g_sequoia_spamming_left[id] = 0
    g_sequoia_attack_phase[id] = none
    g_sequoia_damage_battery[id] = 0.0
    if(reset_stamina){
        g_sequoia_damage_stamina[id] = 0.0
    }
    if(stun_user && !sh_get_stun(id)){

        new Float:stun_time = cvar_val(float, pcvar_post_attack_stun_time),
                Float:stun_movespeed = cvar_val(float, pcvar_post_attack_stun_movespeed)
        
        set_damage_icon(id,dmg_icon_sfx_show,
            DMG_ICON_DROWN,
            LineColors[FX_STUN],
            stun_time)
        
        sh_set_stun(id,stun_time,stun_movespeed)


    }
    stop_user_spam(id)
    sequoia_delete_charging_sound(id)
}
