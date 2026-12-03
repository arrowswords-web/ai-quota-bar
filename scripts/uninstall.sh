#!/bin/bash
# AI Quota Bar — ถอนการติดตั้ง (ไม่ลบแอป Übersicht / SwiftBar เว้นแต่ใส่ --apps)
set -uo pipefail
rm -f "$HOME/Library/Application Support/Übersicht/widgets/ai-quota.jsx"
P="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || echo "$HOME/Library/Application Support/SwiftBar/Plugins")"
rm -f "$P/ai-quota.5m.sh"
rm -rf "$HOME/.ai-quota-bar" "$HOME/Library/Caches/ai-quota-bar"
if [ "${1:-}" = "--apps" ]; then
  for app in Übersicht SwiftBar; do
    osascript -e "tell application \"System Events\" to if exists login item \"$app\" then delete login item \"$app\"" >/dev/null 2>&1 || true
  done
  BREW=$(command -v brew || echo /opt/homebrew/bin/brew)
  "$BREW" uninstall --cask ubersicht swiftbar || true
fi
echo "✓ ถอน AI Quota Bar แล้ว"
