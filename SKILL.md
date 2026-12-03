---
name: ai-quota-bar
description: Install, check, or remove "AI Quota Bar" on a Mac — a desktop widget (Übersicht) and menu bar readout (SwiftBar) showing how much weekly quota is left on Claude Code, Codex (ChatGPT login), Gemini (Antigravity) and Grok, with reset countdowns. Use when the user says "ติดตั้งแถบโควตา AI", "อยากเห็นโควตา AI ที่เหลือ", "โควตา Claude เหลือเท่าไร", "ai quota bar", "show my AI usage limits on the desktop/menu bar", or wants to uninstall it. macOS only.
---

# AI Quota Bar

Shows remaining quota for every AI coding tool the user is logged into, on the desktop and in the
menu bar. Everything runs on the user's Mac. Talk to the user in their language (Thai if they write Thai).

## What it reads (tell the user this before installing)

| Tool | Login it reads | Server it calls |
|---|---|---|
| Claude Code | macOS keychain item `Claude Code-credentials` (or `~/.claude/.credentials.json`) | api.anthropic.com |
| Codex | `~/.codex/auth.json` (ChatGPT login, not API key) | chatgpt.com |
| Gemini | Antigravity login inside T3 Code, or Gemini CLI `~/.gemini/oauth_creds.json` | cloudcode-pa.googleapis.com |
| Grok | `~/.grok/auth.json` (Grok CLI login) | cli-chat-proxy.grok.com |

- Each login goes only to its own vendor. Nothing is stored, uploaded, or written back to the login files.
- It never refreshes Claude / Codex / Grok logins itself; if one is expired the row says so until the user opens that app.
- These are internal endpoints the vendors' own apps use, not public APIs. They can change without notice.
- Tools that are not installed are simply hidden.

## Install

1. Check: `uname` is Darwin; `/usr/bin/python3` works (else ask the user to run `xcode-select --install`);
   Homebrew exists (else point to https://brew.sh — do not install Homebrew for them without asking).
2. Ask which display they want if they did not say: both (default), widget only, or menu bar only;
   widget on the left (default) or right.
3. Run from this skill's folder:
   `bash scripts/install.sh` · add `--widget-only`, `--menubar-only`, or `--right` as chosen.
   It installs the Übersicht / SwiftBar casks if missing, copies the reader to `~/.ai-quota-bar/`,
   drops the widget and plugin in place, adds both apps to Login Items, opens them, and prints the
   current readout.
4. Tell the user what to click the first time:
   - "…downloaded from the Internet. Are you sure you want to open it?" → **Open** (once per app)
   - a keychain prompt for Claude Code's login → **Always Allow**
5. Show them the printed readout. If a row says the login expired, tell them to open that app once.

## Check

`~/.ai-quota-bar/ai-quota --fresh --text` prints the current numbers. The widget and menu bar refresh
every 5 minutes and share a 4-minute cache, so they never call the vendors more often than that.
The menu has "ดึงใหม่ตอนนี้" to fetch immediately.

## Troubleshooting

- Widget missing → Übersicht menu bar icon → Refresh All Widgets; make sure the widget file is
  `~/Library/Application Support/Übersicht/widgets/ai-quota.jsx`.
- Menu bar missing → SwiftBar must be running and its plugin folder must contain `ai-quota.5m.sh`.
  On notched MacBooks a crowded menu bar can hide it behind the notch; suggest `--widget-only` or removing icons.
- Gemini says "no quota" / UNSUPPORTED_CLIENT → Google moved individual Gemini CLI accounts to Antigravity.
  Logging into Antigravity through T3 Code works. The standalone Antigravity app's login location is
  not supported yet; advanced users can point `AIQB_GEMINI_TOKEN_FILE` at a JSON with
  `client_id`, `client_secret`, `refresh_token`, `token_uri`, `project_id`.

## Uninstall

`bash scripts/uninstall.sh` removes the widget, plugin, reader, and cache. Add `--apps` to also remove
Übersicht and SwiftBar and their Login Items (ask first — the user may use them for other things).
