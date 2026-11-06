import React from "react";
import { Icon } from "../core/Icon.jsx";

export function Select({ label, hint, options = [], value, onChange, size = "md", placeholder, disabled = false, style }) {
  const h = size === "sm" ? 32 : size === "lg" ? 48 : 40;
  return (
    <label style={{ display: "flex", flexDirection: "column", gap: 6, minWidth: 0 }}>
      {label && <span style={{ fontSize: 13, fontWeight: 500, color: "var(--text-secondary)" }}>{label}</span>}
      <span style={{ position: "relative", display: "flex" }}>
        <select
          value={value} disabled={disabled} onChange={(e) => onChange && onChange(e.target.value)}
          style={{ width: "100%", height: h, padding: "0 36px 0 12px", borderRadius: "var(--radius-sm)", border: "1px solid var(--border-default)", background: disabled ? "var(--surface-sunken)" : "var(--surface-card)", color: "var(--text-primary)", fontSize: size === "sm" ? 13 : 15, appearance: "none", cursor: "pointer", outline: 0, ...style }}
        >
          {placeholder && <option value="">{placeholder}</option>}
          {options.map((o) => {
            const opt = typeof o === "string" ? { value: o, label: o } : o;
            return <option key={opt.value} value={opt.value}>{opt.label}</option>;
          })}
        </select>
        <Icon name="chevron-down" size={16} style={{ position: "absolute", right: 12, top: "50%", marginTop: -8, color: "var(--text-tertiary)", pointerEvents: "none" }} />
      </span>
      {hint && <span style={{ fontSize: 12, color: "var(--text-tertiary)" }}>{hint}</span>}
    </label>
  );
}
