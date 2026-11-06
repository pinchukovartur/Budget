const D = window.DesignSystem_429cd3;

function MetricGroup({ title, rows }) {
  return (
    <D.Card padding={20} style={{ display: "flex", flexDirection: "column", gap: 14 }}>
      <div style={{ fontSize: 13, fontWeight: 600, color: "var(--text-secondary)" }}>{title}</div>
      {rows.map(([label, value, tone, strong]) => (
        <div key={label} style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", gap: 12 }}>
          <span style={{ fontSize: 14, color: strong ? "var(--text-primary)" : "var(--text-secondary)", fontWeight: strong ? 500 : 400 }}>{label}</span>
          <D.Amount value={value} tone={tone || "default"} size={strong ? "md" : "sm"} />
        </div>
      ))}
    </D.Card>
  );
}

function Dashboard({ data, sum, onNav, onPay }) {
  const upcoming = data.monthly.concat(data.utilities).filter((m) => m.status !== "paid").sort((a, b) => (a.status === "overdue" ? -1 : 0) - (b.status === "overdue" ? -1 : 0) || a.due - b.due).slice(0, 5);
  const cats = {};
  data.monthly.filter((m) => m.status === "paid").forEach((m) => (cats[m.category] = (cats[m.category] || 0) + m.amount));
  data.daily.forEach((d) => (cats[d.category] = (cats[d.category] || 0) + d.amount));
  data.planned.forEach((p) => p.paid && (cats[p.category] = (cats[p.category] || 0) + p.paid));
  const sorted = Object.entries(cats).sort((a, b) => b[1] - a[1]);
  const top = sorted.slice(0, 5).concat(sorted.length > 5 ? [["Прочее", sorted.slice(5).reduce((a, x) => a + x[1], 0)]] : []);
  const segs = top.map(([k, v]) => ({ label: k, value: v, color: (D.CATEGORY_PRESETS[k] || D.CATEGORY_PRESETS["Прочее"]).color }));
  const deficit = sum.free < 0;
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      {deficit && <D.Alert tone="danger" title={"Дефицит " + D.FormatMoney(-sum.free) + " BYN"}>Обязательства и запланированные покупки превышают доступные деньги. Перенесите часть покупок или уменьшите резерв.</D.Alert>}
      {sum.overdue > 0 && !deficit && <D.Alert tone="warning" title={sum.overdue === 1 ? "1 платёж просрочен" : sum.overdue + " платежа просрочены"} action={<D.Button size="sm" variant="ghost" onClick={() => onNav("monthly")}>Открыть</D.Button>} />}
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(280px, 1fr))", gap: 16 }}>
        <D.StatCard variant="hero" label="Можно тратить в день" value={Math.max(sum.dailyLimit, 0)}
          caption={deficit ? "Свободных денег нет" : "Свободно " + D.FormatMoney(sum.free) + " BYN на " + sum.daysLeft + " дней"}>
          <div style={{ marginTop: 10, paddingTop: 12, borderTop: "1px solid rgba(255,255,255,.2)", display: "flex", justifyContent: "space-between", fontSize: 13 }}>
            <span style={{ opacity: 0.85 }}>С учётом ожидаемых доходов</span>
            <D.Amount value={sum.dailyForecast} tone="inherit" size="sm" />
          </div>
        </D.StatCard>
        <D.StatCard label="Доступно сейчас" value={sum.available} caption={"Прогноз на конец месяца: " + D.FormatMoney(sum.endForecast) + " BYN"}>
          <div style={{ marginTop: 12 }}><D.ProgressBar value={sum.spent} reserved={sum.toPay} max={sum.planTotal} label={"Бюджет выполнен на " + sum.execution + "%"} /></div>
        </D.StatCard>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(240px, 1fr))", gap: 16 }}>
        <MetricGroup title="Доходы" rows={[["Получено", sum.received, "income"], ["Ожидается", sum.expected, "forecast"], ["Прогноз", sum.incomeForecast, null, true]]} />
        <MetricGroup title="Расходы" rows={[["Потрачено", sum.spent], ["Предстоит оплатить", sum.toPay], ["План на месяц", sum.planTotal, null, true]]} />
        <MetricGroup title="Остатки" rows={[["Обязательные платежи", sum.unpaidMandatory], ["Запланированные покупки", sum.leftPlanned], ["Свободно после обязательств", sum.free, sum.free < 0 ? "deficit" : "default", true]]} />
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(340px, 1fr))", gap: 16 }}>
        <D.Card padding={0} style={{ overflow: "hidden" }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "16px 16px 8px" }}>
            <div><div style={{ fontSize: 17, fontWeight: 600 }}>Ближайшие платежи</div><div style={{ fontSize: 13, color: "var(--text-tertiary)" }}>Не оплачено: {sum.unpaidCount}</div></div>
            <D.Button variant="ghost" size="sm" iconRight="chevron-right" onClick={() => onNav("monthly")}>Все</D.Button>
          </div>
          {upcoming.map((m, i) => (
            <D.PaymentRow key={m.id} title={m.title} category={m.category} dueDate={(m.status === "overdue" ? "просрочено с " : "до ") + m.due + " марта"} amount={m.amount} status={m.status} source={m.source} divider={i < upcoming.length - 1} onClick={() => onPay(m)} />
          ))}
        </D.Card>
        <D.Card title="Расходы по категориям" subtitle="Фактически оплачено в марте">
          <div style={{ display: "flex", gap: 24, alignItems: "center", flexWrap: "wrap" }}>
            <D.DonutChart size={168} segments={segs} centerValue={D.FormatMoney(sum.spent, { cents: false })} centerLabel="BYN" />
            <div style={{ flex: 1, minWidth: 160, display: "flex", flexDirection: "column", gap: 10 }}>
              {segs.map((s) => (
                <div key={s.label} style={{ display: "flex", alignItems: "center", gap: 8, fontSize: 14 }}>
                  <span style={{ width: 8, height: 8, borderRadius: 2, background: s.color }} />
                  <span style={{ flex: 1, color: "var(--text-secondary)" }}>{s.label}</span>
                  <D.Amount value={s.value} size="xs" cents={false} />
                </div>
              ))}
            </div>
          </div>
        </D.Card>
      </div>
    </div>
  );
}
Object.assign(window, { Dashboard });
