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
    rm -rf -- "$stage" || return 1
    if [ -n "$download" ]; then
        rm -rf -- "$download"
    fi
}

install_from_directory() {
    source_dir=$1
    prefix=${PREFIX:-$HOME/.local}
    package="$prefix/share/init-repo"
    stage="$prefix/share/.init-repo-install"
    command_stage=
    templates_staged=no

    mkdir -p -- "$prefix/bin" "$prefix/share"
    [ ! -d "$prefix/bin/init-repo" ] || return 1
    if ! mkdir -- "$stage"; then
        if [ -d "$stage" ]; then
            printf 'An installer is active or was interrupted at %s. See %s\n' "$stage" \
                'https://github.com/mikezangus/init-repo#interrupted-installations' >&2
        fi
        return 1
    fi
    trap cleanup EXIT
    trap 'exit 1' HUP INT TERM

    command_stage=$(mktemp "$prefix/bin/.init-repo.XXXXXXXX")
    install -m 755 "$source_dir/bin/init-repo" "$command_stage"
    if [ ! -s "$command_stage" ]; then
        printf '%s\n' 'Cannot install an empty init-repo command.' >&2
        return 1
    fi
    cp -R -- "$source_dir/share/init-repo" "$stage/templates"
    rm -- "$stage/templates/.githooks"
    cp -RH -- "$source_dir/share/init-repo/.githooks" "$stage/templates/.githooks"
    for hook in pre-commit commit-msg pre-merge-commit; do
        if [ ! -f "$stage/templates/.githooks/$hook" ] || [ ! -x "$stage/templates/.githooks/$hook" ] ||
            [ ! -s "$stage/templates/.githooks/$hook" ]; then
            printf 'Cannot install %s: expected a nonempty executable hook file.\n' "$hook" >&2
            return 1
        fi
    done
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

main() {
    download=
    if [ "${0##*/}" = install.sh ]; then
        checkout=$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd)
        if [ -f "$checkout/bin/init-repo" ] && [ -d "$checkout/share/init-repo" ]; then
            install_from_directory "$checkout"
            return
        fi
    fi

    download=$(mktemp -d "${TMPDIR:-/tmp}/init-repo.XXXXXXXX")
    trap 'rm -rf -- "$download"' EXIT
    trap 'exit 1' HUP INT TERM
    curl -fsSL https://github.com/mikezangus/init-repo/archive/refs/heads/master.tar.gz > "$download/package.tar.gz"
    tar -xzf "$download/package.tar.gz" -C "$download" --strip-components=1
    install_from_directory "$download"
}

main "$@"
