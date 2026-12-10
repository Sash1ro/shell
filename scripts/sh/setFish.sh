#!/usr/bin/env bash
set -euo pipefail

source "$HOME/.config/quickshell/scripts/sh/base.env"

set_couleur_fish() {
  echo "Setting up fish theme"

  if ! command -v fish >/dev/null; then
    echo "Fish is not installed"
    exit 1
  fi

  printf "y\n" | fish -c "fish_config theme save current" >/dev/null 2>&1 
  echo "Successfully applied fish theme"
}

set_couleur_fish

