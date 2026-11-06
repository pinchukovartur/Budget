const MD = window.DesignSystem_429cd3;
const DAILY_CATS = ["Продукты", "Кафе и рестораны", "Транспорт", "Лекарства", "Автомобиль", "Бытовая химия", "Развлечения", "Здоровье", "Одежда", "Подарки", "Гаджеты", "Прочее"];

function categoryTotals(data, mode) {
  const t = {};
  const add = (c, v) => { if (v > 0) t[c] = (t[c] || 0) + Math.round(v * 100); };
  data.monthly.concat(data.utilities).forEach((m) => { if (m.paused || m.status === "cancelled") return; if (m.status === "paid" || mode === "plan") add(m.category, m.amount); });
  data.planned.forEach((p) => { if (p.status === "moved" || p.status === "cancelled") return; add(p.category, mode === "plan" ? p.amount : p.paid); });
  data.daily.forEach((d) => add(d.category, d.amount));
  const sorted = Object.entries(t).sort((a, b) => b[1] - a[1]);
  const top = sorted.slice(0, 6);
  const rest = sorted.slice(6).reduce((a, x) => a + x[1], 0);
  if (rest) { const o = top.find((x) => x[0] === "Прочее"); o ? (o[1] += rest) : top.push(["Прочее", rest]); }
  return top.map(([label, v]) => ({ label, value: v / 100, color: (MD.CATEGORY_PRESETS[label] || MD.CATEGORY_PRESETS["Прочее"]).color }));
}

function CategoryDonut({ data }) {
  const mode = "fact";
  const [sel, setSel] = React.useState(null);
  const segs = categoryTotals(data, mode);
  const total = segs.reduce((a, s) => a + Math.round(s.value * 100), 0) / 100;
  const active = segs.find((s) => s.label === sel);
  return (
    <MD.Card padding={16}>
      <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: 8, marginBottom: 14 }}>
        <div style={{ fontSize: 16, fontWeight: 600 }}>Расходы за месяц</div>
        <span style={{ fontSize: 12, color: "var(--text-tertiary)" }}>потрачено</span>
      </div>
      <div style={{ display: "flex", justifyContent: "center", marginBottom: 14 }}>
        <MD.DonutChart size={196} thickness={26} segments={active ? segs.map((s) => ({ ...s, color: s.label === sel ? s.color : "color-mix(in srgb, " + s.color + " 25%, var(--surface-card))" })) : segs}
          centerValue={fmt(active ? active.value : total, { cents: false }) + " BYN"} centerLabel={active ? active.label + " · " + Math.round((active.value / total) * 100) + "%" : "потрачено"} />
      </div>
      <div style={{ display: "flex", flexDirection: "column" }}>
        {segs.map((s) => {
          const pct = Math.round((s.value / total) * 100);
          const on = sel === s.label;
          return (
            <button key={s.label} type="button" onClick={() => setSel(on ? null : s.label)} style={{ display: "flex", alignItems: "center", gap: 10, minHeight: 44, padding: "0 8px", margin: "0 -8px", border: 0, borderRadius: 10, background: on ? "var(--surface-sunken)" : "transparent", cursor: "pointer", textAlign: "left", color: "var(--text-primary)" }}>
              <MD.CategoryIcon category={s.label} size={30} />
              <span style={{ flex: 1, minWidth: 0, fontSize: 14, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{s.label}</span>
              <span className="num" style={{ fontSize: 12, color: "var(--text-tertiary)", width: 36, textAlign: "right" }}>{pct}%</span>
              <MD.Amount value={s.value} size="xs" cents={false} style={{ minWidth: 72, justifyContent: "flex-end" }} />
            </button>
          );
        })}
      </div>
    </MD.Card>
  );
}

