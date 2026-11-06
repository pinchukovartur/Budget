import React from "react";

export function SegmentedControl({ options = [], value, onChange, size = "md", fullWidth = false }) {
  const h = size === "sm" ? 32 : 40;
  return (
    <div role="radiogroup" style={{ display: fullWidth ? "flex" : "inline-flex", padding: 3, gap: 2, borderRadius: "var(--radius-sm)", background: "var(--surface-sunken)", height: h }}>
      {options.map((o) => {
        const opt = typeof o === "string" ? { value: o, label: o } : o;
        const on = opt.value === value;
        return (
          <button
            key={opt.value} type="button" role="radio" aria-checked={on} onClick={() => onChange && onChange(opt.value)}
            style={{ flex: fullWidth ? 1 : "none", padding: "0 14px", border: 0, borderRadius: 6, cursor: "pointer", whiteSpace: "nowrap",
              background: on ? "var(--surface-card)" : "transparent", color: on ? "var(--text-primary)" : "var(--text-secondary)",
              boxShadow: on ? "var(--shadow-sm)" : "none", fontSize: size === "sm" ? 13 : 14, fontWeight: on ? 600 : 500,
              transition: "background var(--dur-fast)" }}
          >{opt.label}</button>
        );
      })}
    </div>
  );
}
