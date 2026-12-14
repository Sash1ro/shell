#!/usr/bin/env bash
set -euo pipefail

pkill -USR1 -x cava 2>/dev/null || true
pkill -SIGUSR1 -x kitty 2>/dev/null || true

schema="org.gnome.desktop.interface"
get() { gsettings get "$schema" "$1" | tr -d "'"; }

toggle() {  # key, temporary value
  local key="$1" tmp="$2" cur
  cur="$(get "$key")"
  [[ "$cur" == "$tmp" ]] && return 0
  gsettings set "$schema" "$key" "$tmp"
  sleep 0.15
  gsettings set "$schema" "$key" "$cur"
}

toggle icon-theme "hicolor"

#killall -9 nautilus

