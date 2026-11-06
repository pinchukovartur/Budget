import React from "react";

/** Section tabs. items: [{ value, label, count }]. variant: underline | pill. */
export function Tabs({ items = [], value, onChange, variant = "underline" }) {
  const pill = variant === "pill";
  return (
    <div role="tablist" style={{ display: "flex", gap: pill ? 6 : 20, borderBottom: pill ? "none" : "1px solid var(--border-subtle)", overflowX: "auto" }}>
      {items.map((it) => {
        const on = it.value === value;
        return (
          <button key={it.value} type="button" role="tab" aria-selected={on} onClick={() => onChange && onChange(it.value)}
            style={pill
              ? { height: 32, padding: "0 12px", border: "1px solid " + (on ? "transparent" : "var(--border-default)"), borderRadius: 999, background: on ? "var(--surface-inverse)" : "transparent", color: on ? "var(--text-inverse)" : "var(--text-secondary)", fontSize: 13, fontWeight: 500, cursor: "pointer", whiteSpace: "nowrap", display: "inline-flex", alignItems: "center", gap: 6 }
              : { height: 40, padding: 0, border: 0, borderBottom: "2px solid " + (on ? "var(--accent)" : "transparent"), marginBottom: -1, background: "transparent", color: on ? "var(--text-primary)" : "var(--text-secondary)", fontSize: 14, fontWeight: on ? 600 : 500, cursor: "pointer", whiteSpace: "nowrap", display: "inline-flex", alignItems: "center", gap: 6 }}>
            {it.label}
            {it.count != null && <span style={{ fontSize: 11, fontWeight: 600, minWidth: 18, height: 18, padding: "0 5px", borderRadius: 999, display: "inline-flex", alignItems: "center", justifyContent: "center", background: on && pill ? "rgba(255,255,255,.18)" : "var(--surface-sunken)", color: "inherit" }}>{it.count}</span>}
          </button>
        );
      })}
    </div>
  );
}
