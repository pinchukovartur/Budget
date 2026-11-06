const MM = window.DesignSystem_429cd3;
const ARTICLE_ICONS = ["car", "trees", "house", "baby", "paw-print", "sprout", "graduation-cap", "heart-pulse", "plane", "dumbbell", "smartphone", "gift"];
const ARTICLE_COLORS = ["var(--cat-1)", "var(--cat-2)", "var(--cat-3)", "var(--cat-4)", "var(--cat-5)", "var(--cat-6)", "var(--cat-7)", "var(--cat-12)"];
const ALL_CATS = Object.keys(MM.CATEGORY_PRESETS).filter((c) => c !== "Доход" && c !== "Депозит");
const kop = (x) => Math.round(x * 100);

function MobileMonthly({ data, onPay, onAddPayment, onArticle }) {
  const [filter, setFilter] = React.useState("all");
  const items = data.monthly;
  const total = items.filter((m) => !m.paused).reduce((a, m) => a + kop(m.amount), 0) / 100;
  const paid = items.filter((m) => m.status === "paid").reduce((a, m) => a + kop(m.amount), 0) / 100;
  const groups = data.articles.map((a) => ({ a, list: items.filter((m) => m.article === a.name) }));
  const loose = items.filter((m) => !data.articles.some((a) => a.name === m.article));
  if (loose.length) groups.push({ a: { id: "none", name: "Без статьи", icon: "circle-ellipsis", color: "var(--cat-10)" }, list: loose });
  const show = (m) => filter === "all" || (filter === "open" ? m.status !== "paid" : m.status === "paid");
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 12 }}>
      <MM.Card padding={16} style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 8 }}>
        {[["План", total], ["Оплачено", paid], ["Осталось", (kop(total) - kop(paid)) / 100]].map(([l, v]) => (
          <div key={l} style={{ minWidth: 0 }}><div style={{ fontSize: 12, color: "var(--text-secondary)" }}>{l}</div><MM.Amount value={v} size="sm" cents={false} /></div>
        ))}
      </MM.Card>
      <MM.SegmentedControl fullWidth size="sm" value={filter} onChange={setFilter} options={[{ value: "all", label: "Все" }, { value: "open", label: "К оплате" }, { value: "paid", label: "Оплачено" }]} />
      {groups.map(({ a, list }) => {
        const dailyFact = data.daily.filter((d) => d.article === a.name).reduce((s, d) => s + kop(d.amount), 0);
        const paidA = list.filter((m) => m.status === "paid").reduce((s, m) => s + kop(m.amount), 0);
        const openA = list.filter((m) => m.status !== "paid" && !m.paused).reduce((s, m) => s + kop(m.amount), 0);
        const visible = list.filter(show);
        return (
          <MM.Card key={a.id} padding={0} style={{ overflow: "hidden" }}>
            <div onClick={a.id !== "none" ? () => onArticle(a) : undefined} style={{ display: "flex", alignItems: "center", gap: 12, padding: "14px 16px", cursor: a.id !== "none" ? "pointer" : undefined }}>
              <MM.CategoryIcon icon={a.icon} color={a.color} size={40} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontSize: 16, fontWeight: 600 }}>{a.name}</div>
                <div style={{ fontSize: 13, color: "var(--text-tertiary)" }}>{list.length} платеж{list.length === 1 ? "" : list.length > 1 && list.length < 5 ? "а" : "ей"}{a.limit ? " · лимит " + fmt(a.limit, { cents: false }) + " BYN" : ""}</div>
              </div>
              <MM.Amount value={(paidA + openA + dailyFact) / 100} size="sm" cents={false} />
              {a.id !== "none" && <MM.Icon name="chevron-right" size={18} style={{ color: "var(--text-tertiary)" }} />}
            </div>
            {a.limit > 0 && <div style={{ padding: "0 16px 12px" }}><MM.ProgressBar value={(paidA + dailyFact) / 100} reserved={openA / 100} max={a.limit} height={6} label={dailyFact ? "вкл. повседневные " + fmt(dailyFact / 100) : "оплачено " + fmt(paidA / 100)} showPercent /></div>}
            {visible.map((m) => (
              <ListRow key={m.id} category={m.category} title={m.title + (m.paused ? " · пауза" : "")} sub={m.paused ? "приостановлен" : (m.meter && m.meter.cur ? fmt(m.meter.cur - m.meter.prev, { cents: false }) + " " + m.meter.unit + " · " : "") + dueText(m) + (m.source ? " · из «" + m.source + "»" : "")} subTone={m.status === "overdue" ? "var(--status-overdue-fg)" : null}
                right={<MM.Amount value={m.amount} size="sm" tone={m.status === "paid" || m.paused ? "muted" : "default"} strike={m.paused} />} badge={!m.paused && <MM.Badge status={m.status} size="sm" />} onClick={() => onPay(m, "monthly")} />
            ))}
            {list.length === 0 && <div style={{ padding: "4px 16px 12px", fontSize: 13, color: "var(--text-tertiary)", borderTop: "1px solid var(--border-subtle)", paddingTop: 12 }}>Платежей пока нет. Добавьте первый — он будет повторяться каждый месяц.</div>}
            <div style={{ borderTop: "1px solid var(--border-subtle)", padding: 6 }}>
              <MM.Button variant="ghost" size="sm" icon="plus" onClick={() => onAddPayment(a.id === "none" ? "" : a.name)} style={{ color: "var(--accent-soft-text)" }}>Добавить платёж</MM.Button>
            </div>
          </MM.Card>
        );
      })}
      <MM.Button variant="secondary" size="lg" icon="folder-plus" fullWidth onClick={() => onArticle(null)}>Новая статья расходов</MM.Button>
      <div style={{ fontSize: 12, color: "var(--text-tertiary)", textAlign: "center", padding: "0 16px" }}>Статья группирует платежи и задаёт лимит. Категория нужна для статистики.</div>
    </div>
  );
}

