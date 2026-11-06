import React from "react";
import { Icon } from "../core/Icon.jsx";

function Field({ label, hint, error, children }) {
  return (
    <label style={{ display: "flex", flexDirection: "column", gap: 6, minWidth: 0 }}>
      {label && <span style={{ fontSize: 13, lineHeight: "18px", fontWeight: 500, color: "var(--text-secondary)" }}>{label}</span>}
      {children}
      {(error || hint) && <span style={{ fontSize: 12, lineHeight: "16px", color: error ? "var(--danger)" : "var(--text-tertiary)" }}>{error || hint}</span>}
    </label>
  );
}

export function Input({ label, hint, error, icon, suffix, size = "md", disabled = false, style, ...rest }) {
  const [focus, setFocus] = React.useState(false);
  const h = size === "sm" ? 32 : size === "lg" ? 48 : 40;
  return (
    <Field label={label} hint={hint} error={error}>
      <span style={{
        display: "flex", alignItems: "center", gap: 8, height: h, padding: "0 12px", borderRadius: "var(--radius-sm)",
        background: disabled ? "var(--surface-sunken)" : "var(--surface-card)",
        border: "1px solid " + (error ? "var(--danger)" : focus ? "var(--accent)" : "var(--border-default)"),
        boxShadow: focus ? "var(--focus-ring)" : "none", color: "var(--text-tertiary)",
        transition: "border-color var(--dur-fast), box-shadow var(--dur-fast)", ...style,
      }}>
        {icon && <Icon name={icon} size={18} />}
        <input
          disabled={disabled}
          onFocus={() => setFocus(true)} onBlur={() => setFocus(false)}
          style={{ flex: 1, minWidth: 0, border: 0, outline: 0, background: "transparent", color: "var(--text-primary)", fontSize: size === "sm" ? 13 : 15, height: "100%", padding: 0 }}
          {...rest}
        />
        {suffix && <span style={{ fontSize: 13, color: "var(--text-tertiary)", whiteSpace: "nowrap" }}>{suffix}</span>}
      </span>
    </Field>
  );
}
