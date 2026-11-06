// Mock data — март 2026, «сегодня» = 12 марта. Суммы в BYN, если не указано иное.
window.BUDGET_DATA = {
  today: { year: 2026, month: 2, day: 12, daysInMonth: 31 },
  base: "BYN",
  incomes: [
    { id: "i1", title: "Зарплата мужа", amount: 2800, currency: "BYN", date: "5 марта", received: true, regular: true },
    { id: "i2", title: "Зарплата жены", amount: 1550, currency: "BYN", original: { amount: 500, currency: "USD", rate: "3,10" }, date: "7 марта", received: true, regular: true },
    { id: "i3", title: "Подработка", amount: 650, currency: "BYN", date: "10 марта", received: true, regular: false },
    { id: "i4", title: "Проценты по депозиту", amount: 100, currency: "BYN", date: "25 марта", received: false, regular: true, deposit: true },
    { id: "i5", title: "Премия", amount: 1100, currency: "BYN", date: "28 марта", received: false, regular: false },
  ],
  monthly: [
    { id: "m1", title: "Ипотека", category: "Ипотека", amount: 820, due: 5, status: "paid", paidOn: "5 марта" },
    { id: "m2", title: "Мобильная связь", category: "Прочее", amount: 30, due: 8, status: "paid", source: "из депозита" },
    { id: "m3", title: "Подписки", category: "Развлечения", amount: 25, due: 9, status: "paid" },
    { id: "m4", title: "Секция плавания", category: "Спорт", amount: 120, due: 10, status: "overdue" },
    { id: "m5", title: "Интернет", category: "ЖКХ", amount: 40, due: 15, status: "pending", source: "из депозита" },
    { id: "m6", title: "Кредит за автомобиль", category: "Автомобиль", amount: 610, due: 18, status: "pending", article: "Автомобиль" },
    { id: "m7", title: "Детский сад", category: "Образование", amount: 260, due: 20, status: "pending", article: "Дети" },
    { id: "m8", title: "Английский для детей", category: "Образование", amount: 300, due: 28, status: "pending", article: "Дети" },
  ],
  utilities: [
    { id: "u1", title: "Квартплата", category: "ЖКХ", amount: 145, due: 25, status: "pending" },
    { id: "u2", title: "Отопление", category: "ЖКХ", amount: 180, due: 25, status: "pending" },
    { id: "u3", title: "Электроэнергия", category: "ЖКХ", amount: 62, due: 25, status: "pending", meter: "4 812 → 5 034 кВт·ч × 0,28" },
    { id: "u4", title: "Вода", category: "ЖКХ", amount: 45, due: 25, status: "pending", meter: "312 → 321 м³ × 5,00" },
    { id: "u5", title: "Газ", category: "ЖКХ", amount: 38, due: 25, status: "pending" },
  ],
  planned: [
    { id: "p1", title: "Стол на кухню", category: "Ремонт", amount: 360, paid: 180, date: "до 20 марта", status: "partial", priority: "Средний", article: "Дом" },
    { id: "p2", title: "Зимняя куртка ребёнку", category: "Одежда", amount: 280, paid: 0, date: "до 22 марта", status: "planned", priority: "Высокий", article: "Дети" },
    { id: "p3", title: "Подарок маме", category: "Подарки", amount: 150, paid: 0, date: "29 марта", status: "planned", priority: "Высокий" },
    { id: "p4", title: "Шиномонтаж", category: "Автомобиль", amount: 90, paid: 0, date: "до 31 марта", status: "planned", priority: "Низкий", article: "Автомобиль" },
    { id: "p5", title: "Новый пылесос", category: "Гаджеты", amount: 420, paid: 0, date: "апрель", status: "moved", priority: "Низкий" },
  ],
  daily: [
    { id: "d1", day: 12, title: "Кофе", category: "Кафе и рестораны", amount: 7.5 },
    { id: "d2", day: 12, title: "Такси", category: "Транспорт", amount: 20, original: { amount: 6.45, currency: "USD", rate: 3.1 } },
    { id: "d3", day: 11, title: "Продукты", category: "Продукты", amount: 86.4 },
    { id: "d4", day: 11, title: "Аптека", category: "Лекарства", amount: 24.1 },
    { id: "d5", day: 10, title: "Топливо", category: "Автомобиль", amount: 95, article: "Автомобиль" },
    { id: "d6", day: 9, title: "Продукты", category: "Продукты", amount: 112.3 },
    { id: "d7", day: 8, title: "Цветы", category: "Праздники", amount: 45 },
    { id: "d8", day: 6, title: "Бытовая химия", category: "Бытовая химия", amount: 32.7 },
    { id: "d9", day: 3, title: "Продукты", category: "Продукты", amount: 22 },
  ],
  deposits: [
    { id: "dp1", title: "Резервный вклад", bank: "Беларусбанк", currency: "BYN", capital: 12000, rate: 10, payout: "ежемесячно", interest: 100, ends: "14 ноября 2026", topUp: true },
    { id: "dp2", title: "Валютный вклад", bank: "Приорбанк", currency: "USD", capital: 3000, rate: 2.5, payout: "капитализация", interest: 6.25, ends: "2 февраля 2027", topUp: false },
    { id: "dp3", title: "Наличные накопления", bank: null, currency: "USD", capital: 1500, rate: 0, payout: "—", interest: 0, ends: null, topUp: true },
  ],
  months: [
    { label: "Окт", income: 4800, expense: 4210 }, { label: "Ноя", income: 4850, expense: 4530 }, { label: "Дек", income: 6200, expense: 5940 },
    { label: "Янв", income: 5050, expense: 4320 }, { label: "Фев", income: 5100, expense: 4610 }, { label: "Мар", income: 5000, expense: 1500 },
  ],
};

