#!/bin/sh
# LM4BSD BEGIN ADDITION — Check an installation as a regular desktop user.
set -eu
selftests=$1
build=${2:-}

check_installation() (
  set -eu
  app=/usr/local/bin/libremerge
  test -x "$app"
  test -r /usr/local/share/applications/libremerge.desktop
  test ! -e /usr/local/share/kio/servicemenus/libremerge.desktop
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  export XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data"
  export XDG_CACHE_HOME="$work/cache" XDG_STATE_HOME="$work/state"
  export XDG_RUNTIME_DIR="$work/runtime" LC_ALL=en_US.UTF-8
  mkdir -m 700 "$XDG_RUNTIME_DIR"
  # A package can install successfully even when its executable needs a newer Qt.
  # Run the same command that exposed the failure and check its output.
  XDG_DATA_HOME="$work/help-data" QT_QPA_PLATFORM=offscreen "$app" --help > "$work/help.txt"
  grep -F 'Usage: libremerge ' "$work/help.txt"
  # Exercise the first use of Trash in a fresh XDG data directory.
  test ! -d "$XDG_DATA_HOME"
  QT_QPA_PLATFORM=offscreen "$app" --selftest-folder3-ops
  test -s "$XDG_DATA_HOME/Trash/info/a.txt.trashinfo"
  printf '1\n' | cmp - "$XDG_DATA_HOME/Trash/files/a.txt"
  if [ -n "$build" ]; then
    ctest --test-dir "$build" --output-on-failure --no-tests=error
  fi
  QT_QPA_PLATFORM=offscreen sh "$selftests" "$app"

  Xvfb -screen 0 1280x900x24 -nolisten tcp -displayfd 1 > "$work/display" &
  server=$!
  trap 'kill "$server" 2>/dev/null || true; rm -rf "$work"' EXIT
  for attempt in $(jot 30); do
    [ ! -s "$work/display" ] || break
    kill -0 "$server"
    sleep 1
  done
  test -s "$work/display"
  export DISPLAY=":$(cat "$work/display")" QT_QPA_PLATFORM=xcb
  mkdir "$work/left" "$work/right"
  printf 'first\nleft\nlast\n' > "$work/left/example.txt"
  printf 'first\nright\nlast\n' > "$work/right/example.txt"
  cp "$work/right/example.txt" "$work/before.txt"
  # An ordinary interactive launch registers the menus. The two identical
  # files let LibreMerge close the window by itself as soon as it compares them.
  (
    export XDG_CURRENT_DESKTOP=KDE XDG_DATA_DIRS=/usr/local/share:/usr/share
    export XDG_DATA_HOME="$work/menus" XDG_CONFIG_HOME="$work/menu-settings"
    "$app" -xq -enableexitcode -set-usertasks-to-jumplist 32769 \
      "$work/before.txt" "$work/right/example.txt" &
    pid=$!
    for attempt in $(jot 60); do
      kill -0 "$pid" 2>/dev/null || break
      sleep 1
    done
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid"
      echo "LibreMerge did not close after comparing identical files." >&2
      exit 1
    fi
    wait "$pid"
    menu="$XDG_DATA_HOME/kio/servicemenus/libremerge-shell-1-3.desktop"
    test -x "$menu"
    grep -Fx "Exec=\"$app\" --shell-menu compare %F" "$menu"
    test -s "$XDG_DATA_HOME/nemo/actions/libremerge-1-01-compare.nemo_action"
    test -s "$XDG_DATA_HOME/nautilus-python/extensions/libremerge.py"
    test -s "$XDG_DATA_HOME/libremerge/shell-menu.json"
    entry="$XDG_DATA_HOME/applications/libremerge.desktop"
    grep -Fx "Exec=\"$app\" -new -t text" "$entry"
    grep -Fx "Exec=\"$app\" -show-dialog options" "$entry"
  )
  "$app" --screenshot "$work/files.png" "$work/left/example.txt" "$work/right/example.txt"
  "$app" --screenshot "$work/folders.png" "$work/left" "$work/right"
  test -s "$work/files.png"
  test -s "$work/folders.png"
  "$app" --selftest-folder-sync
  # Read the reports written by the installed command, including paths with spaces.
  "$app" -noninteractive -noprefs -or "$work/file comparison.html" \
      "$work/left/example.txt" "$work/right/example.txt"
  grep -Fq 'cmp-table-text' "$work/file comparison.html"
  grep -Fq '</html>' "$work/file comparison.html"
  "$app" -noninteractive -noprefs -or "$work/folder comparison.csv" "$work/left" "$work/right"
  grep -Fq 'example.txt' "$work/folder comparison.csv"
  cmp "$work/before.txt" "$work/right/example.txt"
  printf 'first\nleft\nlast\n' | cmp - "$work/left/example.txt"
  echo "The file and folder reports passed. Both input files are unchanged."
  status=0
  "$app" -noninteractive -enableexitcode -noprefs "$work/left/example.txt" "$work/right/example.txt" || status=$?
  test "$status" -eq 1
  # Merge two independent edits into a separate file. A conflict in the middle
  # must keep the original line in the result. None of the inputs may change.
  (
    cd "$work"
    printf 'first\nsecond\nthird\nfourth\nfifth\n' > 'common ancestor.txt'
    printf 'new first\nsecond\nleft third\nfourth\nfifth\n' > 'left edit.txt'
    printf 'first\nsecond\nright third\nfourth\nnew fifth\n' > 'right edit.txt'
    for input in 'left edit.txt' 'common ancestor.txt' 'right edit.txt'; do
      cp "$input" "$input.original"
    done
    "$app" -noninteractive -noprefs -u -am -o 'automatic merge.txt' \
        'left edit.txt' 'common ancestor.txt' 'right edit.txt'
    printf 'new first\nsecond\nthird\nfourth\nnew fifth\n' | cmp - 'automatic merge.txt'
    for input in 'left edit.txt' 'common ancestor.txt' 'right edit.txt'; do
      cmp "$input.original" "$input"
    done
    echo "Auto Merge combined both edits, kept the original line at the conflict and left all three inputs unchanged."
  )
  "$app" --selftest-save "$work/left/example.txt" "$work/right/example.txt"
  printf 'first\nleft\nlast\n' | cmp - "$work/left/example.txt"
  cmp "$work/left/example.txt" "$work/right/example.txt"
  cmp "$work/before.txt" "$work/right/example.txt.bak"
  "$app" -noninteractive -enableexitcode -noprefs "$work/left/example.txt" "$work/right/example.txt"
  echo "The merged file matches the unchanged left file. The backup matches the original right file."
)

for zone in UTC Europe/Madrid; do
  printf '\nRunning %s tests in %s\n' "$(uname -s)" "$zone"
  TZ=$zone
  export TZ
  check_installation
done
# LM4BSD END
