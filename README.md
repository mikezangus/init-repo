<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# init-repo

`init-repo` starts a Git repository with editable project instructions, a place to write requirements, and checks for commits. It can also add missing starter files to an existing repository.

## Install and run

Run `./install.sh` from this checkout. By default it installs the command in `$HOME/.local/bin` and the templates in `$HOME/.local/share/init-repo`. Put the bin directory on `PATH`. To install elsewhere, set `PREFIX` before running the installer. Reinstalling replaces the installed templates.

```sh
mkdir my-project
cd my-project
init-repo
```

For an existing project, run `init-repo` from the root of the working tree. It preserves existing files, symlinks, and tracked deletions. Run it after cloning to enable unchanged starter hooks in the new checkout. It preserves custom hooks and leaves shared Git settings alone when there are linked worktrees. [Git worktree configuration](https://git-scm.com/docs/git-worktree#_configuration_file)

## Checks in a generated project

Run `make check` to find whitespace errors and conflict markers introduced by staged changes or unstaged edits to tracked files. With the starter hooks enabled, Git checks the staged changes before an ordinary commit and before creating an automatic merge commit. To check work already committed on a branch, run `git diff --check BASE...HEAD` with the intended base branch or commit. [Git diff](https://git-scm.com/docs/git-diff)

The commit-message hook checks the Conventional Commits subject and the blank line before a body or footer. Git's default merge subjects and temporary autosquash subjects fail this check. To supply a merge subject, use a command such as `git merge --no-ff -m 'merge: integrate the parser changes' feature`. [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/#specification) · [Git hooks](https://git-scm.com/docs/githooks)

The starter Makefile also provides `make check-document-references`. Run it to check the opening reference in root and nested `README.md` and `AGENTS.md` files. It reports the path and expected URL. To require it in the project's ordinary checks, add it as a prerequisite of `check`.

## Check the initializer

In this checkout, `make check` lints the shell scripts, checks the opening references and local Markdown links, and tests installation, reruns, commits, and merges in temporary repositories. It requires Git, GNU Make, ShellCheck, and lychee on `PATH`. [ShellCheck](https://github.com/koalaman/shellcheck) · [lychee](https://github.com/lycheeverse/lychee)
