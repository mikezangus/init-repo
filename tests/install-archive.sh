#!/bin/sh
set -eu

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

stream_installer() {
    cat < "$source_dir/install.sh" | sh
}

check_cleanup() {
    [ -z "$(ls -A .)" ] || fail 'download left files in the invoking directory'
    [ -z "$(ls -A "$TMPDIR")" ] || fail 'download left temporary files'
}

main() {
    if [ "${1-}" != --in-test-directory ]; then
        exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
    fi
    source_dir=$2
    scratch=$(pwd -P)
    archive=$scratch/init-repo.tar.gz
    git -C "$source_dir" archive --worktree-attributes --format=tar.gz --prefix=init-repo-revision/ HEAD > "$archive"
    tar -tzf "$archive" > contents
    if grep -E '^init-repo-revision/(tests/|specifications/|Makefile$)' contents; then
        fail 'installation archive includes project maintenance files'
    fi

    mkdir transport client
    cat > transport/curl <<'TRANSPORT'
#!/bin/sh
set -eu
for arg do
    if [ "$arg" = https://github.com/mikezangus/init-repo/archive/refs/heads/master.tar.gz ]; then
        cat -- "$TEST_ARCHIVE"
        exit "$TEST_DOWNLOAD_STATUS"
    fi
done
exit 1
TRANSPORT
    chmod +x transport/curl
    PATH=$scratch/transport:$PATH
    TEST_ARCHIVE=$archive
    TEST_DOWNLOAD_STATUS=0
    export PATH TEST_ARCHIVE TEST_DOWNLOAD_STATUS
    cd client
    stream_installer
    check_cleanup
    printf '\nPrevious installation\n' >> "$PREFIX/share/init-repo/AGENTS.md"
    cp "$PREFIX/share/init-repo/AGENTS.md" "$scratch/previous-instructions"

    TEST_DOWNLOAD_STATUS=1
    if stream_installer; then fail 'failed transfer reported success'; fi
    cmp "$scratch/previous-instructions" "$PREFIX/share/init-repo/AGENTS.md"
    check_cleanup

    TEST_DOWNLOAD_STATUS=0
    TEST_ARCHIVE=$scratch/truncated.tar.gz
    size=$(wc -c < "$archive")
    head -c "$((size / 2))" "$archive" > "$TEST_ARCHIVE"
    if stream_installer; then fail 'truncated archive reported success'; fi
    cmp "$scratch/previous-instructions" "$PREFIX/share/init-repo/AGENTS.md"
    check_cleanup

    rm -- "$archive" "$TEST_ARCHIVE"
    cd "$scratch"
    mkdir project
    cd project
    "$PREFIX/bin/init-repo"
    cmp "$scratch/previous-instructions" AGENTS.md
    [ -s specifications/README.md ] || fail 'missing specification guide'
    git config user.name Tester
    git config user.email test@example.invalid
    git add .
    git commit -qm 'chore: initialize repository'
    if git commit --allow-empty -qm 'Invalid subject'; then
        fail 'downloaded installation did not enforce the commit message hook'
    fi
}

main "$@"
