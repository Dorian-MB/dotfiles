#!/bin/bash
# Usage: handoff.sh <task-file> [--savvy]   open a fresh session that executes the task file
#        handoff.sh --clear [slug]          delete one task file (default: the most recent)
#        handoff.sh --clear-all             delete every task file of this project
set -euo pipefail
dir=.claude/tasks

case "${1:-}" in
  --clear-all)
    shopt -s nullglob; files=("$dir"/*.md)
    [ ${#files[@]} -gt 0 ] || { echo "handoff: aucun fichier de tâche dans $dir"; exit 0; }
    rm -- "${files[@]}"; printf 'handoff: supprimé %s\n' "${files[@]}"; exit 0 ;;
  --clear)
    if [ -n "${2:-}" ]; then file="$dir/$(basename "$2" .md).md"
    else file=$(ls -t "$dir"/*.md 2>/dev/null | head -1 || true); fi
    [ -n "$file" ] && [ -f "$file" ] || { echo "handoff: aucun fichier de tâche à supprimer (${2:-le plus récent})" >&2; exit 1; }
    rm -- "$file"; echo "handoff: supprimé $file"; exit 0 ;;
esac

file=${1:?usage: handoff.sh <task-file> [--savvy] | --clear [slug] | --clear-all}
mode=${2:-}
[ -f "$file" ] || { echo "handoff: task file not found: $file" >&2; exit 1; }
rel=${file#"$PWD"/}
slug=$(basename "$file" .md)

prompt="Lis $rel et exécute la tâche qu'il décrit."
[ "$mode" = "--savvy" ] && prompt="/savvy-flow $prompt"

# tuios avant herdr : tuios exporte aussi HERDR_ENV=1 (compat herdr)
if [ "${TUIOS_ENV:-}" = 1 ] && command -v tuios >/dev/null; then
  # onglet herdr = workspace tuios : premier workspace 1..9 sans fenêtre
  used=$(tuios list-workspaces --json | jq -r '.workspaces[] | select(.window_count > 0) | .workspace')
  ws=$(for i in 1 2 3 4 5 6 7 8 9; do grep -qx "$i" <<<"$used" || { echo "$i"; break; }; done)
  [ -n "$ws" ] || { echo "handoff: aucun workspace tuios libre (1-9)" >&2; exit 1; }
  pane=$(tuios start-agent claude --workspace "$ws" --cwd "$PWD" --name "$slug" --prompt "$prompt" --no-wait --print-id)
  # attendre que le workspace compte sa fenêtre, sinon un handoff lancé juste après le reprendrait
  for _ in $(seq 30); do
    tuios list-workspaces --json | jq -e --argjson ws "$ws" '.workspaces[] | select(.workspace == $ws and .window_count > 0)' >/dev/null && break
    sleep 0.1
  done
  tuios set-workspace-name "$ws" "$slug" >/dev/null || true
  tuios select-workspace "$ws" >/dev/null
  echo "handoff: workspace $ws '$slug' ouvert (pane $pane)"
elif [ "${HERDR_ENV:-}" = 1 ] && command -v herdr >/dev/null; then
  pane=$(herdr tab create --cwd "$PWD" --label "$slug" --focus | jq -r '.result.root_pane.pane_id // empty')
  [ -n "$pane" ] || { echo "handoff: herdr tab create failed" >&2; exit 1; }
  # herdr types the command into the shell as one line: quote it ourselves
  herdr pane run "$pane" "$(printf '%q ' claude "$prompt")" >/dev/null
  echo "handoff: onglet '$slug' ouvert (pane $pane)"
else
  # --session-id est ignoré avec --bg : on relit le vrai sessionId dans `claude agents --json`
  id=$(claude --bg "$prompt" | awk '/backgrounded/ {print $NF}')
  [ -n "$id" ] || { echo "handoff: claude --bg a échoué" >&2; exit 1; }
  sid=$(claude agents --json | jq -r --arg id "$id" '.[] | select(.id == $id) | .sessionId')
  echo "handoff: '$slug' en arrière-plan → claude --resume ${sid:-$id}"
fi
