#!/usr/bin/env bash
# Wine games on XWayland (wow.exe) sometimes keep the active border but get no
# keyboard input until the mouse leaves and re-enters. This listens to
# Hyprland's focus events and, when a wow.exe window becomes active, sets X11
# input focus on that exact window so keys work right away.
CLASSES='^(wow\.exe)$'
SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

# one copy only
exec 9>"$XDG_RUNTIME_DIR/xwayland-focus-fix.lock"
flock -n 9 || exit 0

fix() {
  local info pid xid
  info=$(hyprctl -j activewindow | jq -r --arg re "$CLASSES" \
    'select(.xwayland and (.class | test($re))) | .pid')
  [ -z "$info" ] && return
  pid=$info
  xid=$(xdotool search --all --onlyvisible --pid "$pid" --name 'World of Warcraft' | head -1)
  [ -z "$xid" ] && return
  # twice: once now, once after XWayland has settled
  xdotool windowfocus "$xid" 2>/dev/null
  sleep 0.08
  xdotool windowfocus "$xid" 2>/dev/null
}

while true; do
  socat -u UNIX-CONNECT:"$SOCK" - | while read -r line; do
    case $line in
      activewindowv2\>\>*) fix & ;;
    esac
  done
  sleep 1
done
