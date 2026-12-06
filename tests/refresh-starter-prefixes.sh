#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

expect_refresh() {
    index=$(git write-tree)
    head=$(git rev-parse HEAD)
    cat "$starter" "$TMPDIR/local" > "$TMPDIR/expected"
    ./bin/init-repo
    cmp "$TMPDIR/expected" AGENTS.md || fail "$1 changed checkout-specific bytes or supplied the wrong starter"
    [ "$(git write-tree)" = "$index" ] || fail "$1 changed the index"
    [ "$(git rev-parse HEAD)" = "$head" ] || fail "$1 advanced the branch"
}

git config --global user.name Tester
git config --global user.email test@example.invalid
git clone -q --no-local -- "$2" maintainer
scratch=$(pwd -P)
cd maintainer
starter=share/init-repo/AGENTS.md
cp "$starter" "$TMPDIR/original"
printf 'This line occurs in both sections.\n' > "$TMPDIR/overlap"
cat "$TMPDIR/overlap" > "$TMPDIR/local"
printf 'Staged local text' >> "$TMPDIR/local"
cat "$starter" "$TMPDIR/local" > AGENTS.md
git add AGENTS.md
printf '\nUnstaged local text' >> "$TMPDIR/local"
cat "$starter" "$TMPDIR/local" > AGENTS.md

cat "$TMPDIR/overlap" >> "$starter"
git commit --only -qm 'test: extend the starter' -- "$starter"
expect_refresh 'committed template growth'
git diff --binary > "$TMPDIR/first-run"
expect_refresh 'second initialization'
git diff --binary > "$TMPDIR/second-run"
cmp "$TMPDIR/first-run" "$TMPDIR/second-run" || fail 'second initialization changed the worktree again'

cp "$TMPDIR/original" "$starter"
git add "$starter"
expect_refresh 'staged template shrinkage'
printf 'Replacement without a final newline' > "$starter"
expect_refresh 'unstaged template replacement'

cp AGENTS.md "$TMPDIR/reconciled"
printf 'Edited the shared prefix\n' > AGENTS.md
cat "$TMPDIR/local" >> AGENTS.md
printf '\nNew shared instruction\n' >> "$starter"
printf '\nprefix-refresh-example\n' >> share/init-repo/.gitignore
index=$(git write-tree)
git diff --binary > "$TMPDIR/before-conflict"
if ./bin/init-repo > "$TMPDIR/report" 2>&1; then fail 'initializer accepted a local edit to the shared prefix'; fi
grep -F 'AGENTS.md' "$TMPDIR/report" >/dev/null || fail 'conflict report omitted the affected file'
git diff --binary > "$TMPDIR/after-conflict"
cmp "$TMPDIR/before-conflict" "$TMPDIR/after-conflict" || fail 'a prefix conflict partially updated the checkout'
[ "$(git write-tree)" = "$index" ] || fail 'a prefix conflict changed the index'
cp "$TMPDIR/reconciled" AGENTS.md
expect_refresh 'retry after restoring the prefix'
grep -Fx 'prefix-refresh-example' .gitignore >/dev/null || fail 'retry skipped the other changed starter'

mkdir "$scratch/interrupt"
ln -s "$2/tests/support/interrupt-after-move.sh" "$scratch/interrupt/mv"
REAL_MV=$(command -v mv)
export REAL_MV
cat "$TMPDIR/overlap" >> "$starter"
printf 'ignore-after-retry\n' >> share/init-repo/.gitignore
touch "$TMPDIR/request"
if PATH="$scratch/interrupt:$PATH" INTERRUPT_AFTER=AGENTS.md INTERRUPT_REQUEST="$TMPDIR/request" \
    ./bin/init-repo; then fail 'interrupted refresh reported success'; fi
[ ! -e "$TMPDIR/request" ] || fail 'refresh stopped before the requested interruption'
expect_refresh 'retry after interruption'
cmp share/init-repo/.gitignore .gitignore || fail 'retry lost a change to another starter'
expect_refresh 'rerun after recovery'

cd "$scratch"
mkdir independent
cd independent
"$2/install.sh"
"$PREFIX/bin/init-repo"
mkdir -p share/init-repo
cp AGENTS.md share/init-repo/AGENTS.md
printf '\nIndependent project instructions' >> AGENTS.md
git add -A
git commit -qm 'test: record the independent project'
"$scratch/maintainer/bin/init-repo"
git diff --exit-code HEAD || fail 'running the checkout command in another project changed its files'

cd "$scratch"
mkdir installed-project
cd installed-project
git init -q
PREFIX=$(pwd -P) "$2/install.sh"
cp -R "$2/checkout" .
printf 'Project-specific root instructions\n' > AGENTS.md
git add .
./bin/init-repo
git diff --exit-code -- AGENTS.md || fail 'installing under the project root replaced its instructions'
