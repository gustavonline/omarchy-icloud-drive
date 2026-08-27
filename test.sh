#!/usr/bin/env bash

set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

jq -e . "$repo_dir/manifest.json" >/dev/null
jq -e '
  .schemaVersion == 1 and
  .id == "io.github.gustavonline.icloud-drive" and
  .version == "0.2.0" and
  .license == "MIT" and
  .entryPoints.barWidget == "ICloudDrive.qml" and
  .barWidget.defaults.windowWidth == 920 and
  .barWidget.defaults.windowHeight == 650
' "$repo_dir/manifest.json" >/dev/null
bash -n "$repo_dir/toggle-icloud-drive"
grep -qE 'id: feedbackClearTimer' "$repo_dir/ICloudDrive.qml"
grep -qE 'function showTransientFeedback\(message\)' "$repo_dir/ICloudDrive.qml"

test_root=$(mktemp -d)
trap 'rm -rf -- "$test_root"' EXIT
mkdir -p "$test_root/bin" "$test_root/runtime"
printf 'closed\n' >"$test_root/state"
: >"$test_root/actions.log"

cat >"$test_root/bin/hyprctl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in
  clients)
    if [[ $(<"$WEBAPP_TEST_STATE") == open ]]; then
      printf '[{"address":"0x1","class":"www.icloud.com__iclouddrive_","monitor":0}]\n'
    else
      printf '[]\n'
    fi
    ;;
  monitors)
    printf '[{"id":0,"x":0,"y":0,"width":1600,"height":1000,"scale":1,"reserved":[0,32,0,0]}]\n'
    ;;
  dispatch)
    printf '%s\n' "${2:-}" >>"$WEBAPP_TEST_LOG"
    if [[ ${2:-} == *'window.close'* ]]; then printf 'closed\n' >"$WEBAPP_TEST_STATE"; fi
    ;;
  *) exit 2 ;;
esac
EOF
cat >"$test_root/bin/omarchy-launch-webapp" <<'EOF'
#!/usr/bin/env bash
printf 'open\n' >"$WEBAPP_TEST_STATE"
printf 'launch %s\n' "$*" >>"$WEBAPP_TEST_LOG"
EOF
chmod +x "$test_root/bin/hyprctl" "$test_root/bin/omarchy-launch-webapp"

export WEBAPP_TEST_STATE="$test_root/state"
export WEBAPP_TEST_LOG="$test_root/actions.log"
test_path="$test_root/bin:$PATH"
[[ $(PATH="$test_path" XDG_RUNTIME_DIR="$test_root/runtime" "$repo_dir/toggle-icloud-drive" status) == closed ]]
[[ $(PATH="$test_path" XDG_RUNTIME_DIR="$test_root/runtime" "$repo_dir/toggle-icloud-drive" toggle 800 600) == opened ]]
[[ $(PATH="$test_path" XDG_RUNTIME_DIR="$test_root/runtime" "$repo_dir/toggle-icloud-drive" status) == open ]]
grep -Fq 'x = 800, y = 600' "$test_root/actions.log"
[[ $(PATH="$test_path" XDG_RUNTIME_DIR="$test_root/runtime" "$repo_dir/toggle-icloud-drive" toggle 800 600) == closed ]]
if PATH="$test_path" XDG_RUNTIME_DIR="$test_root/runtime" "$repo_dir/toggle-icloud-drive" toggle unsafe 600 >/dev/null 2>&1; then
  printf 'Invalid window width unexpectedly succeeded\n' >&2
  exit 1
fi

if command -v omarchy >/dev/null 2>&1; then
  omarchy plugin validate "$repo_dir" >/dev/null
fi

if grep -nE '/home/[^/]+|/Users/[^/]+' \
  "$repo_dir/ICloudDrive.qml" \
  "$repo_dir/toggle-icloud-drive" \
  "$repo_dir/manifest.json"; then
  echo "test: found a machine-specific absolute path" >&2
  exit 1
fi

printf 'iCloud Drive plugin checks passed\n'
