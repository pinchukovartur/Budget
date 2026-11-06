const DS2 = window.DesignSystem_429cd3;

function Analytics({ data, sum }) {
  const [period, setPeriod] = React.useState("6m");
  const cats = [["Ипотека", 820], ["Кредит и авто", 705], ["Продукты", 220.7], ["Ремонт", 180], ["Кафе и рестораны", 7.5], ["Прочее", 166.8]];
  const top = [["Продукты", 220.7, 198.2], ["Автомобиль", 95, 140], ["Лекарства", 24.1, 61.3], ["Праздники", 45, 0], ["Транспорт", 20, 34.5]];
  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
      <div style={{ display: "flex", gap: 12, flexWrap: "wrap", alignItems: "center" }}>
        <DS2.SegmentedControl size="sm" value={period} onChange={setPeriod} options={[{ value: "1m", label: "Месяц" }, { value: "6m", label: "6 месяцев" }, { value: "1y", label: "Год" }]} />
        <div style={{ width: 200 }}><DS2.Select size="sm" value="" placeholder="Все категории" options={["Продукты", "Автомобиль", "ЖКХ"]} /></div>
        <div style={{ width: 200 }}><DS2.Select size="sm" value="" placeholder="Все статьи" options={["Автомобиль", "Дети", "Дом"]} /></div>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(340px, 1fr))", gap: 16 }}>
        <DS2.Card title="Доходы и расходы" subtitle="Октябрь 2025 — март 2026">
          <DS2.BarChart height={180} activeIndex={5} data={data.months.map((m) => ({ label: m.label, values: [m.income, m.expense] }))} />
        </DS2.Card>
        <DS2.Card title="Дневной лимит" subtitle="Март · пунктир — прогноз">
          <div style={{ display: "flex", gap: 24, marginBottom: 12 }}>
            <div><div style={{ fontSize: 12, color: "var(--text-tertiary)" }}>Сегодня</div><DS2.Amount value={sum.dailyLimit} size="md" /></div>
            <div><div style={{ fontSize: 12, color: "var(--text-tertiary)" }}>Средний расход в день</div><DS2.Amount value={37.08} size="md" /></div>
          </div>
          <DS2.LineChart height={120} points={[64, 61, 63, 58, 57, 55, 56, 52, 53, 51, 50, 50, 49, 50, 48, 47]} forecastFrom={11} baseline={50} labels={["1 мар", "10", "20", "31 мар"]} />
        </DS2.Card>
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(340px, 1fr))", gap: 16 }}>
        <DS2.Card title="Структура расходов">
          <div style={{ display: "flex", gap: 24, alignItems: "center", flexWrap: "wrap" }}>
            <DS2.DonutChart size={160} segments={cats.map(([l, v], i) => ({ label: l, value: v, color: "var(--cat-" + [1, 10, 5, 9, 2, 12][i] + ")" }))} centerValue="58%" centerLabel="обязательные" />
            <div style={{ flex: 1, minWidth: 160, display: "flex", flexDirection: "column", gap: 12 }}>
              <DS2.ProgressBar value={58} max={100} tone="accent" label="Обязательные · 58%" />
              <DS2.ProgressBar value={42} max={100} tone="neutral" label="Необязательные · 42%" />
            </div>
          </div>
        </DS2.Card>
        <DS2.Card title="Изменение по категориям" subtitle="Март к февралю, повседневные расходы" padding={0}>
          <div style={{ padding: "0 0 8px" }}>
            {top.map(([c, now, prev]) => {
              const diff = Math.round((now - prev) * 100) / 100;
              return (
                <div key={c} style={{ display: "flex", alignItems: "center", gap: 12, padding: "10px 20px" }}>
                  <DS2.CategoryIcon category={c} size={32} />
                  <span style={{ flex: 1, fontSize: 14 }}>{c}</span>
                  <DS2.Amount value={now} size="xs" />
                  <span className="num" style={{ width: 96, textAlign: "right", fontSize: 13, color: diff > 0 ? "var(--status-overdue-fg)" : "var(--status-paid-fg)" }}>{diff > 0 ? "+" : diff < 0 ? "\u2212" : ""}{DS2.FormatMoney(Math.abs(diff))}</span>
                </div>
              );
            })}
          </div>
        </DS2.Card>
      </div>
    </div>
  );
}
Object.assign(window, { Analytics });