function IncomeCard({ data }) {
  const active = data.incomes.filter((i) => !i.deposit);
  const k = (x) => Math.round(x * 100);
  const rec = active.filter((i) => i.received).reduce((a, i) => a + k(i.amount), 0) / 100;
  const exp = active.filter((i) => !i.received).reduce((a, i) => a + k(i.amount), 0) / 100;
  const prev = data.months[data.months.length - 2].income;
  const max = Math.max(...active.map((i) => i.amount));
  return (
    <MD.Card padding={16}>
      <div style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 12 }}>
        <MD.CategoryIcon category="Доход" icon="briefcase" size={36} />
        <div style={{ flex: 1 }}><div style={{ fontSize: 16, fontWeight: 600 }}>Доходы</div><div style={{ fontSize: 12, color: "var(--text-tertiary)" }}>зарплаты, подработка, разовые</div></div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12, marginBottom: 14 }}>
        <div><div style={{ fontSize: 12, color: "var(--text-secondary)" }}>Получено</div><MD.Amount value={rec} size={22} tone="income" sign="auto" /></div>
        <div><div style={{ fontSize: 12, color: "var(--text-secondary)" }}>Ожидается</div><MD.Amount value={exp} size={22} tone="forecast" /></div>
      </div>
      <MD.ProgressBar value={rec} max={rec + exp} tone="success" height={6} label={"Прогноз " + fmt(rec + exp) + " BYN"} showPercent />
      <div style={{ display: "flex", flexDirection: "column", gap: 10, marginTop: 14 }}>
        {active.map((i) => (
          <div key={i.id} style={{ display: "grid", gridTemplateColumns: "minmax(0,1fr) auto", gap: "4px 12px", alignItems: "center" }}>
            <span style={{ fontSize: 14, color: i.received ? "var(--text-primary)" : "var(--text-tertiary)" }}>{i.title}{i.received ? "" : " · ожидается"}</span>
            <MD.Amount value={i.amount} size="xs" tone={i.received ? "default" : "forecast"} />
            <div style={{ gridColumn: "1 / -1", height: 4, borderRadius: 2, background: "var(--surface-sunken)" }}><div style={{ width: (i.amount / max) * 100 + "%", height: "100%", borderRadius: 2, background: i.received ? "var(--money-income)" : "var(--border-strong)" }} /></div>
          </div>
        ))}
      </div>
      <div style={{ marginTop: 12, paddingTop: 10, borderTop: "1px solid var(--border-subtle)", fontSize: 12, color: "var(--text-tertiary)", fontFeatureSettings: "var(--num-features)" }}>В феврале: {fmt(prev)} BYN · ожидаемые деньги не входят в дневной лимит</div>
    </MD.Card>
  );
}

function MobileHome({ data, sum, onTab, onPay }) {
  const deficit = sum.free < 0;
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <div style={{ display: "flex", alignItems: "center", gap: 12, padding: "14px 16px", borderRadius: "var(--radius-lg)", background: deficit ? "var(--danger)" : "var(--accent)", color: "var(--text-on-accent)" }}>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontSize: 13, opacity: 0.85 }}>{deficit ? "Дефицит до конца месяца" : "Можно тратить в день"}</div>
          <MD.Amount value={deficit ? -sum.free : sum.dailyLimit} size={30} tone="inherit" />
        </div>
        <div style={{ textAlign: "right", fontSize: 12, lineHeight: "17px", opacity: 0.9, fontFeatureSettings: "var(--num-features)" }}>свободно {fmt(sum.free, { cents: false })}<br />{sum.daysLeft} дн. до конца</div>
      </div>
      {sum.overdue > 0 && <MD.Alert tone="warning" title={"Просрочено платежей: " + sum.overdue} action={<MD.Button size="sm" variant="ghost" onClick={() => onTab("monthly")}>Открыть</MD.Button>} />}
      <PassiveCard data={data} onTab={onTab} />
      <CategoryDonut data={data} />
      <IncomeCard data={data} />
    </div>
  );
}

