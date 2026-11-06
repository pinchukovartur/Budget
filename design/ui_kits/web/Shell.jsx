const { NavItem, MonthSwitcher, Button, IconButton } = window.DesignSystem_429cd3;

const NAV = [
  { id: "home", icon: "layout-dashboard", label: "Главная" },
  { id: "income", icon: "arrow-down-left", label: "Доходы" },
  { id: "monthly", icon: "repeat", label: "Ежемесячные" },
  { id: "planned", icon: "calendar-check", label: "Запланированные" },
  { id: "daily", icon: "wallet", label: "Повседневные" },
  { id: "utilities", icon: "plug-zap", label: "Коммунальные" },
  { id: "deposits", icon: "landmark", label: "Активы и депозиты" },
  { id: "stats", icon: "chart-pie", label: "Статистика" },
  { id: "settings", icon: "settings", label: "Настройки" },
];

function Sidebar({ screen, onNav, counts, collapsed, dark, onTheme }) {
  return (
    <aside style={{ width: collapsed ? 72 : "var(--sidebar-w)", flex: "none", height: "100vh", position: "sticky", top: 0, borderRight: "1px solid var(--border-subtle)", background: "var(--surface-card)", display: "flex", flexDirection: "column", padding: collapsed ? "20px 12px" : "20px 16px", gap: 4 }}>
      <div style={{ height: 40, display: "flex", alignItems: "center", padding: collapsed ? 0 : "0 12px", justifyContent: collapsed ? "center" : "flex-start", marginBottom: 16, fontSize: collapsed ? 15 : 17, fontWeight: 600, letterSpacing: "var(--ls-tight)", whiteSpace: "nowrap" }}>
        {collapsed ? "СБ" : "Семейный Бюджет"}
      </div>
      {NAV.map((n) => (
        <NavItem key={n.id} icon={n.icon} label={n.label} collapsed={collapsed} active={screen === n.id} onClick={() => onNav(n.id)}
          count={counts[n.id]} countTone={n.id === "monthly" && counts.monthlyOverdue ? "danger" : "neutral"} />
      ))}
      <div style={{ flex: 1 }} />
      <NavItem icon={dark ? "sun" : "moon"} label={dark ? "Светлая тема" : "Тёмная тема"} collapsed={collapsed} onClick={onTheme} />
    </aside>
  );
}

function PageHeader({ title, period, onPeriod, onAdd, children }) {
  return (
    <header style={{ display: "flex", alignItems: "center", gap: 16, flexWrap: "wrap", marginBottom: 24 }}>
      <h1 style={{ flex: 1, minWidth: 200 }}>{title}</h1>
      {children}
      <MonthSwitcher value={period} onChange={onPeriod} />
      {onAdd && <Button icon="plus" onClick={onAdd}>Добавить расход</Button>}
    </header>
  );
}

Object.assign(window, { Sidebar, PageHeader, NAV });
