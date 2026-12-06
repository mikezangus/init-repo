#!/bin/sh
set -eu

source_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 1' HUP INT TERM

env -i PATH="$PATH" HOME="$scratch" GIT_CONFIG_NOSYSTEM=1 LC_ALL=C \
    sh -eu -s -- "$source_dir" <<'TEST'
fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

git -c init.defaultBranch=main init -q "$HOME/project"
cd "$HOME/project"
git config user.name Tester
git config user.email test@example.invalid
git config core.hooksPath "$1/share/init-repo/.githooks"

accept() {
    git commit --allow-empty -qm "$1" || fail "rejected valid message [$1]"
}

reject() {
    before=$(git rev-parse HEAD)
    if git commit --allow-empty -qm "$1" >"$HOME/output" 2>&1; then
        fail "accepted malformed message [$1]"
    fi
    [ "$(git rev-parse HEAD)" = "$before" ] || fail "rejection advanced HEAD for [$1]"
}

accept 'docs: describe configuration'
accept 'SÉCURITÉ: document the disclosure process'
accept 'release.notes(Web API/v2): Record the changes.'
accept 'feat!: remove the old configuration'
accept 'FiX(Cache)!: drop stale cache entries'
accept 'fix: handle incomplete records

Keep the original record for review.
The migration guide uses the term "breaking change".

Include a reference to the retry.

Reviewed-by: A Reviewer
Refs #42'
accept 'feat: retire the legacy endpoint

BREAKING CHANGE: use the new endpoint
for clients sending batched requests.
Reviewed-by: A Reviewer'
accept 'feat: remove the old default

BREAKING-CHANGE: select a mode explicitly'

reject 'No conventional subject'
reject ': describe configuration'
reject 'fix:'
reject 'fix:missing space'
reject "$(printf 'fix:\twrong separator')"
reject 'fix:: repeated colon'
reject 'fix!!: repeated exclamation mark'
reject 'fix!(api): misplaced breaking marker'
reject 'fix(): empty scope'
reject 'fix( ): whitespace-only scope'
reject 'fix(api: unclosed scope'
reject 'two types: whitespace in the type'
reject 'docs: describe configuration
Body without a separating blank line.'
reject 'docs: describe configuration
Refs #42'
reject '# literal first line

docs: this is the second paragraph'

if git -c commit.cleanup=strip commit --cleanup=verbatim --allow-empty -qm '# kept in the commit

docs: this is the second paragraph'; then
    fail 'accepted a literal comment as the committed subject'
fi

GIT_EDITOR='printf "%s\n" "docs: describe editor setup" >>' \
    git commit -q --allow-empty || fail 'rejected a message entered after Git editor comments'
[ "$(git log -1 --format=%B)" = 'docs: describe editor setup' ] || fail 'unexpected edited message'

git checkout -qb topic
accept 'docs: describe the topic'
topic=$(git rev-parse HEAD)
git checkout -q main
before=$(git rev-parse HEAD)
if git merge --no-edit --no-ff topic >"$HOME/output" 2>&1; then
    fail 'accepted an unmodified Git merge subject'
fi
[ "$(git rev-parse HEAD)" = "$before" ] || fail 'rejected merge advanced HEAD'
if git rev-parse --verify --quiet MERGE_HEAD >/dev/null; then git merge --abort; fi
git merge -q --no-ff -m 'merge: incorporate topic' topic || fail 'rejected a conventional merge subject'
[ "$(git rev-parse HEAD^2)" = "$topic" ] || fail 'conventional merge did not incorporate the topic'
TEST
