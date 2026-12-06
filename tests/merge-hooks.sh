#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi
source_dir=$2

git init -qb main project
cd project
"$source_dir/install.sh"
"$PREFIX/bin/init-repo"
git config user.email tester@example.invalid
git config user.name Tester
git add .
git commit -qm 'chore: initialize project'
base=$(git rev-parse HEAD)

git switch -qc incoming
printf 'note with trailing whitespace \n' > note
git add note
git commit --no-verify -qm 'docs: add note'

git switch -q main
if git merge --no-ff -qm 'merge: incorporate note' incoming; then
    printf '%s\n' 'FAIL: merge accepted trailing whitespace' >&2
    exit 1
fi
if [ "$(git rev-parse HEAD)" != "$base" ]; then
    printf '%s\n' 'FAIL: rejected merge advanced HEAD' >&2
    exit 1
fi
git merge --abort

git switch -q incoming
printf 'corrected note\n' > note
git commit -qam 'docs: correct note'
incoming=$(git rev-parse HEAD)
git switch -q main
git merge --no-ff -qm 'merge: incorporate corrected note' incoming
if [ "$(git rev-parse HEAD^2)" != "$incoming" ]; then
    printf '%s\n' 'FAIL: merge did not include the corrected note' >&2
    exit 1
fi
