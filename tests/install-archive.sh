#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/run-in-test-directory.sh" "$0"
fi

git -C "$2" archive --worktree-attributes --format=tar.gz --prefix=init-repo-revision/ HEAD > init-repo.tar.gz
mkdir package
tar -xzf init-repo.tar.gz --strip-components=1 -C package
for path in tests specifications Makefile; do
    if [ -e "package/$path" ]; then
        printf 'FAIL: installation archive includes project maintenance file or directory %s\n' "$path" >&2
        exit 1
    fi
done
./package/install.sh
rm -r -- package init-repo.tar.gz

mkdir project
cd project
"$PREFIX/bin/init-repo"
if [ ! -s specifications/README.md ]; then
    printf 'FAIL: missing specification guide\n' >&2
    exit 1
fi
git config user.name Tester
git config user.email test@example.invalid
git add .
git commit -qm 'chore: initialize repository'
if git commit --allow-empty -qm 'Invalid subject'; then
    printf 'FAIL: archive installation did not enforce the commit message hook\n' >&2
    exit 1
fi
