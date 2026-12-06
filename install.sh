#!/bin/sh
set -eu

cleanup() {
    trap '' HUP INT TERM
    if [ -n "$command_stage" ] && [ -e "$command_stage" ]; then
        if [ "$templates_staged" = yes ] && [ ! -e "$stage/templates" ]; then
            mv -- "$package" "$stage/templates" || return 1
        fi
        if [ -d "$stage/previous" ]; then
            mv -- "$stage/previous" "$package" || return 1
        fi
        rm -f -- "$command_stage" || return 1
    fi
    rm -rf -- "$stage"
}

main() {
    prefix=${PREFIX:-$HOME/.local}
    source_dir=$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd)
    package="$prefix/share/init-repo"
    stage="$prefix/share/.init-repo-install"
    command_stage=
    templates_staged=no

    mkdir -p -- "$prefix/bin" "$prefix/share"
    [ ! -d "$prefix/bin/init-repo" ] || return 1
    mkdir -- "$stage"
    trap cleanup EXIT
    trap 'exit 1' HUP INT TERM

    command_stage=$(mktemp "$prefix/bin/.init-repo.XXXXXXXX")
    install -m 755 "$source_dir/bin/init-repo" "$command_stage"
    cp -R -- "$source_dir/share/init-repo" "$stage/templates"
    rm -- "$stage/templates/.githooks"
    cp -RH -- "$source_dir/share/init-repo/.githooks" "$stage/templates/.githooks"
    templates_staged=yes
    if [ -e "$package" ] || [ -L "$package" ]; then
        [ -d "$package" ] && [ ! -L "$package" ] || return 1
        if [ "$(CDPATH='' cd -P -- "$package" && pwd)" = "$source_dir/share/init-repo" ]; then
            printf '%s\n' 'choose an installation prefix outside the source checkout' >&2
            return 1
        fi
        mv -- "$package" "$stage/previous"
    fi
    mv -- "$stage/templates" "$package"
    mv -f -- "$command_stage" "$prefix/bin/init-repo"
    printf 'installed %s\n' "$prefix/bin/init-repo"
}

main "$@"
