<!-- This README explains how to install init-repo and what happens when it runs in a working tree. -->

# init-repo

`init-repo` starts a Git repository in the current directory or fills in missing foundation files at the root of an existing working tree. Project-specific requirements come from the project itself.

## Install and run

From this checkout, run `./install.sh`. The installer places the command in `$HOME/.local/bin` and its templates in `$HOME/.local/share/init-repo`. Reinstalling replaces the installed template directory. Set `PREFIX` to choose another installation prefix. Put its `bin` directory on `PATH`.

```sh
mkdir my-project
cd my-project
init-repo
```

Run the same command from the root of an existing project or a fresh clone. Git uses its configured initial branch. Existing files, symlinks, and tracked deletions are preserved. Existing README formats and makefiles keep their place. The starter README begins with an HTML comment for its future author. The agent instructions point to the method for deriving requirements from the work.

## Git checks

The starter `make check` checks staged and unstaged diffs for conflict markers and whitespace errors under Git's whitespace configuration. Add project-specific checks as their requirements become known. [Git diff](https://git-scm.com/docs/git-diff#Documentation/git-diff.txt---check)

The tracked pre-commit hook checks the staged diff. Running `init-repo` enables it for a new repository or a clone containing the unchanged starter hook. Existing hook configurations, active default hooks, and custom hook directories keep control. In a repository with multiple linked worktrees, hook setup stays with the project because local Git configuration is shared. [Git hooks](https://git-scm.com/docs/githooks) · [Git worktree configuration](https://git-scm.com/docs/git-worktree#_configuration_file)
