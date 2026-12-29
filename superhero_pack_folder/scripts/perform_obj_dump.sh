#!/bin/bash


objdump -sd ./"${1}" > ./core.so.dump
