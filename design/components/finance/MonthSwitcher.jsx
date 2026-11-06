import React from "react";
import { IconButton } from "../core/IconButton.jsx";

export const MONTHS_RU = ["Январь", "Февраль", "Март", "Апрель", "Май", "Июнь", "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"];

/** ‹ Март 2026 › with a month-grid popover. value = { year, month } (month 0–11). */
export function MonthSwitcher({ value, onChange, size = "md" }) {
  const now = new Date();
  const v = value || { year: now.getFullYear(), month: now.getMonth() };
  const [open, setOpen] = React.useState(false);
  const [year, setYear] = React.useState(v.year);
  const shift = (d) => { const m = v.month + d; onChange && onChange({ year: v.year + Math.floor(m / 12), month: ((m % 12) + 12) % 12 }); };
  const sm = size === "sm";
  return (
    <div style={{ position: "relative", display: "inline-flex", alignItems: "center", gap: 4 }}>
      <IconButton icon="chevron-left" label="Предыдущий месяц" size={sm ? "sm" : "md"} onClick={() => shift(-1)} />
      <button type="button" onClick={() => { setYear(v.year); setOpen(!open); }}
        style={{ minWidth: sm ? 120 : 148, height: sm ? 32 : 40, padding: "0 12px", border: 0, borderRadius: "var(--radius-sm)", background: open ? "var(--surface-hover)" : "transparent", cursor: "pointer", fontSize: sm ? 15 : 17, fontWeight: 600, color: "var(--text-primary)", letterSpacing: "var(--ls-tight)" }}>
        {MONTHS_RU[v.month]} {v.year}
      </button>
      <IconButton icon="chevron-right" label="Следующий месяц" size={sm ? "sm" : "md"} onClick={() => shift(1)} />
      {open && (
        <div style={{ position: "absolute", top: "calc(100% + 6px)", left: "50%", transform: "translateX(-50%)", width: 264, padding: 12, zIndex: 20, background: "var(--surface-card)", border: "1px solid var(--border-subtle)", borderRadius: "var(--radius-md)", boxShadow: "var(--shadow-lg)" }}>
          <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", marginBottom: 8 }}>
            <IconButton icon="chevron-left" label="Предыдущий год" size="sm" onClick={() => setYear(year - 1)} />
            <span style={{ fontWeight: 600, fontFeatureSettings: "var(--num-features)" }}>{year}</span>
            <IconButton icon="chevron-right" label="Следующий год" size="sm" onClick={() => setYear(year + 1)} />
          </div>
          <div style={{ display: "grid", gridTemplateColumns: "repeat(3,1fr)", gap: 4 }}>
            {MONTHS_RU.map((m, i) => {
              const on = i === v.month && year === v.year;
              const cur = i === now.getMonth() && year === now.getFullYear();
              return (
                <button key={m} type="button" onClick={() => { onChange && onChange({ year, month: i }); setOpen(false); }}
                  style={{ height: 36, border: cur && !on ? "1px solid var(--accent)" : "1px solid transparent", borderRadius: 8, cursor: "pointer", fontSize: 13, fontWeight: on ? 600 : 500, background: on ? "var(--accent)" : "transparent", color: on ? "var(--text-on-accent)" : "var(--text-primary)" }}>
                  {m.slice(0, 3)}
                </button>
              );
            })}
          </div>
        </div>
      )}
    </div>
  );
}
