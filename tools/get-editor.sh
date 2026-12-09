#!/bin/sh
# Puts the face editor into the site, at site/editor/: downloads the build named here, checks
# its SHA-256, unpacks it and adds this repository's sample data. The editor is a static page
# that draws with InkDesk's renderer as WebAssembly; its NOTICES.txt lists the licences of the
# fonts, icons and crates in it. A new build of the editor is a new release, and a change here.
#
#   tools/get-editor.sh            after tools/check.sh, which builds site/
set -eu
cd "$(dirname "$0")/.."
TAG=editor-0.3.0
SHA256=e645fc726a70bf651af275c69481ceba2c8c61f341dc4a8f3aac4d638b869912
URL="https://github.com/andreisimedre/inkdesk-faces/releases/download/$TAG/inkdesk-editor-0.3.0.tar.gz"

tmp="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/inkdesk-editor.tar.gz"
curl -fsSL --retry 3 -o "$tmp" "$URL"
if command -v sha256sum >/dev/null; then sum="sha256sum"; else sum="shasum -a 256"; fi
echo "$SHA256  $tmp" | $sum -c -
rm -rf site/editor
mkdir -p site/editor
tar -xzf "$tmp" -C site/editor
cp sample-data.json site/editor/sample-data.json
echo "The editor is in site/editor/."
