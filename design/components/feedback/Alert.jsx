import React from "react";
import { Icon } from "../core/Icon.jsx";

const TONES = {
  danger: { bg: "var(--danger-soft)", fg: "var(--status-overdue-fg)", icon: "circle-alert" },
  warning: { bg: "var(--warning-soft)", fg: "var(--status-pending-fg)", icon: "triangle-alert" },
  info: { bg: "var(--info-soft)", fg: "var(--status-planned-fg)", icon: "info" },
  success: { bg: "var(--success-soft)", fg: "var(--status-paid-fg)", icon: "circle-check" },
};

/** Inline banner: deficit, overdue payments, over-allocated deposit income. */
export function Alert({ tone = "warning", title, children, action, icon }) {
  const t = TONES[tone] || TONES.warning;
  return (
    <div role="alert" style={{ display: "flex", alignItems: "flex-start", gap: 12, padding: "12px 14px", borderRadius: "var(--radius-md)", background: t.bg, color: t.fg }}>
      <Icon name={icon || t.icon} size={20} style={{ marginTop: 1 }} />
      <div style={{ flex: 1, minWidth: 0, fontSize: 14, lineHeight: "20px", fontFeatureSettings: "var(--num-features)" }}>
        {title && <div style={{ fontWeight: 600 }}>{title}</div>}
        {children && <div style={{ color: "var(--text-primary)", opacity: 0.85 }}>{children}</div>}
      </div>
      {action}
    </div>
  );
}
