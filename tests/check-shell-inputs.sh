#!/bin/sh
set -eu

main() {
    if [ "${1-}" != --in-test-directory ]; then
        exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
    fi
    git init -q project
    cd project
    mkdir -p tests/support .githooks tools ignored "$TMPDIR/seen"
    cp "$2/Makefile" .
    cp "$2/tests/support/check-shell-files.sh" tests/support/
    printf 'ignored/\n' > .gitignore
    printf '#!/bin/sh\n' > '.githooks/new hook'
    printf '#!/usr/bin/env -S bash -e\n' > 'tools/new script'
    printf 'echo example\n' > 'tools/no interpreter.sh'
    printf 'text\n#!/bin/sh\n' > example
    printf '#!/usr/bin/python3\n' > .githooks/python
    : > ignored/untracked.sh
    : > ignored/tracked.sh
    : > tools/missing.sh
    git add -f ignored/tracked.sh tools/missing.sh
    rm tools/missing.sh
    ln -s 'no interpreter.sh' tools/link.sh
    cat > "$TMPDIR/checker" <<'CHECKER'
#!/bin/sh
set -eu
for path do
    mkdir -p "$TMPDIR/seen/$(dirname -- "$path")"
    touch "$TMPDIR/seen/$path"
done
CHECKER
    chmod +x "$TMPDIR/checker"
    make -s check-shell SHELLCHECK="$TMPDIR/checker"
    for path in '.githooks/new hook' 'tools/new script' 'tools/no interpreter.sh' ignored/tracked.sh; do
        [ -f "$TMPDIR/seen/$path" ] || { printf 'missing shell input: %s\n' "$path" >&2; return 1; }
    done
    for path in ignored/untracked.sh tools/missing.sh tools/link.sh example .githooks/python; do
        [ ! -e "$TMPDIR/seen/$path" ] || { printf 'unexpected shell input: %s\n' "$path" >&2; return 1; }
    done
    cat > 'tests/test with spaces.sh' <<'SUITE'
#!/bin/sh
touch "$TMPDIR/suite-ran"
SUITE
    chmod +x 'tests/test with spaces.sh'
    printf 'exit 1\n' > tests/nonexecutable.sh
    printf '/tests/ignored.sh\n' >> .gitignore
    printf '#!/bin/sh\nexit 1\n' > tests/ignored.sh
    chmod +x tests/ignored.sh
    make -s test
    test -f "$TMPDIR/suite-ran"
}

main "$@"
