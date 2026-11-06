const DD = window.DesignSystem_429cd3;
const QUICK_CATS = ["Продукты", "Кафе и рестораны", "Транспорт", "Лекарства", "Автомобиль", "Бытовая химия", "Развлечения", "Прочее"];
const WD = ["вс", "пн", "вт", "ср", "чт", "пт", "сб"];

function QuickAdd({ onAdd }) {
  const [amount, setAmount] = React.useState("");
  const [cat, setCat] = React.useState("Продукты");
  const [title, setTitle] = React.useState("");
  const [cur, setCur] = React.useState("BYN");
  const num = parseFloat(String(amount).replace(",", ".")) || 0;
  const rate = cur === "USD" ? 3.1 : cur === "EUR" ? 3.38 : cur === "RUB" ? 0.0352 : 1;
  const save = () => {
    if (!num) return;
    const byn = Math.round(num * rate * 100) / 100;
    onAdd({ id: "n" + Date.now(), day: 12, title: title || cat, category: cat, amount: byn, original: cur !== "BYN" ? { amount: num, currency: cur, rate } : undefined });
    setAmount(""); setTitle("");
  };
  return (
    <DD.Card padding={20} style={{ display: "flex", flexDirection: "column", gap: 14 }}>
      <div style={{ display: "grid", gridTemplateColumns: "minmax(0,1.3fr) minmax(0,1fr)", gap: 12, alignItems: "start" }}>
        <DD.MoneyInput size="lg" value={amount} onChange={setAmount} currency={cur} onCurrencyChange={setCur} baseCurrency="BYN" rate={String(rate).replace(".", ",")} />
        <DD.Input size="lg" placeholder="Описание (необязательно)" value={title} onChange={(e) => setTitle(e.target.value)} />
      </div>
      <div style={{ display: "flex", gap: 8, flexWrap: "wrap", alignItems: "center" }}>
        {QUICK_CATS.map((c) => {
          const on = c === cat;
          return (
            <button key={c} type="button" onClick={() => setCat(c)} style={{ display: "inline-flex", alignItems: "center", gap: 8, height: 40, padding: "0 12px 0 4px", borderRadius: 999, cursor: "pointer", fontSize: 14, fontWeight: 500, border: "1px solid " + (on ? "var(--accent)" : "var(--border-subtle)"), background: on ? "var(--accent-soft)" : "var(--surface-card)", color: on ? "var(--accent-soft-text)" : "var(--text-primary)" }}>
              <DD.CategoryIcon category={c} size={30} />{c}
            </button>
          );
        })}
        <div style={{ flex: 1 }} />
        <DD.Button size="lg" icon="check" onClick={save} disabled={!num}>Сохранить</DD.Button>
      </div>
    </DD.Card>
  );
}

function Daily({ data, onAdd, onDelete }) {
  const days = {};
  data.daily.forEach((d) => (days[d.day] = days[d.day] || []).push(d));
  const keys = Object.keys(days).map(Number).sort((a, b) => b - a);
  const label = (d) => (d === 12 ? "Сегодня, " : d === 11 ? "Вчера, " : WD[new Date(2026, 2, d).getDay()] + ", ") + d + " марта";
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <QuickAdd onAdd={onAdd} />
      <DD.Card padding={0} style={{ overflow: "hidden", paddingBottom: 4 }}>
        {keys.length === 0 && <DD.EmptyState icon="receipt" title="Расходов пока нет" text="Введите сумму и выберите категорию — этого достаточно." />}
        {keys.map((d) => (
          <div key={d}>
            <DD.DayHeader label={label(d)} total={days[d].reduce((a, x) => a + Math.round(x.amount * 100), 0) / 100} />
            {days[d].map((t, i) => (
              <DD.TransactionRow key={t.id} title={t.title} category={t.category} article={t.article} amount={t.amount} original={t.original} divider={i < days[d].length - 1} onClick={() => onDelete(t)} />
            ))}
          </div>
        ))}
      </DD.Card>
    </div>
  );
}
Object.assign(window, { Daily });
