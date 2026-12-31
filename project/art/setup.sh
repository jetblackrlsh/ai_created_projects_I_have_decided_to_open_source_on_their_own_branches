#!/bin/sh
set -eu
mkdir -p "${1:?supply workspace folder}"
cd "$1"
node -e 'if (+process.versions.node.split(".")[0]<22) process.exit(1)'
pin=207aff0c0af27032b1ef0ff84747c11c971d2e50
if [ ! -e orc-lab ]; then
 git clone https://github.com/TheOrcDev/orc-blood.git orc-lab
 git -C orc-lab checkout --detach "$pin"
fi
[ "$(git -C orc-lab rev-parse HEAD)" = "$pin" ] || { echo "Different ORC checkout. Use a fresh workspace."; exit 1; }
if [ ! -e orc ]; then
cat > orc <<'LAUNCH'
#!/bin/sh
root="$(cd "$(dirname "$0")" && pwd)"
export ORC_HOME="$root/.orc-tools"
exec node "$root/orc-lab/cli/orc.mjs" "$@"
LAUNCH
chmod +x orc
fi
ORC_HOME="$PWD/.orc-tools" node orc-lab/cli/orc.mjs doctor --install
