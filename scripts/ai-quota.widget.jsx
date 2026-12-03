// AI Quota Bar — โควตา AI ที่เหลือบน desktop (Übersicht) · MIT
// ข้อมูลจาก ~/.ai-quota-bar/ai-quota ซึ่งคุยกับเซิร์ฟเวอร์ของค่าย AI นั้นโดยตรงเท่านั้น
import { css } from "uebersicht";

const SCRIPT = "$HOME/.ai-quota-bar/ai-quota";
export const command = `"${SCRIPT}"`;
export const refreshFrequency = 5 * 60 * 1000;

const COLORS = {
  codex: "#B9B9BE",
  claude: "#E9A48F",
  gemini: "#8AB4F8",
  grok: "#9A9AA2",
};
const ICONS = { codex: "◎", claude: "✳", gemini: "✦", grok: "⊘" };

export const className = css`
  top: 44px;
  __SIDE__: 24px;
  width: 300px;
  font-family: "Prompt", "Noto Sans Thai", -apple-system, sans-serif;
  color: #f4f4f5;
  background: rgba(20, 20, 24, 0.80);
  backdrop-filter: blur(18px) saturate(140%);
  -webkit-backdrop-filter: blur(18px) saturate(140%);
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 16px;
  padding: 14px 16px 10px;
  box-shadow: 0 8px 28px rgba(0, 0, 0, 0.35);
`;

const s = {
  head: { display: "flex", alignItems: "center", gap: 7, fontSize: 13, fontWeight: 500, margin: "10px 0 4px" },
  row: { margin: "6px 0 2px" },
  label: { display: "flex", justifyContent: "space-between", fontSize: 11, opacity: 0.72, marginBottom: 3 },
  barWrap: { position: "relative", height: 16, borderRadius: 8, background: "rgba(255,255,255,0.08)", overflow: "hidden" },
  pct: { position: "absolute", left: 8, top: 0, lineHeight: "16px", fontSize: 11, fontWeight: 600, color: "#111" },
  err: { fontSize: 11, color: "#ffb4a8", margin: "2px 0 4px" },
  foot: { fontSize: 10, opacity: 0.45, textAlign: "right", marginTop: 8 },
  title: { fontSize: 11, letterSpacing: 1, opacity: 0.55 },
};

function untilText(iso) {
  if (!iso) return "";
  let m = Math.max(0, Math.round((new Date(iso) - Date.now()) / 60000));
  const d = Math.floor(m / 1440); m -= d * 1440;
  const h = Math.floor(m / 60); m -= h * 60;
  if (d) return `↻ ${d}ว ${h}ชม`;
  if (h) return `↻ ${h}ชม ${m}น`;
  return `↻ ${m}น`;
}

function Bar({ id, row }) {
  const color = row.left <= 15 ? "#FF7A6B" : COLORS[id] || "#aaa";
  const dark = row.left > 12;
  return (
    <div style={s.row}>
      <div style={s.label}>
        <span>{row.label}</span>
        <span>{untilText(row.resetsAt)}</span>
      </div>
      <div style={s.barWrap}>
        <div style={{ width: `${row.left}%`, height: "100%", background: color, borderRadius: 8 }} />
        <span style={{ ...s.pct, color: dark ? "#141416" : "#f4f4f5" }}>เหลือ {row.left}%</span>
      </div>
    </div>
  );
}

export const render = ({ output, error }) => {
  let data = null;
  try { data = JSON.parse(output); } catch (e) {}
  if (!data) {
    return (
      <div>
        <div style={s.title}>โควตา AI</div>
        <div style={s.err}>อ่านโควตาไม่ได้ — จะลองใหม่ใน 5 นาที</div>
      </div>
    );
  }
  const t = new Date(data.checkedAt);
  const hhmm = t.toLocaleTimeString("th-TH", { hour: "2-digit", minute: "2-digit" });
  return (
    <div>
      <div style={s.title}>โควตา AI ที่เหลือ</div>
      {data.providers.map((p) => (
        <div key={p.id}>
          <div style={s.head}>
            <span style={{ color: COLORS[p.id] }}>{ICONS[p.id]}</span>
            <span>{p.name}</span>
          </div>
          {p.error ? <div style={s.err}>อ่านไม่ได้: {p.error}</div> : p.rows.map((r) => <Bar key={r.label} id={p.id} row={r} />)}
        </div>
      ))}
      <div style={s.foot}>อัปเดต {hhmm} น.</div>
    </div>
  );
};
