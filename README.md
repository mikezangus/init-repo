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

The tracked pre-commit hook checks the staged diff. To check committed work on a branch, use `git diff --check BASE...HEAD` with the intended base branch or commit. [Git diff](https://git-scm.com/docs/git-diff)

The commit-msg hook checks the Conventional Commits subject and the blank line before any body or footers. For example, `fix: handle an empty file`, `docs(guide): describe installation`, and `feat(api)!: replace the response format` are valid subjects. A scope is optional. Custom types and mixed case are allowed. Authors choose the type that describes the change and can declare a breaking change with `!` or an uppercase `BREAKING CHANGE:` or `BREAKING-CHANGE:` footer. [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/#specification)

The same subject rule applies to messages Git presents during a merge. Supply a subject such as `git merge --no-ff -m 'chore: integrate the parser changes' feature`. Git's temporary autosquash subjects (`fixup!`, `amend!`, and `squash!`) also fail this local check. Hooks can be bypassed, and a client hook only checks operations that invoke it. [Git hooks](https://git-scm.com/docs/githooks#_commit_msg) · [Git commit](https://git-scm.com/docs/git-commit)

Running `init-repo` enables the starter hooks in a new repository or a fresh clone containing the unchanged hooks. Rerunning it in a repository using the unchanged pre-commit starter adds the commit-msg hook. Custom hook setups and tracked deletions are preserved. In a repository with multiple linked worktrees, hook setup stays with the project because local Git configuration is shared. [Git worktree configuration](https://git-scm.com/docs/git-worktree#_configuration_file)
