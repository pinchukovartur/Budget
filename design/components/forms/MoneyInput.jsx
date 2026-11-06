import React from "react";

function groupDigits(raw) {
  const clean = String(raw || "").replace(/[^0-9,.]/g, "").replace(".", ",");
  const [int, dec] = clean.split(",");
  const g = (int || "").replace(/^0+(?=\d)/, "").replace(/\B(?=(\d{3})+(?!\d))/g, "\u202f");
  return dec !== undefined ? g + "," + dec.slice(0, 2) : g;
}

/** Amount entry with currency chip; optional conversion line when currency ≠ base. */
export function MoneyInput({ label, value = "", onChange, currency = "BYN", currencies = ["BYN", "USD", "EUR", "RUB"], onCurrencyChange, baseCurrency, rate, size = "md", autoFocus, placeholder = "0" }) {
  const [focus, setFocus] = React.useState(false);
  const lg = size === "lg";
  const num = parseFloat(String(value).replace(/\s|\u202f/g, "").replace(",", ".")) || 0;
  const showConv = baseCurrency && currency !== baseCurrency && rate;
  const conv = (num * (parseFloat(String(rate).replace(",", ".")) || 0)).toLocaleString("ru-RU", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 6 }}>
      {label && <span style={{ fontSize: 13, fontWeight: 500, color: "var(--text-secondary)" }}>{label}</span>}
      <div style={{
        display: "flex", alignItems: "center", gap: 10, height: lg ? 72 : 48, padding: lg ? "0 16px 0 20px" : "0 8px 0 14px",
        borderRadius: lg ? "var(--radius-lg)" : "var(--radius-sm)", background: "var(--surface-card)",
        border: "1px solid " + (focus ? "var(--accent)" : "var(--border-default)"), boxShadow: focus ? "var(--focus-ring)" : "none",
      }}>
        <input
          inputMode="decimal" autoFocus={autoFocus} placeholder={placeholder}
          value={groupDigits(value)}
          onChange={(e) => onChange && onChange(e.target.value.replace(/\u202f|\s/g, ""))}
          onFocus={() => setFocus(true)} onBlur={() => setFocus(false)}
          style={{ flex: 1, minWidth: 0, border: 0, outline: 0, background: "transparent", color: "var(--text-primary)", fontSize: lg ? 36 : 20, fontWeight: 600, letterSpacing: "-0.02em", fontFeatureSettings: "var(--num-features)", padding: 0 }}
        />
        <select
          value={currency} onChange={(e) => onCurrencyChange && onCurrencyChange(e.target.value)}
          style={{ height: lg ? 36 : 32, padding: "0 10px", borderRadius: "var(--radius-pill)", border: 0, background: "var(--surface-sunken)", color: "var(--text-secondary)", fontSize: 13, fontWeight: 600, cursor: "pointer", appearance: "none" }}
        >
          {currencies.map((c) => <option key={c} value={c}>{c}</option>)}
        </select>
      </div>
      {showConv && <span style={{ fontSize: 12, color: "var(--text-tertiary)", fontFeatureSettings: "var(--num-features)" }}>≈ {conv} {baseCurrency} по курсу {rate}</span>}
    </div>
  );
}
