const MU = window.DesignSystem_429cd3;
const parseMoney = (v) => Math.round((parseFloat(String(v || "").replace(/\s|\u202f/g, "").replace(",", ".")) || 0) * 100) / 100;
const fmt = (v, o) => MU.FormatMoney(v, o);

function AppBar({ title, month, onMonth, onBack, action }) {
  return (
    <div style={{ display: "flex", alignItems: "center", gap: 4, minHeight: 56, padding: "4px 4px 4px " + (onBack ? 4 : 16) + "px", background: "var(--bg-app)", position: "sticky", top: 0, zIndex: 4 }}>
      {onBack && <MU.IconButton icon="arrow-left" label="Назад" onClick={onBack} />}
      <h2 style={{ flex: 1, fontSize: 22, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{title}</h2>
      {action}
      {onMonth && <MU.MonthSwitcher size="sm" value={month} onChange={onMonth} />}
    </div>
  );
}

function TabBar({ tab, onTab, badges = {} }) {
  const items = [["daily", "wallet", "Повседневные"], ["monthly", "repeat", "Ежемесячные"], ["home", "house", "Главная"], ["passive", "landmark", "Пассивный"], ["more", "menu", "Ещё"]];
  return (
    <nav style={{ position: "absolute", left: 0, right: 0, bottom: 0, height: 80, background: "var(--surface-card)", borderTop: "1px solid var(--border-subtle)", display: "flex", alignItems: "center", zIndex: 5 }}>
      {items.map(([id, icon, label]) => {
        const on = tab === id || (id === "more" && ["income", "planned", "deposits", "stats", "settings"].includes(tab));
        if (id === "home") return (
          <button key={id} type="button" onClick={() => onTab(id)} style={{ flex: 1, minWidth: 0, height: 72, border: 0, background: "transparent", display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "flex-end", gap: 4, paddingBottom: 6, cursor: "pointer", color: on ? "var(--accent-soft-text)" : "var(--text-secondary)", fontSize: 11, fontWeight: 600 }}>
            <span style={{ width: 52, height: 52, marginTop: -22, borderRadius: 18, display: "flex", alignItems: "center", justifyContent: "center", background: on ? "var(--accent)" : "var(--surface-card)", color: on ? "var(--text-on-accent)" : "var(--accent)", border: on ? "none" : "1px solid var(--border-default)", boxShadow: "var(--shadow-md)", transition: "background var(--dur-base) var(--ease-out)" }}>
              <MU.Icon name={icon} size={26} />
            </span>
            {label}
          </button>
        );
        return (
          <button key={id} type="button" onClick={() => onTab(id)} style={{ flex: 1, minWidth: 0, height: 64, border: 0, background: "transparent", display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 4, cursor: "pointer", color: on ? "var(--text-primary)" : "var(--text-secondary)", fontSize: 11, fontWeight: on ? 600 : 500 }}>
            <span style={{ position: "relative", width: 56, height: 32, borderRadius: 16, display: "flex", alignItems: "center", justifyContent: "center", background: on ? "var(--accent-soft-hover)" : "transparent", color: on ? "var(--accent-soft-text)" : "inherit" }}>
              <MU.Icon name={icon} size={22} />
              {badges[id] > 0 && <span style={{ position: "absolute", top: 2, right: 10, minWidth: 16, height: 16, padding: "0 4px", borderRadius: 8, background: "var(--danger)", color: "#fff", fontSize: 10, fontWeight: 700, display: "flex", alignItems: "center", justifyContent: "center" }}>{badges[id]}</span>}
            </span>
            <span style={{ maxWidth: "100%", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap", padding: "0 2px" }}>{label}</span>
          </button>
        );
      })}
    </nav>
  );
}

function Fab({ label, icon = "plus", onClick }) {
  return (
    <button type="button" onClick={onClick} style={{ position: "absolute", right: 16, bottom: 96, zIndex: 6, height: 56, padding: "0 20px 0 16px", borderRadius: 16, border: 0, background: "var(--accent)", color: "var(--text-on-accent)", display: "flex", alignItems: "center", gap: 10, boxShadow: "var(--shadow-md)", cursor: "pointer", fontSize: 15, fontWeight: 600 }}>
      <MU.Icon name={icon} size={24} />{label}
    </button>
  );
}

function Sheet({ title, subtitle, onClose, children, footer }) {
  return (
    <div onClick={onClose} style={{ position: "absolute", inset: 0, zIndex: 20, background: "var(--surface-overlay)", display: "flex", alignItems: "flex-end" }}>
      <div onClick={(e) => e.stopPropagation()} style={{ width: "100%", maxHeight: "92%", background: "var(--surface-card)", borderRadius: "var(--radius-xl) var(--radius-xl) 0 0", display: "flex", flexDirection: "column", boxShadow: "var(--shadow-lg)" }}>
        <div style={{ width: 32, height: 4, borderRadius: 2, background: "var(--border-strong)", alignSelf: "center", margin: "12px 0 4px", flex: "none" }} />
        <div style={{ display: "flex", alignItems: "center", gap: 8, padding: "8px 8px 8px 20px", flex: "none" }}>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontSize: 18, fontWeight: 600 }}>{title}</div>
            {subtitle && <div style={{ fontSize: 13, color: "var(--text-tertiary)" }}>{subtitle}</div>}
          </div>
          <MU.IconButton icon="x" label="Закрыть" onClick={onClose} />
        </div>
        <div style={{ overflowY: "auto", padding: "4px 20px 16px", display: "flex", flexDirection: "column", gap: 14 }}>{children}</div>
        {footer && <div style={{ padding: "12px 20px 20px", borderTop: "1px solid var(--border-subtle)", display: "flex", gap: 8, flex: "none" }}>{footer}</div>}
      </div>
    </div>
  );
}

function ListRow({ category, icon, color, title, sub, subTone, right, badge, onClick, divider = true }) {
  return (
    <div onClick={onClick} style={{ display: "flex", alignItems: "center", gap: 12, minHeight: 64, padding: "10px 16px", borderTop: divider ? "1px solid var(--border-subtle)" : "none", cursor: onClick ? "pointer" : undefined }}>
      <MU.CategoryIcon category={category} icon={icon} color={color} size={40} />
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 15, lineHeight: "20px", fontWeight: 500, whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{title}</div>
        {sub && <div style={{ fontSize: 13, lineHeight: "18px", color: subTone || "var(--text-tertiary)", whiteSpace: "nowrap", overflow: "hidden", textOverflow: "ellipsis" }}>{sub}</div>}
      </div>
      <div style={{ display: "flex", flexDirection: "column", alignItems: "flex-end", gap: 4, flex: "none" }}>
        {right}
        {badge}
      </div>
    </div>
  );
}

function SectionTitle({ children, action }) {
  return (
    <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", padding: "8px 4px 0" }}>
      <span style={{ fontSize: 12, fontWeight: 600, letterSpacing: "var(--ls-caps)", textTransform: "uppercase", color: "var(--text-tertiary)" }}>{children}</span>
      {action}
    </div>
  );
}

const dueText = (m) => m.status === "paid" ? "оплачено" + (m.paidOn ? " " + m.paidOn : "") : (m.status === "overdue" ? "просрочено с " : "до ") + m.due + " марта";

Object.assign(window, { AppBar, TabBar, Fab, Sheet, ListRow, SectionTitle, parseMoney, fmt, dueText });
