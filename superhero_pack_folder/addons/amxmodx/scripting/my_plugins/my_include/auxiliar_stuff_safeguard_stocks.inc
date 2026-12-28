#if defined auxiliar_stuff_safeguard_stocks_inc
  #endinput
#endif
#define auxiliar_stuff_safeguard_stocks_inc

stock task_safeguard_macro_for_player_task(id,taskid,range){
	
	if((client_is_within_custom_range(id,range))){ 
		if(task_exists(id+taskid)){
			remove_task(id+taskid)
		}
	
	}
}

stock list_activated_bits_in_bitsum(generic_bitsum,bool:exclude_mode=false){
	
	new count=0
	new bit_sum_to_actually_do = exclude_mode ? (~(generic_bitsum)): (generic_bitsum)
	for ( new i=0;i<32;i++)
	{	
		new bool:do_eht= bool:((bit_sum_to_actually_do & (1<<i)))
		if ( do_eht )
		{	
			count++
			server_print("The bit %d (on %d position) in this bitsum is the number: %d",count,i,(1<<i));	
		}
	}
}
