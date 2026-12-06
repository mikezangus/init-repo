#!/bin/sh
set -eu

source_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd -P)
suite=$source_dir/tests/${1##*/}
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
trap 'exit 1' HUP INT TERM

(
    cd "$scratch"
    directory=$(pwd -P)
    mkdir home tmp
    exec env -i GIT_CEILING_DIRECTORIES="$directory" GIT_CONFIG_NOSYSTEM=1 \
        HOME="$directory/home" LC_ALL=C PATH="$PATH" PREFIX="$directory/installed tools" \
        TMPDIR="$directory/tmp" "$suite" --in-test-directory "$source_dir"
)
