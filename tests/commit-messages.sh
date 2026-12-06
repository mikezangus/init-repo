#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi
source_dir=$2

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

git -c init.defaultBranch=main init -q "$HOME/project"
cd "$HOME/project"
git config user.name Tester
git config user.email test@example.invalid
"$source_dir/install.sh"
"$PREFIX/bin/init-repo"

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

cat > .git/insert-subject <<'EDITOR'
#!/bin/sh
set -eu
cp "$1" "$TMPDIR/editor-template"
{
    printf '%s\n' 'docs: describe editor setup'
    cat "$TMPDIR/editor-template"
} > "$1"
EDITOR
chmod +x .git/insert-subject
GIT_EDITOR=.git/insert-subject git commit -q --allow-empty || fail 'rejected a subject above Git editor comments'
[ "$(git log -1 --format=%B)" = 'docs: describe editor setup' ] || fail 'unexpected edited message'

printf '%s\n' '# Draft note' '' 'docs: describe editor setup' > .git/draft-message
editor='cp .git/draft-message'
before=$(git rev-parse HEAD)
if GIT_EDITOR="$editor" git commit --allow-empty --cleanup=verbatim -q; then
    fail 'accepted a comment as the verbatim subject'
fi
[ "$(git rev-parse HEAD)" = "$before" ] || fail 'rejected draft advanced HEAD'
cmp .git/draft-message .git/COMMIT_EDITMSG || fail 'rewrote the rejected draft'

printf '%s\n' 'docs: quote a review' '' '# keep this verbatim' > .git/draft-message
GIT_EDITOR="$editor" git commit --allow-empty --cleanup=verbatim -q || fail 'rejected a quoted body'
git cat-file commit HEAD | sed '1,/^$/d' > "$TMPDIR/saved-message"
cmp .git/draft-message "$TMPDIR/saved-message" || fail 'changed a verbatim message'

printf '%s\n' 'docs: describe editor setup' '' 'Body text' > .git/draft-message
before=$(git rev-parse HEAD)
if GIT_EDITOR="$editor" git -c core.commentChar=d commit --allow-empty -q; then
    fail "accepted a subject beginning with Git's comment marker"
fi
[ "$(git rev-parse HEAD)" = "$before" ] || fail 'rejected comment subject advanced HEAD'

printf '%s\n' ';docs: describe editor setup' '' 'Body text' > .git/draft-message
if GIT_EDITOR="$editor" git -c core.commentChar=Auto commit --allow-empty -q --edit -m '# editor draft'; then
    fail "accepted a subject beginning with Git's automatically chosen comment marker"
fi
[ "$(git rev-parse HEAD)" = "$before" ] || fail 'rejected ambiguous subject advanced HEAD'

git config core.commentChar AUTO
accept '_docs: use a type with an underscore'
git -c core.commentChar=';' commit --allow-empty -qm '@docs: use a fixed comment marker' ||
    fail 'applied a superseded automatic comment marker setting'
git config --unset core.commentChar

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
