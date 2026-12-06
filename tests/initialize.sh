#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi

source_dir=$2
scratch=$(pwd -P)
git config --global user.name Tester
git config --global user.email test@example.invalid
git config --global init.defaultBranch main

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

"$source_dir/install.sh"
mkdir -p "$PREFIX/share/init-repo/tests"
touch "$PREFIX/share/init-repo/tests/check-document-references.sh"
mkdir checkout
cp -R -- "$source_dir/.githooks" "$source_dir/bin" "$source_dir/install.sh" "$source_dir/share" checkout/
./checkout/install.sh
mv checkout moved-checkout
[ ! -e "$PREFIX/share/init-repo/tests" ] || fail 'reinstall shipped tests with the templates'
init=$PREFIX/bin/init-repo
[ -x "$init" ] || fail 'installation did not provide executable bin/init-repo'

mkdir incomplete
cd incomplete
[ -x "$PREFIX/share/init-repo/.githooks/pre-merge-commit" ] || fail 'installed hooks depend on the source checkout'
chmod -x "$PREFIX/share/init-repo/.githooks/pre-merge-commit"
if "$init"; then fail 'initializer accepted a disabled merge hook template'; fi
[ -z "$(ls -A)" ] || fail 'initializer changed the project before detecting the disabled template'
chmod +x "$PREFIX/share/init-repo/.githooks/pre-merge-commit"
cp "$PREFIX/share/init-repo/.githooks/commit-msg" "$TMPDIR/commit-msg"
: > "$PREFIX/share/init-repo/.githooks/commit-msg"
if "$init"; then fail 'initializer accepted an empty commit hook'; fi
[ -z "$(ls -A)" ] || fail 'initializer changed the project before detecting the empty hook'
cp "$TMPDIR/commit-msg" "$PREFIX/share/init-repo/.githooks/commit-msg"
cd "$scratch"

mkdir quota
cd quota
"$init"
rm specifications/README.md
if (ulimit -f 1 && "$init" >/dev/null 2>&1); then fail 'file size limit did not interrupt the copy'; fi
[ ! -e specifications/README.md ] || fail 'failed copy left a partial specifications guide'
"$init"
cmp "$PREFIX/share/init-repo/specifications/README.md" specifications/README.md
cd "$scratch"

mkdir 'new project'
cd 'new project'
"$init"
[ "$(git rev-parse --show-toplevel)" = "$(pwd -P)" ] || fail 'missing Git worktree in new project'
for file in README.md AGENTS.md specifications/README.md .gitignore .gitattributes Makefile; do
    [ -f "$file" ] || fail "missing starter file $file"
done
[ ! -e tests ] || fail 'initializer added tests to a fresh project'
if make -n check-document-references >/dev/null 2>&1; then fail 'starter Makefile exposes a reference check'; fi
printf '# Project\n' > README.md
printf '# Project instructions\n' > AGENTS.md
mkdir tests
printf '%s\n' 'exit 0' > tests/check-document-references.sh
git add -A
make check
git commit -qm 'chore: start the project'
"$init"
[ -z "$(git status --porcelain --untracked-files=all)" ] || fail 'second initialization changed the worktree'

printf 'staged trailing space \n' > note.txt
git add note.txt
printf 'clean worktree\n' > note.txt
if make check; then fail 'make check accepted staged trailing whitespace'; fi
before=$(git rev-parse HEAD)
if git commit -qm 'docs: add a note'; then
    fail 'ordinary commit accepted staged trailing whitespace'
fi
[ "$(git rev-parse HEAD)" = "$before" ] || fail 'rejected commit advanced HEAD'
git add note.txt
git commit -qm 'docs: add a note'

printf '<<<<<<< unresolved\n' >> note.txt
if make check; then fail 'make check accepted an unstaged conflict marker'; fi
git restore -- note.txt
make check

mkdir nested
cd nested
if "$init"; then fail 'initialization accepted a nested working directory'; fi
[ -z "$(ls -A)" ] || fail 'nested working directory was modified'

