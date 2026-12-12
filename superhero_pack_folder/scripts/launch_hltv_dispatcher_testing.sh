#!/bin/bash

export STEAM_RUNTIME=0
unset STEAM_COMPAT_CLIENT_INSTALL_PATH
unset STEAM_COMPAT_DATA_PATH

while [ true ]; do

	#taskset -c 1 bash ./launch_hltv.sh  +connect 127.0.0.1:29015 \
	#		-port "29010" \
	#		+exec "cstrike/hltv_dispatcher.cfg" \ 
	#		+name '"Sprawling garden HLTV Dispatcher testing"' \
	#		+hostname '"Sprawling garden HLTV dispatcher testing"'
	
	taskset -c 1 bash ./launch_hltv.sh  +connect 192.168.0.100:29015 \
			-port "29010" \
			+exec "cstrike/hltv_dispatcher.cfg" \ 
			+name '"Sprawling garden HLTV Dispatcher testing"' \
			+hostname '"Sprawling garden HLTV dispatcher testing"'
	
	echo "HLTV Dispatcher Server crashed at '`date`' - Restarting"
	echo "HLTV Dispatcher Server crashed at '`date`' - Restarting" >> crash_timestamps_hltv_dispatcher.log
	sleep 5
done
