#!/usr/bin/env bash

odin build ./04 -out:debugExe -debug -o:none && ./debugExe
# odin run ./03/ 
