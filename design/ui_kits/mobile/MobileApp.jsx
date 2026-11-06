const MA = window.DesignSystem_429cd3;

function initMobileData() {
  const d = JSON.parse(JSON.stringify(window.BUDGET_DATA));
  const art = { m1: "Дом", m2: "Дом", m3: "Дом", m5: "Дом", m4: "Дети", m7: "Дети", m8: "Дети", m6: "Автомобиль" };
  d.monthly.forEach((m) => (m.article = art[m.id]));
  d.monthly.push(
    { id: "m9", title: "Страховка КАСКО", category: "Автомобиль", amount: 50, due: 22, status: "pending", article: "Автомобиль" },
    { id: "m10", title: "Свет в деревне", category: "Деревня", amount: 18, due: 20, status: "pending", article: "Деревня" },
    { id: "m11", title: "Вывоз мусора в деревне", category: "Деревня", amount: 6, due: 25, status: "pending", article: "Деревня" }
  );
  d.articles = [
    { id: "a1", name: "Дом", icon: "house", color: "var(--cat-1)", limit: 0 },
    { id: "a2", name: "Автомобиль", icon: "car", color: "var(--cat-10)", limit: 800 },
    { id: "a3", name: "Дети", icon: "baby", color: "var(--cat-3)", limit: 700 },
    { id: "a4", name: "Деревня", icon: "trees", color: "var(--cat-12)", limit: 50 },
  ];
  d.utilities.find((u) => u.id === "u3").meter = { prev: 4812, cur: 5034, tariff: 0.28, unit: "кВт·ч" };
  d.utilities.find((u) => u.id === "u4").meter = { prev: 312, cur: 321, tariff: 5, unit: "м³" };
  d.utilities.find((u) => u.id === "u3").amount = 62.16;
  d.monthly = d.monthly.concat(d.utilities.map((u) => ({ ...u, article: "ЖКХ" })));
  d.utilities = [];
  d.articles.push({ id: "a5", name: "ЖКХ", icon: "plug-zap", color: "var(--cat-7)", limit: 500 });
  d.incomes = d.incomes.filter((i) => !i.deposit);
  d.passive = [
    { id: "pp1", type: "deposit", title: "Резервный вклад", bank: "Беларусбанк", capital: 12000, rate: 10, amount: 100, currency: "BYN", fx: 1, day: 25, payout: "выплата", auto: true, received: false },
    { id: "pp2", type: "deposit", title: "Валютный вклад", bank: "Приорбанк", capital: 3000, rate: 2.5, amount: 6.25, currency: "USD", fx: 3.1, day: 2, payout: "капитализация", auto: true, received: true },
    { id: "pp3", type: "rent", title: "Аренда гаража", bank: null, capital: 0, rate: 0, amount: 120, currency: "BYN", fx: 1, day: 1, payout: "выплата", auto: true, received: true },
  ];
  d.monthly.forEach((m) => { delete m.source; if (m.id === "m2" || m.id === "m5") { m.fundedBy = "pp1"; m.source = "Резервный вклад"; } });
  return d;
}

const TITLES_M = { home: "Главная", daily: "Повседневные", monthly: "Ежемесячные", passive: "Пассивный доход", more: "Ещё", income: "Доходы", planned: "Запланированные", deposits: "Депозиты", stats: "Статистика", settings: "Настройки" };

