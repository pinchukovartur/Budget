import React from "react";

const VARIANTS = {
  default: { bg: "var(--surface-card)", bd: "var(--border-subtle)", sh: "var(--shadow-sm)" },
  sunken: { bg: "var(--surface-sunken)", bd: "transparent", sh: "none" },
  outline: { bg: "transparent", bd: "var(--border-default)", sh: "none" },
  accent: { bg: "var(--accent)", bd: "transparent", sh: "none", fg: "var(--text-on-accent)" },
};

export function Card({ variant = "default", padding = 20, title, subtitle, action, interactive = false, onClick, children, style }) {
  const [hover, setHover] = React.useState(false);
  const v = VARIANTS[variant] || VARIANTS.default;
  return (
    <div
      onClick={onClick}
      onMouseEnter={interactive ? () => setHover(true) : undefined}
      onMouseLeave={interactive ? () => setHover(false) : undefined}
      style={{
        background: v.bg, color: v.fg, border: "1px solid " + v.bd, borderRadius: "var(--radius-lg)",
        boxShadow: interactive && hover ? "var(--shadow-md)" : v.sh, padding,
        cursor: interactive ? "pointer" : undefined, minWidth: 0,
        transition: "box-shadow var(--dur-base) var(--ease-out)", ...style,
      }}
    >
      {(title || action) && (
        <div style={{ display: "flex", alignItems: "flex-start", justifyContent: "space-between", gap: 12, marginBottom: 16 }}>
          <div style={{ minWidth: 0 }}>
            {title && <div style={{ fontSize: "var(--fs-h3)", lineHeight: "var(--lh-h3)", fontWeight: 600 }}>{title}</div>}
            {subtitle && <div style={{ fontSize: 13, lineHeight: "18px", color: v.fg ? "inherit" : "var(--text-secondary)", opacity: v.fg ? 0.8 : 1, marginTop: 2 }}>{subtitle}</div>}
          </div>
          {action}
        </div>
      )}
      {children}
    </div>
  );
}
