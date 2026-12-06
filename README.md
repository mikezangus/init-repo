<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# init-repo

`init-repo` keeps a shared starting point for Git projects in one place. It adds a Makefile, Git settings and hooks, and editable project instructions wherever those files are missing.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/mikezangus/init-repo/refs/heads/master/install.sh | sh
```

The command installs to `$HOME/.local/bin`. Add that directory to `PATH` if needed. To use another prefix, set `PREFIX` in the environment before installing. Run the same command to update. If the package download fails or the archive is truncated, the previous installation stays usable.

## Initialize a project

Run `init-repo` in the directory where the project should live. In an existing Git repository, run it from the root of the working tree.

Existing files, symlinks, and tracked deletions are preserved. Projects with custom hooks keep their setup.
