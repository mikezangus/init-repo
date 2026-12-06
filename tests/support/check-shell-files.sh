#!/bin/sh
set -eu

regular_file() {
    [ -f "$1" ] || return 1
    while [ "$1" != . ]; do
        [ ! -L "$1" ] || return 1
        set -- "${1%/*}"
    done
}

select_files() {
    kind=$1
    shift
    for path do
        path=./$path
        regular_file "$path" || continue
        if [ "$kind" = suite ]; then
            case ${path#./tests/} in */*) continue ;; *.sh) ;; *) continue ;; esac
            [ -x "$path" ] || continue
        else
            case $path in
            *.sh|*.bash|*.bats|*.dash|*.ksh) ;;
            *)
                LC_ALL=C awk '
                    NR == 1 {
                        shell = /^#![[:blank:]]*([^[:blank:]]*\/)?(env[[:blank:]]+(-S[[:blank:]]+)?)?(sh|bash|bats|dash|ksh|ksh88|ksh93)([[:space:]]|$)/
                        exit
                    }
                    END { exit !shell }
                ' "$path" || continue ;;
            esac
        fi
        printf '%s\0' "$path"
    done
}

main() {
    if [ "${1-}" = --select ]; then
        shift
        select_files "$@"
        return
    fi

    kind=shell
    if [ "${1-}" = --tests ]; then
        kind=suite
        shift
    fi
    scratch=$(mktemp -d)
    trap 'rm -rf -- "$scratch"' EXIT
    trap 'exit 1' HUP INT TERM
    git ls-files --cached --others --exclude-standard -z > "$scratch/files"
    xargs -0 "$0" --select "$kind" < "$scratch/files" > "$scratch/selected"
    if [ -s "$scratch/selected" ]; then
        xargs -0 "$@" < "$scratch/selected"
    fi
}

main "$@"
