#!/bin/sh
set -eu

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

check_private_permissions() {
    [ -n "$(find README.md -perm 0600 -print)" ] || fail 'expected mode 0600 on README.md'
    [ -n "$(find .githooks/pre-commit -perm 0700 -print)" ] || fail 'expected mode 0700 on the pre-commit hook'
}

main() {
    if [ "${1-}" != --in-test-directory ]; then
        exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
    fi
    scratch=$(pwd -P)
    package=$scratch/distribution
    starter=$package/share/init-repo
    init=$PREFIX/bin/init-repo
    mkdir "$package"
    cp -R -- "$2/bin" "$2/install.sh" "$2/share" "$package/"
    mkdir -p "$starter/.github/workflows"
    cat > "$starter/.github/workflows/check.yml" <<'WORKFLOW'
name: Check Git
on: push
jobs:
  git:
    runs-on: ubuntu-latest
    steps:
      - run: git --version
WORKFLOW
    "$package/install.sh"
    git config --global user.name Tester
    git config --global user.email tester@example.invalid

    mkdir fresh
    cd fresh
    "$init"
    git add .
    git commit -qm 'test: adopt starter files'

    cd "$scratch"
    git init -q existing
    cd existing
    mkdir -p .github/workflows specifications
    set -- README.md Makefile AGENTS.md .gitignore .gitattributes .github/workflows/check.yml
    for file do
        cp "$starter/$file" "$file"
        printf '\n# Project settings for %s\n' "$file" >> "$file"
    done
    cp "$starter/specifications/README.md" specifications/README.md
    git add .
    git commit -qm 'test: record existing project files'
    printf '%s\n' '#!/bin/sh' 'touch .git/project-index-hook-ran' > .git/hooks/post-index-change
    chmod +x .git/hooks/post-index-change
    "$init"
    [ ! -e .git/project-index-hook-ran ] || fail 'recording starter files invoked the project index hook'
    git diff --exit-code HEAD -- "$@"

    for file in "$@" specifications/README.md; do
        printf '\n# Revised starter for %s\n' "$file" >> "$starter/$file"
    done
    "$package/install.sh"
    "$init"
    git diff --exit-code HEAD -- "$@"
    cmp "$starter/specifications/README.md" specifications/README.md

    cd "$scratch/fresh"
    "$init"
    for file in "$@" specifications/README.md; do
        cmp "$starter/$file" "$file"
    done
    printf 'Work in progress\n' > notes
    git add notes
    before_index=$(git write-tree)
    before_head=$(git rev-parse HEAD)
    printf '\nProject overview\n' >> README.md
    cp README.md "$TMPDIR/project-readme"
    "$init"
    cmp "$TMPDIR/project-readme" README.md

    printf '\nProject setup instructions\n' >> "$starter/README.md"
    "$package/install.sh"
    if "$init" > "$TMPDIR/refresh-log" 2>&1; then fail 'conflicting README edits reported success'; fi
    grep -Eq '(^|[[:space:]])(\./)?README\.md([[:space:]:]|$)' "$TMPDIR/refresh-log" ||
        fail 'refresh did not identify the conflicting path'
    cmp "$TMPDIR/project-readme" README.md
    [ "$(git write-tree)" = "$before_index" ] || fail 'refresh changed the index'
    [ "$(git rev-parse HEAD)" = "$before_head" ] || fail 'refresh changed the branch tip'

    "$init"
    cmp "$TMPDIR/project-readme" README.md
    cp "$starter/README.md" README.md
    "$init"
    printf '\nRelease instructions\n' >> "$starter/README.md"
    mv "$starter/.github/workflows/check.yml" "$TMPDIR/retired-workflow"
    "$package/install.sh"
    [ ! -e "$PREFIX/share/init-repo/.github/workflows/check.yml" ] || fail 'retired workflow is still distributed'
    "$init"
    cmp "$starter/README.md" README.md
    cmp "$TMPDIR/retired-workflow" .github/workflows/check.yml
    [ "$(git write-tree)" = "$before_index" ] || fail 'resolving the conflict changed the index'
    [ "$(git rev-parse HEAD)" = "$before_head" ] || fail 'resolving the conflict changed the branch tip'

    cd "$scratch"
    git init -q staged
    cd staged
    "$init"
    git add .
    git commit -qm 'test: record the original starter'
    cp AGENTS.md "$TMPDIR/working-instructions"
    printf '\nInstructions ready to commit\n' >> AGENTS.md
    git add AGENTS.md
    before_index=$(git write-tree)
    cp "$TMPDIR/working-instructions" AGENTS.md
    printf '\nUpdated starter instructions\n' >> "$starter/AGENTS.md"
    "$package/install.sh"
    if "$init" > "$TMPDIR/staged-log" 2>&1; then fail 'overlooked conflicting staged instructions'; fi
    grep -F AGENTS.md "$TMPDIR/staged-log" >/dev/null || fail 'staged conflict did not identify the file'
    cmp "$TMPDIR/working-instructions" AGENTS.md
    [ "$(git write-tree)" = "$before_index" ] || fail 'refresh replaced the staged instructions'

    git restore --staged -- AGENTS.md
    cp "$starter/AGENTS.md" AGENTS.md
    git config --local --unset core.hooksPath
    printf '%s\n' '#!/bin/sh' 'touch .git/local-hook-ran' > .githooks/pre-commit
    cp .githooks/pre-commit "$TMPDIR/local-hook"
    printf '\nexit 0\n' >> "$starter/.githooks/pre-commit"
    "$package/install.sh"
    if "$init" > "$TMPDIR/hook-log" 2>&1; then fail 'conflicting hook edits reported success'; fi
    grep -F .githooks/pre-commit "$TMPDIR/hook-log" >/dev/null || fail 'hook conflict did not identify the file'
    cmp "$TMPDIR/local-hook" .githooks/pre-commit
    [ -x .githooks/pre-commit ] || fail 'changed the executable mode of a custom hook'
    if git config --get core.hooksPath; then fail 'activated the customized hook directory'; fi
    git commit --allow-empty -qm 'Plain subject'
    [ ! -e .git/local-hook-ran ] || fail 'Git ran the previously inactive hook'
    "$init"
    cmp "$TMPDIR/local-hook" .githooks/pre-commit
    if git config --get core.hooksPath; then fail 'activated a customized hook after acknowledging the conflict'; fi

    cd "$scratch"
    git init -q private
    cd private
    (umask 077 && "$init")
    check_private_permissions
    printf '\nPrivate project setup\n' >> "$starter/README.md"
    printf '\nexit 0\n' >> "$starter/.githooks/pre-commit"
    "$package/install.sh"
    (umask 022 && "$init")
    cmp "$starter/README.md" README.md
    cmp "$starter/.githooks/pre-commit" .githooks/pre-commit
    check_private_permissions

    cd "$scratch"
    git init -q interrupted
    cd interrupted
    "$init"
    git config --local --unset core.hooksPath
    printf '\nexit 0\n' >> "$starter/.githooks/pre-merge-commit"
    "$package/install.sh"
    mkdir "$scratch/commands"
    system_cp=$(command -v cp)
    export system_cp
    cat > "$scratch/commands/cp" <<'COPY'
#!/bin/sh
set -eu
for argument do
    if [ "$argument" = "$PREFIX/share/init-repo/.githooks/pre-merge-commit" ]; then
        rm .githooks/commit-msg
    fi
done
exec "$system_cp" "$@"
COPY
    chmod +x "$scratch/commands/cp"
    PATH="$scratch/commands:$PATH" "$init" > "$TMPDIR/interrupted-log" 2>&1 || :
    [ ! -e .githooks/commit-msg ] || fail 'the commit hook was not removed during the update'
    if git config --get core.hooksPath; then fail 'activated hooks after one disappeared during the update'; fi
}

main "$@"
