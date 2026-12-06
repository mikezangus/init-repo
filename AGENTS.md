<!-- https://agents.md/ -->

# Repository instructions

## Project requirements

Use the [project specifications](specifications/) when implementing or reviewing project requirements.

## Starter templates

Run `./bin/init-repo` in a fresh checkout. Edit the files distributed to new projects in `share/init-repo/`, then rerun `./bin/init-repo` to apply those edits to the checkout's starter copies. Keep instructions for maintaining the initializer here.

## Shell scripts

Write the installed command, installer, and hooks for `/bin/sh`. In a script with helper functions, define the helpers first, put the steps of the command in a final `main` function, and call it with `main "$@"`. A script without helper functions can run its commands directly. [POSIX shell functions](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html#tag_19_09_05) · [Google Shell Style Guide on main](https://google.github.io/styleguide/shellguide.html#main)

## Tests

Run `make check` in the initializer checkout. Make discovers executable shell test suites directly under `tests/`. Put test helpers in `tests/support/`. The checks use Git, GNU Make, ShellCheck, and lychee.

Run acceptance tests through the installer, installed command, Make, or Git operation that the requirement describes. Use the [test runner](tests/support/run-in-test-directory.sh) for a temporary working directory, home directory, and installation prefix. For a preservation requirement, establish the original contents or Git state before running the command and compare afterward. [Google on testing through public APIs](https://abseil.io/resources/swe-book/html/ch12.html#test_via_public_apis)
