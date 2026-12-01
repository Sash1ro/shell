#!/usr/bin/env bash
set -euo pipefail

source "$HOME/.config/hyprlab/scripts/data/conf.env"

CONFIG="$HOME/.config"
CURRENT="$THEMES_DIR/current"
SIZE_DIR="$THEMES_DIR/size"

updateLink="$HYPRLAB/scripts/others/updateLink.sh"
updateFish="$HYPRLAB/scripts/others/setFish.sh"

appliquer_icon() {
  "$HYPRLAB/scripts/utils/folderColors.sh"
}

appliquer_theme() {
  local dossier="$1"
  local themeName=$(basename "$dossier")

  if [[ ! -d "$dossier" ]]; then
    hyprlab message fail "Unknown theme : $(basename "$dossier")"
    exit 1
  fi

  hyprlab message info "Applying theme : $(basename "$dossier")"
  ln -sfn "$dossier" "$CURRENT"

  $updateLink
  $updateFish

  hyprlab message info "Applying GTK themes"

  gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' >/dev/null 2>&1
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' >/dev/null 2>&1

  hyprlab reload
  hyprlab message info "Applying Papirus icon theme"
  appliquer_icon "$dossier"

  hyprlab message info "Reloading Neovim"
  for pid in $(pgrep nvim); do
    kill -USR1 "$pid"
  done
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
