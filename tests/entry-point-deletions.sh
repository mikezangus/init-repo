#!/bin/sh
set -eu

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

check_pending_deletions() {
    before=$(git status --porcelain --untracked-files=no)
    "$PREFIX/bin/init-repo"
    [ "$(git status --porcelain --untracked-files=no)" = "$before" ] || fail "changed Git state during $1"
    for file in README.md Makefile "$2" "$3"; do
        if [ -e "$file" ] || [ -L "$file" ]; then
            fail "added $file during $1"
        fi
    done
}

main() {
    if [ "${1-}" != --in-test-directory ]; then
        exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
    fi
    scratch=$(pwd -P)
    "$2/install.sh"
    git init -q project
    cd project
    git config user.name Tester
    git config user.email test@example.invalid
    mkdir nested README.assets README
    touch nested/README.txt README.assets/diagram.txt README/example.txt README-old rEaDmE.rst GNUmakefile
    git add .
    git commit -qm 'test: record project entry points'

    git rm -q rEaDmE.rst GNUmakefile
    check_pending_deletions 'staged deletions' rEaDmE.rst GNUmakefile
    git restore --staged -- rEaDmE.rst GNUmakefile
    check_pending_deletions 'unstaged deletions' rEaDmE.rst GNUmakefile
    git add -u
    git commit -qm 'test: remove project entry points'
    "$PREFIX/bin/init-repo"
    [ -f README.md ] || fail 'a removed README or an unrelated file or directory blocked the default README'
    [ -f Makefile ] || fail 'committed deletion blocked the default Makefile'

    cd "$scratch"
    git init -q unborn
    cd unborn
    touch readme makefile
    git add readme makefile
    rm readme makefile
    check_pending_deletions 'unstaged deletions before the first commit' readme makefile

    cd "$scratch"
    git init -q linked-readme
    cd linked-readme
    touch guide.txt
    ln -s guide.txt README.txt
    "$PREFIX/bin/init-repo"
    [ ! -e README.md ] || fail 'added a second README alongside a linked README'
    rm guide.txt
    "$PREFIX/bin/init-repo"
    [ ! -e README.md ] || fail 'added a second README alongside a dangling README link'
    [ "$(readlink README.txt)" = guide.txt ] || fail 'changed the README symlink'
}

main "$@"
