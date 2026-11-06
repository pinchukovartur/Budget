const DP = window.DesignSystem_429cd3;

function Summary({ items }) {
  return (
    <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(180px, 1fr))", gap: 16 }}>
      {items.map(([label, v, tone]) => (
        <DP.Card key={label} padding={16}><div style={{ fontSize: 13, color: "var(--text-secondary)", marginBottom: 4 }}>{label}</div><DP.Amount value={v} size={22} tone={tone} /></DP.Card>
      ))}
    </div>
  );
}

function Payments({ kind, data, onPay }) {
  const [tab, setTab] = React.useState("all");
  const list = kind === "planned" ? data.planned : kind === "utilities" ? data.utilities : data.monthly;
  const filt = list.filter((x) => tab === "all" || (tab === "open" ? x.status !== "paid" && x.status !== "moved" : x.status === tab));
  const c = (x) => Math.round(x * 100);
  const total = list.filter((x) => x.status !== "moved").reduce((a, x) => a + c(x.amount), 0) / 100;
  const paid = list.reduce((a, x) => a + c(kind === "planned" ? x.paid : x.status === "paid" ? x.amount : 0), 0) / 100;
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <Summary items={[["План", total], ["Оплачено", paid, "muted"], ["Осталось оплатить", Math.round((total - paid) * 100) / 100]]} />
      {kind === "utilities" && <DP.Alert tone="info">Коммунальные платежи входят в категорию ЖКХ. Интернет учитывается в ежемесячных расходах и здесь не дублируется.</DP.Alert>}
      <DP.Card padding={0} style={{ overflow: "hidden" }}>
        <div style={{ padding: "4px 16px 0" }}>
          <DP.Tabs value={tab} onChange={setTab} items={[{ value: "all", label: "Все", count: list.length }, { value: "open", label: "К оплате", count: list.filter((x) => x.status !== "paid" && x.status !== "moved").length }, { value: "paid", label: "Оплачено" }].concat(kind === "planned" ? [{ value: "moved", label: "Перенесено" }] : [{ value: "overdue", label: "Просрочено" }])} />
        </div>
        {filt.length === 0 && <DP.EmptyState compact icon="circle-check" title="Здесь пусто" text="Нет платежей с таким статусом." />}
        {filt.map((m, i) => (
          <DP.PaymentRow key={m.id} title={m.title} category={m.category}
            dueDate={kind === "planned" ? m.date : (m.status === "overdue" ? "просрочено с " : m.status === "paid" ? "оплачено " : "до ") + m.due + " марта"}
            meta={kind === "planned" ? (m.paid ? "оплачено " + DP.FormatMoney(m.paid) + " из " + DP.FormatMoney(m.amount) : "приоритет: " + m.priority.toLowerCase()) : m.meter || m.article}
            amount={m.amount} status={m.status} source={m.source} divider={i < filt.length - 1} onClick={() => onPay(m, kind)} />
        ))}
      </DP.Card>
    </div>
  );
}

function PayDialog({ item, onClose, onConfirm, onMove }) {
  const [amount, setAmount] = React.useState(String(item.amount - (item.paid || 0)).replace(".", ","));
  const planned = item.paid !== undefined;
  return (
    <DP.Dialog title={item.title} description={planned ? "Оплата создаст связанную фактическую операцию, расход не будет посчитан дважды." : "Сумма в шаблоне не изменится — только запись за март."} onClose={onClose}
      actions={<>{planned && <DP.Button variant="ghost" icon="calendar-arrow-up" onClick={onMove}>Перенести на апрель</DP.Button>}<DP.Button variant="secondary" onClick={onClose}>Отмена</DP.Button><DP.Button icon="check" onClick={() => onConfirm(parseFloat(amount.replace(",", ".")) || 0)}>Отметить оплату</DP.Button></>}>
      <DP.MoneyInput label="Фактическая сумма" value={amount} onChange={setAmount} currencies={["BYN"]} />
      <DP.Select label="Источник финансирования" value={item.source ? "dep" : "main"} options={[{ value: "main", label: "Основной бюджет" }, { value: "dep", label: "Проценты по депозиту" }]} />
    </DP.Dialog>
  );
}
Object.assign(window, { Payments, PayDialog });
