# Repository initialization

The same install command, initializer, and Git hooks must work on macOS and Linux on x86-64 and ARM64, and inside Ubuntu on WSL 2 using its Linux filesystem. The project filesystem must support hard links. [Supported environments](../README.md#install) · [Project filesystem requirement](../README.md#initialize-a-project) · [Microsoft on WSL filesystems](https://learn.microsoft.com/en-us/windows/wsl/filesystems)

For a given release, the [platform test workflow](../.github/workflows/platforms.yml) identifies the operating system releases and architectures exercised. Its results establish which checks passed on those configurations.

## Adding starter files

When run in a directory outside a Git repository, `init-repo` initializes a Git working tree rooted at that directory. When run below the root of an existing working tree or inside a bare repository, it exits unsuccessfully without adding project files. [Project usage instructions](https://github.com/mikezangus/init-repo/blob/f298aad5e8be4d097f53bf23f796e2db55d2e76e/README.md#initialize-a-project) · [Fresh directory, nested directory, and bare repository cases](../tests/initialize.sh)

At the root of the new or existing working tree, the first run adds missing starter files and preserves existing contents. Every run preserves symlinks, including dangling links, and leaves staged and unstaged deletions intact. [Project preservation promise](https://github.com/mikezangus/init-repo/blob/f298aad5e8be4d097f53bf23f796e2db55d2e76e/README.md#initialize-a-project) · [Acceptance cases](../tests/initialize.sh)

When adding files inside an existing directory, stay within the selected working tree. Leave nested Git repositories and submodule paths untouched, including an empty directory left by deinitializing a submodule. [Git on nested repositories and deinitialized submodules](https://git-scm.com/docs/gitsubmodules#_forms) · [Initialization cases](../tests/initialize.sh)

A root file or symlink named `README` or `README.*` in any letter case takes the place of the starter `README.md`. A directory such as `README.assets/` can coexist with the starter README. The recognized root Make entry points are `Makefile`, `makefile`, `GNUmakefile`, and `BSDmakefile`. A staged or unstaged deletion reserves the same entry point. For example, while removal of `README.rst` is staged, leave `README.md` absent. Once removal is committed, supply the default on the next run if the project still has no such entry point. [Project decision](https://github.com/mikezangus/init-repo/commit/442d654fb588b7ea4397d0f84918cd8812bc058a) · [Git working-tree and index states](https://git-scm.com/docs/git-status#_short_format) · [Deletion and reinitialization cases](../tests/entry-point-deletions.sh)

## Activating Git hooks

In a single-worktree repository with the default hook setup, install and activate the starter hooks. In a fresh clone with unchanged executable starter hooks, activate them if there is no competing setup. Preserve custom or disabled hooks, pending hook deletions, and inherited hook settings. With multiple registered worktrees, leave the hook files and hook configuration as found. [Project hook policy](https://github.com/mikezangus/init-repo/blob/c24d3048f7549860c5acb7175763ba4dd5cb03f7/README.md#git-checks) · [Git worktree configuration](https://git-scm.com/docs/git-worktree#_configuration_file) · [Hook activation cases](../tests/initialize.sh)

A default hooks directory containing only Git's `.sample` files qualifies for starter hook activation. If the directory contains a disabled hook such as a non-executable `commit-msg`, preserve the hook and leave Git using that directory. [Git hook lookup and execute permissions](https://git-scm.com/docs/githooks#_description) · [Git's sample hook names](https://git-scm.com/docs/git-init#_template_directory) · [Commit behavior before and after initialization](../tests/initialize.sh)

If setup stops after creating `.githooks/` or copying some of the starter hooks, rerunning `init-repo` must complete installation and activate them when the hook setup still qualifies for activation. [Interrupted hook setup cases](../tests/initialize.sh)

When a sparse checkout excludes a tracked hook, preserve the existing hook lookup and leave the excluded file absent. The normal activation rules apply when the checkout includes every tracked hook. [Git sparse checkout](https://git-scm.com/docs/git-sparse-checkout) · [Sparse hook activation cases](../tests/initialize.sh)

## Commit messages

The starter hook requires a Conventional Commit subject on the first line of Git's proposed message and a blank line before any body, footers, or editor comments. The subject must survive Git's comment stripping. When Git chooses its comment marker automatically, the hook rejects a subject beginning with one of the candidate markers. It leaves the message file untouched. Git applies the requested cleanup after the hook returns. [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/#specification) · [Git hook input](https://git-scm.com/docs/githooks#_commit_msg) · [Git cleanup modes](https://git-scm.com/docs/git-commit#Documentation/git-commit.txt---cleanupmode) · [Git comment markers](https://git-scm.com/docs/git-config#Documentation/git-config.txt-corecommentChar) · [Git's candidate markers](https://github.com/git/git/blob/v2.43.0/builtin/commit.c#L643-L670) · [Commit cases](../tests/commit-messages.sh)

## Rerunning initialization

Within each working tree, remember the starter contents and executable mode for files supplied by the initializer and for existing files that exactly match their starter. Leave other pre-existing files in place. This allows a caller to rerun after a template update without granting permission to overwrite unrelated work. [Debian's comparison of the previous, incoming, and local file](https://www.debian.org/doc/debian-policy/ap-pkg-conffiles.html#automatic-handling-of-configuration-files-by-dpkg) · [Project update policy](../README.md#initialize-a-project) · [Existing project and conflict cases](../tests/refresh-starter-files.sh)

When only the starter has changed, update the working copy. When only the project has changed, keep the project version. When both have changed to the same contents and mode, accept that version. When the changes disagree, or applying the update would overwrite staged work, keep the project version, identify the conflict, and return a failure status on its first detection. A rerun after that notice keeps the local choice for that starter revision. Adopting the starter version makes the file eligible for future updates. The command must preserve the Git index and branch tip throughout. [Project update policy](../README.md#initialize-a-project) · [Existing project and conflict cases](../tests/refresh-starter-files.sh) · [Checkout update cases](../tests/initialize-checkout.sh)

A content update must preserve the project's read and write permissions. A README created with mode `0600` and a hook created with mode `0700` must retain those permissions when refreshed under a less restrictive file creation mask. [POSIX file copy semantics](https://man7.org/linux/man-pages/man1/cp.1p.html#DESCRIPTION) · [Permission checks before and after an update](../tests/refresh-starter-files.sh)

If a release stops supplying a file, leave the existing project copy in place. [Project update policy](../README.md#initialize-a-project) · [Removed starter case](../tests/refresh-starter-files.sh)

Once initialization succeeds, running the same version again with unchanged inputs must leave the working tree, Git index, and branch tip unchanged. [Checkout acceptance test](../tests/initialize-checkout.sh)

If copying a starter file fails, leave its destination available for a complete copy on retry. An incomplete file at that path would be preserved as existing project content. [File size limit and retry case](../tests/initialize.sh)

If another process creates the destination while the initializer is copying a starter file, preserve that directory entry, including a dangling symlink. [POSIX link creation and existing entries](https://pubs.opengroup.org/onlinepubs/9799919799/functions/link.html) · [Concurrent file creation case](../tests/concurrent-file-creation.sh)

## Installing the command

The installer stages the package download in the caller's temporary directory when `TMPDIR` is set to a nonempty directory path. It removes that download after success or a handled failure. [POSIX definition of TMPDIR](https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap08.html) · [Download location and cleanup cases](../tests/install-archive.sh)

The documented install command must report a failed download of either the installer or its package. An incomplete transfer, an empty command, or a package with a missing, empty, or non-executable starter hook must leave an existing installation usable. The initializer checks the installed hooks before creating any project files. [Install command](../README.md#install) · [Archive and download checks](../tests/install-archive.sh) · [Damaged hook cases](../tests/initialize.sh)

If an installation already holds the staging directory, another installer must stop and identify it. After a forced stop, the saved templates must remain available for manual recovery. [Recovery instructions](../README.md#interrupted-installations) · [Interruption checks](../tests/install-interruption.sh)
