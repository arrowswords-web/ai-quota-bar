#!/bin/bash
# <swiftbar.title>AI Quota Bar</swiftbar.title>
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>false</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>false</swiftbar.hideSwiftBar>
# AI Quota Bar — โควตา AI ที่เหลือบน menu bar (SwiftBar) · MIT
JSON=$("$HOME/.ai-quota-bar/ai-quota" 2>/dev/null)
if [ -z "$JSON" ]; then
  echo "AI ?"
  echo "---"
  echo "อ่านโควตาไม่ได้ | color=#d9534f"
  echo "ลองใหม่ | refresh=true"
  exit 0
fi
export JSON
/usr/bin/osascript -l JavaScript <<'JS'
ObjC.import('stdlib');
const d = JSON.parse($.getenv('JSON'));
const ICON = {codex:'◎', claude:'✳', gemini:'✦', grok:'⊘'};
const ORDER = ['claude','codex','gemini','grok'];
function until(iso){
  if(!iso) return '';
  let m = Math.max(0, Math.round((new Date(iso) - Date.now())/60000));
  const dd = Math.floor(m/1440); m -= dd*1440; const h = Math.floor(m/60); m -= h*60;
  return dd ? `${dd}ว ${h}ชม` : (h ? `${h}ชม ${m}น` : `${m}น`);
}
const ps = ORDER.map(id => d.providers.find(p => p.id === id)).filter(Boolean);
if (!ps.length) { 'AI –\n---\nไม่พบ Claude Code / Codex / Gemini / Grok ที่ login ไว้'; } else {
// แถบบน: แต่ละค่ายใช้แถวแรก (โควตาหลัก) — ค่ายที่อ่านไม่ได้ขึ้น ?
const top = ps.map(p => `${ICON[p.id]}${p.error || !p.rows.length ? '?' : p.rows[0].left}`).join(' ');
const low = ps.some(p => p.rows.some(r => r.left <= 15));
const out = [top + (low ? ' | color=#e5534b' : '') + ' | size=12', '---'];
for (const p of ps) {
  out.push(`${ICON[p.id]} ${p.name} | size=13`);
  if (p.error) { out.push(`--อ่านไม่ได้: ${p.error} | color=#d9534f`); }
  for (const r of p.rows) {
    const bar = '█'.repeat(Math.round(r.left/10)) + '░'.repeat(10 - Math.round(r.left/10));
    const color = r.left <= 15 ? ' color=#e5534b' : '';
    const reset = r.resetsAt ? `  ↻ ${until(r.resetsAt)}` : '';
    out.push(`${bar} ${String(r.left).padStart(3)}%   ${r.label}${reset} | font=Menlo size=12${color}`);
  }
}
const t = new Date(d.checkedAt);
out.push('---');
out.push(`ข้อมูลเมื่อ ${t.toLocaleTimeString('th-TH',{hour:'2-digit',minute:'2-digit'})} น. | size=11`);
out.push(`ดึงใหม่ตอนนี้ | bash="${$.getenv('HOME')}/.ai-quota-bar/ai-quota" param1=--fresh terminal=false refresh=true`);
out.join('\n');
}
JS
