#!/bin/sh
set -eu

PREFIX=${PREFIX:-$HOME/.local}
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
INSTALL_BIN_DIR=${PREFIX}/bin
INSTALL_SHARE_DIR=${PREFIX}/share/repo-init

mkdir -p "$INSTALL_BIN_DIR" "$INSTALL_SHARE_DIR"
install -m 755 "$SCRIPT_DIR/bin/repo-init" "$INSTALL_BIN_DIR/repo-init"
cp -R "$SCRIPT_DIR/share/repo-init/." "$INSTALL_SHARE_DIR/"
printf '%s\n' "installed command file: $INSTALL_BIN_DIR/repo-init"
printf '%s\n' "installed template directory: $INSTALL_SHARE_DIR"
