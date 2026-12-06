#!/bin/sh
set -eu

if [ "${1-}" != --in-test-directory ]; then
    exec "$(dirname -- "$0")/support/run-in-test-directory.sh" "$0"
fi

"$2/install.sh"
mkdir commands project
system_cp=$(command -v cp)
export system_cp
cat > commands/cp <<'SH'
#!/bin/sh
set -eu
for argument do
    if [ "$argument" = "$PREFIX/share/init-repo/AGENTS.md" ]; then
        ln -s missing-instructions AGENTS.md
    fi
done
exec "$system_cp" "$@"
SH
chmod +x commands/cp
PATH=$(pwd -P)/commands:$PATH
cd project
"$PREFIX/bin/init-repo"
if [ ! -L AGENTS.md ] || [ "$(readlink AGENTS.md)" != missing-instructions ] || [ -e missing-instructions ]; then
    printf '%s\n' 'FAIL: initialization replaced or wrote through a dangling link created during copying' >&2
    exit 1
fi
cmp README.md "$PREFIX/share/init-repo/README.md"
