#!/usr/bin/env bash
set -euo pipefail

source "$HOME/.config/quickshell/scripts/sh/base.env"

folder_file="$QUICKSHELL/data/matugen-folder-color"
colors_json="$QUICKSHELL/data/matugen-colors.json"
dist_py="$SCRIPT_DIR/py/dist.py"
cache_file="$STATE_DIR/last-folder-color"

command -v papirus-folders >/dev/null 2>&1 || exit 0

if [[ -f "$folder_file" ]]; then
  base="$(<"$folder_file")"
elif [[ -f "$colors_json" ]]; then
  base="$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get("primary", ""))' "$colors_json")"
else
  exit 0
fi

base="${base//[$'\r\n\t ']/}"
[[ -n "$base" ]] || exit 0

available="$(papirus-folders -l 2>/dev/null | sed 's/^[[:space:]>]*//' | grep -v '^$' | paste -sd, - || true)"

if [[ -n "$available" ]]; then
  result="$(python3 "$dist_py" --closest "$base" --only "$available")"
else
  result="$(python3 "$dist_py" --closest "$base")"
fi
[[ -n "$result" ]] || exit 0

mkdir -p "$STATE_DIR"
if [[ -f "$cache_file" ]] && [[ "$(<"$cache_file")" == "$result" ]]; then
  exit 0
fi

if papirus-folders -C "$result" >/dev/null; then
  echo "$result" 
  printf '%s' "$result" >"$cache_file"
fi