cd "$scratch"
git clone -q 'new project' clone
cd clone
[ -x .githooks/pre-commit ] || fail 'fresh clone lacks executable tracked pre-commit hook'
[ -x .githooks/commit-msg ] || fail 'fresh clone lacks executable tracked commit-msg hook'
[ -x .githooks/pre-merge-commit ] || fail 'fresh clone lacks executable tracked pre-merge-commit hook'
"$init"
[ -z "$(git status --porcelain --untracked-files=all)" ] || fail 'activating the hook modified cloned project files'
if git commit --allow-empty -qm 'Edit the cloned note.'; then fail 'clone accepted a malformed subject'; fi
printf 'cloned trailing space \n' > note.txt
git add note.txt
if git commit -qm 'docs: edit the cloned note'; then fail 'rerun in clone failed to activate tracked hook'; fi

cd "$scratch"
git init -q --bare bare.git
cd bare.git
if "$init"; then fail 'initialization accepted a bare repository'; fi
[ ! -e .git ] || fail 'bare repository gained a nested Git repository'
[ ! -e AGENTS.md ] || fail 'bare repository gained project files'

for makefile in Makefile GNUmakefile makefile BSDmakefile; do
    project=$(mktemp -d "$scratch/project.XXXXXXXX")
    git init -q "$project"
    cd "$project"
    mkdir specifications
    for file in AGENTS.md specifications/README.md .gitignore .gitattributes; do
        printf 'custom %s\n' "$file" > "$file"
    done
    if [ "$makefile" != Makefile ]; then printf 'Existing project\n' > README.md; fi
    printf 'check:\n\t@echo project-check\n' > "$makefile"
    git add -A
    git commit -qm 'Preserve these files.'
    if [ "$makefile" = Makefile ]; then
        hook_dir=.git/hooks
    else
        hook_dir=custom-hooks
        mkdir "$hook_dir"
        git config core.hooksPath "$hook_dir"
    fi
    printf '%s\n' '#!/bin/sh' 'touch .git/custom-hook-ran' > "$hook_dir/pre-commit"
    chmod +x "$hook_dir/pre-commit"
    "$init"
    git diff --exit-code HEAD -- README.md AGENTS.md specifications/README.md .gitignore .gitattributes "$makefile"
    [ -f README.md ] || fail 'initializer did not add a missing README at an existing Git root'
    [ "$(printf '%s\n' ./*[Mm]akefile)" = "./$makefile" ] || fail "initializer changed the set of Makefiles in the $makefile project"
    if [ "$makefile" != Makefile ]; then
        [ "$(git config --get core.hooksPath)" = "$hook_dir" ] || fail 'custom hooksPath changed'
    fi
    [ "$(make -sf "$makefile" check)" = project-check ] || fail "changed the project's $makefile"
    git add -A
    git commit --allow-empty -qm 'Use the project hook.'
    [ -f .git/custom-hook-ran ] || fail "initializer disabled $hook_dir/pre-commit"
done

cd "$scratch"
mkdir outside
git init -q linked
cd linked
ln -s ../outside specifications
"$init"
[ "$(readlink specifications)" = ../outside ] || fail 'specifications symlink changed'
[ -z "$(ls -A ../outside)" ] || fail 'initializer wrote through specifications symlink'

cd "$scratch"
git init -q library
git -C library commit --allow-empty -qm 'test: initialize library'
git init -q parent
cd parent
git -c protocol.file.allow=always submodule add -q ../library specifications
git -c protocol.file.allow=always submodule add -q ../library README.assets
"$init"
[ -f README.md ] || fail 'a submodule containing README assets blocked the default README'
[ -z "$(git -C specifications status --porcelain)" ] || fail 'added starter files inside a submodule'
git submodule deinit -q -f -- specifications
"$init"
[ -z "$(ls -A specifications)" ] || fail 'populated a deinitialized submodule'
git commit -qm 'test: add specifications submodule'
git rm --cached -q specifications
"$init"
[ -z "$(ls -A specifications)" ] || fail 'populated a submodule pending removal'
rmdir specifications
"$init"
[ ! -e specifications ] || fail 'recreated a removed submodule'

