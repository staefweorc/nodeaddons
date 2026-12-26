#!/usr/bin/env sh
#
# Checks the package as a consumer gets it: packs the tarball, installs it into
# a throwaway project outside the repo, compiles the addon there and imports it.
# Catches broken "exports" or "files" that in-repo tests cannot see.
#
# Expects dist/ to be built already. Usage: scripts/pack-check.sh

set -eu

cd "$(dirname "$0")/.."

[ -d dist ] || { echo "error: dist/ is missing; build first" >&2; exit 1; }

name="$(node -p 'require("./package.json").name')"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

npm pack --ignore-scripts --silent --pack-destination "$work" >/dev/null

mkdir "$work/consumer"
cd "$work/consumer"
printf '{ "name": "consumer", "private": true, "type": "module" }\n' >package.json
npm install --silent "$work"/*.tgz

if [ -e "node_modules/$name/build" ]; then
	echo "error: the tarball contains build/, which only fits the machine that packed it" >&2
	exit 1
fi

# npm skips a dependency's install script until the project approves it.
npm install-scripts approve "$name"
npm rebuild "$name"

# Importing the bare name exercises the "exports" map.
node --input-type=module -e "
const addon = await import(\"$name\");
if (Object.keys(addon).length === 0) throw new Error(\"no exports\");
"
echo "$name installs, compiles and imports."
