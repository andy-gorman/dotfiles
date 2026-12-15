#!/usr/bin/env bash
# claude - add an untracked, machine-local settings overlay when one exists.
#
# Claude Code's auto-mode classifier only reads `autoMode` from user settings,
# managed settings, and --settings (not from project or local settings files),
# so work-specific autoMode rules live in ~/.claude/settings.work.json (never
# tracked) and get layered on here. Scopes are merged additively.

function claude() {
	local overlay="${HOME}/.claude/settings.work.json"
	if [[ -r "${overlay}" ]]; then
		command claude --settings "${overlay}" "$@"
	else
		command claude "$@"
	fi
}
