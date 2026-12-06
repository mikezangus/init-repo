#!/bin/sh
set -eu

"$REAL_MV" "$@"
for destination do :; done
if [ "$destination" = "$INTERRUPT_AFTER" ] && [ -e "$INTERRUPT_REQUEST" ]; then
    rm -- "$INTERRUPT_REQUEST"
    kill -s "${INTERRUPT_SIGNAL:-TERM}" "$PPID"
fi
