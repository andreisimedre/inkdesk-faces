#!/bin/sh
# Downloads the inkface tool CI runs, checks it is the build named here, and puts it on PATH.
# A new build of the tool is a new release, and a change to this file.
set -eu
TAG=inkface-0.2.0
SHA256=a8fbe6443dde62096d11a0149864176e1375e54ac1493aca108159c2504a946e
URL="https://github.com/andreisimedre/inkdesk-faces/releases/download/$TAG/inkface-x86_64-linux"

dir="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/inkface-bin"
mkdir -p "$dir"
curl -fsSL --retry 3 -o "$dir/inkface" "$URL"
echo "$SHA256  $dir/inkface" | sha256sum -c -
chmod +x "$dir/inkface"
if [ -n "${GITHUB_PATH:-}" ]; then echo "$dir" >> "$GITHUB_PATH"; else echo "inkface is at $dir/inkface"; fi
