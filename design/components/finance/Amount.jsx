import React from "react";

/** Format a number the ru-RU way: narrow-nbsp thousands, comma decimals, U+2212 minus. */
export function formatMoney(value, { cents = true, sign = "auto" } = {}) {
  const n = Number(value) || 0;
  const abs = Math.abs(n).toLocaleString("ru-RU", { minimumFractionDigits: cents ? 2 : 0, maximumFractionDigits: cents ? 2 : 0 });
  const pre = n < 0 ? "\u2212" : sign === "always" && n > 0 ? "+" : "";
  return pre + abs;
}

/** Capitalised alias so formatMoney is reachable on the DS namespace. */
export const FormatMoney = formatMoney;

const TONES = {
  default: "var(--text-primary)", income: "var(--money-income)", expense: "var(--money-expense)",
  deficit: "var(--money-deficit)", forecast: "var(--money-forecast)", muted: "var(--text-secondary)", inherit: "inherit",
};
const SIZES = { xs: 13, sm: 15, md: 17, lg: 28, xl: 44 };

export function Amount({ value = 0, currency = "BYN", tone = "default", size = "md", sign, cents = true, approx = false, strike = false, showCurrency = true, weight, style }) {
  const fs = SIZES[size] || size;
  const big = fs >= 28;
  const resolvedSign = sign || (tone === "income" ? "always" : "auto");
  return (
    <span style={{
      display: "inline-flex", alignItems: "baseline", gap: "0.25em", whiteSpace: "nowrap",
      fontSize: fs, lineHeight: 1.15, fontWeight: weight || (big ? 600 : fs >= 15 ? 600 : 500),
      letterSpacing: big ? "var(--ls-display)" : fs >= 17 ? "var(--ls-tight)" : 0,
      color: TONES[tone] || TONES.default, fontFeatureSettings: "var(--num-features)",
      textDecoration: strike ? "line-through" : "none", ...style,
    }}>
      <span>{approx ? "≈\u2009" : ""}{formatMoney(value, { cents, sign: resolvedSign })}</span>
      {showCurrency && <span style={{ fontSize: big ? "0.55em" : "0.8em", fontWeight: 500, color: tone === "default" || tone === "expense" ? "var(--text-tertiary)" : "inherit", opacity: tone === "default" || tone === "expense" ? 1 : 0.8, letterSpacing: 0 }}>{currency}</span>}
    </span>
  );
}
