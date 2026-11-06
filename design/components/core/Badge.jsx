import React from "react";

const LABELS = {
  paid: "Оплачено", pending: "Ожидает оплаты", overdue: "Просрочено", planned: "Запланировано",
  partial: "Частично оплачено", moved: "Перенесено", cancelled: "Отменено", expected: "Ожидается",
};

/** Status pill. status picks the colour pair; children override the default Russian label. */
export function Badge({ status = "expected", dot = true, size = "md", children, style }) {
  const key = LABELS[status] ? status : "expected";
  const sm = size === "sm";
  return (
    <span style={{
      display: "inline-flex", alignItems: "center", gap: 6, height: sm ? 20 : 24, padding: sm ? "0 8px" : "0 10px",
      borderRadius: "var(--radius-pill)", background: "var(--status-" + key + "-bg)", color: "var(--status-" + key + "-fg)",
      fontSize: sm ? 11 : 12, fontWeight: 500, lineHeight: 1, whiteSpace: "nowrap", ...style,
    }}>
      {dot && <span style={{ width: 6, height: 6, borderRadius: "50%", background: "currentColor", flex: "none" }} />}
      {children || LABELS[key]}
    </span>
  );
}
