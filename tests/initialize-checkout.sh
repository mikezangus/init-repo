#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi

(
    cd "$2"
    git diff --no-index -- .githooks share/init-repo/.githooks
    git diff --no-index -- specifications/README.md share/init-repo/specifications/README.md
)
git clone -q --no-local --config core.symlinks=false -- "$2" checkout
cd checkout
git config user.name Tester
git config user.email test@example.invalid
if [ "$(git ls-files -- BSDmakefile GNUmakefile Makefile makefile)" != Makefile ]; then
    printf 'FAIL: expected Makefile as the only root Make entry point\n' >&2
    exit 1
fi
make -f Makefile check-document-references
./install.sh

for command in ./bin/init-repo "$PREFIX/bin/init-repo"; do
    before=$(git rev-parse HEAD)
    "$command"
    git diff --exit-code
    git diff --cached --exit-code
    if [ "$(git rev-parse HEAD)" != "$before" ]; then
        printf 'FAIL: %s changed the branch tip\n' "$command" >&2
        exit 1
    fi
    git ls-files --others -z > "$TMPDIR/additions"
    if [ -s "$TMPDIR/additions" ]; then
        git ls-files --others >&2
        printf 'FAIL: %s added files to the checkout\n' "$command" >&2
        exit 1
    fi

    if git commit --allow-empty -qm 'Check initialization'; then
        printf 'FAIL: malformed subject accepted after running %s\n' "$command" >&2
        exit 1
    fi
    if [ "$(git rev-parse HEAD)" != "$before" ]; then
        printf 'FAIL: rejected commit changed the branch tip\n' >&2
        exit 1
    fi
    git commit --allow-empty -qm 'test: check initialization'
done

printf '\nLocal instructions\n' >> AGENTS.md
cp AGENTS.md "$TMPDIR/expected"
printf '\nNew starter instructions\n' >> share/init-repo/AGENTS.md
printf 'New starter file\n' > share/init-repo/example.txt
./bin/init-repo
cmp "$TMPDIR/expected" AGENTS.md
cmp share/init-repo/example.txt example.txt
