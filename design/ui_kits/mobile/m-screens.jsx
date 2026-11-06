const MX = window.DesignSystem_429cd3;

function MobileMore({ onTab, sum, data }) {
  const rows = [
    ["income", "arrow-down-left", "Доходы", "получено " + fmt(sum.received) + " · ожидается " + fmt(sum.expected)],
    ["planned", "calendar-check", "Запланированные расходы", "осталось " + fmt(sum.leftPlanned) + " BYN"],
    ["deposits", "wallet-cards", "Счета и накопления", "наличные, накопительные счета"],
    ["stats", "chart-pie", "Статистика", "сравнение месяцев, категории"],
    ["settings", "settings", "Настройки", "валюты, категории, резервная копия"],
  ];
  return (
    <MX.Card padding={0} style={{ overflow: "hidden" }}>
      {rows.map(([id, icon, t, s], i) => (
        <div key={id} onClick={() => onTab(id)} style={{ display: "flex", alignItems: "center", gap: 14, minHeight: 64, padding: "10px 16px", borderTop: i ? "1px solid var(--border-subtle)" : "none", cursor: "pointer" }}>
          <span style={{ width: 40, height: 40, borderRadius: 12, background: "var(--surface-sunken)", color: "var(--text-secondary)", display: "flex", alignItems: "center", justifyContent: "center" }}><MX.Icon name={icon} size={20} /></span>
          <div style={{ flex: 1, minWidth: 0 }}><div style={{ fontSize: 15, fontWeight: 500 }}>{t}</div><div style={{ fontSize: 13, color: "var(--text-tertiary)", whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{s}</div></div>
          <MX.Icon name="chevron-right" size={18} style={{ color: "var(--text-tertiary)" }} />
        </div>
      ))}
    </MX.Card>
  );
}

function MobileIncome({ data, onConfirm }) {
  const rec = data.incomes.filter((i) => i.received), exp = data.incomes.filter((i) => !i.received);
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <SectionTitle>Получено</SectionTitle>
      <MX.Card padding={0} style={{ overflow: "hidden" }}>
        {rec.map((i, k) => <MX.TransactionRow key={i.id} income title={i.title} article={i.date} time={i.regular ? "регулярный" : "разовый"} amount={i.amount} original={i.original} divider={k < rec.length - 1} />)}
      </MX.Card>
      <SectionTitle>Ожидается</SectionTitle>
      <MX.Card padding={0} style={{ overflow: "hidden" }}>
        {exp.length === 0 && <MX.EmptyState compact icon="circle-check" title="Всё получено" />}
        {exp.map((i, k) => (
          <ListRow key={i.id} category="Доход" icon="clock" color="var(--text-tertiary)" title={i.title} sub={"ожидается " + i.date} divider={k > 0}
            right={<MX.Amount value={i.amount} size="sm" tone="forecast" approx />} badge={<MX.Button size="sm" variant="soft" onClick={() => onConfirm(i)}>Получено</MX.Button>} />
        ))}
      </MX.Card>
    </div>
  );
}

function MobilePlanned({ data, onPay }) {
  return (
    <MX.Card padding={0} style={{ overflow: "hidden" }}>
      {data.planned.map((p, i) => (
        <ListRow key={p.id} category={p.category} title={p.title} divider={i > 0}
          sub={p.paid ? "оплачено " + fmt(p.paid) + " из " + fmt(p.amount) : p.date + (p.article ? " · " + p.article : "")}
          right={<MX.Amount value={p.amount - p.paid} size="sm" tone={p.status === "moved" ? "muted" : "default"} />} badge={<MX.Badge status={p.status} size="sm" />} onClick={() => onPay(p)} />
      ))}
    </MX.Card>
  );
}

function MobileStats({ data }) {
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <MX.Card title="Доходы и расходы"><MX.BarChart height={150} activeIndex={5} data={data.months.map((m) => ({ label: m.label, values: [m.income, m.expense] }))} /></MX.Card>
      <MX.Card title="Дневной лимит" subtitle="пунктир — прогноз"><MX.LineChart height={110} points={[64, 61, 63, 58, 57, 55, 56, 52, 53, 51, 50, 50, 49, 50, 48, 47]} forecastFrom={11} baseline={50} labels={["1", "10", "20", "31"]} /></MX.Card>
    </div>
  );
}

Object.assign(window, { MobileMore, MobileIncome, MobilePlanned, MobileStats });
