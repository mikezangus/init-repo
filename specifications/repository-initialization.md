# Repository initialization

## Adding starter files

At the root of an existing working tree, `init-repo` adds missing starter files. It preserves existing files and symlinks, including dangling links, and leaves staged and unstaged deletions intact. [Project preservation promise](https://github.com/mikezangus/init-repo/blob/f298aad5e8be4d097f53bf23f796e2db55d2e76e/README.md#initialize-a-project) · [Acceptance cases](../tests/initialize.sh)

A root README named `README` or `README.*` in any letter case takes the place of the starter `README.md`. The recognized root Make entry points are `Makefile`, `makefile`, `GNUmakefile`, and `BSDmakefile`. A staged or unstaged deletion reserves the same entry point. For example, while removal of `README.rst` is staged, leave `README.md` absent. Once removal is committed, supply the default on the next run if the project still has no such entry point. [Project decision](https://github.com/mikezangus/init-repo/commit/442d654fb588b7ea4397d0f84918cd8812bc058a) · [Git working-tree and index states](https://git-scm.com/docs/git-status#_short_format) · [Deletion and reinitialization cases](../tests/entry-point-deletions.sh)

## Activating Git hooks

In a single-worktree repository with the default hook setup, install and activate the starter hooks. In a fresh clone with unchanged executable starter hooks, activate them if there is no competing setup. Preserve custom or disabled hooks, pending hook deletions, and inherited hook settings. With multiple registered worktrees, leave the hook files and hook configuration as found. [Project hook policy](https://github.com/mikezangus/init-repo/blob/c24d3048f7549860c5acb7175763ba4dd5cb03f7/README.md#git-checks) · [Git worktree configuration](https://git-scm.com/docs/git-worktree#_configuration_file) · [Hook activation cases](../tests/initialize.sh)

A default hooks directory containing only Git's `.sample` files qualifies for starter hook activation. If the directory contains a disabled hook such as a non-executable `commit-msg`, preserve the hook and leave Git using that directory. [Git hook lookup and execute permissions](https://git-scm.com/docs/githooks#_description) · [Git's sample hook names](https://git-scm.com/docs/git-init#_template_directory) · [Commit behavior before and after initialization](../tests/initialize.sh)

## Rerunning initialization

Once initialization succeeds, running the same version again with unchanged inputs must leave the working tree, Git index, and branch tip unchanged. [Checkout acceptance test](../tests/initialize-checkout.sh)

When a maintainer runs `./bin/init-repo` in the initializer's own checkout, replace the previously applied starter text at the beginning of each file that also holds checkout-specific content. Preserve all bytes after that text, including uncommitted additions. If a local edit changes the previous starter text, report the conflicting path and leave the files untouched. An installed command run in a project continues to follow the [file preservation rules](#adding-starter-files). [Maintainer workflow](../AGENTS.md#starter-templates) · [Refresh acceptance cases](../tests/refresh-starter-prefixes.sh)
