#!/usr/bin/env bash
# Toggle the current scrolling workspace between two columns and one focus column.
set -euo pipefail

TWO_UP=0.49
FOCUS=0.97

workspace=$(hyprctl activeworkspace -j | jq -r '.id')
layout=$(hyprctl activeworkspace -j | jq -r '.tiledLayout')
if [[ "$layout" != "scrolling" ]]; then
  omarchy-notification-send -g 󱂬 -t 1200 "Focus view is only available in scrolling layout" 2>/dev/null || true
  exit 0
fi

state_dir="${XDG_RUNTIME_DIR:-/tmp}/omarchy-scrolling-focus"
state_file="$state_dir/$workspace"
mkdir -p "$state_dir"

if [[ -f "$state_file" ]]; then
  width=$TWO_UP
  label="Two columns"
  rm -f "$state_file"
else
  width=$FOCUS
  label="Focus view"
  : >"$state_file"
fi

# The option controls new columns; colresize updates the columns already open.
hyprctl eval "hl.config({ scrolling = { column_width = ${width} } })" >/dev/null
hyprctl dispatch "hl.dsp.layout(\"colresize all ${width}\")" >/dev/null
hyprctl dispatch 'hl.dsp.layout("fit_into_view")' >/dev/null || true
omarchy-notification-send -g 󱂬 -t 1200 "$label" 2>/dev/null || true
