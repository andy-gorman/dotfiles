#!/usr/bin/env bash
# fnm - fast Node.js version manager

if command -v fnm &> /dev/null; then
    eval "$(fnm env --use-on-cd --shell bash)"
fi
