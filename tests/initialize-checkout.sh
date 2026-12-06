#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/run-in-test-directory.sh" "$0"
fi

git clone -q --no-local -- "$2" checkout
cd checkout
git config user.name Tester
git config user.email test@example.invalid
./install.sh

for run in first second; do
    before=$(git rev-parse HEAD)
    "$PREFIX/bin/init-repo"
    changes=$(git status --porcelain --untracked-files=all)
    if [ -n "$changes" ] || [ "$(git rev-parse HEAD)" != "$before" ]; then
        printf 'FAIL: %s initialization changed the checkout\n%s\n' "$run" "$changes" >&2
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
