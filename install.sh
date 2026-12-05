#!/bin/sh
set -eu

PREFIX=${PREFIX:-$HOME/.local}
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
INSTALL_BIN_DIR=${PREFIX}/bin
INSTALL_SHARE_DIR=${PREFIX}/share/init-repo

mkdir -p "$INSTALL_BIN_DIR" "$INSTALL_SHARE_DIR"
install -m 755 "$SCRIPT_DIR/bin/init-repo" "$INSTALL_BIN_DIR/init-repo"
cp -R "$SCRIPT_DIR/share/init-repo/." "$INSTALL_SHARE_DIR/"
printf '%s\n' "installed command file: $INSTALL_BIN_DIR/init-repo"
printf '%s\n' "installed template directory: $INSTALL_SHARE_DIR"
