#!/bin/sh
set -eu

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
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
    install_command=$(awk '/^```sh$/ { getline; print; exit }' "$source_dir/README.md")
    [ -n "$install_command" ] || fail 'README has no install command'
    scratch=$(pwd -P)
    archive=$scratch/init-repo.tar.gz
    git -C "$source_dir" archive --worktree-attributes --format=tar.gz --prefix=init-repo-revision/ HEAD > "$archive"
    tar -tzf "$archive" > contents
    if grep -E '^init-repo-revision/(\.githooks/|tests/|specifications/|Makefile$)' contents; then
        fail 'installation archive includes project maintenance files'
    fi

    TMPDIR="$scratch/download space"
    mkdir transport client "$TMPDIR"
    cat > transport/curl <<'TRANSPORT'
#!/bin/sh
set -eu
for arg do
    case "$arg" in
        https://raw.githubusercontent.com/mikezangus/init-repo/refs/heads/master/install.sh)
            cat -- "$TEST_INSTALLER"
            exit "$TEST_INSTALLER_STATUS" ;;
        https://github.com/mikezangus/init-repo/archive/refs/heads/master.tar.gz)
            if [ -z "$(find "$TMPDIR" -type f -print)" ]; then
                printf '%s\n' 'FAIL: package download did not create a file in TMPDIR' >&2
                exit 1
            fi
            cat -- "$TEST_ARCHIVE"
            exit "$TEST_DOWNLOAD_STATUS" ;;
    esac
done
exit 1
TRANSPORT
    chmod +x transport/curl
    PATH=$scratch/transport:$PATH
    TEST_ARCHIVE=$archive
    TEST_DOWNLOAD_STATUS=0
    TEST_INSTALLER=$source_dir/install.sh
    TEST_INSTALLER_STATUS=1
    export PATH TEST_ARCHIVE TEST_DOWNLOAD_STATUS TEST_INSTALLER TEST_INSTALLER_STATUS
    cd client
    if sh -c "$install_command"; then fail 'failed bootstrap transfer reported success'; fi
    [ ! -e "$PREFIX/bin/init-repo" ] || fail 'command ran after a failed bootstrap transfer'
    TEST_INSTALLER_STATUS=0
    sh -c "$install_command"
    check_cleanup
    printf '\n' >> "$PREFIX/bin/init-repo"
    cp "$PREFIX/bin/init-repo" "$scratch/previous-command"
    printf '\nPrevious installation\n' >> "$PREFIX/share/init-repo/AGENTS.md"
    cp "$PREFIX/share/init-repo/AGENTS.md" "$scratch/previous-instructions"

    TEST_DOWNLOAD_STATUS=1
    if sh -c "$install_command"; then fail 'failed transfer reported success'; fi
    cmp "$scratch/previous-instructions" "$PREFIX/share/init-repo/AGENTS.md"
    check_cleanup

    TEST_DOWNLOAD_STATUS=0
    TEST_ARCHIVE=$scratch/truncated.tar.gz
    size=$(wc -c < "$archive")
    head -c "$((size / 2))" "$archive" > "$TEST_ARCHIVE"
    if sh -c "$install_command"; then fail 'truncated archive reported success'; fi
    cmp "$scratch/previous-instructions" "$PREFIX/share/init-repo/AGENTS.md"
    check_cleanup

    mkdir "$scratch/package"
    tar -xzf "$archive" -C "$scratch/package"
    command_file=$scratch/package/init-repo-revision/bin/init-repo
    cp "$command_file" "$scratch/command"
    : > "$command_file"
    tar -czf "$TEST_ARCHIVE" -C "$scratch/package" init-repo-revision
    if sh -c "$install_command"; then fail 'installed an empty command'; fi
    cmp "$scratch/previous-command" "$PREFIX/bin/init-repo"
    cmp "$scratch/previous-instructions" "$PREFIX/share/init-repo/AGENTS.md"
    check_cleanup
    cp "$scratch/command" "$command_file"
    hook=$scratch/package/init-repo-revision/share/init-repo/.githooks/commit-msg
    for state in disabled empty missing; do
        case "$state" in
            disabled) chmod -x "$hook" ;;
            empty) chmod +x "$hook"; : > "$hook" ;;
            missing) rm "$hook" ;;
        esac
        tar -czf "$TEST_ARCHIVE" -C "$scratch/package" init-repo-revision
        if sh -c "$install_command"; then fail "installed an archive containing a $state commit hook"; fi
        cmp "$scratch/previous-command" "$PREFIX/bin/init-repo"
        cmp "$scratch/previous-instructions" "$PREFIX/share/init-repo/AGENTS.md"
        check_cleanup
    done

    rm -- "$archive" "$TEST_ARCHIVE"
    cd "$scratch"
    mkdir project
    cd project
    "$PREFIX/bin/init-repo"
    cmp "$scratch/previous-instructions" AGENTS.md
    git -C "$source_dir" show HEAD:share/init-repo/specifications/README.md > "$scratch/release-guide"
    cmp "$scratch/release-guide" specifications/README.md || fail 'installed guide differs from the release'
    git config user.name Tester
    git config user.email test@example.invalid
    git add .
    git commit -qm 'chore: initialize repository'
    if git commit --allow-empty -qm 'Invalid subject'; then
        fail 'downloaded installation did not enforce the commit message hook'
    fi
}

main "$@"