function ArticleSheet({ article, onClose, onSave, onArchive }) {
  const [name, setName] = React.useState(article ? article.name : "");
  const [icon, setIcon] = React.useState(article ? article.icon : "trees");
  const [color, setColor] = React.useState(article ? article.color : "var(--cat-12)");
  const [limit, setLimit] = React.useState(article && article.limit ? String(article.limit) : "");
  return (
    <Sheet title={article ? "Статья «" + article.name + "»" : "Новая статья"} subtitle="Например: Деревня, Автомобиль, Дети, Животные" onClose={onClose}
      footer={<>{article && <MM.Button variant="ghost" icon="archive" onClick={onArchive}>В архив</MM.Button>}<MM.Button size="lg" fullWidth icon="check" disabled={!name.trim()} onClick={() => onSave({ id: article ? article.id : "a" + Date.now(), name: name.trim(), icon, color, limit: parseMoney(limit) })}>{article ? "Сохранить" : "Создать статью"}</MM.Button></>}>
      <div style={{ display: "flex", alignItems: "center", gap: 12 }}>
        <MM.CategoryIcon icon={icon} color={color} size={48} />
        <div style={{ flex: 1 }}><MM.Input placeholder="Название статьи" value={name} onChange={(e) => setName(e.target.value)} autoFocus={!article} /></div>
      </div>
      <div>
        <div style={{ fontSize: 13, fontWeight: 500, color: "var(--text-secondary)", marginBottom: 8 }}>Иконка</div>
        <div style={{ display: "grid", gridTemplateColumns: "repeat(6, 1fr)", gap: 6 }}>
          {ARTICLE_ICONS.map((ic) => (
            <button key={ic} type="button" onClick={() => setIcon(ic)} style={{ height: 48, borderRadius: 12, border: "1px solid " + (ic === icon ? "var(--accent)" : "var(--border-subtle)"), background: ic === icon ? "var(--accent-soft)" : "transparent", color: ic === icon ? "var(--accent-soft-text)" : "var(--text-secondary)", display: "flex", alignItems: "center", justifyContent: "center", cursor: "pointer" }}><MM.Icon name={ic} size={22} /></button>
          ))}
        </div>
      </div>
      <div>
        <div style={{ fontSize: 13, fontWeight: 500, color: "var(--text-secondary)", marginBottom: 8 }}>Цвет</div>
        <div style={{ display: "flex", gap: 10 }}>
          {ARTICLE_COLORS.map((c) => (
            <button key={c} type="button" aria-label="Цвет" onClick={() => setColor(c)} style={{ width: 32, height: 32, borderRadius: "50%", background: c, cursor: "pointer", border: 0, boxShadow: c === color ? "0 0 0 2px var(--surface-card), 0 0 0 4px " + c : "none" }} />
          ))}
        </div>
      </div>
      <MM.MoneyInput label="Месячный лимит (необязательно)" value={limit} onChange={setLimit} currencies={["BYN"]} />
    </Sheet>
  );
}

