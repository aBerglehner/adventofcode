#!/usr/bin/env bash

odin build ./05 -out:debugExe -debug -o:none && ./debugExe
# odin run ./03/ 
