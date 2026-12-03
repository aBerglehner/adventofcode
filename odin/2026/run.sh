#!/usr/bin/env bash

odin build ./03 -out:debugExe -debug -o:none && ./debugExe
# odin run ./03/ 