function PaymentSheet({ kind, articles, preset, passives = [], monthly = [], onClose, onSave }) {
  const util = kind === "utilities" || preset === "ЖКХ";
  const [title, setTitle] = React.useState("");
  const [amount, setAmount] = React.useState("");
  const [day, setDay] = React.useState(util ? "25" : "15");
  const [cat, setCat] = React.useState(util ? "ЖКХ" : "Прочее");
  const [article, setArticle] = React.useState(preset || "");
  const [repeat, setRepeat] = React.useState(true);
  const [meter, setMeter] = React.useState(false);
  const [source, setSource] = React.useState("main");
  const save = () => onSave({ id: "x" + Date.now(), title: title.trim(), category: cat, amount: parseMoney(amount), due: Number(day), status: "pending", article: article || undefined, repeat, meter: meter ? { prev: 0, cur: 0, tariff: 0, unit: "ед." } : undefined, fundedBy: source !== "main" ? source : undefined, source: source !== "main" ? (passives.find((p) => p.id === source) || {}).title : undefined });
  return (
    <Sheet title={util ? "Новая коммунальная услуга" : "Новый ежемесячный платёж"} subtitle={repeat ? "Появится с марта и в следующих месяцах" : "Только в марте"} onClose={onClose}
      footer={<MM.Button size="lg" fullWidth icon="check" disabled={!title.trim() || !parseMoney(amount)} onClick={save}>Добавить</MM.Button>}>
      <MM.Input label="Название" placeholder={util ? "Например, Электроэнергия" : "Например, Свет в деревне"} value={title} onChange={(e) => setTitle(e.target.value)} />
      <MM.MoneyInput label="Сумма" value={amount} onChange={setAmount} currencies={["BYN", "USD", "EUR"]} />
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1.4fr", gap: 12 }}>
        <MM.Select label="Срок оплаты" value={day} onChange={setDay} options={Array.from({ length: 28 }, (_, i) => ({ value: String(i + 1), label: "до " + (i + 1) + "-го" }))} />
        <MM.Select label="Категория" value={cat} onChange={setCat} options={ALL_CATS} />
      </div>
      {<MM.Select label="Статья бюджета" value={article} onChange={setArticle} placeholder="Без статьи" options={articles.map((a) => a.name)} />}
      <SourceField value={source} onChange={setSource} passives={passives} monthly={monthly} amount={parseMoney(amount)} />
      <MM.Switch checked={repeat} onChange={setRepeat} label="Повторять каждый месяц" description="Прошлые месяцы не изменятся" />
      {util && <MM.Switch checked={meter} onChange={setMeter} label="Вводить показания счётчика" description="Сумма = (текущее − предыдущее) × тариф" />}
    </Sheet>
  );
}

function sourceOptions(passives, monthly, itemId) {
  return [{ value: "main", label: "Основной бюджет" }].concat(passives.filter((p) => p.payout === "выплата" && !p.paused).map((p) => {
    const used = monthly.filter((m) => m.fundedBy === p.id && m.id !== itemId && !m.paused).reduce((a, m) => a + Math.round(m.amount * 100), 0);
    const free = (Math.round(toByn(p) * 100) - used) / 100;
    return { value: p.id, label: p.title + " · свободно " + fmt(free), free };
  }));
}

function SourceField({ value, onChange, passives, monthly, item, amount }) {
  const opts = sourceOptions(passives, monthly, item && item.id);
  const o = opts.find((x) => x.value === value);
  const short = o && o.free != null && amount > o.free ? Math.round((amount - o.free) * 100) / 100 : 0;
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 8 }}>
      <MM.Select label="Источник оплаты" value={value} onChange={onChange} options={opts} hint="Платёж остаётся в общей сумме расходов" />
      {short > 0 && <MM.Alert tone="warning" title={"Не хватает " + fmt(short) + " BYN"}>Свободный остаток этого дохода меньше суммы платежа. Разница будет оплачена из основного бюджета.</MM.Alert>}
    </div>
  );
}

