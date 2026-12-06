#!/bin/sh
# Lexicon helper for the home-screen widget: add, remove, and prune words.
# Reads and writes the same words.json the lexicon skill uses, so both stay in sync.
# Usage:
#   lexicon.sh add WORD          append WORD with today's date, unless it's already there
#   lexicon.sh remove WORD       drop WORD
#   lexicon.sh use WORD          bump WORD's usage count by 1
#   lexicon.sh remove-old DATE   drop words whose added date is before DATE (YYYY-MM-DD)
set -eu

dir=~/.config/opencode/lexicon
file="$dir/words.json"
mkdir -p "$dir"
[ -f "$file" ] || printf '[]\n' > "$file"

case "$1" in
  add)
    word="$2"
    today="$(date +%F)"
    jq --arg w "$word" --arg d "$today" \
      'if (map(.word) | index($w)) then . else . + [{word: $w, added: $d, used: 0}] end' \
      "$file" > "$file.tmp"
    mv "$file.tmp" "$file"
    ;;
  remove)
    word="$2"
    jq --arg w "$word" 'map(select(.word != $w))' "$file" > "$file.tmp"
    mv "$file.tmp" "$file"
    ;;
  use)
    word="$2"
    jq --arg w "$word" 'map(if .word == $w then .used = ((.used // 0) + 1) else . end)' "$file" > "$file.tmp"
    mv "$file.tmp" "$file"
    ;;
  remove-old)
    cutoff="$2"
    jq --arg c "$cutoff" 'map(select(.added >= $c))' "$file" > "$file.tmp"
    mv "$file.tmp" "$file"
    ;;
esac
