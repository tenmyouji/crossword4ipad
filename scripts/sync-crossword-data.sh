#!/usr/bin/env bash
#
# Refresh the crossword data bundled with the app from the crossword-data repo.
#
# The app fetches its word list and seed puzzles from tenmyouji/crossword-data
# at runtime, but keeps copies in the app bundle as an offline fallback. Those
# bundled copies drift as the data repo changes; run this script to pull the
# latest published data back into the app source so the fallback stays current.
#
# Usage:
#   scripts/sync-crossword-data.sh            # fetch from the raw GitHub URLs
#   scripts/sync-crossword-data.sh path/to/crossword-data   # copy from a local checkout
#
# Downloads are validated as JSON and written atomically; the existing bundled
# file is left untouched if a source is unreachable or invalid, so a failed run
# never corrupts the fallback data. Exits non-zero if any file fails to update.

set -euo pipefail

REPO="tenmyouji/crossword-data"
BRANCH="main"
FILES=(crossword_entries.json crossword_seed_puzzles.json)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="$SCRIPT_DIR/../crosswordapp"
LOCAL_SOURCE="${1:-}"

is_valid_json() {
    if command -v python3 >/dev/null 2>&1; then
        python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$1" >/dev/null 2>&1
    else
        # No validator available; accept a non-empty file.
        [ -s "$1" ]
    fi
}

fetch_to() {
    # fetch_to <file_name> <tmp_path>
    local file="$1" tmp="$2"
    if [ -n "$LOCAL_SOURCE" ]; then
        cp "$LOCAL_SOURCE/$file" "$tmp"
    else
        curl -fsSL "https://raw.githubusercontent.com/$REPO/$BRANCH/$file" -o "$tmp"
    fi
}

status=0
for file in "${FILES[@]}"; do
    tmp="$(mktemp)"
    trap 'rm -f "$tmp"' EXIT

    if ! fetch_to "$file" "$tmp"; then
        echo "warning: could not read $file from source; keeping bundled copy" >&2
        rm -f "$tmp"
        status=1
        continue
    fi

    if ! is_valid_json "$tmp"; then
        echo "warning: $file is not valid JSON; keeping bundled copy" >&2
        rm -f "$tmp"
        status=1
        continue
    fi

    mv "$tmp" "$DEST_DIR/$file"
    echo "updated $file"
done

trap - EXIT
exit "$status"
