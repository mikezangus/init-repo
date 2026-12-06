#!/bin/sh
set -eu

"$REAL_MV" "$@"
for destination do :; done
if [ "$destination" = "$INTERRUPT_AFTER" ] && [ -e "$INTERRUPT_REQUEST" ]; then
    rm -- "$INTERRUPT_REQUEST"
    kill -TERM "$PPID"
fi