// Fallback if the bundle predates the FormatMoney export.
(function () {
  const ns = window.DesignSystem_429cd3;
  if (ns && !ns.FormatMoney) {
    ns.FormatMoney = function (value, o) {
      o = o || {}; const cents = o.cents !== false; const n = Number(value) || 0;
      const abs = Math.abs(n).toLocaleString("ru-RU", { minimumFractionDigits: cents ? 2 : 0, maximumFractionDigits: cents ? 2 : 0 });
      return (n < 0 ? "\u2212" : o.sign === "always" && n > 0 ? "+" : "") + abs;
    };
  }
})();

// Exact arithmetic in kopecks; returns BYN numbers.
window.computeBudget = function (s) {
  const c = (x) => Math.round(x * 100);
  const sum = (arr, f) => arr.reduce((a, x) => a + c(f(x)), 0);
  const received = sum(s.incomes.filter((i) => i.received), (i) => i.amount);
  const expected = sum(s.incomes.filter((i) => !i.received), (i) => i.amount);
  const mandatory = s.monthly.concat(s.utilities);
  const paidMandatory = sum(mandatory.filter((m) => m.status === "paid"), (m) => m.amount);
  const unpaidMandatory = sum(mandatory.filter((m) => m.status !== "paid" && m.status !== "cancelled"), (m) => m.amount);
  const activePlanned = s.planned.filter((p) => p.status !== "moved" && p.status !== "cancelled");
  const paidPlanned = sum(activePlanned, (p) => p.paid);
  const leftPlanned = sum(activePlanned, (p) => p.amount - p.paid);
  const daily = sum(s.daily, (d) => d.amount);
  const spent = paidMandatory + paidPlanned + daily;
  const available = received - spent;
  const reserve = c(s.reserve || 0);
  const free = available - unpaidMandatory - leftPlanned - reserve;
  const daysLeft = s.today.daysInMonth - s.today.day + 1;
  const b = (x) => x / 100;
  return {
    received: b(received), expected: b(expected), incomeForecast: b(received + expected),
    spent: b(spent), toPay: b(unpaidMandatory + leftPlanned), unpaidMandatory: b(unpaidMandatory), leftPlanned: b(leftPlanned), planTotal: b(spent + unpaidMandatory + leftPlanned),
    available: b(available), endForecast: b(received + expected - spent - unpaidMandatory - leftPlanned), free: b(free), reserve: b(reserve),
    daysLeft, dailyLimit: b(Math.floor(free / daysLeft)), dailyForecast: b(Math.floor((free + expected) / daysLeft)),
    overdue: mandatory.filter((m) => m.status === "overdue").length, unpaidCount: mandatory.filter((m) => m.status !== "paid").length,
    execution: Math.round((spent / (spent + unpaidMandatory + leftPlanned)) * 100),
  };
};