cd "$scratch"
git init -q nested-project
cd nested-project
git init -q specifications
"$init"
[ ! -e specifications/README.md ] || fail 'populated an independent nested repository'

cd "$scratch"
git init -q existing-directory
cd existing-directory
mkdir specifications
touch specifications/existing.txt
git add specifications
"$init"
cmp "$PREFIX/share/init-repo/specifications/README.md" specifications/README.md

cd "$scratch"
git init -q preserved
cd preserved
printf 'Existing documentation\n' > README.rst
touch AGENTS.md .gitignore
git add .
git commit -qm 'Record the existing foundation.'
git rm -q AGENTS.md
rm .gitignore
git worktree add -q --detach "$scratch/other-tree"
"$init"
[ ! -e README.md ] || fail 'a second README obscures the existing document'
[ ! -e AGENTS.md ] || fail 'initializer recreated a staged deletion'
[ ! -e .gitignore ] || fail 'initializer recreated an unstaged deletion'
if git config --local --get core.hooksPath; then fail 'changed configuration shared with a linked worktree'; fi
cd "$scratch/other-tree"
"$init"
[ -f Makefile ] || fail 'detached linked worktree did not receive starter files'

cd "$scratch"
git init -q inactive
cd inactive
mkdir .githooks
printf '%s\n' '#!/bin/sh' 'exit 1' > .githooks/post-checkout
chmod +x .githooks/post-checkout
"$init"
if git config --get core.hooksPath; then fail 'activated previously inactive custom hooks'; fi

for setup in samples disabled; do
    cd "$scratch"
    git init -q "default-hooks-$setup"
    cd "default-hooks-$setup"
    if [ "$setup" = disabled ]; then
        mkdir -p .git/hooks
        printf '%s\n' '#!/bin/sh' 'exit 1' > .git/hooks/commit-msg
        chmod -x .git/hooks/commit-msg
        original_hook=$(git hash-object .git/hooks/commit-msg)
    fi
    git commit --allow-empty -qm 'Plain subject'
    "$init"
    if [ "$setup" = disabled ]; then
        git commit --allow-empty -qm 'Plain subject' || fail 'initializer shadowed the disabled default commit-msg hook'
        if git config --get core.hooksPath; then fail 'changed hook lookup with a disabled default hook'; fi
        [ "$(git hash-object .git/hooks/commit-msg)" = "$original_hook" ] || fail 'changed the disabled default hook'
        [ ! -x .git/hooks/commit-msg ] || fail 'enabled the disabled default hook'
    else
        if git commit --allow-empty -qm 'Plain subject'; then fail 'default samples blocked starter hook activation'; fi
        git commit --allow-empty -qm 'test: use the starter hooks'
    fi
done

for setup in empty partial; do
    cd "$scratch"
    git init -q "unfinished-hooks-$setup"
    cd "unfinished-hooks-$setup"
    mkdir .githooks
    if [ "$setup" = partial ]; then
        cp "$PREFIX/share/init-repo/.githooks/commit-msg" .githooks/
    fi
    "$init"
    for hook in pre-commit pre-merge-commit commit-msg; do
        [ -x ".githooks/$hook" ] || fail "initialization left $hook missing from the $setup hook directory"
    done
    if git commit --allow-empty -qm 'Plain subject'; then fail "starter hooks stayed inactive after $setup setup"; fi
    git commit --allow-empty -qm 'test: complete starter hooks'
done

cd "$scratch"
git clone -q 'new project' sparse-hooks
cd sparse-hooks
git sparse-checkout set --no-cone '/.githooks/pre-commit' '/README.md'
"$init"
[ ! -e .githooks/commit-msg ] || fail 'initializer restored a sparse-excluded hook'
if git config --get core.hooksPath; then fail 'activated a sparse subset of the starter hooks'; fi
git commit --allow-empty -qm 'Plain subject'
git sparse-checkout set --no-cone '/.githooks/' '/README.md'
"$init"
if git commit --allow-empty -qm 'Plain subject'; then fail 'complete hooks in a sparse checkout stayed inactive'; fi
git commit --allow-empty -qm 'test: activate the complete starter hooks'

