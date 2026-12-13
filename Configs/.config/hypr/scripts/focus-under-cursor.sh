#!/usr/bin/env bash
# Focus the window under the cursor. Bound to left click (non-consuming) so a
# click always gives keyboard focus, even when Wine/XWayland games miss the
# hover focus from follow_mouse = 1.
read -r x y < <(hyprctl -j cursorpos | jq -r '"\(.x) \(.y)"')
ws=$(hyprctl -j monitors | jq -c '[.[] | .activeWorkspace.id, .specialWorkspace.id]')
addr=$(hyprctl -j clients | jq -r --argjson x "$x" --argjson y "$y" --argjson ws "$ws" '
  [.[] | select(.mapped and (.hidden | not)
      and (.workspace.id as $w | $ws | index($w))
      and $x >= .at[0] and $x < .at[0] + .size[0]
      and $y >= .at[1] and $y < .at[1] + .size[1])]
  | sort_by((if .floating then 0 else 1 end), .focusHistoryID)
  | .[0].address // empty')
[ -z "$addr" ] && exit 0
[ "$addr" = "$(hyprctl -j activewindow | jq -r '.address // empty')" ] && exit 0
hyprctl dispatch "hl.dsp.focus({window = \"address:$addr\"})" >/dev/null
