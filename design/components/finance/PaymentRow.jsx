import React from "react";
import { CategoryIcon } from "./CategoryIcon.jsx";
import { Amount } from "./Amount.jsx";
import { Badge } from "../core/Badge.jsx";
import { Icon } from "../core/Icon.jsx";

/** Compact row for regular / planned / utility payments: name, due date, plan vs fact, status. */
export function PaymentRow({ title, category, meta, dueDate, amount, factAmount, currency = "BYN", status = "pending", source, onClick, action, divider = true }) {
  const [hover, setHover] = React.useState(false);
  const paid = status === "paid";
  const showFact = factAmount != null && factAmount !== amount;
  return (
    <div
      onClick={onClick} onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)}
      style={{ display: "flex", alignItems: "center", gap: 12, minHeight: "var(--row-h)", padding: "10px 16px", cursor: onClick ? "pointer" : undefined,
        background: hover && onClick ? "var(--surface-hover)" : "transparent", borderBottom: divider ? "1px solid var(--border-subtle)" : "none", transition: "background var(--dur-fast)" }}
    >
      <CategoryIcon category={category} size={36} />
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 15, lineHeight: "20px", fontWeight: 500, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis", color: status === "cancelled" ? "var(--text-tertiary)" : undefined, textDecoration: status === "cancelled" ? "line-through" : "none" }}>{title}</div>
        <div style={{ display: "flex", alignItems: "center", gap: 6, fontSize: 13, lineHeight: "18px", color: status === "overdue" ? "var(--status-overdue-fg)" : "var(--text-tertiary)", flexWrap: "wrap" }}>
          {dueDate && <span>{dueDate}</span>}
          {meta && <span>{dueDate ? "· " : ""}{meta}</span>}
          {source && <span style={{ display: "inline-flex", alignItems: "center", gap: 4, color: "var(--accent-soft-text)" }}><Icon name="landmark" size={12} />{source}</span>}
        </div>
      </div>
      <div style={{ display: "flex", flexDirection: "column", alignItems: "flex-end", gap: 4 }}>
        <Amount value={showFact ? factAmount : amount} currency={currency} size="sm" tone={paid ? "muted" : "default"} />
        {showFact && <Amount value={amount} currency={currency} size="xs" tone="forecast" strike />}
      </div>
      <div style={{ width: 132, display: "flex", justifyContent: "flex-end", flex: "none" }}><Badge status={status} size="sm" /></div>
      {action}
    </div>
  );
}
