import React from "react";
import { Icon } from "../core/Icon.jsx";

export function Checkbox({ checked = false, onChange, label, description, disabled = false }) {
  return (
    <label style={{ display: "inline-flex", alignItems: "flex-start", gap: 10, cursor: disabled ? "not-allowed" : "pointer", opacity: disabled ? 0.5 : 1 }}>
      <input type="checkbox" checked={checked} disabled={disabled} onChange={(e) => onChange && onChange(e.target.checked)} style={{ position: "absolute", opacity: 0, width: 0, height: 0 }} />
      <span style={{ width: 20, height: 20, flex: "none", marginTop: 1, borderRadius: 6, display: "flex", alignItems: "center", justifyContent: "center", background: checked ? "var(--accent)" : "var(--surface-card)", border: "1.5px solid " + (checked ? "var(--accent)" : "var(--border-strong)"), color: "var(--text-on-accent)", transition: "background var(--dur-fast)" }}>
        {checked && <Icon name="check" size={14} />}
      </span>
      {(label || description) && (
        <span style={{ display: "flex", flexDirection: "column", gap: 2 }}>
          {label && <span style={{ fontSize: 15, lineHeight: "22px" }}>{label}</span>}
          {description && <span style={{ fontSize: 13, lineHeight: "18px", color: "var(--text-tertiary)" }}>{description}</span>}
        </span>
      )}
    </label>
  );
}
