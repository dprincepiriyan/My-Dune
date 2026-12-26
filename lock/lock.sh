#!/bin/sh
pidof hyprlock >/dev/null || exec hyprlock -c "$(dirname "$(readlink -f "$0")")/hyprlock.conf"