function MobileDaily({ data, onDelete }) {
  const days = {};
  data.daily.forEach((d) => (days[d.day] = days[d.day] || []).push(d));
  const keys = Object.keys(days).map(Number).sort((a, b) => b - a);
  const total = data.daily.reduce((a, x) => a + Math.round(x.amount * 100), 0) / 100;
  const WDN = ["вс", "пн", "вт", "ср", "чт", "пт", "сб"];
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <MD.Card padding={16} style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
        <div><div style={{ fontSize: 13, color: "var(--text-secondary)" }}>Повседневные за март</div><MD.Amount value={total} size={22} /></div>
        <div style={{ textAlign: "right" }}><div style={{ fontSize: 13, color: "var(--text-secondary)" }}>Сегодня</div><MD.Amount value={(days[12] || []).reduce((a, x) => a + x.amount, 0)} size="sm" /></div>
      </MD.Card>
      <MD.Card padding={0} style={{ overflow: "hidden" }}>
        {keys.length === 0 && <MD.EmptyState compact icon="receipt" title="Расходов пока нет" text="Нажмите «Расход», введите сумму и выберите категорию." />}
        {keys.map((d) => (
          <div key={d}>
            <MD.DayHeader label={(d === 12 ? "Сегодня, " : d === 11 ? "Вчера, " : WDN[new Date(2026, 2, d).getDay()] + ", ") + d + " марта"} total={days[d].reduce((a, x) => a + Math.round(x.amount * 100), 0) / 100} />
            {days[d].map((t, i) => <MD.TransactionRow key={t.id} title={t.title} category={t.category} article={t.article} amount={t.amount} original={t.original} divider={i < days[d].length - 1} onClick={() => onDelete(t)} />)}
          </div>
        ))}
      </MD.Card>
    </div>
  );
}

function AddExpenseSheet({ articles, onClose, onSave }) {
  const [amount, setAmount] = React.useState("");
  const [cur, setCur] = React.useState("BYN");
  const [cat, setCat] = React.useState("Продукты");
  const [title, setTitle] = React.useState("");
  const [article, setArticle] = React.useState("");
  const rate = { BYN: 1, USD: 3.1, EUR: 3.38, RUB: 0.0352 }[cur];
  const num = parseMoney(amount);
  const save = () => onSave({ id: "n" + Date.now(), day: 12, title: title || cat, category: cat, article: article || undefined, amount: Math.round(num * rate * 100) / 100, original: cur !== "BYN" ? { amount: num, currency: cur, rate } : undefined });
  return (
    <Sheet title="Новый расход" subtitle="сегодня, 12 марта" onClose={onClose} footer={<MD.Button size="lg" fullWidth icon="check" disabled={!num} onClick={save}>Сохранить</MD.Button>}>
      <MD.MoneyInput size="lg" value={amount} onChange={setAmount} currency={cur} onCurrencyChange={setCur} baseCurrency="BYN" rate={String(rate).replace(".", ",")} autoFocus />
      <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 6 }}>
        {DAILY_CATS.map((c) => (
          <button key={c} type="button" onClick={() => setCat(c)} style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: 6, padding: "8px 2px", borderRadius: 12, cursor: "pointer", border: "1px solid " + (c === cat ? "var(--accent)" : "transparent"), background: c === cat ? "var(--accent-soft)" : "transparent", color: "var(--text-secondary)", fontSize: 11, lineHeight: "13px", minHeight: 72 }}>
            <MD.CategoryIcon category={c} size={36} />{c}
          </button>
        ))}
      </div>
      <MD.Input placeholder="Описание (необязательно)" value={title} onChange={(e) => setTitle(e.target.value)} />
      <MD.Select label="Статья бюджета" value={article} onChange={setArticle} placeholder="Без статьи" options={articles.map((a) => a.name)} />
    </Sheet>
  );
}

Object.assign(window, { MobileHome, MobileDaily, AddExpenseSheet });
