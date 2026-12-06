<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# init-repo

`init-repo` keeps a shared starting point for Git projects in one place. It adds a Makefile, Git settings and hooks, and editable project instructions wherever those files are missing.

## Install

Sign in to the GitHub CLI with an account that can read this private repository. Run this from any directory.

```sh
(
  set -e
  package=$(mktemp -d)
  trap 'rm -rf "$package"' EXIT
  gh api repos/mikezangus/init-repo/tarball > "$package/init-repo.tar.gz"
  tar -xzf "$package/init-repo.tar.gz" -C "$package" --strip-components=1
  "$package/install.sh"
)
```

The command installs to `$HOME/.local/bin`. Add that directory to `PATH` if needed. To use another prefix, set `PREFIX` in the environment before installing. Run the same command to update.

## Initialize a project

Run `init-repo` in the directory where the project should live. In an existing Git repository, run it from the root of the working tree.

```sh
mkdir my-project
cd my-project
init-repo
```

Existing files, symlinks, and tracked deletions are preserved. After cloning an initialized project, run `init-repo` to enable its starter hooks in that checkout. Projects with custom hooks keep their setup.

## Develop the initializer

From a source checkout, run `./bin/init-repo` to enable the hooks. Run `make check` to check the shell scripts and Markdown and exercise the installer and generated projects. The suite uses Git, GNU Make, ShellCheck, and lychee.
