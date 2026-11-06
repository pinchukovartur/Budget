import React from "react";

/** Category share donut. segments: [{ label, value, color }]. */
export function DonutChart({ segments = [], size = 180, thickness = 22, centerLabel, centerValue, gap = 2 }) {
  const total = segments.reduce((s, x) => s + x.value, 0) || 1;
  const r = (size - thickness) / 2;
  const C = 2 * Math.PI * r;
  let acc = 0;
  return (
    <div style={{ position: "relative", width: size, height: size, flex: "none" }}>
      <svg width={size} height={size} viewBox={"0 0 " + size + " " + size} style={{ transform: "rotate(-90deg)" }}>
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke="var(--surface-sunken)" strokeWidth={thickness} />
        {segments.map((s, i) => {
          const len = (s.value / total) * C;
          const el = <circle key={i} cx={size / 2} cy={size / 2} r={r} fill="none" stroke={s.color} strokeWidth={thickness}
            strokeDasharray={Math.max(len - gap, 0) + " " + C} strokeDashoffset={-acc} />;
          acc += len;
          return el;
        })}
      </svg>
      {(centerLabel || centerValue) && (
        <div style={{ position: "absolute", inset: 0, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", textAlign: "center", padding: thickness + 6 }}>
          {centerValue && <div style={{ fontSize: size > 160 ? 22 : 17, fontWeight: 600, letterSpacing: "var(--ls-tight)", fontFeatureSettings: "var(--num-features)", lineHeight: 1.1 }}>{centerValue}</div>}
          {centerLabel && <div style={{ fontSize: 12, color: "var(--text-tertiary)", marginTop: 2 }}>{centerLabel}</div>}
        </div>
      )}
    </div>
  );
}
