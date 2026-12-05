#!/bin/sh
set -eu

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 1' HUP INT TERM

env -i PATH="$PATH" HOME="$scratch/home" TMPDIR="$scratch/tmp" PREFIX="$scratch/installed tools" \
    GIT_CONFIG_NOSYSTEM=1 GIT_CEILING_DIRECTORIES="$scratch" LC_ALL=C \
    sh -eu -s -- "$source_dir" "$scratch" <<'TEST'
source_dir=$1
cd "$2"
scratch=$(pwd -P)
mkdir -p "$HOME" "$TMPDIR"
git config --global user.name Tester
git config --global user.email test@example.invalid
git config --global init.defaultBranch main

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

"$source_dir/install.sh"
touch "$PREFIX/share/init-repo/removed-template"
"$source_dir/install.sh"
[ ! -e "$PREFIX/share/init-repo/removed-template" ] || fail 'reinstall retained an obsolete template'
init=$PREFIX/bin/init-repo
[ -x "$init" ] || fail 'installation did not provide executable bin/init-repo'

mkdir 'new project'
cd 'new project'
"$init"
[ "$(git rev-parse --show-toplevel)" = "$(pwd -P)" ] || fail 'missing Git worktree in new project'
for file in README.md AGENTS.md specifications/README.md .gitignore .gitattributes Makefile; do
    [ -f "$file" ] || fail "missing starter file $file"
done
make check
git add -A
git commit -qm 'Start the project.'
"$init"
[ -z "$(git status --porcelain --untracked-files=all)" ] || fail 'second initialization changed the worktree'

printf 'staged trailing space \n' > note.txt
git add note.txt
printf 'clean worktree\n' > note.txt
before=$(git rev-parse HEAD)
if git commit -qm 'Add a note.'; then
    fail 'ordinary commit accepted staged trailing whitespace'
fi
[ "$(git rev-parse HEAD)" = "$before" ] || fail 'rejected commit advanced HEAD'
git add note.txt
git commit -qm 'Add a note.'

mkdir nested
cd nested
if "$init"; then fail 'initialization accepted a nested working directory'; fi
[ -z "$(ls -A)" ] || fail 'nested working directory was modified'

cd "$scratch"
git clone -q 'new project' clone
cd clone
[ -x .githooks/pre-commit ] || fail 'fresh clone lacks executable tracked pre-commit hook'
"$init"
[ -z "$(git status --porcelain --untracked-files=all)" ] || fail 'activating the hook modified cloned project files'
printf 'cloned trailing space \n' > note.txt
git add note.txt
if git commit -qm 'Edit the cloned note.'; then fail 'rerun in clone failed to activate tracked hook'; fi

cd "$scratch"
git init -q --bare bare.git
cd bare.git
if "$init"; then fail 'initialization accepted a bare repository'; fi
[ ! -e .git ] && [ ! -e AGENTS.md ] || fail 'bare repository gained project files'

for makefile in Makefile GNUmakefile makefile BSDmakefile; do
    cd "$scratch"
    git init -q "project-$makefile"
    cd "project-$makefile"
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
    if [ "$makefile" != Makefile ]; then
        [ ! -e Makefile ] || fail "initializer installed competing Makefile alongside $makefile"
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
[ -L specifications ] && [ "$(readlink specifications)" = ../outside ] || fail 'specifications symlink changed'
[ -z "$(ls -A ../outside)" ] || fail 'initializer wrote through specifications symlink'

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
[ ! -e AGENTS.md ] && [ ! -e .gitignore ] || fail 'initializer recreated a tracked deletion'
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
TEST
