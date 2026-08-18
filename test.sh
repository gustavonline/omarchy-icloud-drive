#!/usr/bin/env bash

set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

jq -e . "$repo_dir/manifest.json" >/dev/null
bash -n "$repo_dir/toggle-icloud-drive"

if command -v omarchy >/dev/null 2>&1; then
  omarchy plugin validate "$repo_dir"
fi

if rg -n '/home/[^/]+|/Users/[^/]+' \
  "$repo_dir/ICloudDrive.qml" \
  "$repo_dir/toggle-icloud-drive" \
  "$repo_dir/manifest.json"; then
  echo "test: found a machine-specific absolute path" >&2
  exit 1
fi

echo "iCloud Drive plugin checks passed"
