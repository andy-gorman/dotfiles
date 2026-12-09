#!/usr/bin/env bash
# rx - Rex counterpart of the tmux() wrapper, with TOFU security for .rex files.
#
#   rx            run ./.rex (after trust check) if present, otherwise create/find a session
#                 named after the current directory; then select it in the Rex app
#   rx <args>     passthrough to `rex`
#
# A .rex script must be idempotent and print only the session ID on stdout.

function rx() {
	if [[ -n "$*" ]]; then
		command rex "$@"
		return
	fi

	local id

	if [ -x .rex ]; then
		local DIGEST
		DIGEST="$(openssl sha512 .rex)"
		if [[ -z "$DIGEST" ]]; then
			echo "Error: Unable to compute digest. openssl not found?" >&2
			return 1
		fi

		if ! grep -qF "$DIGEST" ~/.rex.digests 2> /dev/null; then
			cat .rex
			read -n 1 -r -p 'Trust (and run) this .rex file? (t = trust, otherwise = skip) ' REPLY
			echo
			if [[ ! $REPLY =~ ^[Tt]$ ]]; then
				return
			fi
			echo "$DIGEST" >> ~/.rex.digests
		fi

		id="$(./.rex)" || return
	else
		# Default: find or create a session named after the current directory
		local name
		name="$(basename "$PWD")"
		id="$(command rex ls --json | jq -r --arg n "$name" '[.sessions[] | select(.label == $n)][0].session_id // empty')"
		if [[ -z "$id" ]]; then
			id="$(command rex new "$name" -c "$PWD" --json | jq -r '.session_id')" || return
		fi
	fi

	if [[ -z "$id" ]]; then
		echo "rx: no session ID returned" >&2
		return 1
	fi

	# Show it in the app. Needs Remote Control enabled in Rex.app.
	local err
	if ! err="$(command rex "do" session.select session_id="$id" 2>&1 > /dev/null)"; then
		echo "Session ready ($id) but couldn't switch the app to it: $err" >&2
		echo "Switch to it from Rex's session picker." >&2
	fi
}
