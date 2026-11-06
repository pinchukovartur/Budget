const MP = window.DesignSystem_429cd3;
const PASSIVE_TYPES = { deposit: ["Депозит", "landmark"], rent: ["Аренда", "key-round"], other: ["Другое", "sparkles"] };
const toByn = (p) => Math.round(p.amount * (p.currency === "BYN" ? 1 : p.fx || 1) * 100) / 100;
const kp = (x) => Math.round(x * 100);

function passiveStats(data) {
  const live = data.passive.filter((p) => !p.paused);
  const pay = live.filter((p) => p.payout === "выплата");
  const monthly = pay.reduce((a, p) => a + kp(toByn(p)), 0) / 100;
  const received = pay.filter((p) => p.received).reduce((a, p) => a + kp(toByn(p)), 0) / 100;
  const covered = data.monthly.filter((m) => m.fundedBy && !m.paused).reduce((a, m) => a + kp(m.amount), 0) / 100;
  const capitalized = live.filter((p) => p.payout === "капитализация");
  return { monthly, received, expected: (kp(monthly) - kp(received)) / 100, covered, free: (kp(monthly) - kp(covered)) / 100, capitalized };
}

function MobilePassive({ data, onEdit, onConfirm }) {
  const s = passiveStats(data);
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <MP.Card padding={16}>
        <div style={{ fontSize: 13, color: "var(--text-secondary)" }}>Пассивный доход в месяц</div>
        <MP.Amount value={s.monthly} size={28} tone="income" sign="auto" />
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12, marginTop: 14 }}>
          {[["Получено", s.received, "default"], ["Ожидается", s.expected, "forecast"], ["На платежи", s.covered, "default"], ["Свободно", s.free, s.free < 0 ? "deficit" : "default"]].map(([l, v, t]) => (
            <div key={l}><div style={{ fontSize: 12, color: "var(--text-secondary)" }}>{l}</div><MP.Amount value={v} size="sm" tone={t} /></div>
          ))}
        </div>
        {s.free < 0 && <div style={{ marginTop: 12 }}><MP.Alert tone="danger" title={"Распределено больше, чем приносит: " + fmt(-s.free) + " BYN"}>Разница будет оплачена из основного бюджета.</MP.Alert></div>}
      </MP.Card>
      {data.passive.length === 0 && <MP.Card><MP.EmptyState icon="landmark" title="Источников пока нет" text="Добавьте депозит, аренду или другой регулярный доход, который не требует работы." /></MP.Card>}
      {data.passive.map((p) => {
        const [tl, ic] = PASSIVE_TYPES[p.type] || PASSIVE_TYPES.other;
        const cov = data.monthly.filter((m) => m.fundedBy === p.id && !m.paused);
        const covSum = cov.reduce((a, m) => a + kp(m.amount), 0) / 100;
        const byn = toByn(p);
        const cap = p.payout === "капитализация";
        return (
          <MP.Card key={p.id} padding={0} style={{ overflow: "hidden", opacity: p.paused ? 0.6 : 1 }}>
            <div onClick={() => onEdit(p)} style={{ display: "flex", alignItems: "center", gap: 12, padding: "14px 16px", cursor: "pointer" }}>
              <MP.CategoryIcon icon={ic} color="var(--cat-1)" size={40} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 16, fontWeight: 600, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{p.title}</div>
                <div style={{ fontSize: 13, color: "var(--text-tertiary)", whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>
                  {[tl, p.bank, p.type === "deposit" && p.rate ? String(p.rate).replace(".", ",") + "% годовых" : null, cap ? "капитализация" : p.day + "-го числа"].filter(Boolean).join(" · ")}
                </div>
              </div>
              <div style={{ display: "flex", flexDirection: "column", alignItems: "flex-end", gap: 4 }}>
                <MP.Amount value={p.amount} currency={p.currency} size="sm" tone={p.received ? "income" : "forecast"} sign="auto" />
                {p.paused ? <MP.Badge status="cancelled" size="sm">Пауза</MP.Badge> : <MP.Badge status={p.received ? "paid" : "expected"} size="sm">{p.received ? (cap ? "Начислено" : "Получено") : "Ожидается"}</MP.Badge>}
              </div>
            </div>
            {p.type === "deposit" && p.capital > 0 && (
              <div style={{ display: "flex", justifyContent: "space-between", padding: "0 16px 12px", fontSize: 13, color: "var(--text-secondary)" }}>
                <span>Капитал</span><MP.Amount value={p.capital} currency={p.currency} size="xs" />
              </div>
            )}
            {!cap && (
              <div style={{ padding: "0 16px 12px" }}>
                <MP.ProgressBar value={covSum} max={byn} height={6} tone={covSum > byn ? "danger" : "accent"} label={cov.length ? "Покрывает: " + cov.map((m) => m.title).join(", ") : "Не привязан к платежам"} showPercent={cov.length > 0} />
              </div>
            )}
            {cap && <div style={{ padding: "0 16px 12px", fontSize: 12, color: "var(--text-tertiary)" }}>Проценты прибавляются к вкладу: это доход, но не свободные деньги в бюджете.</div>}
            {!p.received && !p.paused && (
              <div style={{ borderTop: "1px solid var(--border-subtle)", padding: 6, display: "flex" }}>
                <MP.Button variant="ghost" size="sm" icon="check" onClick={() => onConfirm(p)} style={{ color: "var(--accent-soft-text)" }}>{cap ? "Подтвердить начисление" : "Подтвердить получение"}</MP.Button>
              </div>
            )}
          </MP.Card>
        );
      })}
      <div style={{ fontSize: 12, color: "var(--text-tertiary)", textAlign: "center", padding: "0 16px" }}>Пока доход не подтверждён, он считается ожидаемым и не входит в дневной лимит.</div>
    </div>
  );
}

