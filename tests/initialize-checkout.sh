#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi

git clone -q --no-local -- "$2" checkout
cd checkout
git config user.name Tester
git config user.email test@example.invalid
if [ "$(git ls-files -- BSDmakefile GNUmakefile Makefile makefile)" != Makefile ]; then
    printf 'FAIL: expected Makefile as the only root Make entry point\n' >&2
    exit 1
fi
make -f Makefile check-document-references
./install.sh
(
    cd "$PREFIX/share/init-repo"
    find . -type f -exec sh -ec '
        checkout=$1
        shift
        for path do
            cmp -n "$(wc -c < "$path")" "$path" "$checkout/$path"
        done
    ' sh "$2" {} +
)

for run in first second; do
    before=$(git rev-parse HEAD)
    "$PREFIX/bin/init-repo"
    git diff --exit-code
    git diff --cached --exit-code
    if [ "$(git rev-parse HEAD)" != "$before" ]; then
        printf 'FAIL: %s initialization changed the branch tip\n' "$run" >&2
        exit 1
    fi
    git ls-files --others -z > "$TMPDIR/additions"
    if [ -s "$TMPDIR/additions" ]; then
        git ls-files --others >&2
        printf 'FAIL: %s initialization added files to the checkout\n' "$run" >&2
        exit 1
    fi

    if git commit --allow-empty -qm 'Check initialization'; then
        printf 'FAIL: %s initialization accepted a malformed commit subject\n' "$run" >&2
        exit 1
    fi
    if [ "$(git rev-parse HEAD)" != "$before" ]; then
        printf 'FAIL: rejected commit changed the branch tip\n' >&2
        exit 1
    fi
    git commit --allow-empty -qm 'test: check initialization'
done
