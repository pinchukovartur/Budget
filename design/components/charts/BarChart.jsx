import React from "react";

/** Grouped bars for month comparison. data: [{ label, values: [a, b] }], series: [{ name, color }]. */
export function BarChart({ data = [], series = [{ name: "Доходы", color: "var(--teal-300)" }, { name: "Расходы", color: "var(--sand-700)" }], height = 180, activeIndex, legend = true }) {
  const max = Math.max(1, ...data.flatMap((d) => d.values));
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <div style={{ display: "flex", alignItems: "flex-end", gap: 10, height, borderBottom: "1px solid var(--border-subtle)" }}>
        {data.map((d, i) => (
          <div key={i} style={{ flex: 1, height: "100%", display: "flex", alignItems: "flex-end", justifyContent: "center", gap: 3, opacity: activeIndex == null || activeIndex === i ? 1 : 0.45 }}>
            {d.values.map((v, j) => (
              <div key={j} title={series[j] && series[j].name + ": " + v.toLocaleString("ru-RU")}
                style={{ flex: 1, maxWidth: 18, height: (v / max) * 100 + "%", background: (series[j] || {}).color, borderRadius: "4px 4px 0 0", transition: "height var(--dur-slow) var(--ease-out)" }} />
            ))}
          </div>
        ))}
      </div>
      <div style={{ display: "flex", gap: 10 }}>
        {data.map((d, i) => <div key={i} style={{ flex: 1, textAlign: "center", fontSize: 12, color: activeIndex === i ? "var(--text-primary)" : "var(--text-tertiary)", fontWeight: activeIndex === i ? 600 : 400 }}>{d.label}</div>)}
      </div>
      {legend && (
        <div style={{ display: "flex", gap: 16, fontSize: 12, color: "var(--text-secondary)" }}>
          {series.map((s) => <span key={s.name} style={{ display: "inline-flex", alignItems: "center", gap: 6 }}><span style={{ width: 10, height: 10, borderRadius: 3, background: s.color }} />{s.name}</span>)}
        </div>
      )}
    </div>
  );
}
