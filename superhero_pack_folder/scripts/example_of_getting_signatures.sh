#!/bin/bash

#engine*.so is the binary you want to check
#then we grep to get the specific function we want

nm -C engine*.so | grep "StartSound"

