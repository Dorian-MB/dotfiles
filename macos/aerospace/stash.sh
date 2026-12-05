#!/bin/bash
# push: hide the focused window in workspace M. pop: bring the last hidden one back to the current workspace.
export PATH=/opt/homebrew/bin:$PATH
stack=/tmp/aerospace-stash

case $1 in
push)
  id=$(aerospace list-windows --focused --format '%{window-id}') || exit
  echo "$id" >> "$stack"
  aerospace move-node-to-workspace M
  ;;
pop)
  ws=$(aerospace list-workspaces --focused)
  [ "$ws" = M ] && exit
  in_m=$(aerospace list-windows --workspace M --format '%{window-id}')
  [ -z "$in_m" ] && exit
  # newest stashed id still in M; else any window in M (closed/moved-by-hand ones are skipped)
  id=$(tail -r "$stack" 2>/dev/null | grep -Fx -f <(echo "$in_m") | head -1)
  [ -z "$id" ] && id=$(echo "$in_m" | head -1)
  aerospace move-node-to-workspace --window-id "$id" "$ws"
  aerospace focus --window-id "$id"
  grep -vFx "$id" "$stack" > "$stack.tmp" 2>/dev/null; mv "$stack.tmp" "$stack"
  ;;
esac
