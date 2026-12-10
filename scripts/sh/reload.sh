#!/usr/bin/env bash
source "$HOME/.config/quickshell/scripts/sh/base.env"
echo "Reloading services..."

if pgrep -x cava >/dev/null; then
    echo "Reloading Cava"
    pkill -USR1 cava 2>/dev/null || pkill cava
fi

#gtk
echo "Reloading GTK"
systemctl --user restart xdg-desktop-portal xdg-desktop-portal-gtk && echo "GTK reloaded" || echo "Error while reloading GTK"
echo "For gtk4 apps, restart them to see any changes !"

if pgrep -x "nautilus" >/dev/null; then
    echo "Reloading nautilus, closing all window"
    nautilus -q && echo "Nautilus reloaded" || echo "Error while reloading Nautilus"
fi

#Kitty
echo "Reloading Kitty"
kill -SIGUSR1 $(pidof kitty) >/dev/null && echo "Kitty reloaded" || echo "Error while reloading Kitty"
