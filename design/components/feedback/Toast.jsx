import React from "react";
import { Icon } from "../core/Icon.jsx";

/** Short confirmation after an action, usually with «Отменить». Inverse surface. */
export function Toast({ message, icon = "check", actionLabel, onAction, tone = "default" }) {
  const ic = tone === "danger" ? "var(--red-100)" : "var(--teal-200)";
  return (
    <div role="status" style={{ display: "inline-flex", alignItems: "center", gap: 12, minHeight: 48, padding: "10px 10px 10px 16px", borderRadius: "var(--radius-md)", background: "var(--surface-inverse)", color: "var(--text-inverse)", boxShadow: "var(--shadow-lg)", fontSize: 14, lineHeight: "20px", maxWidth: 480 }}>
      {icon && <Icon name={icon} size={18} color={ic} />}
      <span style={{ flex: 1, fontFeatureSettings: "var(--num-features)" }}>{message}</span>
      {actionLabel && <button type="button" onClick={onAction} style={{ border: 0, background: "transparent", color: ic, fontWeight: 600, fontSize: 14, cursor: "pointer", padding: "6px 8px", borderRadius: 6 }}>{actionLabel}</button>}
    </div>
  );
}