cd "$scratch"
git init -q previous
cd previous
mkdir .githooks
printf '%s\n' '#!/bin/sh' 'exec git diff --cached --check' > .githooks/pre-commit
chmod +x .githooks/pre-commit
git add .githooks
git commit -qm 'chore: record the original starter hook'
git config --local core.hooksPath .githooks
for project in previous previous-clone; do
    cd "$scratch"
    if [ "$project" = previous-clone ]; then git clone -q previous "$project"; fi
    cd "$project"
    "$init"
    [ -x .githooks/commit-msg ] || fail "$project did not receive the new hook"
    if git commit --allow-empty -qm 'Invalid subject'; then fail "$project missed the message check"; fi
done

cd "$scratch"
git clone -q previous previous-hook-pair
cd previous-hook-pair
cp "$source_dir/share/init-repo/.githooks/commit-msg" .githooks/commit-msg
git add .githooks/commit-msg
git commit -qm 'chore: record the existing message hook'
git config --local core.hooksPath .githooks
"$init"
[ -x .githooks/pre-merge-commit ] || fail 'initializer did not add the merge check to the existing hook pair'
git diff --exit-code HEAD -- .githooks/pre-commit .githooks/commit-msg

for deletion in staged unstaged; do
    cd "$scratch"
    git clone -q 'new project' "merge-hook-deleted-$deletion"
    cd "merge-hook-deleted-$deletion"
    git config --local core.hooksPath .githooks
    case "$deletion" in
        staged) git rm -q .githooks/pre-merge-commit ;;
        unstaged) rm .githooks/pre-merge-commit ;;
    esac
    before=$(git status --porcelain -- .githooks)
    "$init"
    [ ! -e .githooks/pre-merge-commit ] || fail "recreated $deletion deletion of the merge hook"
    [ "$(git status --porcelain -- .githooks)" = "$before" ] || fail "changed $deletion deletion of the merge hook"
done

for state in edited disabled deleted unstaged-removal symlink extra-file extra-link extra-dir inherited worktrees; do
    cd "$scratch"
    git clone -q previous "hooks-$state"
    cd "hooks-$state"
    git config --local core.hooksPath .githooks
    case "$state" in
        edited) printf 'exit 0\n' >> .githooks/pre-commit; git add .githooks/pre-commit ;;
        disabled) chmod -x .githooks/pre-commit; git add .githooks/pre-commit ;;
        deleted) git rm -q .githooks/pre-commit; mkdir -p .githooks ;;
        unstaged-removal) rm .githooks/pre-commit ;;
        symlink) mv .githooks/pre-commit original; ln -s ../original .githooks/pre-commit ;;
        extra-file) touch .githooks/.settings ;;
        extra-link) ln -s missing .githooks/post-checkout ;;
        extra-dir) mkdir .githooks/helpers ;;
        inherited)
            git config --local --unset core.hooksPath
            git config --global core.hooksPath .githooks ;;
        worktrees) git worktree add -q --detach "$scratch/old-linked" ;;
    esac
    "$init"
    [ ! -e .githooks/commit-msg ] || fail "added a hook to the $state setup"
    if [ "$state" = inherited ]; then
        if git config --local --get core.hooksPath; then fail 'shadowed inherited hook configuration'; fi
        git config --global --unset core.hooksPath
    fi
done

for state in edited disabled removed staged-removal; do
    cd "$scratch"
    git clone -q 'new project' "message-hook-$state"
    cd "message-hook-$state"
    case "$state" in
        edited) printf 'exit 0\n' >> .githooks/commit-msg; git add .githooks/commit-msg ;;
        disabled) chmod -x .githooks/commit-msg; git add .githooks/commit-msg ;;
        removed) rm .githooks/commit-msg ;;
        staged-removal) git rm -q .githooks/commit-msg ;;
    esac
    before=$(git status --porcelain -- .githooks)
    "$init"
    [ "$(git status --porcelain -- .githooks)" = "$before" ] || fail "changed $state commit-msg"
    if git config --get core.hooksPath; then fail "activated hooks with $state commit-msg"; fi
done
