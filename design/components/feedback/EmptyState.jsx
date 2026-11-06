import React from "react";
import { Icon } from "../core/Icon.jsx";

export function EmptyState({ icon = "inbox", title, text, action, compact = false }) {
  return (
    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", textAlign: "center", gap: 12, padding: compact ? "24px 16px" : "48px 24px" }}>
      <span style={{ width: compact ? 44 : 56, height: compact ? 44 : 56, borderRadius: "var(--radius-lg)", background: "var(--surface-sunken)", color: "var(--text-tertiary)", display: "flex", alignItems: "center", justifyContent: "center" }}>
        <Icon name={icon} size={compact ? 22 : 26} />
      </span>
      {title && <div style={{ fontSize: 17, lineHeight: "24px", fontWeight: 600 }}>{title}</div>}
      {text && <div style={{ fontSize: 14, lineHeight: "20px", color: "var(--text-secondary)", maxWidth: 360, textWrap: "pretty" }}>{text}</div>}
      {action && <div style={{ marginTop: 4 }}>{action}</div>}
    </div>
  );
}
