#!/usr/bin/env bash
set -e -x

# Set keybindings
SS="xfconf-query -c xfce4-keyboard-shortcuts -n -t string"
$SS -p '/commands/custom/<Shift>Print' -s 'kitten quick-access-terminal'
$SS -p '/commands/custom/Print' -s 'kitten quick-access-terminal'
$SS -p '/commands/custom/<Primary><Alt>l' -s 'xset s activate'
