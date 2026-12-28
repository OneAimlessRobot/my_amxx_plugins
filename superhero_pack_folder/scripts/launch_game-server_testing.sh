#!/bin/bash

export STEAM_RUNTIME=0
unset STEAM_COMPAT_CLIENT_INSTALL_PATH
unset STEAM_COMPAT_DATA_PATH

while [ true ]; do
	
	sleep 2
	
	#taskset -c 0 bash ./server.sh -dew -appid 10 -pingboost 2 -noipx -nojoy -console -num_edicts 3072 -zone 8192 -heapsize 131072 -game cstrike +ip "127.0.0.1" +hostport "29015" +port "29015" +maxplayers "20" \
	#					+hostname '"Sprawling garden SUPERHERO [SH] 60 Levels Testing"' \
	#					+sv_downloadurl '"http://lenasattic.ddns.net:11020/webcrookedstuff/cstrike_testing/"'
	
	taskset -c 0 bash ./server.sh -dew -appid 10 -pingboost 2 -noipx -nojoy -console -num_edicts 3072 -zone 8192 -heapsize 131072 -game cstrike +hostport "29015" +port "29015" +maxplayers "20" \
						+hostname '"Sprawling garden SUPERHERO [SH] 60 Levels Testing"' \
						+sv_downloadurl '"http://lenasattic.ddns.net:11020/webcrookedstuff/cstrike_testing/"'
	
	echo "Game Server crashed at '`date`' - Restarting"
	echo "Game Server crashed at '`date`' - Restarting" >> crash_timestamps_game-server.log
	sleep 5
done
