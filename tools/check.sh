#!/usr/bin/env bash
# Checks every face and builds the gallery's site into site/, as CI does.
#
#   tools/check.sh [BASE]
#
# With BASE (a commit, the pull request's base), a face changed since BASE must have a higher
# version, and no face may be removed or renamed. Uses `inkface` from PATH, or $INKFACE.
# Writes a summary of the changed faces to $GITHUB_STEP_SUMMARY when it is set.
set -euo pipefail
cd "$(dirname "$0")/.."

INKFACE="${INKFACE:-inkface}"
BASE="${1:-}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
failed=0
fail() { echo "error: $*" >&2; failed=1; }

# Folder names: a reverse-DNS id, lower case, nothing a shell or a URL would treat specially.
ID_RE='^[a-z0-9]+(-[a-z0-9]+)*(\.[a-z0-9]+(-[a-z0-9]+)*)+$'

for dir in faces/*/; do
  dir="${dir%/}"
  id="${dir#faces/}"
  [[ "$id" =~ $ID_RE ]] || { fail "$dir: a folder is named by the face's id, like com.example.my-face"; continue; }
  face="$dir/face.inkface"
  [[ -f "$face" ]] || { fail "$dir has no face.inkface"; continue; }
  jq -e '.version | type == "number" and . >= 1 and . == floor' "$face" >/dev/null 2>&1 \
    || fail "$face: \"version\" must be a whole number, 1 or more"
  while IFS= read -r -d '' other; do
    case "${other#"$dir"/}" in
      face.inkface|data.json|samples/*.json) ;;
      samples/*.png|samples/*.jpg|samples/*.jpeg)
        # An image source's sample. inkface refuses one it can't read; keep the repository small.
        [[ $(wc -c < "$other") -le 1048576 ]] || fail "$other: a sample picture is at most 1 MiB" ;;
      *) fail "$other: a face's folder holds face.inkface, data.json, samples/*.json and sample pictures (.png, .jpg) only" ;;
    esac
  done < <(find "$dir" -type f -print0)
done

# The faces this change touches, and the checks against the base.
changed=()
if [[ -n "$BASE" ]]; then
  while IFS=$'\t' read -r status path; do
    [[ "$path" == faces/*/face.inkface ]] || continue
    case "$status" in
      D) fail "$path was removed: faces stay in the gallery; list one in pulled.json to take it out" ;;
      *) changed+=("$path") ;;
    esac
  done < <(git diff --no-renames --name-status "$BASE"...HEAD -- faces)
  for face in "${changed[@]+"${changed[@]}"}"; do
    git cat-file -e "$BASE:$face" 2>/dev/null || continue   # a new face
    old=$(git show "$BASE:$face" | jq '.version // 1' 2>/dev/null || echo 0)
    new=$(jq '.version' "$face" 2>/dev/null || echo 0)
    jq -ne --argjson o "$old" --argjson n "$new" '$n > $o' >/dev/null \
      || fail "$face changed, so its version must go up from $old (it's $new)"
  done
fi

# Format, limits and draw time; then the site, which also needs each hub face's samples and
# fails on a face it can't draw.
"$INKFACE" check faces/*/face.inkface || failed=1
rm -rf site
pulled=()
[[ -f pulled.json ]] && pulled=(--pulled pulled.json)
"$INKFACE" gallery faces --out site --sample-data sample-data.json "${pulled[@]+"${pulled[@]}"}" || failed=1

if [[ ${#changed[@]} -gt 0 && -f site/index.json ]]; then
  {
    echo "## Faces in this change"
    echo
    echo "Previews are in the **previews** artifact below, with the index the gallery would publish."
    echo
    echo "| Face | Version | Reads | Connects to | Settings | Buttons | Signs in to |"
    echo "|---|---|---|---|---|---|---|"
    for face in "${changed[@]}"; do
      id="${face#faces/}"; id="${id%/face.inkface}"
      # Text from the face is a stranger's: keep it to one cell, as code.
      jq -r --arg id "$id" '
        def cell: tostring | gsub("[\r\n|`]"; " ") | "`" + . + "`";
        def list: if length == 0 then "none" else map(cell) | join(", ") end;
        .faces[] | select(.id == $id) |
        "| \(.name | cell) by \(.author | cell)<br>\(.id | cell) | \(.version) | \(.reads | list) | \(.hosts | list) | \(.settings | map("\(.id) (\(.kind))") | list) | \(.buttons // [] | map("\(.button): \(.name)") | list) | \(.accounts // [] | map("\(.name) (\(.scope)), token to \(.sends_token_to | if length == 0 then "nothing" else join(" ") end)") | list) |"
      ' site/index.json
    done
  } >> "$SUMMARY"
fi

if [[ $failed -ne 0 ]]; then
  echo "Some checks failed." >&2
  exit 1
fi
echo "All faces pass; the site is in site/."
