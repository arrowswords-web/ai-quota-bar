#!/bin/bash
# AI Quota Bar — ติดตั้งแถบโควตา AI บน Mac
#   bash install.sh                 ติดตั้งทั้ง widget บน desktop และตัวเลขบน menu bar
#   bash install.sh --widget-only   เฉพาะ widget (Übersicht)
#   bash install.sh --menubar-only  เฉพาะ menu bar (SwiftBar)
#   bash install.sh --right         วาง widget มุมขวาบน (ค่าตั้งต้นซ้ายบน)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WIDGET=1; MENUBAR=1; SIDE=left; NO_APPS=${AIQB_NO_APPS:-0}
for a in "$@"; do
  case "$a" in
    --widget-only) MENUBAR=0 ;;
    --menubar-only) WIDGET=0 ;;
    --right) SIDE=right ;;
    --left) SIDE=left ;;
    *) echo "ไม่รู้จักตัวเลือก $a"; exit 2 ;;
  esac
done

[ "$(uname)" = "Darwin" ] || { echo "ใช้ได้เฉพาะ macOS"; exit 1; }
[ -x /usr/bin/python3 ] && /usr/bin/python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 8) else 1)' 2>/dev/null \
  || { echo "ต้องมี Command Line Tools ก่อน: รัน  xcode-select --install  แล้วติดตั้งใหม่"; exit 1; }

BREW=""
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && BREW="$b" && break; done
if [ "$NO_APPS" != 1 ] && [ -z "$BREW" ]; then
  echo "ต้องมี Homebrew ก่อน (https://brew.sh) แล้วรันใหม่"; exit 1
fi

# 1) ตัวอ่านโควตา
DEST="$HOME/.ai-quota-bar"
mkdir -p "$DEST"
install -m 755 "$HERE/ai-quota" "$DEST/ai-quota"
echo "✓ ติดตั้งตัวอ่านโควตาที่ $DEST/ai-quota"

# 2) widget บน desktop
if [ "$WIDGET" = 1 ]; then
  if [ "$NO_APPS" != 1 ] && [ ! -d "/Applications/Übersicht.app" ]; then "$BREW" install --cask ubersicht; fi
  W="$HOME/Library/Application Support/Übersicht/widgets"
  mkdir -p "$W"
  sed "s#__SIDE__#$SIDE#" "$HERE/ai-quota.widget.jsx" > "$W/ai-quota.jsx"
  echo "✓ วาง widget ที่ $W/ai-quota.jsx"
fi

# 3) ตัวเลขบน menu bar
if [ "$MENUBAR" = 1 ]; then
  if [ "$NO_APPS" != 1 ] && [ ! -d "/Applications/SwiftBar.app" ]; then "$BREW" install --cask swiftbar; fi
  P=""
  [ "$NO_APPS" = 1 ] || P="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
  [ -n "$P" ] || P="$HOME/Library/Application Support/SwiftBar/Plugins"
  mkdir -p "$P"
  install -m 755 "$HERE/ai-quota.5m.sh" "$P/ai-quota.5m.sh"
  [ "$NO_APPS" = 1 ] || defaults write com.ameba.SwiftBar PluginDirectory -string "$P"
  echo "✓ วางปลั๊กอิน menu bar ที่ $P/ai-quota.5m.sh"
fi

# 4) เปิดแอปและตั้งให้เปิดเองตอนเปิดเครื่อง
if [ "$NO_APPS" != 1 ]; then
  for app in $( [ "$WIDGET" = 1 ] && echo "Übersicht" ) $( [ "$MENUBAR" = 1 ] && echo "SwiftBar" ); do
    osascript -e "tell application \"System Events\" to if not (exists login item \"$app\") then make login item at end with properties {path:\"/Applications/$app.app\", hidden:true}" >/dev/null 2>&1 || true
    open "/Applications/$app.app" || true
  done
fi

echo
echo "ผลอ่านโควตาตอนนี้:"
"$DEST/ai-quota" --fresh --text || true
echo
echo "ครั้งแรก macOS อาจถาม 2 อย่าง:"
echo "  • \"…downloaded from the Internet. Are you sure you want to open it?\" → กด Open"
echo "  • ขอสิทธิ์อ่าน keychain ของ Claude Code → กด Always Allow"