function MobileApp() {
  const [tab, setTab] = React.useState(localStorage.getItem("sb-m-tab") || "home");
  const [data, setData] = React.useState(initMobileData);
  const [month, setMonth] = React.useState({ year: 2026, month: 2 });
  const [sheet, setSheet] = React.useState(null);
  const [toast, setToast] = React.useState(null);
  const scroller = React.useRef(null);
  React.useEffect(() => { localStorage.setItem("sb-m-tab", tab); if (scroller.current) scroller.current.scrollTop = 0; }, [tab]);
  const view = { ...data, incomes: data.incomes.concat(data.passive.filter((p) => !p.paused && p.payout === "выплата").map((p) => ({ id: p.id, title: p.title, amount: toByn(p), received: p.received, deposit: true, regular: true, date: p.day + " марта" }))) };
  const sum = window.computeBudget({ ...view, monthly: data.monthly.filter((m) => !m.paused) });
  const flash = (msg, undo) => { setToast({ msg, undo }); clearTimeout(window.__mt); window.__mt = setTimeout(() => setToast(null), 3200); };
  const close = () => setSheet(null);
  const upd = (key, id, fn) => setData((d) => ({ ...d, [key]: d[key].map((x) => (x.id === id ? fn(x) : x)) }));
  const keyOf = (item) => (data.utilities.some((u) => u.id === item.id) ? "utilities" : data.planned.some((p) => p.id === item.id) ? "planned" : "monthly");

  const handlers = {
    pay: (item, v, source) => {
      const k = keyOf(item);
      if (k === "planned") upd(k, item.id, (x) => ({ ...x, paid: Math.min(x.amount, x.paid + v), status: x.paid + v >= x.amount ? "paid" : "partial" }));
      else { const p = data.passive.find((x) => x.id === source); upd(k, item.id, (x) => ({ ...x, status: "paid", amount: v || x.amount, paidOn: "12 марта", fundedBy: p ? p.id : undefined, source: p ? p.title : undefined })); }
      close(); flash("«" + item.title + "» оплачено: " + fmt(v) + " BYN");
    },
    pause: (item) => { upd(keyOf(item), item.id, (x) => ({ ...x, paused: !x.paused })); close(); flash(item.paused ? "Платёж возобновлён" : "Платёж приостановлен с марта"); },
    remove: (item) => { const k = keyOf(item); setData((d) => ({ ...d, [k]: d[k].filter((x) => x.id !== item.id) })); close(); flash("«" + item.title + "» удалён с марта"); },
    addPayment: (kind, p) => { setData((d) => ({ ...d, [kind]: [...d[kind], p] })); close(); flash("«" + p.title + "» добавлен" + (p.repeat ? " — будет повторяться" : "")); },
    saveArticle: (a, old) => {
      setData((d) => ({ ...d, articles: old ? d.articles.map((x) => (x.id === a.id ? a : x)) : [...d.articles, a], monthly: old && old.name !== a.name ? d.monthly.map((m) => (m.article === old.name ? { ...m, article: a.name } : m)) : d.monthly }));
      close(); flash(old ? "Статья сохранена" : "Статья «" + a.name + "» создана");
    },
    archiveArticle: (a) => { setData((d) => ({ ...d, articles: d.articles.filter((x) => x.id !== a.id) })); close(); flash("Статья «" + a.name + "» в архиве. Платежи сохранены."); },
    addExpense: (e) => { setData((d) => ({ ...d, daily: [e, ...d.daily] })); close(); flash("Расход " + fmt(e.amount) + " BYN добавлен", () => setData((d) => ({ ...d, daily: d.daily.filter((x) => x.id !== e.id) }))); },
    removeExpense: (e) => { setData((d) => ({ ...d, daily: d.daily.filter((x) => x.id !== e.id) })); close(); flash("Расход удалён"); },
    savePassive: (p, ids) => {
      setData((d) => ({ ...d, passive: d.passive.some((x) => x.id === p.id) ? d.passive.map((x) => (x.id === p.id ? p : x)) : [...d.passive, p],
        monthly: d.monthly.map((m) => ids === null ? (m.fundedBy === p.id ? { ...m, source: p.title } : m) : m.fundedBy === p.id ? { ...m, fundedBy: undefined, source: undefined } : m) }));
      close(); flash("«" + p.title + "» сохранён");
    },
    setSource: (item, id) => { const p = data.passive.find((x) => x.id === id); upd(keyOf(item), item.id, (x) => ({ ...x, fundedBy: p ? p.id : undefined, source: p ? p.title : undefined })); flash(p ? "«" + item.title + "» оплачивается из «" + p.title + "»" : "«" + item.title + "» — из основного бюджета"); },
    removePassive: (p) => { setData((d) => ({ ...d, passive: d.passive.filter((x) => x.id !== p.id), monthly: d.monthly.map((m) => (m.fundedBy === p.id ? { ...m, fundedBy: undefined, source: undefined } : m)) })); close(); flash("«" + p.title + "» удалён"); },
    confirmPassive: (p) => { upd("passive", p.id, (x) => ({ ...x, received: true })); flash("«" + p.title + "»: " + fmt(p.amount) + " " + p.currency + (p.payout === "капитализация" ? " начислено" : " получено")); },
    confirmIncome: (i) => { if (data.passive.some((p) => p.id === i.id)) return handlers.confirmPassive(data.passive.find((p) => p.id === i.id)); upd("incomes", i.id, (x) => ({ ...x, received: true, date: "12 марта" })); flash("«" + i.title + "» получено: " + fmt(i.amount) + " BYN"); },
  };
  const openPay = (item) => setSheet({ type: "pay", item });

  const fab = { home: ["Расход", () => setSheet({ type: "expense" })], daily: ["Расход", () => setSheet({ type: "expense" })], monthly: ["Платёж", () => setSheet({ type: "payment", kind: "monthly" })], passive: ["Источник", () => setSheet({ type: "passive", item: null })] }[tab];
  const sub = ["income", "planned", "deposits", "stats", "settings"].includes(tab);

  let body;
  if (tab === "home") body = <MobileHome data={view} sum={sum} onTab={setTab} onPay={openPay} />;
  else if (tab === "daily") body = <MobileDaily data={data} onDelete={(e) => setSheet({ type: "delExpense", item: e })} />;
  else if (tab === "monthly") body = <MobileMonthly data={data} onPay={openPay} onAddPayment={(article) => setSheet({ type: "payment", kind: "monthly", article })} onArticle={(a) => setSheet({ type: "article", item: a })} />;
  else if (tab === "passive") body = <MobilePassive data={data} onEdit={(p) => setSheet({ type: "passive", item: p })} onConfirm={handlers.confirmPassive} />;
  else if (tab === "more") body = <MobileMore onTab={setTab} sum={sum} data={data} />;
  else if (tab === "income") body = <MobileIncome data={view} onConfirm={handlers.confirmIncome} />;
  else if (tab === "planned") body = <MobilePlanned data={data} onPay={(p) => p.status !== "paid" && p.status !== "moved" && openPay(p)} />;
  else if (tab === "stats") body = <MobileStats data={data} />;
  else body = <MA.Card><MA.EmptyState icon={tab === "deposits" ? "landmark" : "settings"} title="Экран ещё не спроектирован" text="Этот раздел есть в веб-версии UI-кита; мобильная версия — следующий шаг." /></MA.Card>;

  return (
    <div style={{ position: "relative", height: "100%", overflow: "hidden", background: "var(--bg-app)", color: "var(--text-primary)", fontFamily: "var(--font-sans)" }}>
      <div ref={scroller} style={{ height: "100%", overflowY: "auto", paddingBottom: 168 }}>
        <AppBar title={TITLES_M[tab]} month={month} onMonth={sub || tab === "more" ? null : setMonth} onBack={sub ? () => setTab("more") : null} />
        <div style={{ padding: "4px 16px 0" }}>{body}</div>
      </div>
      {fab && !sheet && <Fab label={fab[0]} onClick={fab[1]} />}
      <TabBar tab={tab} onTab={setTab} badges={{ monthly: sum.overdue }} />
      {toast && <div style={{ position: "absolute", left: 16, right: 16, bottom: 164, zIndex: 30, display: "flex", justifyContent: "center" }}><MA.Toast message={toast.msg} actionLabel={toast.undo ? "Отменить" : null} onAction={() => { toast.undo && toast.undo(); setToast(null); }} /></div>}
      {sheet && sheet.type === "expense" && <AddExpenseSheet articles={data.articles} onClose={close} onSave={handlers.addExpense} />}
      {sheet && sheet.type === "delExpense" && (
        <Sheet title={"Удалить «" + sheet.item.title + "»?"} onClose={close} footer={<><MA.Button variant="secondary" fullWidth onClick={close}>Отмена</MA.Button><MA.Button variant="danger" fullWidth icon="trash-2" onClick={() => handlers.removeExpense(sheet.item)}>Удалить</MA.Button></>}>
          <div style={{ fontSize: 15, color: "var(--text-secondary)" }}>{fmt(sheet.item.amount)} BYN, {sheet.item.day} марта. Дневной лимит пересчитается.</div>
        </Sheet>
      )}
      {sheet && sheet.type === "pay" && <PaySheet item={sheet.item} passives={data.passive} monthly={data.monthly} onSource={(id) => handlers.setSource(sheet.item, id)} onClose={close} onPay={(v, s) => handlers.pay(sheet.item, v, s)} onPause={() => handlers.pause(sheet.item)} onDelete={() => handlers.remove(sheet.item)} />}
      {sheet && sheet.type === "payment" && <PaymentSheet kind={sheet.kind} articles={data.articles} preset={sheet.article} passives={data.passive} monthly={data.monthly} onClose={close} onSave={(p) => handlers.addPayment(sheet.kind, p)} />}
      {sheet && sheet.type === "passive" && <PassiveSheet item={sheet.item} monthly={data.monthly} passives={data.passive} onClose={close} onSave={handlers.savePassive} onDelete={() => handlers.removePassive(sheet.item)} />}
      {sheet && sheet.type === "article" && <ArticleSheet article={sheet.item} onClose={close} onSave={(a) => handlers.saveArticle(a, sheet.item)} onArchive={() => handlers.archiveArticle(sheet.item)} />}
    </div>
  );
}
Object.assign(window, { MobileApp });
