#!/bin/sh
set -eu

is_regular_document() {
    [ -f "$1" ] || return 1
    while [ ! -L "$1" ]; do
        case $1 in
            */*) set -- "${1%/*}" ;;
            *) return 0 ;;
        esac
    done
    return 1
}

check_documents() {
    status=0
    for path do
        is_regular_document "$path" || continue
        case ${path##*/} in
            AGENTS.md) guide=https://agents.md/ ;;
            README.md) guide=https://google.github.io/styleguide/docguide/READMEs.html ;;
            *) continue ;;
        esac
        if ! awk -F '[[:space:]<>()]+' -v guide="$guide" '
            { sub(/\r$/, "") }
            NR == 1 && /^---$/ { metadata = 1; next }
            metadata && /^(---|\.\.\.)$/ { metadata = 0; next }
            metadata || /^[[:space:]]*$/ { next }
            {
                for (i = 1; i <= NF; i++) if ($i == guide) found = 1
                exit
            }
            END { exit !found }
        ' < "$path"; then
            printf '%s: put %s on the first content line\n' "$path" "$guide" >&2
            status=1
        fi
    done
    return "$status"
}

main() {
    if [ "${1-}" = -- ]; then
        shift
        check_documents "$@"
        return
    fi

    files=$(mktemp)
    trap 'rm -f -- "$files"' EXIT
    trap 'exit 1' HUP INT TERM
    git ls-files --cached --others --exclude-standard -z -- \
        ':(glob)**/AGENTS.md' \
        ':(glob)**/README.md' > "$files"
    xargs -0 "$0" -- < "$files"
}

main "$@"
