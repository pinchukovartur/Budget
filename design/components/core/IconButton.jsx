import React from "react";
import { Icon } from "./Icon.jsx";

const VARIANTS = {
  ghost: { bg: "transparent", h: "var(--surface-hover)", fg: "var(--text-secondary)", bd: "transparent" },
  secondary: { bg: "var(--surface-card)", h: "var(--surface-hover)", fg: "var(--text-primary)", bd: "var(--border-default)" },
  soft: { bg: "var(--accent-soft)", h: "var(--accent-soft-hover)", fg: "var(--accent-soft-text)", bd: "transparent" },
  primary: { bg: "var(--accent)", h: "var(--accent-hover)", fg: "var(--text-on-accent)", bd: "transparent" },
};
const SIZES = { sm: [32, 16], md: [40, 20], lg: [48, 22] };

export function IconButton({ icon, label, variant = "ghost", size = "md", round = false, disabled = false, style, ...rest }) {
  const [hover, setHover] = React.useState(false);
  const v = VARIANTS[variant] || VARIANTS.ghost;
  const [box, ic] = SIZES[size] || SIZES.md;
  return (
    <button
      type="button" aria-label={label} title={label} disabled={disabled}
      onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)}
      style={{
        width: box, height: box, flex: "none", display: "inline-flex", alignItems: "center", justifyContent: "center",
        borderRadius: round ? "var(--radius-pill)" : "var(--radius-sm)", border: "1px solid " + v.bd,
        background: hover && !disabled ? v.h : v.bg, color: v.fg, padding: 0,
        cursor: disabled ? "not-allowed" : "pointer", opacity: disabled ? 0.45 : 1,
        transition: "background var(--dur-fast) var(--ease-out)", ...style,
      }}
      {...rest}
    >
      <Icon name={icon} size={ic} />
    </button>
  );
}
