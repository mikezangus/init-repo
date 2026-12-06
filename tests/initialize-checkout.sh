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
rm README.md
git rm -q .gitignore
before_index=$(git write-tree)

revision=0
for command in ./bin/init-repo ./bin/init-repo "$PREFIX/bin/init-repo"; do
    revision=$((revision + 1))
    printf '\nGuide revision %s\n' "$revision" >> share/init-repo/specifications/README.md
    printf '%s\n' '#!/bin/sh' "echo $revision > .git/observed-hook" 'exit 1' > share/init-repo/.githooks/pre-commit
    if [ "$command" = "$PREFIX/bin/init-repo" ]; then ./install.sh; fi
    "$command"
    cmp share/init-repo/specifications/README.md specifications/README.md
    cmp share/init-repo/.githooks/pre-commit .githooks/pre-commit
    cmp "$TMPDIR/expected" AGENTS.md
    cmp share/init-repo/example.txt example.txt
    if [ -e README.md ] || [ -e .gitignore ] || [ "$(git write-tree)" != "$before_index" ]; then
        printf 'FAIL: refresh restored a pending deletion or changed the index\n' >&2
        exit 1
    fi
    if git commit --allow-empty -qm 'test: invoke the refreshed hook'; then
        printf 'FAIL: commit ran without the refreshed pre-commit hook\n' >&2
        exit 1
    fi
    if [ "$(cat .git/observed-hook)" != "$revision" ]; then
        printf 'FAIL: Git did not invoke hook revision %s\n' "$revision" >&2
        exit 1
    fi
done

rm specifications/README.md
git rm -q -f .githooks/pre-commit
before_index=$(git write-tree)
./bin/init-repo
if [ -e specifications/README.md ] || [ -e .githooks/pre-commit ] || [ "$(git write-tree)" != "$before_index" ]; then
    printf 'FAIL: refresh restored a shared file pending deletion or changed the index\n' >&2
    exit 1
fi
