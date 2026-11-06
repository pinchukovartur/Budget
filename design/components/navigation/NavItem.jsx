import React from "react";
import { Icon } from "../core/Icon.jsx";

/** Sidebar navigation entry with optional counter (e.g. overdue payments). */
export function NavItem({ icon, label, active = false, count, countTone = "neutral", onClick, collapsed = false }) {
  const [hover, setHover] = React.useState(false);
  return (
    <button type="button" onClick={onClick} onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)} title={collapsed ? label : undefined}
      style={{ display: "flex", alignItems: "center", gap: 12, width: "100%", height: 40, padding: collapsed ? 0 : "0 12px", justifyContent: collapsed ? "center" : "flex-start", border: 0, borderRadius: "var(--radius-sm)", cursor: "pointer", textAlign: "left",
        background: active ? "var(--accent-soft)" : hover ? "var(--surface-hover)" : "transparent", color: active ? "var(--accent-soft-text)" : "var(--text-secondary)", fontSize: 14, fontWeight: active ? 600 : 500 }}>
      <Icon name={icon} size={20} />
      {!collapsed && <span style={{ flex: 1, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{label}</span>}
      {!collapsed && count != null && count !== 0 && (
        <span style={{ minWidth: 20, height: 20, padding: "0 6px", borderRadius: 999, display: "inline-flex", alignItems: "center", justifyContent: "center", fontSize: 11, fontWeight: 600,
          background: countTone === "danger" ? "var(--danger)" : "var(--surface-sunken)", color: countTone === "danger" ? "#fff" : "var(--text-secondary)" }}>{count}</span>
      )}
    </button>
  );
}
