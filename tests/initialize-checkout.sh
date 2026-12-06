#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi

git clone -q --no-local -- "$2" checkout
cd checkout
git config user.name Tester
git config user.email test@example.invalid
./install.sh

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
        if [ "$run" = second ]; then
            printf 'FAIL: second initialization added files\n' >&2
            exit 1
        fi
        xargs -0 -I '{}' git diff --no-index --exit-code -- \
            "$PREFIX/share/init-repo/{}" '{}' < "$TMPDIR/additions"
        git add --force --all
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
