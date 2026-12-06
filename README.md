<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# init-repo

`init-repo` keeps a shared starting point for Git projects in one place. It adds a Makefile, Git settings and hooks, and editable project instructions wherever those files are missing.

## Install

```sh
installer=$(curl -fsSL https://raw.githubusercontent.com/mikezangus/init-repo/refs/heads/master/install.sh) && sh -c "$installer"
```

The command installs to `$HOME/.local/bin`. Add that directory to `PATH` if needed. To use another prefix, set `PREFIX` in the environment before installing. Run the same command to update. If the package download fails or the archive is truncated, the previous installation stays usable.

### Interrupted installations

If the installer reports an active or interrupted installation, let any installer using that prefix finish. After a forced stop, confirm it has exited. Move the reported staging directory to an unused name. If `share/init-repo` is missing under the prefix and the saved directory contains `previous`, move `previous` back to `share/init-repo`. Run the install command again. Once it succeeds, the saved directory and the interrupted installer's temporary `bin/.init-repo.*` file can be removed.

## Initialize a project

Run `init-repo` in the directory where the project should live. In an existing Git repository, run it from the root of the working tree.

Existing files, symlinks, and tracked deletions are preserved. Projects with custom hooks keep their setup.
