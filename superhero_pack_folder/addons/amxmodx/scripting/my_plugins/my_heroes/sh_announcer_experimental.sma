#include <amxmodx>
#define PLUGIN "Announcer (Experimental)"
#define VERSION "1.0.0"
#include "../my_include/my_author_header.inc"



public plugin_init(){
	
	
	register_plugin(PLUGIN, VERSION, AUTHOR);

	server_print("^n^nWe have loaded %s!^n^n",PLUGIN)
}

public plugin_cfg(){

	server_print("^n^nWe have from the experimental shero plugin.ini file!!^n^n")


}
