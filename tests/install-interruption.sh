#!/bin/sh
set -eu

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

initialize_project() (
    mkdir "$1"
    cd "$1"
    "$PREFIX/bin/init-repo"
    [ -x .githooks/pre-commit ] || fail 'installed command and templates did not initialize a project'
)

interrupt_install() (
    previous=$1
    publish=$2
    mkdir "$previous-$publish"
    cd "$previous-$publish"
    PREFIX=$(pwd -P)/prefix
    export PREFIX
    if [ "$previous" = existing ]; then
        mkdir -p "$PREFIX/bin" "$PREFIX/share/init-repo"
        printf 'previous executable\n' > original-command
        cp original-command "$PREFIX/bin/init-repo"
        chmod +x "$PREFIX/bin/init-repo"
        touch "$PREFIX/share/init-repo/previous-template"
    fi

    case "$publish" in
        command) destination=$PREFIX/bin/init-repo ;;
        templates) destination=$PREFIX/share/init-repo ;;
    esac
    request=$(pwd -P)/interrupt
    touch "$request"
    if PATH="$wrapper_dir:$PATH" INTERRUPT_AFTER="$destination" INTERRUPT_REQUEST="$request" \
        "$source_dir/install.sh"; then
        fail 'interrupted installer reported success'
    fi
    [ ! -e "$request" ] || fail 'installer failed before the requested interruption'

    if [ "$publish" = command ]; then
        cmp "$source_dir/bin/init-repo" "$PREFIX/bin/init-repo"
        [ ! -e "$PREFIX/share/init-repo/previous-template" ] || fail 'new command retained superseded templates'
        initialize_project before-retry
    elif [ "$previous" = existing ]; then
        cmp original-command "$PREFIX/bin/init-repo"
        [ -x "$PREFIX/bin/init-repo" ] || fail 'existing command lost executable mode'
        [ -f "$PREFIX/share/init-repo/previous-template" ] || fail 'existing templates were discarded'
        [ ! -e "$PREFIX/share/init-repo/AGENTS.md" ] || fail 'incomplete update added templates'
    else
        [ ! -e "$PREFIX/bin/init-repo" ] || fail 'incomplete first installation left a command'
        [ ! -e "$PREFIX/share/init-repo" ] || fail 'incomplete first installation left templates'
    fi
    "$source_dir/install.sh"
    initialize_project after-retry
)

main() {
    if [ "${1-}" != --in-test-directory ]; then
        exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
    fi
    source_dir=$2
    REAL_MV=$(command -v mv)
    export REAL_MV
    wrapper_dir=$(pwd -P)/interruption
    mkdir "$wrapper_dir"
    ln -s "$source_dir/tests/support/interrupt-after-move.sh" "$wrapper_dir/mv"

    for previous in first existing; do
        for publish in templates command; do
            interrupt_install "$previous" "$publish"
        done
    done
}

main "$@"