function PaySheet({ item, passives = [], monthly = [], onClose, onPay, onPause, onDelete, onSource }) {
  const m = item.meter;
  const [prev, setPrev] = React.useState(m ? String(m.prev) : "");
  const [cur, setCur] = React.useState(m ? String(m.cur) : "");
  const [tariff, setTariff] = React.useState(m ? String(m.tariff).replace(".", ",") : "");
  const calc = m ? Math.max(0, Math.round((parseMoney(cur) - parseMoney(prev)) * parseMoney(tariff) * 100) / 100) : null;
  const [amount, setAmount] = React.useState(String(item.amount).replace(".", ","));
  const [source, setSource] = React.useState(item.fundedBy || "main");
  const [confirm, setConfirm] = React.useState(false);
  const paid = item.status === "paid";
  React.useEffect(() => { if (calc != null) setAmount(String(calc).replace(".", ",")); }, [prev, cur, tariff]);
  if (confirm) return (
    <Sheet title={"Удалить «" + item.title + "»?"} onClose={onClose} footer={<><MM.Button variant="secondary" fullWidth onClick={() => setConfirm(false)}>Отмена</MM.Button><MM.Button variant="danger" fullWidth icon="trash-2" onClick={onDelete}>Удалить</MM.Button></>}>
      <div style={{ fontSize: 15, lineHeight: "22px", color: "var(--text-secondary)" }}>Платёж исчезнет с марта и из будущих месяцев. Январь и февраль не изменятся.</div>
    </Sheet>
  );
  return (
    <Sheet title={item.title} subtitle={(item.article ? item.article + " · " : "") + dueText(item)} onClose={onClose}
      footer={paid ? <MM.Button variant="secondary" size="lg" fullWidth onClick={onClose}>Закрыть</MM.Button> : <MM.Button size="lg" fullWidth icon="check" onClick={() => onPay(parseMoney(amount), source)}>Отметить оплату</MM.Button>}>
      {m && (
        <MM.Card variant="sunken" padding={14} style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          <div style={{ fontSize: 13, fontWeight: 600, color: "var(--text-secondary)" }}>Показания счётчика, {m.unit}</div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 8 }}>
            <MM.Input size="sm" label="Предыдущее" value={prev} onChange={(e) => setPrev(e.target.value)} />
            <MM.Input size="sm" label="Текущее" value={cur} onChange={(e) => setCur(e.target.value)} />
            <MM.Input size="sm" label="Тариф" value={tariff} onChange={(e) => setTariff(e.target.value)} />
          </div>
          <div style={{ fontSize: 13, color: "var(--text-secondary)", fontFeatureSettings: "var(--num-features)" }}>Расход {fmt(parseMoney(cur) - parseMoney(prev), { cents: false })} {m.unit} → <b style={{ color: "var(--text-primary)" }}>{fmt(calc)} BYN</b></div>
        </MM.Card>
      )}
      <SourceField value={source} onChange={(v) => { setSource(v); onSource && onSource(v); }} passives={passives} monthly={monthly} item={item} amount={parseMoney(amount)} />
      {paid ? <MM.Alert tone="success" title={"Оплачено " + fmt(item.amount) + " BYN"}>{item.paidOn || "в марте"}</MM.Alert> : <>
        <MM.MoneyInput label={m ? "Сумма к оплате" : "Фактическая сумма"} value={amount} onChange={setAmount} currencies={["BYN"]} />
        <div style={{ fontSize: 12, color: "var(--text-tertiary)" }}>Изменение суммы касается только марта. Шаблон и прошлые месяцы не меняются.</div>
      </>}
      <div style={{ display: "flex", gap: 8 }}>
        <MM.Button variant="ghost" size="sm" icon={item.paused ? "play" : "pause"} onClick={onPause}>{item.paused ? "Возобновить" : "Приостановить"}</MM.Button>
        <MM.Button variant="ghost" size="sm" icon="trash-2" onClick={() => setConfirm(true)} style={{ color: "var(--danger)" }}>Удалить</MM.Button>
      </div>
    </Sheet>
  );
}

Object.assign(window, { MobileMonthly, ArticleSheet, PaymentSheet, PaySheet });
