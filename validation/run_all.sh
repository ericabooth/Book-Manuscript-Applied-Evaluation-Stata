#!/bin/bash
# Run the validation scripts in book order, each in a new empty folder.
#
#   STATA=/path/to/stata-mp ./run_all.sh [FIRST [LAST]]
#
# FIRST and LAST are script numbers (for example 0040 0075); without them
# every script runs. The run stops at the first script that does not pass and
# prints the path to its log. A script passes when its log ends with
# "VALIDATION PASSED" (or "VALIDATION SKIPPED", for a block the book says
# needs a newer Stata).
#
# Optional environment variables:
#   CENSUSKEY          Census API key, for the getcensus blocks (Chapter 3)
#   BLSKEY             BLS v2 key, used only if the keyless daily limit is spent
#   VALIDATION_PYTHON  Python executable for Stata 16 (python set exec)
#   KEEP=1             keep each script's folder after it passes
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
export BOOKROOT="$(cd "$HERE/.." && pwd)"
export STATA="${STATA:-stata-mp}"
REALHOME="$HOME"                  # before any script gets its own empty HOME
export PYTHONDONTWRITEBYTECODE=1  # with -B below, keeps this folder free of __pycache__
FIRST="${1:-0000}"
LAST="${2:-9999}"
TMPROOT="${TMPDIR:-/tmp}"

# The Chapter 3 authentication examples call a local stand-in API.
MOCK_PID=""
start_mock() {
    if [ -z "$MOCK_PID" ]; then
        python3 "$HERE/mock_api.py" 8765 "$TMPROOT/bookval_mock.log" >/dev/null 2>&1 &
        MOCK_PID=$!
        sleep 1
    fi
}
trap '[ -n "$MOCK_PID" ] && kill "$MOCK_PID" 2>/dev/null' EXIT

pass=0
skip=0
for f in "$HERE"/[0-9][0-9][0-9][0-9]_*; do
    base="$(basename "$f")"
    case "$base" in *.txt|*.log) continue ;; esac
    num="${base:0:4}"
    [[ "$num" < "$FIRST" || "$num" > "$LAST" ]] && continue
    stem="${base%.*}"
    ext="${base##*.}"
    d="$(mktemp -d "$TMPROOT/bookval.XXXXXX")"
    cp "$f" "$d/"
    : > "$d/profile.do"     # an empty profile, so no personal settings load
    # each script gets an empty HOME, which would hide Python packages installed
    # with pip install --user; link the user's package folders back in
    [ -d "$REALHOME/Library/Python" ] && mkdir -p "$d/Library" && ln -s "$REALHOME/Library/Python" "$d/Library/Python"
    [ -d "$REALHOME/.local/lib" ] && mkdir -p "$d/.local" && ln -s "$REALHOME/.local/lib" "$d/.local/lib"
    : > "$d/sysprofile.do"
    # its expected output and any earlier blocks it reads (NNNN_<id>.*.txt)
    for c in "$HERE/$stem".*.txt; do [ -f "$c" ] && cp "$c" "$d/"; done
    grep -q "127.0.0.1:8765" "$f" && start_mock
    case "$ext" in
        do)  (cd "$d" && HOME="$d" "$STATA" -b do "$base" >/dev/null 2>&1) ;;
        sh)  (cd "$d" && HOME="$d" bash "$base" > "$stem.log" 2>&1) ;;
        py)  (cd "$d" && HOME="$d" python3 -I -B "$base" > "$stem.log" 2>&1) ;;
        R)   (cd "$d" && Rscript "$base" > "$stem.log" 2>&1) ;;
        *)   echo "unknown script type: $base"; exit 2 ;;
    esac
    log="$d/$stem.log"
    if [ -f "$log" ] && grep -q "^VALIDATION SKIPPED" "$log"; then
        skip=$((skip + 1))
        echo "skip  $stem: $(grep -m1 '^VALIDATION SKIPPED' "$log")"
    elif [ -f "$log" ] && grep -q "^VALIDATION PASSED" "$log"; then
        pass=$((pass + 1))
        echo "pass  $stem"
    else
        echo "FAIL  $stem"
        echo "      log: $log"
        echo "$pass passed, $skip skipped before the failure"
        exit 1
    fi
    [ "${KEEP:-0}" = "1" ] || rm -rf "$d"
done
echo "$pass passed, $skip skipped"
