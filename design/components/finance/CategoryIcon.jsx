import React from "react";
import { Icon } from "../core/Icon.jsx";

/** Default categories from the spec: icon (Lucide) + palette slot. */
export const CATEGORY_PRESETS = {
  "Ипотека": { icon: "house", color: "var(--cat-1)" },
  "Продукты": { icon: "shopping-basket", color: "var(--cat-5)" },
  "ЖКХ": { icon: "plug-zap", color: "var(--cat-7)" },
  "Ремонт": { icon: "hammer", color: "var(--cat-9)" },
  "Одежда": { icon: "shirt", color: "var(--cat-6)" },
  "Здоровье": { icon: "heart-pulse", color: "var(--cat-4)" },
  "Бытовая химия": { icon: "spray-can", color: "var(--cat-8)" },
  "Образование": { icon: "graduation-cap", color: "var(--cat-3)" },
  "Автомобиль": { icon: "car", color: "var(--cat-10)" },
  "Спорт": { icon: "dumbbell", color: "var(--cat-2)" },
  "Лекарства": { icon: "pill", color: "var(--cat-11)" },
  "Кафе и рестораны": { icon: "utensils", color: "var(--cat-2)" },
  "Транспорт": { icon: "bus", color: "var(--cat-3)" },
  "Подарки": { icon: "gift", color: "var(--cat-4)" },
  "Развлечения": { icon: "ticket", color: "var(--cat-6)" },
  "Путешествия": { icon: "plane", color: "var(--cat-8)" },
  "Гаджеты": { icon: "smartphone", color: "var(--cat-10)" },
  "Праздники": { icon: "party-popper", color: "var(--cat-7)" },
  "Сад и огород": { icon: "sprout", color: "var(--cat-5)" },
  "Деревня": { icon: "trees", color: "var(--cat-12)" },
  "Прочее": { icon: "circle-ellipsis", color: "var(--cat-10)" },
  "Доход": { icon: "arrow-down-left", color: "var(--green-500)" },
  "Депозит": { icon: "landmark", color: "var(--cat-1)" },
};

export function CategoryIcon({ category, icon, color, size = 36 }) {
  const p = CATEGORY_PRESETS[category] || CATEGORY_PRESETS["Прочее"];
  const c = color || p.color;
  return (
    <span title={category} style={{
      width: size, height: size, flex: "none", borderRadius: Math.round(size * 0.28),
      display: "inline-flex", alignItems: "center", justifyContent: "center",
      color: c, background: "color-mix(in srgb, " + c + " 14%, transparent)",
    }}>
      <Icon name={icon || p.icon} size={Math.round(size * 0.52)} />
    </span>
  );
}
