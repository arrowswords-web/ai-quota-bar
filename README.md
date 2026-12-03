# AI Quota Bar — ดูโควตา AI ที่เหลือ บน desktop และ menu bar ของ Mac

ใช้ Claude, ChatGPT/Codex, Gemini, Grok หลายเจ้า ไม่ต้องเปิดทีละแอปเพื่อดูว่าโควตาสัปดาห์นี้เหลือเท่าไร

```
✳58 ◎100 ✦100 ⊘98        ← บน menu bar  (Claude · Codex · Gemini · Grok)
```

- **widget บน desktop:** แถบสีต่อค่าย บอกเปอร์เซ็นต์ที่เหลือและเวลารีเซ็ต
- **menu bar:** ตัวเลขสั้น ๆ กดดูรายละเอียดได้ เหลือต่ำกว่า 15% จะเป็นสีแดง
- โชว์เฉพาะค่ายที่คุณ login ไว้ในเครื่อง · รีเฟรชทุก 5 นาที

## ติดตั้งด้วย Claude Code (ง่ายที่สุด)

```
git clone https://github.com/arrowswords-web/ai-quota-bar ~/.claude/skills/ai-quota-bar
```

แล้วพิมพ์ใน Claude Code ว่า **"ติดตั้งแถบโควตา AI"**

## ติดตั้งเอง

```
git clone https://github.com/arrowswords-web/ai-quota-bar
cd ai-quota-bar && bash scripts/install.sh
```

ต้องมี macOS, Homebrew และ Command Line Tools (`xcode-select --install`)
ครั้งแรก macOS จะถามให้กด **Open** แอป Übersicht / SwiftBar และกด **Always Allow** ให้อ่าน login ของ Claude Code

ถอนการติดตั้ง: `bash scripts/uninstall.sh` (ใส่ `--apps` ถ้าจะลบ Übersicht กับ SwiftBar ด้วย)

## มันอ่านอะไร ส่งไปไหน

| ค่าย | อ่าน login จาก | ส่งไปที่ |
|---|---|---|
| Claude Code | keychain `Claude Code-credentials` | api.anthropic.com |
| Codex | `~/.codex/auth.json` | chatgpt.com |
| Gemini | Antigravity ที่ login ใน T3 Code หรือ Gemini CLI | cloudcode-pa.googleapis.com |
| Grok | `~/.grok/auth.json` | cli-chat-proxy.grok.com |

- login ของแต่ละค่ายส่งไปที่เซิร์ฟเวอร์ของค่ายนั้นเท่านั้น ไม่มีเซิร์ฟเวอร์กลาง ไม่เก็บ ไม่อัปโหลด
- ไม่ต่ออายุ login ของ Claude / Codex / Grok เอง ถ้าหมดอายุจะขึ้นบอก ให้เปิดแอปนั้นสักครั้ง
- ใช้ API ภายในชุดเดียวกับที่แอปของค่ายใช้เอง **ไม่ใช่ API ทางการ** ค่ายเปลี่ยนเมื่อไหร่ ค่ายนั้นจะอ่านไม่ได้จนกว่าจะอัปเดต
- Gemini CLI บัญชีบุคคลถูก Google ย้ายไป Antigravity แล้ว · แอป Antigravity ตัวเต็มยังไม่รองรับในเวอร์ชันนี้

## ไฟล์

| ไฟล์ | หน้าที่ |
|---|---|
| `scripts/ai-quota` | ตัวอ่านโควตา (Python ที่มากับ macOS ไม่ต้องลงอะไรเพิ่ม) |
| `scripts/ai-quota.widget.jsx` | widget ของ Übersicht |
| `scripts/ai-quota.5m.sh` | ปลั๊กอิน SwiftBar |
| `scripts/install.sh` / `uninstall.sh` | ติดตั้ง / ถอน |
| `SKILL.md` | คู่มือให้ Claude Code ติดตั้งแทนคุณ |

MIT License · ทำโดย Jaynius AI
