const DA = window.DesignSystem_429cd3;

function Deposits({ data }) {
  const covered = data.monthly.filter((m) => m.source);
  const used = covered.reduce((a, m) => a + m.amount, 0);
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(260px, 1fr))", gap: 16 }}>
        {data.deposits.map((d) => (
          <DA.Card key={d.id} interactive padding={20} style={{ display: "flex", flexDirection: "column", gap: 14 }}>
            <div style={{ display: "flex", gap: 12, alignItems: "center" }}>
              <DA.CategoryIcon category="Депозит" icon={d.rate ? "landmark" : "piggy-bank"} size={40} />
              <div style={{ minWidth: 0 }}><div style={{ fontWeight: 600 }}>{d.title}</div><div style={{ fontSize: 13, color: "var(--text-tertiary)" }}>{d.bank || "Без банка"}</div></div>
            </div>
            <DA.Amount value={d.capital} currency={d.currency} size="lg" />
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "8px 12px", fontSize: 13 }}>
              <span style={{ color: "var(--text-tertiary)" }}>Ставка</span><span className="num">{d.rate ? String(d.rate).replace(".", ",") + "% годовых" : "—"}</span>
              <span style={{ color: "var(--text-tertiary)" }}>Выплата</span><span>{d.payout}</span>
              <span style={{ color: "var(--text-tertiary)" }}>Окончание</span><span>{d.ends || "бессрочно"}</span>
            </div>
            {d.interest > 0 && <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", paddingTop: 12, borderTop: "1px solid var(--border-subtle)", fontSize: 13 }}><span style={{ color: "var(--text-secondary)" }}>Проценты в месяц</span><DA.Amount value={d.interest} currency={d.currency} tone="income" size="sm" /></div>}
          </DA.Card>
        ))}
      </div>
      <DA.Card title="Покрытие расходов доходом от депозита" subtitle="Резервный вклад · проценты за март">
        <div style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 16, marginBottom: 16 }}>
          {[["Получено процентов", 100, "income"], ["Направлено на платежи", used], ["Свободный остаток", 100 - used, "default"]].map(([l, v, t]) => (
            <div key={l}><div style={{ fontSize: 13, color: "var(--text-secondary)", marginBottom: 2 }}>{l}</div><DA.Amount value={v} size="md" tone={t} /></div>
          ))}
        </div>
        <DA.ProgressBar value={used} max={100} tone="accent" />
        <div style={{ marginTop: 12, borderTop: "1px solid var(--border-subtle)" }}>
          {covered.map((m, i) => <DA.PaymentRow key={m.id} title={m.title} category={m.category} dueDate={"до " + m.due + " марта"} amount={m.amount} status={m.status} divider={i < covered.length - 1} />)}
        </div>
        <div style={{ fontSize: 13, color: "var(--text-tertiary)", marginTop: 8 }}>Эти платежи остаются в общей статистике расходов — источник лишь показывает, откуда взялись деньги.</div>
      </DA.Card>
    </div>
  );
}
Object.assign(window, { Deposits });
