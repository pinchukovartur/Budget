import React from "react";

/** Hover/focus hint for formulas and abbreviations. */
export function Tooltip({ content, children, placement = "top", forceOpen = false }) {
  const [open, setOpen] = React.useState(false);
  const show = open || forceOpen;
  const top = placement === "top";
  return (
    <span style={{ position: "relative", display: "inline-flex" }} onMouseEnter={() => setOpen(true)} onMouseLeave={() => setOpen(false)} onFocus={() => setOpen(true)} onBlur={() => setOpen(false)}>
      {children}
      {show && (
        <span role="tooltip" style={{ position: "absolute", left: "50%", transform: "translateX(-50%)", [top ? "bottom" : "top"]: "calc(100% + 8px)", zIndex: 50, width: "max-content", maxWidth: 260, padding: "8px 10px", borderRadius: 8, background: "var(--surface-inverse)", color: "var(--text-inverse)", fontSize: 12, lineHeight: "16px", boxShadow: "var(--shadow-md)", pointerEvents: "none", fontFeatureSettings: "var(--num-features)", textAlign: "left" }}>
          {content}
        </span>
      )}
    </span>
  );
}