function PassiveSheet({ item, monthly, passives, onClose, onSave, onDelete }) {
  const [type, setType] = React.useState(item ? item.type : "deposit");
  const [title, setTitle] = React.useState(item ? item.title : "");
  const [bank, setBank] = React.useState(item ? item.bank || "" : "");
  const [capital, setCapital] = React.useState(item && item.capital ? String(item.capital) : "");
  const [rate, setRate] = React.useState(item && item.rate ? String(item.rate).replace(".", ",") : "");
  const [amount, setAmount] = React.useState(item ? String(item.amount).replace(".", ",") : "");
  const [currency, setCurrency] = React.useState(item ? item.currency : "BYN");
  const [fx, setFx] = React.useState(item && item.fx ? String(item.fx).replace(".", ",") : "3,10");
  const [day, setDay] = React.useState(item ? String(item.day) : "25");
  const [payout, setPayout] = React.useState(item ? item.payout : "выплата");
  const [auto, setAuto] = React.useState(item ? item.auto : true);
  const [paused, setPaused] = React.useState(item ? !!item.paused : false);
  const covList = item ? monthly.filter((m) => m.fundedBy === item.id && !m.paused) : [];
  const [confirmDel, setConfirmDel] = React.useState(false);
  const isDep = type === "deposit";
  React.useEffect(() => {
    if (!isDep) return;
    const c = parseMoney(capital), r = parseMoney(rate);
    if (c && r) setAmount(String(Math.round((c * r) / 100 / 12 * 100) / 100).replace(".", ","));
  }, [capital, rate, type]);
  const fxNum = currency === "BYN" ? 1 : parseMoney(fx);
  const bynAmount = Math.round(parseMoney(amount) * fxNum * 100) / 100;
  const save = () => onSave({ id: item ? item.id : "pp" + Date.now(), type, title: title.trim(), bank: bank.trim() || null, capital: parseMoney(capital), rate: parseMoney(rate), amount: parseMoney(amount), currency, fx: fxNum, day: Number(day), payout, auto, paused, received: item ? item.received : false }, payout === "выплата" ? null : []);
  const label = (t) => <div style={{ fontSize: 13, fontWeight: 500, color: "var(--text-secondary)", marginBottom: 8 }}>{t}</div>;

  if (confirmDel) return (
    <Sheet title={"Удалить «" + item.title + "»?"} onClose={onClose} footer={<><MP.Button variant="secondary" fullWidth onClick={() => setConfirmDel(false)}>Отмена</MP.Button><MP.Button variant="danger" fullWidth icon="trash-2" onClick={onDelete}>Удалить</MP.Button></>}>
      <div style={{ fontSize: 15, lineHeight: "22px", color: "var(--text-secondary)" }}>Ожидаемый доход перестанет создаваться с марта. Полученные ранее суммы останутся в истории, платежи вернутся на основной бюджет.</div>
    </Sheet>
  );
  return (
    <Sheet title={item ? item.title : "Новый источник дохода"} subtitle="Пассивный доход" onClose={onClose}
      footer={<>{item && <MP.IconButton icon="trash-2" label="Удалить" variant="secondary" size="lg" onClick={() => setConfirmDel(true)} />}<MP.Button size="lg" fullWidth icon="check" disabled={!title.trim() || !parseMoney(amount)} onClick={save}>{item ? "Сохранить" : "Добавить"}</MP.Button></>}>
      <div>{label("Тип")}<MP.SegmentedControl fullWidth value={type} onChange={setType} options={Object.entries(PASSIVE_TYPES).map(([v, [l]]) => ({ value: v, label: l }))} /></div>
      <MP.Input label="Название" placeholder={isDep ? "Например, Резервный вклад" : type === "rent" ? "Например, Аренда гаража" : "Например, Дивиденды"} value={title} onChange={(e) => setTitle(e.target.value)} />
      {isDep && <MP.Input label="Банк (необязательно)" value={bank} onChange={(e) => setBank(e.target.value)} />}
      {isDep && (
        <>
          <MP.MoneyInput label="Капитал" value={capital} onChange={setCapital} currency={currency} onCurrencyChange={setCurrency} />
          <MP.Input label="Ставка, % годовых" placeholder="Например, 10" suffix="%" inputMode="decimal" value={rate} onChange={(e) => setRate(e.target.value)} />
        </>
      )}
      {isDep && <div>{label("Проценты")}<MP.SegmentedControl fullWidth value={payout} onChange={setPayout} options={[{ value: "выплата", label: "Выплачиваются" }, { value: "капитализация", label: "Капитализируются" }]} /></div>}
      <MP.MoneyInput label={isDep ? "Доход в месяц (рассчитан, можно изменить)" : "Сумма в месяц"} value={amount} onChange={setAmount} currency={currency} onCurrencyChange={setCurrency} baseCurrency="BYN" rate={currency === "BYN" ? null : fx} />
      <div style={{ display: "grid", gridTemplateColumns: currency === "BYN" ? "1fr" : "1fr 1fr", gap: 12 }}>
        {currency !== "BYN" && <MP.Input label="Курс" suffix={"BYN за 1 " + currency} value={fx} onChange={(e) => setFx(e.target.value)} />}
        <MP.Select label={payout === "капитализация" ? "День начисления" : "День выплаты"} value={day} onChange={setDay} options={Array.from({ length: 28 }, (_, i) => ({ value: String(i + 1), label: i + 1 + "-го числа" }))} />
      </div>
      <MP.Switch checked={auto} onChange={setAuto} label="Ожидать каждый месяц" description="Создавать ожидаемый доход; в бюджет попадёт после подтверждения" />
      {item && <MP.Switch checked={paused} onChange={setPaused} label="Приостановить" description="Например, вклад закрыт или аренда прервана" />}
      {payout === "выплата" ? (
        <div>
          {label("Покрывает платежи")}
          {covList.length === 0 ? <div style={{ fontSize: 13, color: "var(--text-tertiary)" }}>Пока ни один платёж не оплачивается из этого дохода.</div> : (
            <MP.Card variant="sunken" padding={0} style={{ overflow: "hidden" }}>
              {covList.map((m, i) => (
                <div key={m.id} style={{ display: "flex", alignItems: "center", gap: 10, padding: "10px 14px", borderTop: i ? "1px solid var(--border-subtle)" : "none" }}>
                  <span style={{ flex: 1, fontSize: 14 }}>{m.title}</span><MP.Amount value={m.amount} size="xs" />
                </div>
              ))}
            </MP.Card>
          )}
          <div style={{ fontSize: 12, color: "var(--text-tertiary)", marginTop: 8 }}>Источник оплаты выбирается в настройках платежа в «Ежемесячных».</div>
        </div>
      ) : (
        <MP.Alert tone="info">При капитализации проценты остаются на вкладе и не могут покрывать платежи.</MP.Alert>
      )}
    </Sheet>
  );
}

