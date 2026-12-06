<!-- https://agents.md/ -->

# Repository instructions

## Starter templates

Files in `share/init-repo/` are copied into other projects. Keep instructions for maintaining the initializer in this checkout. Change a template when the instruction should also apply in a generated project.

## Shell scripts

Write the installed command, installer, and hooks for `/bin/sh`. In a script with helper functions, define the helpers first, put the steps of the command in a final `main` function, and call it with `main "$@"`. A script without helper functions can run its commands directly. [POSIX shell functions](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html#tag_19_09_05) · [Google Shell Style Guide on main](https://google.github.io/styleguide/shellguide.html#main)
