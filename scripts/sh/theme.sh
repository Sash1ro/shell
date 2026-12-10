#!/usr/bin/env bash
set -euo pipefail

source "$HOME/.config/quickshell/scripts/sh/base.env"

CONFIG="$HOME/.config"
CURRENT="$THEMES_DIR/current"
SIZE_DIR="$THEMES_DIR/size"

updateLink="$SCRIPT_DIR/sh/updateLink.sh"
updateFish="$SCRIPT_DIR/sh/setFish.sh"
updateIcon="$SCRIPT_DIR/sh/folderColors.sh"
reload="$SCRIPT_DIR/sh/reload.sh"

appliquer_theme() {
  local dossier="$1"
  local themeName=$(basename "$dossier")

  if [[ ! -d "$dossier" ]]; then
    echo "Unknown theme : $(basename "$dossier")"
    exit 1
  fi

  echo "Applying theme : $(basename "$dossier")"
  ln -sfn "$dossier" "$CURRENT"

  $updateLink
  $updateFish

  echo "Applying GTK themes"

  gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' >/dev/null 2>&1
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' >/dev/null 2>&1

  $reload
  echo "Applying Papirus icon theme"
  $updateIcon "$dossier"
}

list_themes() {
  echo "Themes :"
  find "$THEMES_DIR" -mindepth 1 -maxdepth 1 -type d ! -name "size" ! -name "current" ! -iname ".*" -exec basename {} \;
}

selected_theme() {
  selectedTheme=$(readlink -f $CURRENT)
  themeName=$(basename "$selectedTheme")

  echo $themeName
}

#─────────────────────────────────────────────────────────────
#  MAIN
#─────────────────────────────────────────────────────────────

main() {
  local choice="$1"
  local ctheme="$THEMES_DIR/$choice"
  echo $ctheme
  appliquer_theme "$ctheme" && exit 0
}

case "$1" in
--list)
  list_themes
  exit 0
  ;;
--selected)
  selected_theme
  exit 0
  ;;
*)
  main $1
  ;;
esac
