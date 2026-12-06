<!-- https://google.github.io/styleguide/docguide/READMEs.html#what-to-put-in-your-readme -->

# init-repo

`init-repo` starts a Git repository in the current directory or fills in missing foundation files at the root of an existing working tree. Project-specific requirements come from the project itself.

## Install and run

From this checkout, run `./install.sh`. The installer places the command in `$HOME/.local/bin` and its templates in `$HOME/.local/share/init-repo`. Reinstalling replaces the installed template directory. Set `PREFIX` to choose another installation prefix. Put its `bin` directory on `PATH`.

```sh
mkdir my-project
cd my-project
init-repo
```

Run the same command from the root of an existing project or a fresh clone. Git uses its configured initial branch. Existing files, symlinks, and tracked deletions are preserved. Existing README formats and makefiles keep their place.

## Git checks

In a generated project, the starter `make check` checks staged changes and unstaged edits to tracked files for new conflict markers and whitespace errors. The pre-commit hook checks only the staged changes. To check changes already committed on a branch, run `git diff --check BASE...HEAD` with the intended base branch or commit. [Git diff](https://git-scm.com/docs/git-diff)

The local commit-msg hook checks the Conventional Commits subject and the blank line before a body or footer. Git's generated merge and autosquash subjects fail this check. For a merge commit, supply a subject with `git merge -m`. [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/#specification) · [Git hooks](https://git-scm.com/docs/githooks#_commit_msg)

Running `init-repo` enables the starter hooks in a new repository or a fresh clone containing the unchanged hooks. Rerunning it in a repository using the unchanged pre-commit starter adds the commit-msg hook. Custom hook setups and tracked deletions are preserved. In a repository with multiple linked worktrees, hook setup stays with the project because local Git configuration is shared. [Git worktree configuration](https://git-scm.com/docs/git-worktree#_configuration_file)
