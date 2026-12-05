#!/bin/sh
set -eu

prefix=${PREFIX:-$HOME/.local}
source_dir=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd)
mkdir -p -- "$prefix/bin" "$prefix/share"
package="$prefix/share/init-repo"
stage="$prefix/share/.init-repo-install"
[ ! -d "$prefix/bin/init-repo" ] || exit 1
command_stage=
mkdir -- "$stage"
cleanup() {
    if [ -n "${command_stage:-}" ]; then rm -f -- "$command_stage"; fi
    if [ ! -e "$package" ] && [ -d "$stage/previous" ]; then
        mv -- "$stage/previous" "$package" || return 1
    fi
    rm -rf -- "$stage"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

command_stage=$(mktemp "$prefix/bin/.init-repo.XXXXXXXX")
install -m 755 "$source_dir/bin/init-repo" "$command_stage"
cp -R -- "$source_dir/share/init-repo" "$stage/templates"
if [ -e "$package" ] || [ -L "$package" ]; then
    [ -d "$package" ] && [ ! -L "$package" ] || exit 1
    if [ "$(CDPATH= cd -P -- "$package" && pwd)" = "$source_dir/share/init-repo" ]; then
        printf '%s\n' 'choose an installation prefix outside the source checkout' >&2
        exit 1
    fi
    mv -- "$package" "$stage/previous"
fi
mv -- "$stage/templates" "$package"
if ! mv -f -- "$command_stage" "$prefix/bin/init-repo"; then
    mv -- "$package" "$stage/failed"
    exit 1
fi
printf 'installed %s\n' "$prefix/bin/init-repo"
