#!/usr/bin/env bash
set -euo pipefail

# Load configuration
source "$HOME/.config/quickshell/scripts/sh/base.env"

CONFIG="$HOME/.config"
dossier="$THEMES_DIR/current"

GTK4="$CONFIG/gtk-4.0/gtk.css"
GTK3="$CONFIG/gtk-3.0/gtk.css"
KITTY="$CONFIG/kitty/colors.conf"
ROFI="$CONFIG/rofi/colors.rasi"
STARSHIP="$CONFIG/starship.toml"
VESTOP="$CONFIG/vesktop/themes/current.theme.css"
VENCORD="$CONFIG/Vencord/themes/current.theme.css"
NVIM="$CONFIG/nvim/lua/config/colorscheme.txt"
NCOLORS="$CONFIG/nvim/lua/utils/matugen.lua"
CAVA="$CONFIG/cava/themes/current"
FISH="$CONFIG/fish/themes/current.theme"

lien_conf() {
  local cible="$1" lien="$2" app="$3"
  ln -sfn "$lien" "$cible" \
   || (echo "Error while updating link for $app" && return 1)
  echo "Link updated for $app"
}

apply() {
  echo "Updating configuration"
  lien_conf "$FISH" "$dossier/fish/theme.theme" "fish"
  lien_conf "$KITTY" "$dossier/kitty/colors.conf" "Kitty"
  lien_conf "$GTK3" "$dossier/gtk/gtk.css" "GTK3"
  lien_conf "$GTK4" "$dossier/gtk/gtk.css" "GTK4"
  lien_conf "$STARSHIP" "$dossier/starship/starship.toml" "Starship"
  lien_conf "$VESTOP" "$dossier/vesktop/current.theme.css" "Vesktop"
  lien_conf "$VENCORD" "$dossier/vesktop/current.theme.css" "Vencord"
  lien_conf "$CAVA" "$dossier/cava/theme" "cava"
}

apply || echo "Error while updating links"
