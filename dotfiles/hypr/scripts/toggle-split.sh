#!/usr/bin/env bash
# Toggle split in dwindle; toggle column stacking (expel/consume) in scrolling.
set -euo pipefail
layout=$(hyprctl activeworkspace -j | jq -r '.tiledLayout')
if [[ "$layout" == "scrolling" ]]; then
  # A lone window consumes into the previous (left) column; if there is none, use the next column.
  out=$(hyprctl dispatch 'hl.dsp.layout("consume_or_expel prev")' 2>&1 || true)
  if [[ "$out" == *"no adjacent column"* || "$out" == *"error"* ]]; then
    hyprctl dispatch 'hl.dsp.layout("consume_or_expel next")' >/dev/null || true
  fi
else
  hyprctl dispatch 'hl.dsp.layout("togglesplit")' >/dev/null || true
fi
