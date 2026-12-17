#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "未找到 xcodebuild。请在安装了 Xcode 的 macOS 上运行本脚本。" >&2
  exit 1
fi

python3 tools/generate_xcode_project.py

xcodebuild \
  -project MenkouUIPrototype.xcodeproj \
  -scheme MenkouUIPrototype \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
