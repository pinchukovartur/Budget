import React from "react";

/** Budget execution bar. value = spent, reserved = committed-but-unpaid (lighter), max = plan/limit. */
export function ProgressBar({ value = 0, reserved = 0, max = 100, tone = "auto", height = 8, label, showPercent = false }) {
  const pct = max > 0 ? (value / max) * 100 : 0;
  const rPct = max > 0 ? (reserved / max) * 100 : 0;
  const t = tone !== "auto" ? tone : pct > 100 ? "danger" : pct + rPct > 90 ? "warning" : "accent";
  const color = { accent: "var(--accent)", warning: "var(--warning)", danger: "var(--danger)", success: "var(--success)", neutral: "var(--text-tertiary)" }[t] || t;
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 6, minWidth: 0 }}>
      {(label || showPercent) && (
        <div style={{ display: "flex", justifyContent: "space-between", gap: 8, fontSize: 12, color: "var(--text-secondary)", fontFeatureSettings: "var(--num-features)" }}>
          <span>{label}</span>{showPercent && <span style={{ color: t === "danger" ? "var(--danger)" : undefined, fontWeight: 500 }}>{Math.round(pct)}%</span>}
        </div>
      )}
      <div style={{ height, borderRadius: 999, background: "var(--surface-sunken)", overflow: "hidden", display: "flex" }}>
        <div style={{ width: Math.min(pct, 100) + "%", background: color, borderRadius: 999, transition: "width var(--dur-slow) var(--ease-out)" }} />
        {rPct > 0 && pct < 100 && <div style={{ width: Math.min(rPct, 100 - pct) + "%", background: color, opacity: 0.3, marginLeft: 2, borderRadius: 999 }} />}
      </div>
    </div>
  );
}
