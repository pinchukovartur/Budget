import React from "react";
import { formatMoney } from "./Amount.jsx";

/** Sticky day separator for the everyday list: «Сегодня, 12 марта» + day total. */
export function DayHeader({ label, total, currency = "BYN", sticky = false }) {
  return (
    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", gap: 12, padding: "14px 16px 6px",
      position: sticky ? "sticky" : "static", top: 0, background: sticky ? "var(--surface-card)" : "transparent", zIndex: 1 }}>
      <span style={{ fontSize: 12, lineHeight: "16px", fontWeight: 600, letterSpacing: "var(--ls-caps)", textTransform: "uppercase", color: "var(--text-tertiary)" }}>{label}</span>
      {total != null && <span style={{ fontSize: 13, fontWeight: 600, color: "var(--text-secondary)", fontFeatureSettings: "var(--num-features)" }}>{formatMoney(total)} {currency}</span>}
    </div>
  );
}
