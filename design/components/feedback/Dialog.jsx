import React from "react";
import { IconButton } from "../core/IconButton.jsx";

/** Modal dialog / confirmation. inline renders without overlay (for docs and sheets). */
export function Dialog({ open = true, onClose, title, description, children, actions, width = 440, inline = false }) {
  if (!open) return null;
  const panel = (
    <div role="dialog" aria-modal={!inline} onClick={(e) => e.stopPropagation()}
      style={{ width: "100%", maxWidth: width, background: "var(--surface-card)", borderRadius: "var(--radius-xl)", boxShadow: inline ? "var(--shadow-md)" : "var(--shadow-lg)", border: "1px solid var(--border-subtle)", padding: 24, display: "flex", flexDirection: "column", gap: 16 }}>
      <div style={{ display: "flex", alignItems: "flex-start", gap: 12 }}>
        <div style={{ flex: 1, minWidth: 0 }}>
          {title && <div style={{ fontSize: "var(--fs-h2)", lineHeight: "var(--lh-h2)", fontWeight: 600, letterSpacing: "var(--ls-tight)" }}>{title}</div>}
          {description && <div style={{ fontSize: 15, lineHeight: "22px", color: "var(--text-secondary)", marginTop: 6, textWrap: "pretty" }}>{description}</div>}
        </div>
        {onClose && <IconButton icon="x" label="Закрыть" size="sm" onClick={onClose} />}
      </div>
      {children}
      {actions && <div style={{ display: "flex", justifyContent: "flex-end", gap: 8, flexWrap: "wrap" }}>{actions}</div>}
    </div>
  );
  if (inline) return panel;
  return (
    <div onClick={onClose} style={{ position: "fixed", inset: 0, zIndex: 100, background: "var(--surface-overlay)", display: "flex", alignItems: "center", justifyContent: "center", padding: 16 }}>
      {panel}
    </div>
  );
}