function PassiveCard({ data, onTab }) {
  const s = passiveStats(data);
  const cov = data.monthly.filter((m) => m.fundedBy && !m.paused);
  const capUsd = s.capitalized.reduce((a, p) => a + p.amount, 0);
  return (
    <MP.Card padding={16}>
      <div style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 12 }}>
        <MP.CategoryIcon category="Депозит" size={36} />
        <div style={{ flex: 1 }}><div style={{ fontSize: 16, fontWeight: 600 }}>Пассивный доход</div><div style={{ fontSize: 12, color: "var(--text-tertiary)" }}>{data.passive.filter((p) => !p.paused).length} источника</div></div>
        <MP.IconButton icon="chevron-right" label="Пассивный доход" size="sm" onClick={() => onTab("passive")} />
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 12, marginBottom: 14 }}>
        <div><div style={{ fontSize: 12, color: "var(--text-secondary)" }}>В месяц</div><MP.Amount value={s.monthly} size={22} tone="income" sign="auto" /></div>
        <div><div style={{ fontSize: 12, color: "var(--text-secondary)" }}>Получено</div><MP.Amount value={s.received} size={22} /></div>
      </div>
      <div style={{ display: "flex", height: 10, borderRadius: 5, overflow: "hidden", background: "var(--surface-sunken)", gap: 2 }}>
        <div style={{ width: Math.min(s.covered / (s.monthly || 1), 1) * 100 + "%", background: s.free < 0 ? "var(--danger)" : "var(--accent)" }} />
        <div style={{ flex: 1, background: "var(--teal-200)" }} />
      </div>
      <div style={{ display: "flex", flexDirection: "column", gap: 8, marginTop: 12, fontSize: 14 }}>
        <div style={{ display: "flex", alignItems: "center", gap: 8 }}><span style={{ width: 8, height: 8, borderRadius: 2, background: "var(--accent)" }} /><span style={{ flex: 1, color: "var(--text-secondary)" }}>Покрывает платежи</span><MP.Amount value={s.covered} size="xs" /></div>
        <div style={{ display: "flex", alignItems: "center", gap: 8 }}><span style={{ width: 8, height: 8, borderRadius: 2, background: "var(--teal-200)" }} /><span style={{ flex: 1, color: "var(--text-secondary)" }}>Свободный остаток</span><MP.Amount value={s.free} size="xs" tone={s.free < 0 ? "deficit" : "default"} /></div>
        {capUsd > 0 && <div style={{ display: "flex", alignItems: "center", gap: 8 }}><MP.Icon name="refresh-cw" size={12} style={{ color: "var(--text-tertiary)" }} /><span style={{ flex: 1, color: "var(--text-secondary)" }}>Капитализация</span><MP.Amount value={capUsd} currency={s.capitalized[0].currency} size="xs" tone="forecast" /></div>}
      </div>
      {cov.length > 0 && (
        <div style={{ marginTop: 14, paddingTop: 12, borderTop: "1px solid var(--border-subtle)" }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "baseline", marginBottom: 8 }}>
            <span style={{ fontSize: 12, fontWeight: 600, letterSpacing: "var(--ls-caps)", textTransform: "uppercase", color: "var(--text-tertiary)" }}>Оплачивается из пассива · {cov.length}</span>
            <MP.Amount value={s.covered} size="xs" />
          </div>
          {cov.map((m) => (
            <div key={m.id} style={{ display: "flex", alignItems: "center", gap: 10, minHeight: 40 }}>
              <MP.CategoryIcon category={m.category} size={28} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 14, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{m.title}</div>
                <div style={{ fontSize: 12, color: "var(--text-tertiary)" }}>из «{m.source}»</div>
              </div>
              <MP.Amount value={m.amount} size="xs" tone={m.status === "paid" ? "muted" : "default"} />
              <MP.Badge status={m.status} size="sm" dot={false}>{m.status === "paid" ? "Оплачено" : "до " + m.due}</MP.Badge>
            </div>
          ))}
        </div>
      )}
    </MP.Card>
  );
}

Object.assign(window, { MobilePassive, PassiveSheet, PassiveCard, toByn });
