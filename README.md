<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# init-repo

`init-repo` sets up a new or existing Git working tree with shared starter files. Run it in the project directory to add missing files. Run it again after updating the starter to refresh files the project has kept as supplied.

## Install

Install from a shell on macOS or Linux. On Windows, use Ubuntu under WSL 2 and keep the project on its Linux filesystem. macOS users can install Git with `xcode-select --install` if prompted. [Apple Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) · [Install WSL](https://learn.microsoft.com/en-us/windows/wsl/install)

```sh
installer=$(curl -fsSL https://raw.githubusercontent.com/mikezangus/init-repo/refs/heads/master/install.sh) && sh -c "$installer"
```

The command installs to `$HOME/.local/bin`. Add that directory to `PATH` if needed. To use another prefix, set `PREFIX` in the environment before installing. Run the same command to update. If the package download fails or the archive is truncated, the previous installation stays usable.

### Interrupted installations

If the installer reports an active or interrupted installation, let any installer using that prefix finish. After a forced stop, confirm it has exited. Move the reported staging directory to an unused name. If `share/init-repo` is missing under the prefix and the saved directory contains `previous`, move `previous` back to `share/init-repo`. Run the install command again. Once it succeeds, the saved directory and the interrupted installer's temporary `bin/.init-repo.*` file can be removed.

## Initialize a project

Run `init-repo` in the directory where the project should live. In an existing Git repository, run it from the root of the working tree. The project filesystem must support hard links so a file created during initialization can be preserved.

In an existing project, the first run adds missing starter files. An existing README or Make entry point keeps its name and contents. Project instructions, ignore rules, Git attributes, and CI workflows keep their contents. With one working tree and Git's default hook setup, the initializer activates the starter hooks. Projects with custom or disabled hooks keep their setup. Symlinks and pending tracked deletions are preserved.

After updating the installed starter, rerun `init-repo` at the project root. It remembers the contents and executable mode of files it supplied or found identical to the starter. That record is local to the Git working tree. A fresh clone starts with no record, so existing files that differ from the starter keep their contents. A later run updates a recorded file when only the starter changed. If a release stops shipping a file, the project keeps its copy.

If the project and the starter changed the same file differently, the command keeps the project version, names the conflict, and exits unsuccessfully. Other eligible files can still be updated in that run. Review the changes and rerun to keep the local version, or copy the desired changes from the starter before rerunning. The command leaves staging and committing to the project.
