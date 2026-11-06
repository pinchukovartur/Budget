# Android app UI kit
Android (Material 3-style frame) click-through. Open index.html.

- **Bottom navigation:** Повседневные · Ежемесячные · **Главная** (центр) · Пассивный · Ещё (Доходы, Запланированные, Счета, Статистика, Настройки).
- **Главная:** daily limit, available/to-pay, budget progress, upcoming payments (tap → pay sheet).
- **Повседневные:** month total, list by day; FAB «Расход» → quick-add sheet (amount, currency, category grid, optional article). Tap row → delete confirmation.
- **Ежемесячные:** payments grouped by **budget articles** (Дом, Автомобиль, Дети, Деревня) with limit progress (includes everyday ops tagged with the article). «Добавить платёж» per article, FAB «Платёж», «Новая статья расходов» (name, icon, colour, limit). Tap article header → rename / limit / archive. Tap payment → pay with fact amount + funding source, pause, delete (history kept).
- **ЖКХ** — обычная статья в «Ежемесячных» (лимит, показания счётчиков в окне оплаты).
- **Пассивный:** источники (депозит / аренда / другое), расчёт процентов из капитала и ставки, выплата или капитализация, валюта и курс, день выплаты, привязка платежей с контролем перераспределения, подтверждение получения.
- **Доходы:** confirm expected income → limit updates.

Files: m-ui.jsx (AppBar, TabBar, Fab, Sheet, ListRow), m-daily.jsx, m-monthly.jsx, m-screens.jsx, MobileApp.jsx (state), android-frame.jsx. Data from ../web/data.js.
