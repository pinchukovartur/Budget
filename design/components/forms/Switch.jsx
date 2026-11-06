import React from "react";

export function Switch({ checked = false, onChange, label, description, disabled = false }) {
  return (
    <label style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 16, cursor: disabled ? "not-allowed" : "pointer", opacity: disabled ? 0.5 : 1 }}>
      {(label || description) && (
        <span style={{ display: "flex", flexDirection: "column", gap: 2, minWidth: 0 }}>
          {label && <span style={{ fontSize: 15, lineHeight: "22px" }}>{label}</span>}
          {description && <span style={{ fontSize: 13, lineHeight: "18px", color: "var(--text-tertiary)" }}>{description}</span>}
        </span>
      )}
      <input type="checkbox" role="switch" checked={checked} disabled={disabled} onChange={(e) => onChange && onChange(e.target.checked)} style={{ position: "absolute", opacity: 0, width: 0, height: 0 }} />
      <span style={{ width: 40, height: 24, flex: "none", borderRadius: 999, padding: 2, background: checked ? "var(--accent)" : "var(--border-default)", transition: "background var(--dur-base) var(--ease-out)" }}>
        <span style={{ display: "block", width: 20, height: 20, borderRadius: "50%", background: "#fff", boxShadow: "0 1px 2px rgba(0,0,0,.2)", transform: checked ? "translateX(16px)" : "none", transition: "transform var(--dur-base) var(--ease-out)" }} />
      </span>
    </label>
  );
}
