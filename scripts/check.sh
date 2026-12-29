#!/usr/bin/env bash
# Project rules. Used by CI and by people. Needs only bash, grep and node.
cd "$(dirname "$0")/.." || exit 1

failed=()
run() { echo "== $1"; "${@:2}" || failed+=("$1"); }

file_size() {
  local over=0 lines f
  while IFS= read -r f; do
    lines=$(wc -l <"$f")
    if [ "$lines" -ge 800 ]; then echo "$f has $lines lines"; over=1; fi
  done < <(find src -type f \( -name '*.html' -o -name '*.js' -o -name '*.css' \) | sort)
  return "$over"
}

no_remote_scripts() { ! grep -nE '<script[^>]+src=["'"'"'](https?:)?//' src/index.html; }
no_webgl() { ! grep -RnE 'getContext.*webgl|WebGLRenderingContext' src; }

syntax() {
  local bad=0 f
  for f in src/js/*.js; do node --check "$f" || bad=1; done
  return "$bad"
}

# Every file the HTML player inlines has to exist.
player_sources() {
  local bad=0 f
  for f in $(sed -n '/PLAYER_SOURCES *=/,/\]/p' src/js/export.js | grep -oE "js/[a-z-]+\.js"); do
    [ -f "src/$f" ] || { echo "PLAYER_SOURCES lists src/$f, which does not exist"; bad=1; }
  done
  return "$bad"
}

run "files under 800 lines"   file_size
run "no external JS"          no_remote_scripts
run "Canvas 2D only"          no_webgl
run "javascript syntax"       syntax
run "player export sources"   player_sources

if [ ${#failed[@]} -gt 0 ]; then
  echo; echo "FAILED:"; printf ' - %s\n' "${failed[@]}"; exit 1
fi
echo; echo "All checks passed"
