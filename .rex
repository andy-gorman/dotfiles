#!/usr/bin/env bash
# Author: Andy Gorman
#
# Rex counterpart of .tmux: builds the "dot" session for working in this repo.
# Run via the `rx` wrapper (aspects/rex/files/.bashrc.d/rex.bash). Must be
# idempotent and print only the session ID on stdout.

set -e

root="$(pwd)"
name="dot"

id="$(rex ls --json | jq -r --arg n "$name" '[.sessions[] | select(.label == $n)][0].session_id // empty')"
if [[ -n "$id" ]]; then
	echo "$id"
	exit
fi

# Tab 1: project (plain shell at the repo root)
created="$(rex new "$name" -c "$root" --window project --json)"
id="$(jq -er '.session_id' <<< "$created")"

# Tab 2: vim (nvim config | shell running `git s`)
nvim_dir="$root/aspects/nvim/.config/nvim"
created="$(rex window new vim -s "$id" -c "$nvim_dir" --focus=false --json -- nvim)"
left="$(jq -er '.block_ids[0]' <<< "$created")"
created="$(rex split -s "$id" -b "$left" --split=right -c "$nvim_dir" --focus=false --json)"
right="$(jq -er '.block_ids[0]' <<< "$created")"
sleep 1 # let the shell finish starting before typing into it
rex send -s "$id" -b "$right" "git s" > /dev/null
rex send-key -s "$id" -b "$right" enter > /dev/null

# Tab 3: dot (nvim | shell)
dot_dir="$root/aspects/dotfiles"
created="$(rex window new dot -s "$id" -c "$dot_dir" --focus=false --json -- nvim)"
left="$(jq -er '.block_ids[0]' <<< "$created")"
rex split -s "$id" -b "$left" --split=right -c "$dot_dir" --focus=false --json > /dev/null

echo "$id"
