import React from "react";
import { CategoryIcon } from "./CategoryIcon.jsx";
import { Amount, formatMoney } from "./Amount.jsx";

/** Everyday expense / income line inside a day group. original = foreign-currency source. */
export function TransactionRow({ title, category, article, amount, currency = "BYN", income = false, original, time, onClick, divider = true }) {
  const [hover, setHover] = React.useState(false);
  return (
    <div
      onClick={onClick} onMouseEnter={() => setHover(true)} onMouseLeave={() => setHover(false)}
      style={{ display: "flex", alignItems: "center", gap: 12, minHeight: 60, padding: "10px 16px", cursor: onClick ? "pointer" : undefined,
        background: hover && onClick ? "var(--surface-hover)" : "transparent", borderBottom: divider ? "1px solid var(--border-subtle)" : "none" }}
    >
      <CategoryIcon category={income ? "Доход" : category} size={40} />
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 15, lineHeight: "20px", fontWeight: 500, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{title || category}</div>
        <div style={{ fontSize: 13, lineHeight: "18px", color: "var(--text-tertiary)", whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>
          {[income ? "Доход" : category, article, time].filter(Boolean).join(" · ")}
        </div>
      </div>
      <div style={{ display: "flex", flexDirection: "column", alignItems: "flex-end", gap: 2 }}>
        <Amount value={amount} currency={currency} size="sm" tone={income ? "income" : "default"} />
        {original && <span style={{ fontSize: 12, color: "var(--text-tertiary)", fontFeatureSettings: "var(--num-features)", whiteSpace: "nowrap" }}>{formatMoney(original.amount)} {original.currency} × {String(original.rate).replace(".", ",")}</span>}
      </div>
    </div>
  );
}
