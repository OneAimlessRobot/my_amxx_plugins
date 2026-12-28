#!/bin/bash

#g++ -fPIC -g -ggdb -std=gnu++98  -c numberx.cpp amxxmodule.cpp -m32
g++ -fPIC -std=gnu++98 -O3  -std=gnu++98  -c numberx.cpp amxxmodule.cpp -m32
g++ -shared -o RandomX_amxx_i386.so numberx.o amxxmodule.o -m32
cp RandomX_amxx_i386.so ..
