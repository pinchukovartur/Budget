import React from "react";
import { Icon } from "./Icon.jsx";

const VARIANTS = {
  primary: { bg: "var(--accent)", h: "var(--accent-hover)", p: "var(--accent-press)", fg: "var(--text-on-accent)", bd: "transparent" },
  secondary: { bg: "var(--surface-card)", h: "var(--surface-hover)", p: "var(--surface-press)", fg: "var(--text-primary)", bd: "var(--border-default)" },
  soft: { bg: "var(--accent-soft)", h: "var(--accent-soft-hover)", p: "var(--accent-soft-hover)", fg: "var(--accent-soft-text)", bd: "transparent" },
  ghost: { bg: "transparent", h: "var(--surface-hover)", p: "var(--surface-press)", fg: "var(--text-primary)", bd: "transparent" },
  danger: { bg: "var(--danger)", h: "var(--danger-hover)", p: "var(--danger-hover)", fg: "#fff", bd: "transparent" },
};
const SIZES = {
  sm: { h: 32, px: 12, fs: 13, ic: 16, gap: 6 },
  md: { h: 40, px: 16, fs: 15, ic: 18, gap: 8 },
  lg: { h: 48, px: 20, fs: 16, ic: 20, gap: 8 },
};

export function Button({ variant = "primary", size = "md", icon, iconRight, fullWidth = false, disabled = false, type = "button", children, style, ...rest }) {
  const [hover, setHover] = React.useState(false);
  const [press, setPress] = React.useState(false);
  const v = VARIANTS[variant] || VARIANTS.primary;
  const s = SIZES[size] || SIZES.md;
  return (
    <button
      type={type}
      disabled={disabled}
      onMouseEnter={() => setHover(true)}
      onMouseLeave={() => { setHover(false); setPress(false); }}
      onMouseDown={() => setPress(true)}
      onMouseUp={() => setPress(false)}
      style={{
        display: fullWidth ? "flex" : "inline-flex", width: fullWidth ? "100%" : undefined,
        alignItems: "center", justifyContent: "center", gap: s.gap,
        height: s.h, padding: "0 " + s.px + "px", borderRadius: "var(--radius-sm)",
        border: "1px solid " + v.bd, background: disabled ? v.bg : press ? v.p : hover ? v.h : v.bg, color: v.fg,
        fontFamily: "var(--font-sans)", fontSize: s.fs, fontWeight: 500, lineHeight: 1, whiteSpace: "nowrap",
        cursor: disabled ? "not-allowed" : "pointer", opacity: disabled ? 0.45 : 1,
        transform: press && !disabled ? "scale(0.98)" : "none",
        transition: "background var(--dur-fast) var(--ease-out), transform var(--dur-fast) var(--ease-out)",
        ...style,
      }}
      {...rest}
    >
      {icon && <Icon name={icon} size={s.ic} />}
      {children}
      {iconRight && <Icon name={iconRight} size={s.ic} />}
    </button>
  );
}
