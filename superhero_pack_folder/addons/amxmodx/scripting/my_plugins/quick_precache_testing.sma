#include "../include/amxmodx.inc"
#include "../include/engine.inc"
#include "my_include/emit_sound_two.inc"
#include "../include/fakemeta.inc"
#include "my_include/my_author_header.inc"
#include "my_include/auxiliar_stuff.inc"
#include "my_heroes/sh_aux_stuff/sh_aux_consts_resource_aliases.inc"

#define PLUGIN "quick precache testing"
#define VERSION "1.0.0"

public plugin_init(){

	register_plugin(PLUGIN, VERSION, AUTHOR);
	server_print("Macro test: %d^n",MUL_TWO(8,9))
}


public plugin_precache(){
//add stuff here to test precahing
//Useful when I am trying to see if the sv_downloadurl is correctly set at server.cfg
	for(new material_enum:i = enum_zero;i<material_enum;i++){

		precache_material(i,true)

	}

}