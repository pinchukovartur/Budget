# Семейный Бюджет — Design System

Design system for **«Семейный бюджет»**, a family budgeting app (Russian UI) that tracks income, recurring and planned payments, everyday spending, utilities, deposits, and calculates a **safe daily spending limit** for the rest of the month.

## Sources
- The only source was the product brief (ТЗ «Семейный бюджет», pasted in chat): sections, data fields, statuses, the default category list, the daily-limit formula, and integrity rules.
- No codebase, Figma, logo, or brand assets were supplied. **Everything visual here was designed from scratch** and should be treated as a proposal.

## Products
1. **Web app** (desktop/tablet): sidebar + content, all 9 sections. → `ui_kits/web/`
2. **Android app** (phone): bottom navigation, extended FAB «+ Расход» for quick expense entry. → `ui_kits/mobile/`

---

## CONTENT FUNDAMENTALS
- **Language:** Russian throughout. Formal-neutral; address the user as **«вы»** (lowercase) in hints and confirmations, but prefer impersonal phrasing: «Расходов пока нет», «Дефицит 240,00 BYN».
- **Tone:** calm, factual, reassuring about history. Money is stressful: never alarmist, never jokey. State the number first, then what to do.
- **Casing:** sentence case everywhere (titles, buttons, tabs). UPPERCASE only for small day separators in lists («СЕГОДНЯ, 12 МАРТА»).
- **Buttons:** verb in infinitive: «Добавить расход», «Подтвердить получение», «Отметить оплату», «Перенести на апрель».
- **Statuses:** short participles/nouns, sentence case: Оплачено · Ожидает оплаты · Просрочено · Запланировано · Частично оплачено · Перенесено · Отменено · Ожидается.
- **Confirmations say what will NOT change:** «Удалить платёж «Интернет» только из марта? Январь и февраль не изменятся.»
- **Empty states give the shortest path:** «Введите сумму и выберите категорию — этого достаточно.»
- **Numbers:** `1 550,00 BYN` — narrow no-break space for thousands, comma decimals, ISO code after the number. Income prefixed with "+", deficits with a true minus «−» (U+2212). Forecasts may use «≈». Conversion lines: «500,00 USD × 3,10».
- **Dates:** «12 марта», «пн, 12 марта», «до 15 марта», «Сегодня» / «Вчера». Months in the switcher: «Март 2026».
- **No emoji.** No exclamation marks. No finance jargon ("дебет", "проводка") — words a family uses.

## VISUAL FOUNDATIONS
- **Vibe:** quiet household ledger — warm paper, deep teal ink, lots of air. Numbers are the hero; chrome recedes.
- **Colour:** warm **Sand** neutrals (`--sand-*`) for surfaces and ink; **Teal 500 `#13726B`** as the single accent (primary actions, active nav, hero card, focus). Income is green; **expenses stay in ink** (not red) — red is reserved for deficit and overdue so it keeps meaning. Status pairs (`--status-*-fg/bg`) are soft tinted pills. A 12-hue muted category palette (`--cat-1..12`) feeds category tiles and charts.
- **Themes:** light (default) and dark via `[data-theme="dark"]` on `<html>`; components use semantic tokens only, so they switch automatically. Dark is warm charcoal, not blue-black.
- **Type:** one family, **Golos Text** (variable 400–900, excellent Cyrillic). Weights 400/500/600 only. All money uses tabular lining figures (`--num-features`) and tight tracking at large sizes; the currency code is set smaller and in tertiary ink.
- **Spacing:** 4px base. Page gutter 32 (16 on phones), card padding 20, list rows 12×16 with a 56px min height, grid gaps 16.
- **Corners:** 6 chips · 8 buttons/inputs · 12 rows/alerts · 16 cards · 22 dialogs and sheets · pills for badges.
- **Cards:** `--surface-card` on `--bg-app`, 1px `--border-subtle` plus `--shadow-sm`. Lists live inside cards with hairline dividers. No coloured left borders, no gradients.
- **Elevation:** mostly flat. Shadows only grow for floating layers: popovers `--shadow-md`, dialogs/toasts/sheets `--shadow-lg`.
- **Backgrounds:** flat warm paper. No imagery, textures, patterns, or gradients. The one saturated block per screen is the teal hero card (daily limit).
- **Hover:** surfaces shift one step darker (`--surface-hover`); accent buttons go to `--accent-hover`. Interactive cards gain `--shadow-md`.
- **Press:** `--accent-press` / `--surface-press` plus `scale(0.98)` on buttons.
- **Focus:** 3px translucent teal ring (`--focus-ring`) and accent border on inputs.
- **Motion:** short and functional: 120–280ms, `--ease-out`. Progress bars and chart bars ease in width/height. No bounces, no decorative loops.
- **Transparency/blur:** only the modal overlay (`--surface-overlay`) and tinted category tiles (14% colour-mix). No backdrop blur.
- **Charts:** donut for category share, grouped bars for month comparison, line with a dashed forecast tail for balance/limit dynamics, progress bars for budget execution (solid = spent, faint = committed).
- **Layout:** desktop has a fixed 248px sidebar (collapses to 72px icons under 960px), content max 1200px. Android: 80px bottom navigation with a pill indicator on the active icon, extended FAB bottom-right (16px inset, 16px radius) above it, quick-add as a bottom sheet with drag handle.

