#!/usr/bin/env bash
set -e -x

# Set shortcuts
SS="xfconf-query -c xfce4-keyboard-shortcuts -n"
$SS -p '/commands/custom/<Shift>Print' -s 'kitten quick-access-terminal'
