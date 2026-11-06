import React from "react";

const ICON_BASE = "https://unpkg.com/lucide-static@0.460.0/icons/";

/** Lucide outline icon rendered as a CSS mask so it inherits currentColor. */
export function Icon({ name, size = 20, color, label, style, ...rest }) {
  const url = "url(" + ICON_BASE + name + ".svg)";
  return (
    <span
      role={label ? "img" : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
      style={{
        display: "inline-block", flex: "none", width: size, height: size,
        backgroundColor: color || "currentColor",
        WebkitMask: url + " center/contain no-repeat", mask: url + " center/contain no-repeat",
        ...style,
      }}
      {...rest}
    />
  );
}