## ICONOGRAPHY
- **Set:** [Lucide](https://lucide.dev) outline icons, 2px stroke, loaded from CDN (`lucide-static@0.460.0`) through the `Icon` component, which renders each SVG as a CSS mask so it takes `currentColor`. *Substitution flag:* no icon set was supplied; Lucide was chosen as a neutral, complete outline set.
- **Sizes:** 16 (inline/meta), 18–20 (buttons, nav), 22–26 (tab bar, FAB, empty states).
- **Category tiles:** `CategoryIcon` — icon in the category colour on a 14% tint of that colour, rounded square (28% radius). Presets for all 21 default categories are in `CATEGORY_PRESETS` (Ипотека → house, Продукты → shopping-basket, ЖКХ → plug-zap …).
- **No emoji, no unicode pictographs.** Typographic characters only: «−», «≈», «×», «→».
- **Logo:** none was provided. The name «Семейный Бюджет» is set in Golos Text 600 wherever a mark is needed (sidebar, thumbnail); «СБ» in the collapsed sidebar.

---

## Index
- `styles.css` — entry point (imports only)
- `tokens/` — `fonts.css`, `colors.css` (base + semantic + dark), `typography.css`, `spacing.css`, `effects.css`, `base.css`
- `guidelines/` — foundation specimen cards (Colors, Type, Spacing, Brand)
- `components/` — React primitives, each with `.jsx`, `.d.ts`, `.prompt.md` and one card per folder
- `ui_kits/web/` — desktop click-through (index.html, Shell, Dashboard, Daily, Payments, Deposits, Analytics, data.js)
- `ui_kits/mobile/` — Android click-through (index.html, MobileApp.jsx, android-frame.jsx)
- `thumbnail.html`, `SKILL.md`

## Components
- **core/** — Icon, Button, IconButton, Badge, Card
- **forms/** — Input, MoneyInput, Select, Checkbox, Switch, SegmentedControl
- **finance/** — Amount (+ `formatMoney`), CategoryIcon (+ `CATEGORY_PRESETS`), ProgressBar, StatCard, PaymentRow, TransactionRow, DayHeader, MonthSwitcher (+ `MONTHS_RU`)
- **charts/** — DonutChart, BarChart, LineChart
- **feedback/** — Dialog, Alert, Toast, EmptyState, Tooltip
- **navigation/** — Tabs, NavItem

No source defined a component inventory, so this is a from-scratch set sized to the brief. Domain additions beyond a standard kit (Amount, MoneyInput, PaymentRow, TransactionRow, DayHeader, MonthSwitcher, CategoryIcon, charts) exist because the brief's screens are built from them.

## Calculation reference (from the brief)
Свободный бюджет = доступные деньги − неоплаченные обязательные − оставшиеся запланированные − резерв.
Дневной лимит = свободный бюджет ÷ оставшиеся дни, включая сегодня. Expected income is excluded from the safe limit and shown separately as a forecast limit. `ui_kits/web/data.js → computeBudget()` implements this in integer kopecks.
