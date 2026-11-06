import React from "react";
import { Amount } from "./Amount.jsx";
import { Icon } from "../core/Icon.jsx";

/** Headline metric: label, big amount, caption. variant="hero" for the daily-limit card. */
export function StatCard({ label, value, currency = "BYN", tone = "default", caption, icon, variant = "default", size, children, style }) {
  const hero = variant === "hero";
  return (
    <div style={{
      background: hero ? "var(--accent)" : "var(--surface-card)", color: hero ? "var(--text-on-accent)" : "var(--text-primary)",
      border: hero ? "1px solid transparent" : "1px solid var(--border-subtle)", boxShadow: hero ? "none" : "var(--shadow-sm)",
      borderRadius: "var(--radius-lg)", padding: hero ? 24 : 20, display: "flex", flexDirection: "column", gap: 6, minWidth: 0, ...style,
    }}>
      <div style={{ display: "flex", alignItems: "center", gap: 8, fontSize: 13, lineHeight: "18px", color: hero ? "inherit" : "var(--text-secondary)", opacity: hero ? 0.85 : 1 }}>
        {icon && <Icon name={icon} size={16} />}{label}
      </div>
      <Amount value={value} currency={currency} tone={hero ? "inherit" : tone} size={size || (hero ? "xl" : "lg")} />
      {caption && <div style={{ fontSize: 13, lineHeight: "18px", color: hero ? "inherit" : "var(--text-tertiary)", opacity: hero ? 0.85 : 1 }}>{caption}</div>}
      {children}
    </div>
  );
}
