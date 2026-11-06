import React from "react";

/** Single-series trend (balance, daily limit). points: number[]; optional dashed forecast tail. */
export function LineChart({ points = [], forecastFrom, height = 140, color = "var(--accent)", baseline, labels = [] }) {
  const W = 600, H = height, pad = 6;
  const min = Math.min(...points, baseline != null ? baseline : Infinity);
  const max = Math.max(...points, baseline != null ? baseline : -Infinity);
  const span = max - min || 1;
  const x = (i) => pad + (i * (W - pad * 2)) / Math.max(points.length - 1, 1);
  const y = (v) => pad + (1 - (v - min) / span) * (H - pad * 2);
  const path = (arr, off = 0) => arr.map((v, i) => (i ? "L" : "M") + x(i + off).toFixed(1) + " " + y(v).toFixed(1)).join(" ");
  const cut = forecastFrom != null ? forecastFrom : points.length;
  const solid = points.slice(0, cut + 1);
  const dash = forecastFrom != null ? points.slice(cut) : [];
  const area = path(solid) + " L" + x(solid.length - 1) + " " + H + " L" + x(0) + " " + H + " Z";
  return (
    <div>
      <svg viewBox={"0 0 " + W + " " + H} preserveAspectRatio="none" style={{ width: "100%", height, display: "block", overflow: "visible" }}>
        {baseline != null && <line x1="0" x2={W} y1={y(baseline)} y2={y(baseline)} stroke="var(--border-default)" strokeDasharray="4 4" vectorEffect="non-scaling-stroke" />}
        <path d={area} fill={color} opacity="0.1" />
        <path d={path(solid)} fill="none" stroke={color} strokeWidth="2" strokeLinejoin="round" vectorEffect="non-scaling-stroke" />
        {dash.length > 1 && <path d={path(dash, cut)} fill="none" stroke={color} strokeWidth="2" strokeDasharray="5 5" opacity="0.6" vectorEffect="non-scaling-stroke" />}
      </svg>
      {labels.length > 0 && (
        <div style={{ display: "flex", justifyContent: "space-between", marginTop: 8, fontSize: 12, color: "var(--text-tertiary)" }}>
          {labels.map((l, i) => <span key={i}>{l}</span>)}
        </div>
      )}
    </div>
  );
}
