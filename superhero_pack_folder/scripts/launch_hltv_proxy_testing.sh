#!/bin/bash

export STEAM_RUNTIME=0
unset STEAM_COMPAT_CLIENT_INSTALL_PATH
unset STEAM_COMPAT_DATA_PATH

while [ true ]; do

	#taskset -c 2 bash ./launch_hltv.sh  +connect 127.0.0.1:29010 \
	#		-port "29007" \
	#		+exec "cstrike/hltv_proxy.cfg" \
	#		+name '"Garden HLTV Proxy testing"' \ 
	#		+hostname '"Sprawling garden HLTV Proxy testing"' 
	
	taskset -c 2 bash ./launch_hltv.sh  +connect 192.168.0.100:29010 \
			-port "29007" \
			+exec "cstrike/hltv_proxy.cfg" \
			+name '"Garden HLTV Proxy testing"' \ 
			+hostname '"Sprawling garden HLTV Proxy testing"' 
	
	echo "HLTV Proxy Server crashed at '`date`' - Restarting"
	echo "HLTV Proxy Server crashed at '`date`' - Restarting" >> crash_timestamps_hltv_proxy.log
	sleep 5
done
