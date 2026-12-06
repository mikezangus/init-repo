#!/bin/sh
set -eu

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

expect_missing_reference() {
    if make -s check-document-references > "$TMPDIR/result" 2>&1; then
        fail "accepted missing or misplaced reference in $1"
    fi
    grep -F -- "$1" "$TMPDIR/result" >/dev/null || fail "did not identify $1"
}

main() {
    if [ "${1-}" != --in-test-directory ]; then
        exec "$(dirname -- "$0")/run-in-test-directory.sh" "$0"
    fi
    source_dir=$2
    readme_guide=https://google.github.io/styleguide/docguide/READMEs.html
    agents_guide=https://agents.md/
    git init -qb main project
    cd project
    printf '# Existing project\n' > README.md
    git add README.md
    "$source_dir/bin/init-repo"
    make -s check
    expect_missing_reference README.md
    printf '\n[README guide](%s)\n' "$readme_guide" > README.md
    make -s check-document-references

    mkdir -p 'two words/module' ignored links existing
    printf '%s\n' 'ignored/' 'existing/' >> .gitignore
    touch ignored/AGENTS.md README.rst 'two words/readme.md' links/target
    ln -s target links/AGENTS.md
    readme='two words/module/README.md'
    agents='two words/module/AGENTS.md'
    printf '%s\n' '---' 'title: Module' '---' '' "<!-- $readme_guide -->" > "$readme"
    printf '%s\n' '---' 'title: Instructions' '...' "[$agents_guide]($agents_guide) [More](https://example.org/)" > "$agents"
    make -s check-document-references

    printf '# Module\n\n%s\n' "$readme_guide" > "$readme"
    expect_missing_reference "$readme"
    printf '%s\n' "<!-- ${readme_guide}.old -->" > "$readme"
    expect_missing_reference "$readme"
    printf '%s' "<!-- $readme_guide -->" > "$readme"
    printf '%s\n' "<!-- $readme_guide -->" > "$agents"
    expect_missing_reference "$agents"
    printf '%s\n' "<!-- $agents_guide -->" > "$agents"

    touch existing/README.md
    git add -f existing/README.md
    expect_missing_reference existing/README.md
    rm existing/README.md
    make -s check-document-references

    git add -f "$readme" "$agents"
    mv 'two words' "$TMPDIR/external"
    ln -s "$TMPDIR/external" 'two words'
    printf 'External file\n' > "$TMPDIR/external/module/README.md"
    make -s check-document-references
}

main "$@"
