/* @ds-bundle: {"format":4,"namespace":"DesignSystem_429cd3","components":[{"name":"BarChart","sourcePath":"components/charts/BarChart.jsx"},{"name":"DonutChart","sourcePath":"components/charts/DonutChart.jsx"},{"name":"LineChart","sourcePath":"components/charts/LineChart.jsx"},{"name":"Badge","sourcePath":"components/core/Badge.jsx"},{"name":"Button","sourcePath":"components/core/Button.jsx"},{"name":"Card","sourcePath":"components/core/Card.jsx"},{"name":"Icon","sourcePath":"components/core/Icon.jsx"},{"name":"IconButton","sourcePath":"components/core/IconButton.jsx"},{"name":"Alert","sourcePath":"components/feedback/Alert.jsx"},{"name":"Dialog","sourcePath":"components/feedback/Dialog.jsx"},{"name":"EmptyState","sourcePath":"components/feedback/EmptyState.jsx"},{"name":"Toast","sourcePath":"components/feedback/Toast.jsx"},{"name":"Tooltip","sourcePath":"components/feedback/Tooltip.jsx"},{"name":"FormatMoney","sourcePath":"components/finance/Amount.jsx"},{"name":"Amount","sourcePath":"components/finance/Amount.jsx"},{"name":"CATEGORY_PRESETS","sourcePath":"components/finance/CategoryIcon.jsx"},{"name":"CategoryIcon","sourcePath":"components/finance/CategoryIcon.jsx"},{"name":"DayHeader","sourcePath":"components/finance/DayHeader.jsx"},{"name":"MONTHS_RU","sourcePath":"components/finance/MonthSwitcher.jsx"},{"name":"MonthSwitcher","sourcePath":"components/finance/MonthSwitcher.jsx"},{"name":"PaymentRow","sourcePath":"components/finance/PaymentRow.jsx"},{"name":"ProgressBar","sourcePath":"components/finance/ProgressBar.jsx"},{"name":"StatCard","sourcePath":"components/finance/StatCard.jsx"},{"name":"TransactionRow","sourcePath":"components/finance/TransactionRow.jsx"},{"name":"Checkbox","sourcePath":"components/forms/Checkbox.jsx"},{"name":"Input","sourcePath":"components/forms/Input.jsx"},{"name":"MoneyInput","sourcePath":"components/forms/MoneyInput.jsx"},{"name":"SegmentedControl","sourcePath":"components/forms/SegmentedControl.jsx"},{"name":"Select","sourcePath":"components/forms/Select.jsx"},{"name":"Switch","sourcePath":"components/forms/Switch.jsx"},{"name":"NavItem","sourcePath":"components/navigation/NavItem.jsx"},{"name":"Tabs","sourcePath":"components/navigation/Tabs.jsx"}],"sourceHashes":{"components/charts/BarChart.jsx":"da8328439d5e","components/charts/DonutChart.jsx":"4561ec6a815d","components/charts/LineChart.jsx":"340b5775afdc","components/core/Badge.jsx":"f459461cf9b5","components/core/Button.jsx":"b37c69227a55","components/core/Card.jsx":"74cb428a3558","components/core/Icon.jsx":"2cad73b53b38","components/core/IconButton.jsx":"bb4086f3b5ff","components/feedback/Alert.jsx":"6909fdcdef65","components/feedback/Dialog.jsx":"65a98f7a0135","components/feedback/EmptyState.jsx":"03bc30a55295","components/feedback/Toast.jsx":"bab18c2484ba","components/feedback/Tooltip.jsx":"e0af54ba9a5a","components/finance/Amount.jsx":"fd5244bd5f0b","components/finance/CategoryIcon.jsx":"8c0ab7a6b221","components/finance/DayHeader.jsx":"61d1a12bff9d","components/finance/MonthSwitcher.jsx":"89608372cb36","components/finance/PaymentRow.jsx":"69d52be23edc","components/finance/ProgressBar.jsx":"ba427e8892e4","components/finance/StatCard.jsx":"f9c23ae84f65","components/finance/TransactionRow.jsx":"de2d328132a3","components/forms/Checkbox.jsx":"536e90257c0d","components/forms/Input.jsx":"44cba0c19381","components/forms/MoneyInput.jsx":"eba760bdb077","components/forms/SegmentedControl.jsx":"047bffc7fcf1","components/forms/Select.jsx":"70f135e24548","components/forms/Switch.jsx":"a1eec85124c3","components/navigation/NavItem.jsx":"4d97d607fcfd","components/navigation/Tabs.jsx":"7b3ed6dcb481","ui_kits/mobile/MobileApp.jsx":"c131ca7b7cc4","ui_kits/mobile/android-frame.jsx":"cbf1bf9e56aa","ui_kits/mobile/m-daily.jsx":"2e1af80eb1cc","ui_kits/mobile/m-monthly.jsx":"7f71d31b547a","ui_kits/mobile/m-passive.jsx":"27c7188bf4fa","ui_kits/mobile/m-screens.jsx":"fbcd5bc27dde","ui_kits/mobile/m-ui.jsx":"ac37cd4bae10","ui_kits/web/Analytics.jsx":"39d52b72bcf6","ui_kits/web/Daily.jsx":"964b086bbe50","ui_kits/web/Dashboard.jsx":"f7bcca1076a5","ui_kits/web/Deposits.jsx":"0068eddb46f3","ui_kits/web/Payments.jsx":"7ad4de4eb151","ui_kits/web/Shell.jsx":"c486a2783b77","ui_kits/web/data.js":"ffc85710c98d"},"inlinedExternals":[],"unexposedExports":[{"name":"formatMoney","sourcePath":"components/finance/Amount.jsx"}]} */

(() => {

const __ds_ns = (window.DesignSystem_429cd3 = window.DesignSystem_429cd3 || {});

const __ds_scope = {};

(__ds_ns.__errors = __ds_ns.__errors || []);

// components/charts/BarChart.jsx
try { (() => {
/** Grouped bars for month comparison. data: [{ label, values: [a, b] }], series: [{ name, color }]. */
function BarChart({
  data = [],
  series = [{
    name: "Доходы",
    color: "var(--teal-300)"
  }, {
    name: "Расходы",
    color: "var(--sand-700)"
  }],
  height = 180,
  activeIndex,
  legend = true
}) {
  const max = Math.max(1, ...data.flatMap(d => d.values));
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "flex-end",
      gap: 10,
      height,
      borderBottom: "1px solid var(--border-subtle)"
    }
  }, data.map((d, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      flex: 1,
      height: "100%",
      display: "flex",
      alignItems: "flex-end",
      justifyContent: "center",
      gap: 3,
      opacity: activeIndex == null || activeIndex === i ? 1 : 0.45
    }
  }, d.values.map((v, j) => /*#__PURE__*/React.createElement("div", {
    key: j,
    title: series[j] && series[j].name + ": " + v.toLocaleString("ru-RU"),
    style: {
      flex: 1,
      maxWidth: 18,
      height: v / max * 100 + "%",
      background: (series[j] || {}).color,
      borderRadius: "4px 4px 0 0",
      transition: "height var(--dur-slow) var(--ease-out)"
    }
  }))))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 10
    }
  }, data.map((d, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      flex: 1,
      textAlign: "center",
      fontSize: 12,
      color: activeIndex === i ? "var(--text-primary)" : "var(--text-tertiary)",
      fontWeight: activeIndex === i ? 600 : 400
    }
  }, d.label))), legend && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 16,
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, series.map(s => /*#__PURE__*/React.createElement("span", {
    key: s.name,
    style: {
      display: "inline-flex",
      alignItems: "center",
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      width: 10,
      height: 10,
      borderRadius: 3,
      background: s.color
    }
  }), s.name))));
}
Object.assign(__ds_scope, { BarChart });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/charts/BarChart.jsx", error: String((e && e.message) || e) }); }

// components/charts/DonutChart.jsx
try { (() => {
/** Category share donut. segments: [{ label, value, color }]. */
function DonutChart({
  segments = [],
  size = 180,
  thickness = 22,
  centerLabel,
  centerValue,
  gap = 2
}) {
  const total = segments.reduce((s, x) => s + x.value, 0) || 1;
  const r = (size - thickness) / 2;
  const C = 2 * Math.PI * r;
  let acc = 0;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: "relative",
      width: size,
      height: size,
      flex: "none"
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    viewBox: "0 0 " + size + " " + size,
    style: {
      transform: "rotate(-90deg)"
    }
  }, /*#__PURE__*/React.createElement("circle", {
    cx: size / 2,
    cy: size / 2,
    r: r,
    fill: "none",
    stroke: "var(--surface-sunken)",
    strokeWidth: thickness
  }), segments.map((s, i) => {
    const len = s.value / total * C;
    const el = /*#__PURE__*/React.createElement("circle", {
      key: i,
      cx: size / 2,
      cy: size / 2,
      r: r,
      fill: "none",
      stroke: s.color,
      strokeWidth: thickness,
      strokeDasharray: Math.max(len - gap, 0) + " " + C,
      strokeDashoffset: -acc
    });
    acc += len;
    return el;
  })), (centerLabel || centerValue) && /*#__PURE__*/React.createElement("div", {
    style: {
      position: "absolute",
      inset: 0,
      display: "flex",
      flexDirection: "column",
      alignItems: "center",
      justifyContent: "center",
      textAlign: "center",
      padding: thickness + 6
    }
  }, centerValue && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: size > 160 ? 22 : 17,
      fontWeight: 600,
      letterSpacing: "var(--ls-tight)",
      fontFeatureSettings: "var(--num-features)",
      lineHeight: 1.1
    }
  }, centerValue), centerLabel && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)",
      marginTop: 2
    }
  }, centerLabel)));
}
Object.assign(__ds_scope, { DonutChart });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/charts/DonutChart.jsx", error: String((e && e.message) || e) }); }

// components/charts/LineChart.jsx
try { (() => {
/** Single-series trend (balance, daily limit). points: number[]; optional dashed forecast tail. */
function LineChart({
  points = [],
  forecastFrom,
  height = 140,
  color = "var(--accent)",
  baseline,
  labels = []
}) {
  const W = 600,
    H = height,
    pad = 6;
  const min = Math.min(...points, baseline != null ? baseline : Infinity);
  const max = Math.max(...points, baseline != null ? baseline : -Infinity);
  const span = max - min || 1;
  const x = i => pad + i * (W - pad * 2) / Math.max(points.length - 1, 1);
  const y = v => pad + (1 - (v - min) / span) * (H - pad * 2);
  const path = (arr, off = 0) => arr.map((v, i) => (i ? "L" : "M") + x(i + off).toFixed(1) + " " + y(v).toFixed(1)).join(" ");
  const cut = forecastFrom != null ? forecastFrom : points.length;
  const solid = points.slice(0, cut + 1);
  const dash = forecastFrom != null ? points.slice(cut) : [];
  const area = path(solid) + " L" + x(solid.length - 1) + " " + H + " L" + x(0) + " " + H + " Z";
  return /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("svg", {
    viewBox: "0 0 " + W + " " + H,
    preserveAspectRatio: "none",
    style: {
      width: "100%",
      height,
      display: "block",
      overflow: "visible"
    }
  }, baseline != null && /*#__PURE__*/React.createElement("line", {
    x1: "0",
    x2: W,
    y1: y(baseline),
    y2: y(baseline),
    stroke: "var(--border-default)",
    strokeDasharray: "4 4",
    vectorEffect: "non-scaling-stroke"
  }), /*#__PURE__*/React.createElement("path", {
    d: area,
    fill: color,
    opacity: "0.1"
  }), /*#__PURE__*/React.createElement("path", {
    d: path(solid),
    fill: "none",
    stroke: color,
    strokeWidth: "2",
    strokeLinejoin: "round",
    vectorEffect: "non-scaling-stroke"
  }), dash.length > 1 && /*#__PURE__*/React.createElement("path", {
    d: path(dash, cut),
    fill: "none",
    stroke: color,
    strokeWidth: "2",
    strokeDasharray: "5 5",
    opacity: "0.6",
    vectorEffect: "non-scaling-stroke"
  })), labels.length > 0 && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "space-between",
      marginTop: 8,
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, labels.map((l, i) => /*#__PURE__*/React.createElement("span", {
    key: i
  }, l))));
}
Object.assign(__ds_scope, { LineChart });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/charts/LineChart.jsx", error: String((e && e.message) || e) }); }

// components/core/Badge.jsx
try { (() => {
const LABELS = {
  paid: "Оплачено",
  pending: "Ожидает оплаты",
  overdue: "Просрочено",
  planned: "Запланировано",
  partial: "Частично оплачено",
  moved: "Перенесено",
  cancelled: "Отменено",
  expected: "Ожидается"
};

/** Status pill. status picks the colour pair; children override the default Russian label. */
function Badge({
  status = "expected",
  dot = true,
  size = "md",
  children,
  style
}) {
  const key = LABELS[status] ? status : "expected";
  const sm = size === "sm";
  return /*#__PURE__*/React.createElement("span", {
    style: {
      display: "inline-flex",
      alignItems: "center",
      gap: 6,
      height: sm ? 20 : 24,
      padding: sm ? "0 8px" : "0 10px",
      borderRadius: "var(--radius-pill)",
      background: "var(--status-" + key + "-bg)",
      color: "var(--status-" + key + "-fg)",
      fontSize: sm ? 11 : 12,
      fontWeight: 500,
      lineHeight: 1,
      whiteSpace: "nowrap",
      ...style
    }
  }, dot && /*#__PURE__*/React.createElement("span", {
    style: {
      width: 6,
      height: 6,
      borderRadius: "50%",
      background: "currentColor",
      flex: "none"
    }
  }), children || LABELS[key]);
}
Object.assign(__ds_scope, { Badge });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/core/Badge.jsx", error: String((e && e.message) || e) }); }

// components/core/Card.jsx
try { (() => {
const VARIANTS = {
  default: {
    bg: "var(--surface-card)",
    bd: "var(--border-subtle)",
    sh: "var(--shadow-sm)"
  },
  sunken: {
    bg: "var(--surface-sunken)",
    bd: "transparent",
    sh: "none"
  },
  outline: {
    bg: "transparent",
    bd: "var(--border-default)",
    sh: "none"
  },
  accent: {
    bg: "var(--accent)",
    bd: "transparent",
    sh: "none",
    fg: "var(--text-on-accent)"
  }
};
function Card({
  variant = "default",
  padding = 20,
  title,
  subtitle,
  action,
  interactive = false,
  onClick,
  children,
  style
}) {
  const [hover, setHover] = React.useState(false);
  const v = VARIANTS[variant] || VARIANTS.default;
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClick,
    onMouseEnter: interactive ? () => setHover(true) : undefined,
    onMouseLeave: interactive ? () => setHover(false) : undefined,
    style: {
      background: v.bg,
      color: v.fg,
      border: "1px solid " + v.bd,
      borderRadius: "var(--radius-lg)",
      boxShadow: interactive && hover ? "var(--shadow-md)" : v.sh,
      padding,
      cursor: interactive ? "pointer" : undefined,
      minWidth: 0,
      transition: "box-shadow var(--dur-base) var(--ease-out)",
      ...style
    }
  }, (title || action) && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "flex-start",
      justifyContent: "space-between",
      gap: 12,
      marginBottom: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      minWidth: 0
    }
  }, title && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: "var(--fs-h3)",
      lineHeight: "var(--lh-h3)",
      fontWeight: 600
    }
  }, title), subtitle && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      color: v.fg ? "inherit" : "var(--text-secondary)",
      opacity: v.fg ? 0.8 : 1,
      marginTop: 2
    }
  }, subtitle)), action), children);
}
Object.assign(__ds_scope, { Card });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/core/Card.jsx", error: String((e && e.message) || e) }); }

// components/core/Icon.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const ICON_BASE = "https://unpkg.com/lucide-static@0.460.0/icons/";

/** Lucide outline icon rendered as a CSS mask so it inherits currentColor. */
function Icon({
  name,
  size = 20,
  color,
  label,
  style,
  ...rest
}) {
  const url = "url(" + ICON_BASE + name + ".svg)";
  return /*#__PURE__*/React.createElement("span", _extends({
    role: label ? "img" : undefined,
    "aria-label": label,
    "aria-hidden": label ? undefined : true,
    style: {
      display: "inline-block",
      flex: "none",
      width: size,
      height: size,
      backgroundColor: color || "currentColor",
      WebkitMask: url + " center/contain no-repeat",
      mask: url + " center/contain no-repeat",
      ...style
    }
  }, rest));
}
Object.assign(__ds_scope, { Icon });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/core/Icon.jsx", error: String((e && e.message) || e) }); }

// components/core/Button.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const VARIANTS = {
  primary: {
    bg: "var(--accent)",
    h: "var(--accent-hover)",
    p: "var(--accent-press)",
    fg: "var(--text-on-accent)",
    bd: "transparent"
  },
  secondary: {
    bg: "var(--surface-card)",
    h: "var(--surface-hover)",
    p: "var(--surface-press)",
    fg: "var(--text-primary)",
    bd: "var(--border-default)"
  },
  soft: {
    bg: "var(--accent-soft)",
    h: "var(--accent-soft-hover)",
    p: "var(--accent-soft-hover)",
    fg: "var(--accent-soft-text)",
    bd: "transparent"
  },
  ghost: {
    bg: "transparent",
    h: "var(--surface-hover)",
    p: "var(--surface-press)",
    fg: "var(--text-primary)",
    bd: "transparent"
  },
  danger: {
    bg: "var(--danger)",
    h: "var(--danger-hover)",
    p: "var(--danger-hover)",
    fg: "#fff",
    bd: "transparent"
  }
};
const SIZES = {
  sm: {
    h: 32,
    px: 12,
    fs: 13,
    ic: 16,
    gap: 6
  },
  md: {
    h: 40,
    px: 16,
    fs: 15,
    ic: 18,
    gap: 8
  },
  lg: {
    h: 48,
    px: 20,
    fs: 16,
    ic: 20,
    gap: 8
  }
};
function Button({
  variant = "primary",
  size = "md",
  icon,
  iconRight,
  fullWidth = false,
  disabled = false,
  type = "button",
  children,
  style,
  ...rest
}) {
  const [hover, setHover] = React.useState(false);
  const [press, setPress] = React.useState(false);
  const v = VARIANTS[variant] || VARIANTS.primary;
  const s = SIZES[size] || SIZES.md;
  return /*#__PURE__*/React.createElement("button", _extends({
    type: type,
    disabled: disabled,
    onMouseEnter: () => setHover(true),
    onMouseLeave: () => {
      setHover(false);
      setPress(false);
    },
    onMouseDown: () => setPress(true),
    onMouseUp: () => setPress(false),
    style: {
      display: fullWidth ? "flex" : "inline-flex",
      width: fullWidth ? "100%" : undefined,
      alignItems: "center",
      justifyContent: "center",
      gap: s.gap,
      height: s.h,
      padding: "0 " + s.px + "px",
      borderRadius: "var(--radius-sm)",
      border: "1px solid " + v.bd,
      background: disabled ? v.bg : press ? v.p : hover ? v.h : v.bg,
      color: v.fg,
      fontFamily: "var(--font-sans)",
      fontSize: s.fs,
      fontWeight: 500,
      lineHeight: 1,
      whiteSpace: "nowrap",
      cursor: disabled ? "not-allowed" : "pointer",
      opacity: disabled ? 0.45 : 1,
      transform: press && !disabled ? "scale(0.98)" : "none",
      transition: "background var(--dur-fast) var(--ease-out), transform var(--dur-fast) var(--ease-out)",
      ...style
    }
  }, rest), icon && /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: s.ic
  }), children, iconRight && /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: iconRight,
    size: s.ic
  }));
}
Object.assign(__ds_scope, { Button });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/core/Button.jsx", error: String((e && e.message) || e) }); }

// components/core/IconButton.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
const VARIANTS = {
  ghost: {
    bg: "transparent",
    h: "var(--surface-hover)",
    fg: "var(--text-secondary)",
    bd: "transparent"
  },
  secondary: {
    bg: "var(--surface-card)",
    h: "var(--surface-hover)",
    fg: "var(--text-primary)",
    bd: "var(--border-default)"
  },
  soft: {
    bg: "var(--accent-soft)",
    h: "var(--accent-soft-hover)",
    fg: "var(--accent-soft-text)",
    bd: "transparent"
  },
  primary: {
    bg: "var(--accent)",
    h: "var(--accent-hover)",
    fg: "var(--text-on-accent)",
    bd: "transparent"
  }
};
const SIZES = {
  sm: [32, 16],
  md: [40, 20],
  lg: [48, 22]
};
function IconButton({
  icon,
  label,
  variant = "ghost",
  size = "md",
  round = false,
  disabled = false,
  style,
  ...rest
}) {
  const [hover, setHover] = React.useState(false);
  const v = VARIANTS[variant] || VARIANTS.ghost;
  const [box, ic] = SIZES[size] || SIZES.md;
  return /*#__PURE__*/React.createElement("button", _extends({
    type: "button",
    "aria-label": label,
    title: label,
    disabled: disabled,
    onMouseEnter: () => setHover(true),
    onMouseLeave: () => setHover(false),
    style: {
      width: box,
      height: box,
      flex: "none",
      display: "inline-flex",
      alignItems: "center",
      justifyContent: "center",
      borderRadius: round ? "var(--radius-pill)" : "var(--radius-sm)",
      border: "1px solid " + v.bd,
      background: hover && !disabled ? v.h : v.bg,
      color: v.fg,
      padding: 0,
      cursor: disabled ? "not-allowed" : "pointer",
      opacity: disabled ? 0.45 : 1,
      transition: "background var(--dur-fast) var(--ease-out)",
      ...style
    }
  }, rest), /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: ic
  }));
}
Object.assign(__ds_scope, { IconButton });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/core/IconButton.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Alert.jsx
try { (() => {
const TONES = {
  danger: {
    bg: "var(--danger-soft)",
    fg: "var(--status-overdue-fg)",
    icon: "circle-alert"
  },
  warning: {
    bg: "var(--warning-soft)",
    fg: "var(--status-pending-fg)",
    icon: "triangle-alert"
  },
  info: {
    bg: "var(--info-soft)",
    fg: "var(--status-planned-fg)",
    icon: "info"
  },
  success: {
    bg: "var(--success-soft)",
    fg: "var(--status-paid-fg)",
    icon: "circle-check"
  }
};

/** Inline banner: deficit, overdue payments, over-allocated deposit income. */
function Alert({
  tone = "warning",
  title,
  children,
  action,
  icon
}) {
  const t = TONES[tone] || TONES.warning;
  return /*#__PURE__*/React.createElement("div", {
    role: "alert",
    style: {
      display: "flex",
      alignItems: "flex-start",
      gap: 12,
      padding: "12px 14px",
      borderRadius: "var(--radius-md)",
      background: t.bg,
      color: t.fg
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon || t.icon,
    size: 20,
    style: {
      marginTop: 1
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0,
      fontSize: 14,
      lineHeight: "20px",
      fontFeatureSettings: "var(--num-features)"
    }
  }, title && /*#__PURE__*/React.createElement("div", {
    style: {
      fontWeight: 600
    }
  }, title), children && /*#__PURE__*/React.createElement("div", {
    style: {
      color: "var(--text-primary)",
      opacity: 0.85
    }
  }, children)), action);
}
Object.assign(__ds_scope, { Alert });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Alert.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Dialog.jsx
try { (() => {
/** Modal dialog / confirmation. inline renders without overlay (for docs and sheets). */
function Dialog({
  open = true,
  onClose,
  title,
  description,
  children,
  actions,
  width = 440,
  inline = false
}) {
  if (!open) return null;
  const panel = /*#__PURE__*/React.createElement("div", {
    role: "dialog",
    "aria-modal": !inline,
    onClick: e => e.stopPropagation(),
    style: {
      width: "100%",
      maxWidth: width,
      background: "var(--surface-card)",
      borderRadius: "var(--radius-xl)",
      boxShadow: inline ? "var(--shadow-md)" : "var(--shadow-lg)",
      border: "1px solid var(--border-subtle)",
      padding: 24,
      display: "flex",
      flexDirection: "column",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "flex-start",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, title && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: "var(--fs-h2)",
      lineHeight: "var(--lh-h2)",
      fontWeight: 600,
      letterSpacing: "var(--ls-tight)"
    }
  }, title), description && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      lineHeight: "22px",
      color: "var(--text-secondary)",
      marginTop: 6,
      textWrap: "pretty"
    }
  }, description)), onClose && /*#__PURE__*/React.createElement(__ds_scope.IconButton, {
    icon: "x",
    label: "\u0417\u0430\u043A\u0440\u044B\u0442\u044C",
    size: "sm",
    onClick: onClose
  })), children, actions && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "flex-end",
      gap: 8,
      flexWrap: "wrap"
    }
  }, actions));
  if (inline) return panel;
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClose,
    style: {
      position: "fixed",
      inset: 0,
      zIndex: 100,
      background: "var(--surface-overlay)",
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      padding: 16
    }
  }, panel);
}
Object.assign(__ds_scope, { Dialog });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Dialog.jsx", error: String((e && e.message) || e) }); }

// components/feedback/EmptyState.jsx
try { (() => {
function EmptyState({
  icon = "inbox",
  title,
  text,
  action,
  compact = false
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      alignItems: "center",
      textAlign: "center",
      gap: 12,
      padding: compact ? "24px 16px" : "48px 24px"
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      width: compact ? 44 : 56,
      height: compact ? 44 : 56,
      borderRadius: "var(--radius-lg)",
      background: "var(--surface-sunken)",
      color: "var(--text-tertiary)",
      display: "flex",
      alignItems: "center",
      justifyContent: "center"
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: compact ? 22 : 26
  })), title && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 17,
      lineHeight: "24px",
      fontWeight: 600
    }
  }, title), text && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 14,
      lineHeight: "20px",
      color: "var(--text-secondary)",
      maxWidth: 360,
      textWrap: "pretty"
    }
  }, text), action && /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 4
    }
  }, action));
}
Object.assign(__ds_scope, { EmptyState });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/EmptyState.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Toast.jsx
try { (() => {
/** Short confirmation after an action, usually with «Отменить». Inverse surface. */
function Toast({
  message,
  icon = "check",
  actionLabel,
  onAction,
  tone = "default"
}) {
  const ic = tone === "danger" ? "var(--red-100)" : "var(--teal-200)";
  return /*#__PURE__*/React.createElement("div", {
    role: "status",
    style: {
      display: "inline-flex",
      alignItems: "center",
      gap: 12,
      minHeight: 48,
      padding: "10px 10px 10px 16px",
      borderRadius: "var(--radius-md)",
      background: "var(--surface-inverse)",
      color: "var(--text-inverse)",
      boxShadow: "var(--shadow-lg)",
      fontSize: 14,
      lineHeight: "20px",
      maxWidth: 480
    }
  }, icon && /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: 18,
    color: ic
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      fontFeatureSettings: "var(--num-features)"
    }
  }, message), actionLabel && /*#__PURE__*/React.createElement("button", {
    type: "button",
    onClick: onAction,
    style: {
      border: 0,
      background: "transparent",
      color: ic,
      fontWeight: 600,
      fontSize: 14,
      cursor: "pointer",
      padding: "6px 8px",
      borderRadius: 6
    }
  }, actionLabel));
}
Object.assign(__ds_scope, { Toast });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Toast.jsx", error: String((e && e.message) || e) }); }

// components/feedback/Tooltip.jsx
try { (() => {
/** Hover/focus hint for formulas and abbreviations. */
function Tooltip({
  content,
  children,
  placement = "top",
  forceOpen = false
}) {
  const [open, setOpen] = React.useState(false);
  const show = open || forceOpen;
  const top = placement === "top";
  return /*#__PURE__*/React.createElement("span", {
    style: {
      position: "relative",
      display: "inline-flex"
    },
    onMouseEnter: () => setOpen(true),
    onMouseLeave: () => setOpen(false),
    onFocus: () => setOpen(true),
    onBlur: () => setOpen(false)
  }, children, show && /*#__PURE__*/React.createElement("span", {
    role: "tooltip",
    style: {
      position: "absolute",
      left: "50%",
      transform: "translateX(-50%)",
      [top ? "bottom" : "top"]: "calc(100% + 8px)",
      zIndex: 50,
      width: "max-content",
      maxWidth: 260,
      padding: "8px 10px",
      borderRadius: 8,
      background: "var(--surface-inverse)",
      color: "var(--text-inverse)",
      fontSize: 12,
      lineHeight: "16px",
      boxShadow: "var(--shadow-md)",
      pointerEvents: "none",
      fontFeatureSettings: "var(--num-features)",
      textAlign: "left"
    }
  }, content));
}
Object.assign(__ds_scope, { Tooltip });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/feedback/Tooltip.jsx", error: String((e && e.message) || e) }); }

// components/finance/Amount.jsx
try { (() => {
/** Format a number the ru-RU way: narrow-nbsp thousands, comma decimals, U+2212 minus. */
function formatMoney(value, {
  cents = true,
  sign = "auto"
} = {}) {
  const n = Number(value) || 0;
  const abs = Math.abs(n).toLocaleString("ru-RU", {
    minimumFractionDigits: cents ? 2 : 0,
    maximumFractionDigits: cents ? 2 : 0
  });
  const pre = n < 0 ? "\u2212" : sign === "always" && n > 0 ? "+" : "";
  return pre + abs;
}

/** Capitalised alias so formatMoney is reachable on the DS namespace. */
const FormatMoney = formatMoney;
const TONES = {
  default: "var(--text-primary)",
  income: "var(--money-income)",
  expense: "var(--money-expense)",
  deficit: "var(--money-deficit)",
  forecast: "var(--money-forecast)",
  muted: "var(--text-secondary)",
  inherit: "inherit"
};
const SIZES = {
  xs: 13,
  sm: 15,
  md: 17,
  lg: 28,
  xl: 44
};
function Amount({
  value = 0,
  currency = "BYN",
  tone = "default",
  size = "md",
  sign,
  cents = true,
  approx = false,
  strike = false,
  showCurrency = true,
  weight,
  style
}) {
  const fs = SIZES[size] || size;
  const big = fs >= 28;
  const resolvedSign = sign || (tone === "income" ? "always" : "auto");
  return /*#__PURE__*/React.createElement("span", {
    style: {
      display: "inline-flex",
      alignItems: "baseline",
      gap: "0.25em",
      whiteSpace: "nowrap",
      fontSize: fs,
      lineHeight: 1.15,
      fontWeight: weight || (big ? 600 : fs >= 15 ? 600 : 500),
      letterSpacing: big ? "var(--ls-display)" : fs >= 17 ? "var(--ls-tight)" : 0,
      color: TONES[tone] || TONES.default,
      fontFeatureSettings: "var(--num-features)",
      textDecoration: strike ? "line-through" : "none",
      ...style
    }
  }, /*#__PURE__*/React.createElement("span", null, approx ? "≈\u2009" : "", formatMoney(value, {
    cents,
    sign: resolvedSign
  })), showCurrency && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: big ? "0.55em" : "0.8em",
      fontWeight: 500,
      color: tone === "default" || tone === "expense" ? "var(--text-tertiary)" : "inherit",
      opacity: tone === "default" || tone === "expense" ? 1 : 0.8,
      letterSpacing: 0
    }
  }, currency));
}
Object.assign(__ds_scope, { formatMoney, FormatMoney, Amount });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/Amount.jsx", error: String((e && e.message) || e) }); }

// components/finance/CategoryIcon.jsx
try { (() => {
/** Default categories from the spec: icon (Lucide) + palette slot. */
const CATEGORY_PRESETS = {
  "Ипотека": {
    icon: "house",
    color: "var(--cat-1)"
  },
  "Продукты": {
    icon: "shopping-basket",
    color: "var(--cat-5)"
  },
  "ЖКХ": {
    icon: "plug-zap",
    color: "var(--cat-7)"
  },
  "Ремонт": {
    icon: "hammer",
    color: "var(--cat-9)"
  },
  "Одежда": {
    icon: "shirt",
    color: "var(--cat-6)"
  },
  "Здоровье": {
    icon: "heart-pulse",
    color: "var(--cat-4)"
  },
  "Бытовая химия": {
    icon: "spray-can",
    color: "var(--cat-8)"
  },
  "Образование": {
    icon: "graduation-cap",
    color: "var(--cat-3)"
  },
  "Автомобиль": {
    icon: "car",
    color: "var(--cat-10)"
  },
  "Спорт": {
    icon: "dumbbell",
    color: "var(--cat-2)"
  },
  "Лекарства": {
    icon: "pill",
    color: "var(--cat-11)"
  },
  "Кафе и рестораны": {
    icon: "utensils",
    color: "var(--cat-2)"
  },
  "Транспорт": {
    icon: "bus",
    color: "var(--cat-3)"
  },
  "Подарки": {
    icon: "gift",
    color: "var(--cat-4)"
  },
  "Развлечения": {
    icon: "ticket",
    color: "var(--cat-6)"
  },
  "Путешествия": {
    icon: "plane",
    color: "var(--cat-8)"
  },
  "Гаджеты": {
    icon: "smartphone",
    color: "var(--cat-10)"
  },
  "Праздники": {
    icon: "party-popper",
    color: "var(--cat-7)"
  },
  "Сад и огород": {
    icon: "sprout",
    color: "var(--cat-5)"
  },
  "Деревня": {
    icon: "trees",
    color: "var(--cat-12)"
  },
  "Прочее": {
    icon: "circle-ellipsis",
    color: "var(--cat-10)"
  },
  "Доход": {
    icon: "arrow-down-left",
    color: "var(--green-500)"
  },
  "Депозит": {
    icon: "landmark",
    color: "var(--cat-1)"
  }
};
function CategoryIcon({
  category,
  icon,
  color,
  size = 36
}) {
  const p = CATEGORY_PRESETS[category] || CATEGORY_PRESETS["Прочее"];
  const c = color || p.color;
  return /*#__PURE__*/React.createElement("span", {
    title: category,
    style: {
      width: size,
      height: size,
      flex: "none",
      borderRadius: Math.round(size * 0.28),
      display: "inline-flex",
      alignItems: "center",
      justifyContent: "center",
      color: c,
      background: "color-mix(in srgb, " + c + " 14%, transparent)"
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon || p.icon,
    size: Math.round(size * 0.52)
  }));
}
Object.assign(__ds_scope, { CATEGORY_PRESETS, CategoryIcon });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/CategoryIcon.jsx", error: String((e && e.message) || e) }); }

// components/finance/DayHeader.jsx
try { (() => {
/** Sticky day separator for the everyday list: «Сегодня, 12 марта» + day total. */
function DayHeader({
  label,
  total,
  currency = "BYN",
  sticky = false
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "space-between",
      alignItems: "center",
      gap: 12,
      padding: "14px 16px 6px",
      position: sticky ? "sticky" : "static",
      top: 0,
      background: sticky ? "var(--surface-card)" : "transparent",
      zIndex: 1
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      lineHeight: "16px",
      fontWeight: 600,
      letterSpacing: "var(--ls-caps)",
      textTransform: "uppercase",
      color: "var(--text-tertiary)"
    }
  }, label), total != null && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      fontWeight: 600,
      color: "var(--text-secondary)",
      fontFeatureSettings: "var(--num-features)"
    }
  }, __ds_scope.formatMoney(total), " ", currency));
}
Object.assign(__ds_scope, { DayHeader });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/DayHeader.jsx", error: String((e && e.message) || e) }); }

// components/finance/MonthSwitcher.jsx
try { (() => {
const MONTHS_RU = ["Январь", "Февраль", "Март", "Апрель", "Май", "Июнь", "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"];

/** ‹ Март 2026 › with a month-grid popover. value = { year, month } (month 0–11). */
function MonthSwitcher({
  value,
  onChange,
  size = "md"
}) {
  const now = new Date();
  const v = value || {
    year: now.getFullYear(),
    month: now.getMonth()
  };
  const [open, setOpen] = React.useState(false);
  const [year, setYear] = React.useState(v.year);
  const shift = d => {
    const m = v.month + d;
    onChange && onChange({
      year: v.year + Math.floor(m / 12),
      month: (m % 12 + 12) % 12
    });
  };
  const sm = size === "sm";
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: "relative",
      display: "inline-flex",
      alignItems: "center",
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.IconButton, {
    icon: "chevron-left",
    label: "\u041F\u0440\u0435\u0434\u044B\u0434\u0443\u0449\u0438\u0439 \u043C\u0435\u0441\u044F\u0446",
    size: sm ? "sm" : "md",
    onClick: () => shift(-1)
  }), /*#__PURE__*/React.createElement("button", {
    type: "button",
    onClick: () => {
      setYear(v.year);
      setOpen(!open);
    },
    style: {
      minWidth: sm ? 120 : 148,
      height: sm ? 32 : 40,
      padding: "0 12px",
      border: 0,
      borderRadius: "var(--radius-sm)",
      background: open ? "var(--surface-hover)" : "transparent",
      cursor: "pointer",
      fontSize: sm ? 15 : 17,
      fontWeight: 600,
      color: "var(--text-primary)",
      letterSpacing: "var(--ls-tight)"
    }
  }, MONTHS_RU[v.month], " ", v.year), /*#__PURE__*/React.createElement(__ds_scope.IconButton, {
    icon: "chevron-right",
    label: "\u0421\u043B\u0435\u0434\u0443\u044E\u0449\u0438\u0439 \u043C\u0435\u0441\u044F\u0446",
    size: sm ? "sm" : "md",
    onClick: () => shift(1)
  }), open && /*#__PURE__*/React.createElement("div", {
    style: {
      position: "absolute",
      top: "calc(100% + 6px)",
      left: "50%",
      transform: "translateX(-50%)",
      width: 264,
      padding: 12,
      zIndex: 20,
      background: "var(--surface-card)",
      border: "1px solid var(--border-subtle)",
      borderRadius: "var(--radius-md)",
      boxShadow: "var(--shadow-lg)"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      justifyContent: "space-between",
      marginBottom: 8
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.IconButton, {
    icon: "chevron-left",
    label: "\u041F\u0440\u0435\u0434\u044B\u0434\u0443\u0449\u0438\u0439 \u0433\u043E\u0434",
    size: "sm",
    onClick: () => setYear(year - 1)
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      fontWeight: 600,
      fontFeatureSettings: "var(--num-features)"
    }
  }, year), /*#__PURE__*/React.createElement(__ds_scope.IconButton, {
    icon: "chevron-right",
    label: "\u0421\u043B\u0435\u0434\u0443\u044E\u0449\u0438\u0439 \u0433\u043E\u0434",
    size: "sm",
    onClick: () => setYear(year + 1)
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(3,1fr)",
      gap: 4
    }
  }, MONTHS_RU.map((m, i) => {
    const on = i === v.month && year === v.year;
    const cur = i === now.getMonth() && year === now.getFullYear();
    return /*#__PURE__*/React.createElement("button", {
      key: m,
      type: "button",
      onClick: () => {
        onChange && onChange({
          year,
          month: i
        });
        setOpen(false);
      },
      style: {
        height: 36,
        border: cur && !on ? "1px solid var(--accent)" : "1px solid transparent",
        borderRadius: 8,
        cursor: "pointer",
        fontSize: 13,
        fontWeight: on ? 600 : 500,
        background: on ? "var(--accent)" : "transparent",
        color: on ? "var(--text-on-accent)" : "var(--text-primary)"
      }
    }, m.slice(0, 3));
  }))));
}
Object.assign(__ds_scope, { MONTHS_RU, MonthSwitcher });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/MonthSwitcher.jsx", error: String((e && e.message) || e) }); }

// components/finance/PaymentRow.jsx
try { (() => {
/** Compact row for regular / planned / utility payments: name, due date, plan vs fact, status. */
function PaymentRow({
  title,
  category,
  meta,
  dueDate,
  amount,
  factAmount,
  currency = "BYN",
  status = "pending",
  source,
  onClick,
  action,
  divider = true
}) {
  const [hover, setHover] = React.useState(false);
  const paid = status === "paid";
  const showFact = factAmount != null && factAmount !== amount;
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClick,
    onMouseEnter: () => setHover(true),
    onMouseLeave: () => setHover(false),
    style: {
      display: "flex",
      alignItems: "center",
      gap: 12,
      minHeight: "var(--row-h)",
      padding: "10px 16px",
      cursor: onClick ? "pointer" : undefined,
      background: hover && onClick ? "var(--surface-hover)" : "transparent",
      borderBottom: divider ? "1px solid var(--border-subtle)" : "none",
      transition: "background var(--dur-fast)"
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.CategoryIcon, {
    category: category,
    size: 36
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      lineHeight: "20px",
      fontWeight: 500,
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis",
      color: status === "cancelled" ? "var(--text-tertiary)" : undefined,
      textDecoration: status === "cancelled" ? "line-through" : "none"
    }
  }, title), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 6,
      fontSize: 13,
      lineHeight: "18px",
      color: status === "overdue" ? "var(--status-overdue-fg)" : "var(--text-tertiary)",
      flexWrap: "wrap"
    }
  }, dueDate && /*#__PURE__*/React.createElement("span", null, dueDate), meta && /*#__PURE__*/React.createElement("span", null, dueDate ? "· " : "", meta), source && /*#__PURE__*/React.createElement("span", {
    style: {
      display: "inline-flex",
      alignItems: "center",
      gap: 4,
      color: "var(--accent-soft-text)"
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: "landmark",
    size: 12
  }), source))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      alignItems: "flex-end",
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Amount, {
    value: showFact ? factAmount : amount,
    currency: currency,
    size: "sm",
    tone: paid ? "muted" : "default"
  }), showFact && /*#__PURE__*/React.createElement(__ds_scope.Amount, {
    value: amount,
    currency: currency,
    size: "xs",
    tone: "forecast",
    strike: true
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 132,
      display: "flex",
      justifyContent: "flex-end",
      flex: "none"
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Badge, {
    status: status,
    size: "sm"
  })), action);
}
Object.assign(__ds_scope, { PaymentRow });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/PaymentRow.jsx", error: String((e && e.message) || e) }); }

// components/finance/ProgressBar.jsx
try { (() => {
/** Budget execution bar. value = spent, reserved = committed-but-unpaid (lighter), max = plan/limit. */
function ProgressBar({
  value = 0,
  reserved = 0,
  max = 100,
  tone = "auto",
  height = 8,
  label,
  showPercent = false
}) {
  const pct = max > 0 ? value / max * 100 : 0;
  const rPct = max > 0 ? reserved / max * 100 : 0;
  const t = tone !== "auto" ? tone : pct > 100 ? "danger" : pct + rPct > 90 ? "warning" : "accent";
  const color = {
    accent: "var(--accent)",
    warning: "var(--warning)",
    danger: "var(--danger)",
    success: "var(--success)",
    neutral: "var(--text-tertiary)"
  }[t] || t;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 6,
      minWidth: 0
    }
  }, (label || showPercent) && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "space-between",
      gap: 8,
      fontSize: 12,
      color: "var(--text-secondary)",
      fontFeatureSettings: "var(--num-features)"
    }
  }, /*#__PURE__*/React.createElement("span", null, label), showPercent && /*#__PURE__*/React.createElement("span", {
    style: {
      color: t === "danger" ? "var(--danger)" : undefined,
      fontWeight: 500
    }
  }, Math.round(pct), "%")), /*#__PURE__*/React.createElement("div", {
    style: {
      height,
      borderRadius: 999,
      background: "var(--surface-sunken)",
      overflow: "hidden",
      display: "flex"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: Math.min(pct, 100) + "%",
      background: color,
      borderRadius: 999,
      transition: "width var(--dur-slow) var(--ease-out)"
    }
  }), rPct > 0 && pct < 100 && /*#__PURE__*/React.createElement("div", {
    style: {
      width: Math.min(rPct, 100 - pct) + "%",
      background: color,
      opacity: 0.3,
      marginLeft: 2,
      borderRadius: 999
    }
  })));
}
Object.assign(__ds_scope, { ProgressBar });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/ProgressBar.jsx", error: String((e && e.message) || e) }); }

// components/finance/StatCard.jsx
try { (() => {
/** Headline metric: label, big amount, caption. variant="hero" for the daily-limit card. */
function StatCard({
  label,
  value,
  currency = "BYN",
  tone = "default",
  caption,
  icon,
  variant = "default",
  size,
  children,
  style
}) {
  const hero = variant === "hero";
  return /*#__PURE__*/React.createElement("div", {
    style: {
      background: hero ? "var(--accent)" : "var(--surface-card)",
      color: hero ? "var(--text-on-accent)" : "var(--text-primary)",
      border: hero ? "1px solid transparent" : "1px solid var(--border-subtle)",
      boxShadow: hero ? "none" : "var(--shadow-sm)",
      borderRadius: "var(--radius-lg)",
      padding: hero ? 24 : 20,
      display: "flex",
      flexDirection: "column",
      gap: 6,
      minWidth: 0,
      ...style
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8,
      fontSize: 13,
      lineHeight: "18px",
      color: hero ? "inherit" : "var(--text-secondary)",
      opacity: hero ? 0.85 : 1
    }
  }, icon && /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: 16
  }), label), /*#__PURE__*/React.createElement(__ds_scope.Amount, {
    value: value,
    currency: currency,
    tone: hero ? "inherit" : tone,
    size: size || (hero ? "xl" : "lg")
  }), caption && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      color: hero ? "inherit" : "var(--text-tertiary)",
      opacity: hero ? 0.85 : 1
    }
  }, caption), children);
}
Object.assign(__ds_scope, { StatCard });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/StatCard.jsx", error: String((e && e.message) || e) }); }

// components/finance/TransactionRow.jsx
try { (() => {
/** Everyday expense / income line inside a day group. original = foreign-currency source. */
function TransactionRow({
  title,
  category,
  article,
  amount,
  currency = "BYN",
  income = false,
  original,
  time,
  onClick,
  divider = true
}) {
  const [hover, setHover] = React.useState(false);
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClick,
    onMouseEnter: () => setHover(true),
    onMouseLeave: () => setHover(false),
    style: {
      display: "flex",
      alignItems: "center",
      gap: 12,
      minHeight: 60,
      padding: "10px 16px",
      cursor: onClick ? "pointer" : undefined,
      background: hover && onClick ? "var(--surface-hover)" : "transparent",
      borderBottom: divider ? "1px solid var(--border-subtle)" : "none"
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.CategoryIcon, {
    category: income ? "Доход" : category,
    size: 40
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      lineHeight: "20px",
      fontWeight: 500,
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, title || category), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      color: "var(--text-tertiary)",
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, [income ? "Доход" : category, article, time].filter(Boolean).join(" · "))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      alignItems: "flex-end",
      gap: 2
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Amount, {
    value: amount,
    currency: currency,
    size: "sm",
    tone: income ? "income" : "default"
  }), original && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)",
      fontFeatureSettings: "var(--num-features)",
      whiteSpace: "nowrap"
    }
  }, __ds_scope.formatMoney(original.amount), " ", original.currency, " \xD7 ", String(original.rate).replace(".", ","))));
}
Object.assign(__ds_scope, { TransactionRow });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/finance/TransactionRow.jsx", error: String((e && e.message) || e) }); }

// components/forms/Checkbox.jsx
try { (() => {
function Checkbox({
  checked = false,
  onChange,
  label,
  description,
  disabled = false
}) {
  return /*#__PURE__*/React.createElement("label", {
    style: {
      display: "inline-flex",
      alignItems: "flex-start",
      gap: 10,
      cursor: disabled ? "not-allowed" : "pointer",
      opacity: disabled ? 0.5 : 1
    }
  }, /*#__PURE__*/React.createElement("input", {
    type: "checkbox",
    checked: checked,
    disabled: disabled,
    onChange: e => onChange && onChange(e.target.checked),
    style: {
      position: "absolute",
      opacity: 0,
      width: 0,
      height: 0
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      width: 20,
      height: 20,
      flex: "none",
      marginTop: 1,
      borderRadius: 6,
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      background: checked ? "var(--accent)" : "var(--surface-card)",
      border: "1.5px solid " + (checked ? "var(--accent)" : "var(--border-strong)"),
      color: "var(--text-on-accent)",
      transition: "background var(--dur-fast)"
    }
  }, checked && /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: "check",
    size: 14
  })), (label || description) && /*#__PURE__*/React.createElement("span", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 2
    }
  }, label && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 15,
      lineHeight: "22px"
    }
  }, label), description && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      color: "var(--text-tertiary)"
    }
  }, description)));
}
Object.assign(__ds_scope, { Checkbox });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Checkbox.jsx", error: String((e && e.message) || e) }); }

// components/forms/Input.jsx
try { (() => {
function _extends() { return _extends = Object.assign ? Object.assign.bind() : function (n) { for (var e = 1; e < arguments.length; e++) { var t = arguments[e]; for (var r in t) ({}).hasOwnProperty.call(t, r) && (n[r] = t[r]); } return n; }, _extends.apply(null, arguments); }
function Field({
  label,
  hint,
  error,
  children
}) {
  return /*#__PURE__*/React.createElement("label", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 6,
      minWidth: 0
    }
  }, label && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      fontWeight: 500,
      color: "var(--text-secondary)"
    }
  }, label), children, (error || hint) && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      lineHeight: "16px",
      color: error ? "var(--danger)" : "var(--text-tertiary)"
    }
  }, error || hint));
}
function Input({
  label,
  hint,
  error,
  icon,
  suffix,
  size = "md",
  disabled = false,
  style,
  ...rest
}) {
  const [focus, setFocus] = React.useState(false);
  const h = size === "sm" ? 32 : size === "lg" ? 48 : 40;
  return /*#__PURE__*/React.createElement(Field, {
    label: label,
    hint: hint,
    error: error
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8,
      height: h,
      padding: "0 12px",
      borderRadius: "var(--radius-sm)",
      background: disabled ? "var(--surface-sunken)" : "var(--surface-card)",
      border: "1px solid " + (error ? "var(--danger)" : focus ? "var(--accent)" : "var(--border-default)"),
      boxShadow: focus ? "var(--focus-ring)" : "none",
      color: "var(--text-tertiary)",
      transition: "border-color var(--dur-fast), box-shadow var(--dur-fast)",
      ...style
    }
  }, icon && /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: 18
  }), /*#__PURE__*/React.createElement("input", _extends({
    disabled: disabled,
    onFocus: () => setFocus(true),
    onBlur: () => setFocus(false),
    style: {
      flex: 1,
      minWidth: 0,
      border: 0,
      outline: 0,
      background: "transparent",
      color: "var(--text-primary)",
      fontSize: size === "sm" ? 13 : 15,
      height: "100%",
      padding: 0
    }
  }, rest)), suffix && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)",
      whiteSpace: "nowrap"
    }
  }, suffix)));
}
Object.assign(__ds_scope, { Input });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Input.jsx", error: String((e && e.message) || e) }); }

// components/forms/MoneyInput.jsx
try { (() => {
function groupDigits(raw) {
  const clean = String(raw || "").replace(/[^0-9,.]/g, "").replace(".", ",");
  const [int, dec] = clean.split(",");
  const g = (int || "").replace(/^0+(?=\d)/, "").replace(/\B(?=(\d{3})+(?!\d))/g, "\u202f");
  return dec !== undefined ? g + "," + dec.slice(0, 2) : g;
}

/** Amount entry with currency chip; optional conversion line when currency ≠ base. */
function MoneyInput({
  label,
  value = "",
  onChange,
  currency = "BYN",
  currencies = ["BYN", "USD", "EUR", "RUB"],
  onCurrencyChange,
  baseCurrency,
  rate,
  size = "md",
  autoFocus,
  placeholder = "0"
}) {
  const [focus, setFocus] = React.useState(false);
  const lg = size === "lg";
  const num = parseFloat(String(value).replace(/\s|\u202f/g, "").replace(",", ".")) || 0;
  const showConv = baseCurrency && currency !== baseCurrency && rate;
  const conv = (num * (parseFloat(String(rate).replace(",", ".")) || 0)).toLocaleString("ru-RU", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  });
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 6
    }
  }, label && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      fontWeight: 500,
      color: "var(--text-secondary)"
    }
  }, label), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 10,
      height: lg ? 72 : 48,
      padding: lg ? "0 16px 0 20px" : "0 8px 0 14px",
      borderRadius: lg ? "var(--radius-lg)" : "var(--radius-sm)",
      background: "var(--surface-card)",
      border: "1px solid " + (focus ? "var(--accent)" : "var(--border-default)"),
      boxShadow: focus ? "var(--focus-ring)" : "none"
    }
  }, /*#__PURE__*/React.createElement("input", {
    inputMode: "decimal",
    autoFocus: autoFocus,
    placeholder: placeholder,
    value: groupDigits(value),
    onChange: e => onChange && onChange(e.target.value.replace(/\u202f|\s/g, "")),
    onFocus: () => setFocus(true),
    onBlur: () => setFocus(false),
    style: {
      flex: 1,
      minWidth: 0,
      border: 0,
      outline: 0,
      background: "transparent",
      color: "var(--text-primary)",
      fontSize: lg ? 36 : 20,
      fontWeight: 600,
      letterSpacing: "-0.02em",
      fontFeatureSettings: "var(--num-features)",
      padding: 0
    }
  }), /*#__PURE__*/React.createElement("select", {
    value: currency,
    onChange: e => onCurrencyChange && onCurrencyChange(e.target.value),
    style: {
      height: lg ? 36 : 32,
      padding: "0 10px",
      borderRadius: "var(--radius-pill)",
      border: 0,
      background: "var(--surface-sunken)",
      color: "var(--text-secondary)",
      fontSize: 13,
      fontWeight: 600,
      cursor: "pointer",
      appearance: "none"
    }
  }, currencies.map(c => /*#__PURE__*/React.createElement("option", {
    key: c,
    value: c
  }, c)))), showConv && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)",
      fontFeatureSettings: "var(--num-features)"
    }
  }, "\u2248 ", conv, " ", baseCurrency, " \u043F\u043E \u043A\u0443\u0440\u0441\u0443 ", rate));
}
Object.assign(__ds_scope, { MoneyInput });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/MoneyInput.jsx", error: String((e && e.message) || e) }); }

// components/forms/SegmentedControl.jsx
try { (() => {
function SegmentedControl({
  options = [],
  value,
  onChange,
  size = "md",
  fullWidth = false
}) {
  const h = size === "sm" ? 32 : 40;
  return /*#__PURE__*/React.createElement("div", {
    role: "radiogroup",
    style: {
      display: fullWidth ? "flex" : "inline-flex",
      padding: 3,
      gap: 2,
      borderRadius: "var(--radius-sm)",
      background: "var(--surface-sunken)",
      height: h
    }
  }, options.map(o => {
    const opt = typeof o === "string" ? {
      value: o,
      label: o
    } : o;
    const on = opt.value === value;
    return /*#__PURE__*/React.createElement("button", {
      key: opt.value,
      type: "button",
      role: "radio",
      "aria-checked": on,
      onClick: () => onChange && onChange(opt.value),
      style: {
        flex: fullWidth ? 1 : "none",
        padding: "0 14px",
        border: 0,
        borderRadius: 6,
        cursor: "pointer",
        whiteSpace: "nowrap",
        background: on ? "var(--surface-card)" : "transparent",
        color: on ? "var(--text-primary)" : "var(--text-secondary)",
        boxShadow: on ? "var(--shadow-sm)" : "none",
        fontSize: size === "sm" ? 13 : 14,
        fontWeight: on ? 600 : 500,
        transition: "background var(--dur-fast)"
      }
    }, opt.label);
  }));
}
Object.assign(__ds_scope, { SegmentedControl });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/SegmentedControl.jsx", error: String((e && e.message) || e) }); }

// components/forms/Select.jsx
try { (() => {
function Select({
  label,
  hint,
  options = [],
  value,
  onChange,
  size = "md",
  placeholder,
  disabled = false,
  style
}) {
  const h = size === "sm" ? 32 : size === "lg" ? 48 : 40;
  return /*#__PURE__*/React.createElement("label", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 6,
      minWidth: 0
    }
  }, label && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      fontWeight: 500,
      color: "var(--text-secondary)"
    }
  }, label), /*#__PURE__*/React.createElement("span", {
    style: {
      position: "relative",
      display: "flex"
    }
  }, /*#__PURE__*/React.createElement("select", {
    value: value,
    disabled: disabled,
    onChange: e => onChange && onChange(e.target.value),
    style: {
      width: "100%",
      height: h,
      padding: "0 36px 0 12px",
      borderRadius: "var(--radius-sm)",
      border: "1px solid var(--border-default)",
      background: disabled ? "var(--surface-sunken)" : "var(--surface-card)",
      color: "var(--text-primary)",
      fontSize: size === "sm" ? 13 : 15,
      appearance: "none",
      cursor: "pointer",
      outline: 0,
      ...style
    }
  }, placeholder && /*#__PURE__*/React.createElement("option", {
    value: ""
  }, placeholder), options.map(o => {
    const opt = typeof o === "string" ? {
      value: o,
      label: o
    } : o;
    return /*#__PURE__*/React.createElement("option", {
      key: opt.value,
      value: opt.value
    }, opt.label);
  })), /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: "chevron-down",
    size: 16,
    style: {
      position: "absolute",
      right: 12,
      top: "50%",
      marginTop: -8,
      color: "var(--text-tertiary)",
      pointerEvents: "none"
    }
  })), hint && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, hint));
}
Object.assign(__ds_scope, { Select });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Select.jsx", error: String((e && e.message) || e) }); }

// components/forms/Switch.jsx
try { (() => {
function Switch({
  checked = false,
  onChange,
  label,
  description,
  disabled = false
}) {
  return /*#__PURE__*/React.createElement("label", {
    style: {
      display: "flex",
      alignItems: "center",
      justifyContent: "space-between",
      gap: 16,
      cursor: disabled ? "not-allowed" : "pointer",
      opacity: disabled ? 0.5 : 1
    }
  }, (label || description) && /*#__PURE__*/React.createElement("span", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 2,
      minWidth: 0
    }
  }, label && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 15,
      lineHeight: "22px"
    }
  }, label), description && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      color: "var(--text-tertiary)"
    }
  }, description)), /*#__PURE__*/React.createElement("input", {
    type: "checkbox",
    role: "switch",
    checked: checked,
    disabled: disabled,
    onChange: e => onChange && onChange(e.target.checked),
    style: {
      position: "absolute",
      opacity: 0,
      width: 0,
      height: 0
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      width: 40,
      height: 24,
      flex: "none",
      borderRadius: 999,
      padding: 2,
      background: checked ? "var(--accent)" : "var(--border-default)",
      transition: "background var(--dur-base) var(--ease-out)"
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      display: "block",
      width: 20,
      height: 20,
      borderRadius: "50%",
      background: "#fff",
      boxShadow: "0 1px 2px rgba(0,0,0,.2)",
      transform: checked ? "translateX(16px)" : "none",
      transition: "transform var(--dur-base) var(--ease-out)"
    }
  })));
}
Object.assign(__ds_scope, { Switch });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/forms/Switch.jsx", error: String((e && e.message) || e) }); }

// components/navigation/NavItem.jsx
try { (() => {
/** Sidebar navigation entry with optional counter (e.g. overdue payments). */
function NavItem({
  icon,
  label,
  active = false,
  count,
  countTone = "neutral",
  onClick,
  collapsed = false
}) {
  const [hover, setHover] = React.useState(false);
  return /*#__PURE__*/React.createElement("button", {
    type: "button",
    onClick: onClick,
    onMouseEnter: () => setHover(true),
    onMouseLeave: () => setHover(false),
    title: collapsed ? label : undefined,
    style: {
      display: "flex",
      alignItems: "center",
      gap: 12,
      width: "100%",
      height: 40,
      padding: collapsed ? 0 : "0 12px",
      justifyContent: collapsed ? "center" : "flex-start",
      border: 0,
      borderRadius: "var(--radius-sm)",
      cursor: "pointer",
      textAlign: "left",
      background: active ? "var(--accent-soft)" : hover ? "var(--surface-hover)" : "transparent",
      color: active ? "var(--accent-soft-text)" : "var(--text-secondary)",
      fontSize: 14,
      fontWeight: active ? 600 : 500
    }
  }, /*#__PURE__*/React.createElement(__ds_scope.Icon, {
    name: icon,
    size: 20
  }), !collapsed && /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, label), !collapsed && count != null && count !== 0 && /*#__PURE__*/React.createElement("span", {
    style: {
      minWidth: 20,
      height: 20,
      padding: "0 6px",
      borderRadius: 999,
      display: "inline-flex",
      alignItems: "center",
      justifyContent: "center",
      fontSize: 11,
      fontWeight: 600,
      background: countTone === "danger" ? "var(--danger)" : "var(--surface-sunken)",
      color: countTone === "danger" ? "#fff" : "var(--text-secondary)"
    }
  }, count));
}
Object.assign(__ds_scope, { NavItem });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/navigation/NavItem.jsx", error: String((e && e.message) || e) }); }

// components/navigation/Tabs.jsx
try { (() => {
/** Section tabs. items: [{ value, label, count }]. variant: underline | pill. */
function Tabs({
  items = [],
  value,
  onChange,
  variant = "underline"
}) {
  const pill = variant === "pill";
  return /*#__PURE__*/React.createElement("div", {
    role: "tablist",
    style: {
      display: "flex",
      gap: pill ? 6 : 20,
      borderBottom: pill ? "none" : "1px solid var(--border-subtle)",
      overflowX: "auto"
    }
  }, items.map(it => {
    const on = it.value === value;
    return /*#__PURE__*/React.createElement("button", {
      key: it.value,
      type: "button",
      role: "tab",
      "aria-selected": on,
      onClick: () => onChange && onChange(it.value),
      style: pill ? {
        height: 32,
        padding: "0 12px",
        border: "1px solid " + (on ? "transparent" : "var(--border-default)"),
        borderRadius: 999,
        background: on ? "var(--surface-inverse)" : "transparent",
        color: on ? "var(--text-inverse)" : "var(--text-secondary)",
        fontSize: 13,
        fontWeight: 500,
        cursor: "pointer",
        whiteSpace: "nowrap",
        display: "inline-flex",
        alignItems: "center",
        gap: 6
      } : {
        height: 40,
        padding: 0,
        border: 0,
        borderBottom: "2px solid " + (on ? "var(--accent)" : "transparent"),
        marginBottom: -1,
        background: "transparent",
        color: on ? "var(--text-primary)" : "var(--text-secondary)",
        fontSize: 14,
        fontWeight: on ? 600 : 500,
        cursor: "pointer",
        whiteSpace: "nowrap",
        display: "inline-flex",
        alignItems: "center",
        gap: 6
      }
    }, it.label, it.count != null && /*#__PURE__*/React.createElement("span", {
      style: {
        fontSize: 11,
        fontWeight: 600,
        minWidth: 18,
        height: 18,
        padding: "0 5px",
        borderRadius: 999,
        display: "inline-flex",
        alignItems: "center",
        justifyContent: "center",
        background: on && pill ? "rgba(255,255,255,.18)" : "var(--surface-sunken)",
        color: "inherit"
      }
    }, it.count));
  }));
}
Object.assign(__ds_scope, { Tabs });
})(); } catch (e) { __ds_ns.__errors.push({ path: "components/navigation/Tabs.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/MobileApp.jsx
try { (() => {
const MA = window.DesignSystem_429cd3;
function initMobileData() {
  const d = JSON.parse(JSON.stringify(window.BUDGET_DATA));
  const art = {
    m1: "Дом",
    m2: "Дом",
    m3: "Дом",
    m5: "Дом",
    m4: "Дети",
    m7: "Дети",
    m8: "Дети",
    m6: "Автомобиль"
  };
  d.monthly.forEach(m => m.article = art[m.id]);
  d.monthly.push({
    id: "m9",
    title: "Страховка КАСКО",
    category: "Автомобиль",
    amount: 50,
    due: 22,
    status: "pending",
    article: "Автомобиль"
  }, {
    id: "m10",
    title: "Свет в деревне",
    category: "Деревня",
    amount: 18,
    due: 20,
    status: "pending",
    article: "Деревня"
  }, {
    id: "m11",
    title: "Вывоз мусора в деревне",
    category: "Деревня",
    amount: 6,
    due: 25,
    status: "pending",
    article: "Деревня"
  });
  d.articles = [{
    id: "a1",
    name: "Дом",
    icon: "house",
    color: "var(--cat-1)",
    limit: 0
  }, {
    id: "a2",
    name: "Автомобиль",
    icon: "car",
    color: "var(--cat-10)",
    limit: 800
  }, {
    id: "a3",
    name: "Дети",
    icon: "baby",
    color: "var(--cat-3)",
    limit: 700
  }, {
    id: "a4",
    name: "Деревня",
    icon: "trees",
    color: "var(--cat-12)",
    limit: 50
  }];
  d.utilities.find(u => u.id === "u3").meter = {
    prev: 4812,
    cur: 5034,
    tariff: 0.28,
    unit: "кВт·ч"
  };
  d.utilities.find(u => u.id === "u4").meter = {
    prev: 312,
    cur: 321,
    tariff: 5,
    unit: "м³"
  };
  d.utilities.find(u => u.id === "u3").amount = 62.16;
  d.monthly = d.monthly.concat(d.utilities.map(u => ({
    ...u,
    article: "ЖКХ"
  })));
  d.utilities = [];
  d.articles.push({
    id: "a5",
    name: "ЖКХ",
    icon: "plug-zap",
    color: "var(--cat-7)",
    limit: 500
  });
  d.incomes = d.incomes.filter(i => !i.deposit);
  d.passive = [{
    id: "pp1",
    type: "deposit",
    title: "Резервный вклад",
    bank: "Беларусбанк",
    capital: 12000,
    rate: 10,
    amount: 100,
    currency: "BYN",
    fx: 1,
    day: 25,
    payout: "выплата",
    auto: true,
    received: false
  }, {
    id: "pp2",
    type: "deposit",
    title: "Валютный вклад",
    bank: "Приорбанк",
    capital: 3000,
    rate: 2.5,
    amount: 6.25,
    currency: "USD",
    fx: 3.1,
    day: 2,
    payout: "капитализация",
    auto: true,
    received: true
  }, {
    id: "pp3",
    type: "rent",
    title: "Аренда гаража",
    bank: null,
    capital: 0,
    rate: 0,
    amount: 120,
    currency: "BYN",
    fx: 1,
    day: 1,
    payout: "выплата",
    auto: true,
    received: true
  }];
  d.monthly.forEach(m => {
    delete m.source;
    if (m.id === "m2" || m.id === "m5") {
      m.fundedBy = "pp1";
      m.source = "Резервный вклад";
    }
  });
  return d;
}
const TITLES_M = {
  home: "Главная",
  daily: "Повседневные",
  monthly: "Ежемесячные",
  passive: "Пассивный доход",
  more: "Ещё",
  income: "Доходы",
  planned: "Запланированные",
  deposits: "Депозиты",
  stats: "Статистика",
  settings: "Настройки"
};
function MobileApp() {
  const [tab, setTab] = React.useState(localStorage.getItem("sb-m-tab") || "home");
  const [data, setData] = React.useState(initMobileData);
  const [month, setMonth] = React.useState({
    year: 2026,
    month: 2
  });
  const [sheet, setSheet] = React.useState(null);
  const [toast, setToast] = React.useState(null);
  const scroller = React.useRef(null);
  React.useEffect(() => {
    localStorage.setItem("sb-m-tab", tab);
    if (scroller.current) scroller.current.scrollTop = 0;
  }, [tab]);
  const view = {
    ...data,
    incomes: data.incomes.concat(data.passive.filter(p => !p.paused && p.payout === "выплата").map(p => ({
      id: p.id,
      title: p.title,
      amount: toByn(p),
      received: p.received,
      deposit: true,
      regular: true,
      date: p.day + " марта"
    })))
  };
  const sum = window.computeBudget({
    ...view,
    monthly: data.monthly.filter(m => !m.paused)
  });
  const flash = (msg, undo) => {
    setToast({
      msg,
      undo
    });
    clearTimeout(window.__mt);
    window.__mt = setTimeout(() => setToast(null), 3200);
  };
  const close = () => setSheet(null);
  const upd = (key, id, fn) => setData(d => ({
    ...d,
    [key]: d[key].map(x => x.id === id ? fn(x) : x)
  }));
  const keyOf = item => data.utilities.some(u => u.id === item.id) ? "utilities" : data.planned.some(p => p.id === item.id) ? "planned" : "monthly";
  const handlers = {
    pay: (item, v, source) => {
      const k = keyOf(item);
      if (k === "planned") upd(k, item.id, x => ({
        ...x,
        paid: Math.min(x.amount, x.paid + v),
        status: x.paid + v >= x.amount ? "paid" : "partial"
      }));else {
        const p = data.passive.find(x => x.id === source);
        upd(k, item.id, x => ({
          ...x,
          status: "paid",
          amount: v || x.amount,
          paidOn: "12 марта",
          fundedBy: p ? p.id : undefined,
          source: p ? p.title : undefined
        }));
      }
      close();
      flash("«" + item.title + "» оплачено: " + fmt(v) + " BYN");
    },
    pause: item => {
      upd(keyOf(item), item.id, x => ({
        ...x,
        paused: !x.paused
      }));
      close();
      flash(item.paused ? "Платёж возобновлён" : "Платёж приостановлен с марта");
    },
    remove: item => {
      const k = keyOf(item);
      setData(d => ({
        ...d,
        [k]: d[k].filter(x => x.id !== item.id)
      }));
      close();
      flash("«" + item.title + "» удалён с марта");
    },
    addPayment: (kind, p) => {
      setData(d => ({
        ...d,
        [kind]: [...d[kind], p]
      }));
      close();
      flash("«" + p.title + "» добавлен" + (p.repeat ? " — будет повторяться" : ""));
    },
    saveArticle: (a, old) => {
      setData(d => ({
        ...d,
        articles: old ? d.articles.map(x => x.id === a.id ? a : x) : [...d.articles, a],
        monthly: old && old.name !== a.name ? d.monthly.map(m => m.article === old.name ? {
          ...m,
          article: a.name
        } : m) : d.monthly
      }));
      close();
      flash(old ? "Статья сохранена" : "Статья «" + a.name + "» создана");
    },
    archiveArticle: a => {
      setData(d => ({
        ...d,
        articles: d.articles.filter(x => x.id !== a.id)
      }));
      close();
      flash("Статья «" + a.name + "» в архиве. Платежи сохранены.");
    },
    addExpense: e => {
      setData(d => ({
        ...d,
        daily: [e, ...d.daily]
      }));
      close();
      flash("Расход " + fmt(e.amount) + " BYN добавлен", () => setData(d => ({
        ...d,
        daily: d.daily.filter(x => x.id !== e.id)
      })));
    },
    removeExpense: e => {
      setData(d => ({
        ...d,
        daily: d.daily.filter(x => x.id !== e.id)
      }));
      close();
      flash("Расход удалён");
    },
    savePassive: (p, ids) => {
      setData(d => ({
        ...d,
        passive: d.passive.some(x => x.id === p.id) ? d.passive.map(x => x.id === p.id ? p : x) : [...d.passive, p],
        monthly: d.monthly.map(m => ids === null ? m.fundedBy === p.id ? {
          ...m,
          source: p.title
        } : m : m.fundedBy === p.id ? {
          ...m,
          fundedBy: undefined,
          source: undefined
        } : m)
      }));
      close();
      flash("«" + p.title + "» сохранён");
    },
    setSource: (item, id) => {
      const p = data.passive.find(x => x.id === id);
      upd(keyOf(item), item.id, x => ({
        ...x,
        fundedBy: p ? p.id : undefined,
        source: p ? p.title : undefined
      }));
      flash(p ? "«" + item.title + "» оплачивается из «" + p.title + "»" : "«" + item.title + "» — из основного бюджета");
    },
    removePassive: p => {
      setData(d => ({
        ...d,
        passive: d.passive.filter(x => x.id !== p.id),
        monthly: d.monthly.map(m => m.fundedBy === p.id ? {
          ...m,
          fundedBy: undefined,
          source: undefined
        } : m)
      }));
      close();
      flash("«" + p.title + "» удалён");
    },
    confirmPassive: p => {
      upd("passive", p.id, x => ({
        ...x,
        received: true
      }));
      flash("«" + p.title + "»: " + fmt(p.amount) + " " + p.currency + (p.payout === "капитализация" ? " начислено" : " получено"));
    },
    confirmIncome: i => {
      if (data.passive.some(p => p.id === i.id)) return handlers.confirmPassive(data.passive.find(p => p.id === i.id));
      upd("incomes", i.id, x => ({
        ...x,
        received: true,
        date: "12 марта"
      }));
      flash("«" + i.title + "» получено: " + fmt(i.amount) + " BYN");
    }
  };
  const openPay = item => setSheet({
    type: "pay",
    item
  });
  const fab = {
    home: ["Расход", () => setSheet({
      type: "expense"
    })],
    daily: ["Расход", () => setSheet({
      type: "expense"
    })],
    monthly: ["Платёж", () => setSheet({
      type: "payment",
      kind: "monthly"
    })],
    passive: ["Источник", () => setSheet({
      type: "passive",
      item: null
    })]
  }[tab];
  const sub = ["income", "planned", "deposits", "stats", "settings"].includes(tab);
  let body;
  if (tab === "home") body = /*#__PURE__*/React.createElement(MobileHome, {
    data: view,
    sum: sum,
    onTab: setTab,
    onPay: openPay
  });else if (tab === "daily") body = /*#__PURE__*/React.createElement(MobileDaily, {
    data: data,
    onDelete: e => setSheet({
      type: "delExpense",
      item: e
    })
  });else if (tab === "monthly") body = /*#__PURE__*/React.createElement(MobileMonthly, {
    data: data,
    onPay: openPay,
    onAddPayment: article => setSheet({
      type: "payment",
      kind: "monthly",
      article
    }),
    onArticle: a => setSheet({
      type: "article",
      item: a
    })
  });else if (tab === "passive") body = /*#__PURE__*/React.createElement(MobilePassive, {
    data: data,
    onEdit: p => setSheet({
      type: "passive",
      item: p
    }),
    onConfirm: handlers.confirmPassive
  });else if (tab === "more") body = /*#__PURE__*/React.createElement(MobileMore, {
    onTab: setTab,
    sum: sum,
    data: data
  });else if (tab === "income") body = /*#__PURE__*/React.createElement(MobileIncome, {
    data: view,
    onConfirm: handlers.confirmIncome
  });else if (tab === "planned") body = /*#__PURE__*/React.createElement(MobilePlanned, {
    data: data,
    onPay: p => p.status !== "paid" && p.status !== "moved" && openPay(p)
  });else if (tab === "stats") body = /*#__PURE__*/React.createElement(MobileStats, {
    data: data
  });else body = /*#__PURE__*/React.createElement(MA.Card, null, /*#__PURE__*/React.createElement(MA.EmptyState, {
    icon: tab === "deposits" ? "landmark" : "settings",
    title: "\u042D\u043A\u0440\u0430\u043D \u0435\u0449\u0451 \u043D\u0435 \u0441\u043F\u0440\u043E\u0435\u043A\u0442\u0438\u0440\u043E\u0432\u0430\u043D",
    text: "\u042D\u0442\u043E\u0442 \u0440\u0430\u0437\u0434\u0435\u043B \u0435\u0441\u0442\u044C \u0432 \u0432\u0435\u0431-\u0432\u0435\u0440\u0441\u0438\u0438 UI-\u043A\u0438\u0442\u0430; \u043C\u043E\u0431\u0438\u043B\u044C\u043D\u0430\u044F \u0432\u0435\u0440\u0441\u0438\u044F \u2014 \u0441\u043B\u0435\u0434\u0443\u044E\u0449\u0438\u0439 \u0448\u0430\u0433."
  }));
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: "relative",
      height: "100%",
      overflow: "hidden",
      background: "var(--bg-app)",
      color: "var(--text-primary)",
      fontFamily: "var(--font-sans)"
    }
  }, /*#__PURE__*/React.createElement("div", {
    ref: scroller,
    style: {
      height: "100%",
      overflowY: "auto",
      paddingBottom: 168
    }
  }, /*#__PURE__*/React.createElement(AppBar, {
    title: TITLES_M[tab],
    month: month,
    onMonth: sub || tab === "more" ? null : setMonth,
    onBack: sub ? () => setTab("more") : null
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: "4px 16px 0"
    }
  }, body)), fab && !sheet && /*#__PURE__*/React.createElement(Fab, {
    label: fab[0],
    onClick: fab[1]
  }), /*#__PURE__*/React.createElement(TabBar, {
    tab: tab,
    onTab: setTab,
    badges: {
      monthly: sum.overdue
    }
  }), toast && /*#__PURE__*/React.createElement("div", {
    style: {
      position: "absolute",
      left: 16,
      right: 16,
      bottom: 164,
      zIndex: 30,
      display: "flex",
      justifyContent: "center"
    }
  }, /*#__PURE__*/React.createElement(MA.Toast, {
    message: toast.msg,
    actionLabel: toast.undo ? "Отменить" : null,
    onAction: () => {
      toast.undo && toast.undo();
      setToast(null);
    }
  })), sheet && sheet.type === "expense" && /*#__PURE__*/React.createElement(AddExpenseSheet, {
    articles: data.articles,
    onClose: close,
    onSave: handlers.addExpense
  }), sheet && sheet.type === "delExpense" && /*#__PURE__*/React.createElement(Sheet, {
    title: "Удалить «" + sheet.item.title + "»?",
    onClose: close,
    footer: /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement(MA.Button, {
      variant: "secondary",
      fullWidth: true,
      onClick: close
    }, "\u041E\u0442\u043C\u0435\u043D\u0430"), /*#__PURE__*/React.createElement(MA.Button, {
      variant: "danger",
      fullWidth: true,
      icon: "trash-2",
      onClick: () => handlers.removeExpense(sheet.item)
    }, "\u0423\u0434\u0430\u043B\u0438\u0442\u044C"))
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      color: "var(--text-secondary)"
    }
  }, fmt(sheet.item.amount), " BYN, ", sheet.item.day, " \u043C\u0430\u0440\u0442\u0430. \u0414\u043D\u0435\u0432\u043D\u043E\u0439 \u043B\u0438\u043C\u0438\u0442 \u043F\u0435\u0440\u0435\u0441\u0447\u0438\u0442\u0430\u0435\u0442\u0441\u044F.")), sheet && sheet.type === "pay" && /*#__PURE__*/React.createElement(PaySheet, {
    item: sheet.item,
    passives: data.passive,
    monthly: data.monthly,
    onSource: id => handlers.setSource(sheet.item, id),
    onClose: close,
    onPay: (v, s) => handlers.pay(sheet.item, v, s),
    onPause: () => handlers.pause(sheet.item),
    onDelete: () => handlers.remove(sheet.item)
  }), sheet && sheet.type === "payment" && /*#__PURE__*/React.createElement(PaymentSheet, {
    kind: sheet.kind,
    articles: data.articles,
    preset: sheet.article,
    passives: data.passive,
    monthly: data.monthly,
    onClose: close,
    onSave: p => handlers.addPayment(sheet.kind, p)
  }), sheet && sheet.type === "passive" && /*#__PURE__*/React.createElement(PassiveSheet, {
    item: sheet.item,
    monthly: data.monthly,
    passives: data.passive,
    onClose: close,
    onSave: handlers.savePassive,
    onDelete: () => handlers.removePassive(sheet.item)
  }), sheet && sheet.type === "article" && /*#__PURE__*/React.createElement(ArticleSheet, {
    article: sheet.item,
    onClose: close,
    onSave: a => handlers.saveArticle(a, sheet.item),
    onArchive: () => handlers.archiveArticle(sheet.item)
  }));
}
Object.assign(window, {
  MobileApp
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/MobileApp.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/android-frame.jsx
try { (() => {
// @ds-adherence-ignore -- omelette starter scaffold (raw elements/hex/px by design)
// Copied omelette starter. Re-running copy_starter_component with this kind overwrites this file with the latest version (page content is unaffected).

/* BEGIN USAGE */
// Android.jsx — Simplified Android (Material 3) device frame
// Status bar + top app bar + content + gesture nav + keyboard.
// Based on Figma M3 spec. No dependencies, no image assets.
// Exports (to window): AndroidDevice, AndroidStatusBar, AndroidAppBar, AndroidListItem, AndroidNavBar, AndroidKeyboard
//
// Usage — wrap your screen content in <AndroidDevice> to get the bezel, status
// bar and gesture nav (props: title, large, keyboard, dark):
//
//   <AndroidDevice title="Inbox" large>
//     ...your screen content...
//   </AndroidDevice>
//   <AndroidDevice title="Compose" keyboard>…</AndroidDevice>
/* END USAGE */

const MD_C = {
  surface: '#f4fbf8',
  surfaceVariant: '#dae5e1',
  inverseOnSurface: '#ecf2ef',
  secondaryContainer: '#cde8e1',
  primaryFixedDim: '#83d5c6',
  onSurface: '#171d1b',
  onSurfaceVar: '#49454f',
  onPrimaryContainer: '#00201c',
  primary: '#006a60',
  frameBorder: 'rgba(116,119,117,0.5)'
};

// ─────────────────────────────────────────────────────────────
// Status bar (time left, wifi/cell/battery right)
// ─────────────────────────────────────────────────────────────
function AndroidStatusBar({
  dark = false
}) {
  const c = dark ? '#fff' : MD_C.onSurface;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: 40,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      padding: '0 16px',
      position: 'relative',
      fontFamily: 'Roboto, system-ui, sans-serif'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 128,
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14,
      fontWeight: 400,
      letterSpacing: 0.25,
      lineHeight: '20px',
      color: c
    }
  }, "9:30")), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      left: '50%',
      top: 8,
      transform: 'translateX(-50%)',
      width: 24,
      height: 24,
      borderRadius: 100,
      background: '#2e2e2e'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      paddingRight: 2
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "16",
    height: "16",
    viewBox: "0 0 16 16",
    style: {
      marginRight: -2
    }
  }, /*#__PURE__*/React.createElement("path", {
    d: "M8 13.3L.67 5.97a10.37 10.37 0 0114.66 0L8 13.3z",
    fill: c
  })), /*#__PURE__*/React.createElement("svg", {
    width: "16",
    height: "16",
    viewBox: "0 0 16 16",
    style: {
      marginRight: -2
    }
  }, /*#__PURE__*/React.createElement("path", {
    d: "M14.67 14.67V1.33L1.33 14.67h13.34z",
    fill: c
  }))), /*#__PURE__*/React.createElement("svg", {
    width: "16",
    height: "16",
    viewBox: "0 0 16 16"
  }, /*#__PURE__*/React.createElement("rect", {
    x: "3.75",
    y: "2",
    width: "8.5",
    height: "13",
    rx: "1.5",
    fill: c
  }), /*#__PURE__*/React.createElement("rect", {
    x: "5.5",
    y: "0.9",
    width: "5",
    height: "2",
    rx: "0.5",
    fill: c
  }))));
}

// ─────────────────────────────────────────────────────────────
// Top app bar (Material 3 small/medium)
// ─────────────────────────────────────────────────────────────
function AndroidAppBar({
  title = 'Title',
  large = false
}) {
  const iconDot = /*#__PURE__*/React.createElement("div", {
    style: {
      width: 48,
      height: 48,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 22,
      height: 22,
      borderRadius: '50%',
      background: MD_C.onSurfaceVar,
      opacity: 0.3
    }
  }));
  return /*#__PURE__*/React.createElement("div", {
    style: {
      background: MD_C.surface,
      padding: '4px 4px 0'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      height: 56,
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, iconDot, !large && /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      fontSize: 22,
      fontWeight: 400,
      color: MD_C.onSurface,
      fontFamily: 'Roboto, system-ui, sans-serif'
    }
  }, title), large && /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }), iconDot), large && /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '16px 16px 20px',
      fontSize: 28,
      fontWeight: 400,
      color: MD_C.onSurface,
      fontFamily: 'Roboto, system-ui, sans-serif'
    }
  }, title));
}

// ─────────────────────────────────────────────────────────────
// List item (Material 3)
// ─────────────────────────────────────────────────────────────
function AndroidListItem({
  headline,
  supporting,
  leading
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 16,
      padding: '12px 16px',
      minHeight: 56,
      boxSizing: 'border-box',
      fontFamily: 'Roboto, system-ui, sans-serif'
    }
  }, leading && /*#__PURE__*/React.createElement("div", {
    style: {
      width: 40,
      height: 40,
      borderRadius: '50%',
      background: MD_C.primary,
      color: '#fff',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 18,
      fontWeight: 500,
      flexShrink: 0
    }
  }, leading), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 16,
      color: MD_C.onSurface,
      lineHeight: '24px'
    }
  }, headline), supporting && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 14,
      color: MD_C.onSurfaceVar,
      lineHeight: '20px'
    }
  }, supporting)));
}

// ─────────────────────────────────────────────────────────────
// Gesture nav bar (pill)
// ─────────────────────────────────────────────────────────────
function AndroidNavBar({
  dark = false
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: 24,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 108,
      height: 4,
      borderRadius: 2,
      background: dark ? '#fff' : MD_C.onSurface,
      opacity: 0.4
    }
  }));
}

// ─────────────────────────────────────────────────────────────
// Device frame — wraps everything
// ─────────────────────────────────────────────────────────────
function AndroidDevice({
  children,
  width = 412,
  height = 892,
  dark = false,
  title,
  large = false,
  keyboard = false
}) {
  return (
    /*#__PURE__*/
    // data-om-starter: inert presence marker — Claude Design's starter-usage
    // probe reads it; it renders nothing. Keep it on this root element.
    React.createElement("div", {
      "data-om-starter": "android-frame",
      style: {
        width,
        height,
        borderRadius: 18,
        overflow: 'hidden',
        background: dark ? '#1d1b20' : MD_C.surface,
        border: `8px solid ${MD_C.frameBorder}`,
        boxShadow: '0 30px 80px rgba(0,0,0,0.25)',
        display: 'flex',
        flexDirection: 'column',
        boxSizing: 'border-box'
      }
    }, /*#__PURE__*/React.createElement(AndroidStatusBar, {
      dark: dark
    }), title !== undefined && /*#__PURE__*/React.createElement(AndroidAppBar, {
      title: title,
      large: large
    }), /*#__PURE__*/React.createElement("div", {
      style: {
        flex: 1,
        overflow: 'auto'
      }
    }, children), keyboard && /*#__PURE__*/React.createElement(AndroidKeyboard, null), /*#__PURE__*/React.createElement(AndroidNavBar, {
      dark: dark
    }))
  );
}

// ─────────────────────────────────────────────────────────────
// Keyboard — Gboard (Material 3)
// ─────────────────────────────────────────────────────────────
function AndroidKeyboard() {
  let _k = 0;
  const key = (l, {
    flex = 1,
    bg = MD_C.surface,
    r = 6,
    minW,
    fs = 21
  } = {}) => /*#__PURE__*/React.createElement("div", {
    key: _k++,
    style: {
      height: 46,
      borderRadius: r,
      flex,
      minWidth: minW,
      background: bg,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'Roboto, system-ui',
      fontSize: fs,
      color: MD_C.onPrimaryContainer
    }
  }, l);
  const row = (keys, style = {}) => /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6,
      justifyContent: 'center',
      ...style
    }
  }, keys.map(l => key(l)));
  return /*#__PURE__*/React.createElement("div", {
    style: {
      background: MD_C.inverseOnSurface,
      padding: '0 8px 8px',
      display: 'flex',
      flexDirection: 'column',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      height: 44
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 12
    }
  }, row(['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p']), row(['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'], {
    padding: '0 20px'
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6
    }
  }, key('', {
    bg: MD_C.surfaceVariant
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6,
      flex: 7,
      minWidth: 274
    }
  }, ['z', 'x', 'c', 'v', 'b', 'n', 'm'].map(l => key(l))), key('', {
    bg: MD_C.surfaceVariant
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6
    }
  }, key('?123', {
    bg: MD_C.secondaryContainer,
    r: 100,
    minW: 58,
    fs: 14
  }), key(',', {
    bg: MD_C.surfaceVariant
  }), key('', {
    flex: 3,
    minW: 154
  }), key('.', {
    bg: MD_C.surfaceVariant
  }), key('', {
    bg: MD_C.primaryFixedDim,
    r: 100,
    minW: 58
  }))));
}
Object.assign(window, {
  AndroidDevice,
  AndroidStatusBar,
  AndroidAppBar,
  AndroidListItem,
  AndroidNavBar,
  AndroidKeyboard
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/android-frame.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/m-daily.jsx
try { (() => {
const MD = window.DesignSystem_429cd3;
const DAILY_CATS = ["Продукты", "Кафе и рестораны", "Транспорт", "Лекарства", "Автомобиль", "Бытовая химия", "Развлечения", "Здоровье", "Одежда", "Подарки", "Гаджеты", "Прочее"];
function categoryTotals(data, mode) {
  const t = {};
  const add = (c, v) => {
    if (v > 0) t[c] = (t[c] || 0) + Math.round(v * 100);
  };
  data.monthly.concat(data.utilities).forEach(m => {
    if (m.paused || m.status === "cancelled") return;
    if (m.status === "paid" || mode === "plan") add(m.category, m.amount);
  });
  data.planned.forEach(p => {
    if (p.status === "moved" || p.status === "cancelled") return;
    add(p.category, mode === "plan" ? p.amount : p.paid);
  });
  data.daily.forEach(d => add(d.category, d.amount));
  const sorted = Object.entries(t).sort((a, b) => b[1] - a[1]);
  const top = sorted.slice(0, 6);
  const rest = sorted.slice(6).reduce((a, x) => a + x[1], 0);
  if (rest) {
    const o = top.find(x => x[0] === "Прочее");
    o ? o[1] += rest : top.push(["Прочее", rest]);
  }
  return top.map(([label, v]) => ({
    label,
    value: v / 100,
    color: (MD.CATEGORY_PRESETS[label] || MD.CATEGORY_PRESETS["Прочее"]).color
  }));
}
function CategoryDonut({
  data
}) {
  const mode = "fact";
  const [sel, setSel] = React.useState(null);
  const segs = categoryTotals(data, mode);
  const total = segs.reduce((a, s) => a + Math.round(s.value * 100), 0) / 100;
  const active = segs.find(s => s.label === sel);
  return /*#__PURE__*/React.createElement(MD.Card, {
    padding: 16
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      justifyContent: "space-between",
      gap: 8,
      marginBottom: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 16,
      fontWeight: 600
    }
  }, "\u0420\u0430\u0441\u0445\u043E\u0434\u044B \u0437\u0430 \u043C\u0435\u0441\u044F\u0446"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, "\u043F\u043E\u0442\u0440\u0430\u0447\u0435\u043D\u043E")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "center",
      marginBottom: 14
    }
  }, /*#__PURE__*/React.createElement(MD.DonutChart, {
    size: 196,
    thickness: 26,
    segments: active ? segs.map(s => ({
      ...s,
      color: s.label === sel ? s.color : "color-mix(in srgb, " + s.color + " 25%, var(--surface-card))"
    })) : segs,
    centerValue: fmt(active ? active.value : total, {
      cents: false
    }) + " BYN",
    centerLabel: active ? active.label + " · " + Math.round(active.value / total * 100) + "%" : "потрачено"
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column"
    }
  }, segs.map(s => {
    const pct = Math.round(s.value / total * 100);
    const on = sel === s.label;
    return /*#__PURE__*/React.createElement("button", {
      key: s.label,
      type: "button",
      onClick: () => setSel(on ? null : s.label),
      style: {
        display: "flex",
        alignItems: "center",
        gap: 10,
        minHeight: 44,
        padding: "0 8px",
        margin: "0 -8px",
        border: 0,
        borderRadius: 10,
        background: on ? "var(--surface-sunken)" : "transparent",
        cursor: "pointer",
        textAlign: "left",
        color: "var(--text-primary)"
      }
    }, /*#__PURE__*/React.createElement(MD.CategoryIcon, {
      category: s.label,
      size: 30
    }), /*#__PURE__*/React.createElement("span", {
      style: {
        flex: 1,
        minWidth: 0,
        fontSize: 14,
        whiteSpace: "nowrap",
        overflow: "hidden",
        textOverflow: "ellipsis"
      }
    }, s.label), /*#__PURE__*/React.createElement("span", {
      className: "num",
      style: {
        fontSize: 12,
        color: "var(--text-tertiary)",
        width: 36,
        textAlign: "right"
      }
    }, pct, "%"), /*#__PURE__*/React.createElement(MD.Amount, {
      value: s.value,
      size: "xs",
      cents: false,
      style: {
        minWidth: 72,
        justifyContent: "flex-end"
      }
    }));
  })));
}
function IncomeCard({
  data
}) {
  const active = data.incomes.filter(i => !i.deposit);
  const k = x => Math.round(x * 100);
  const rec = active.filter(i => i.received).reduce((a, i) => a + k(i.amount), 0) / 100;
  const exp = active.filter(i => !i.received).reduce((a, i) => a + k(i.amount), 0) / 100;
  const prev = data.months[data.months.length - 2].income;
  const max = Math.max(...active.map(i => i.amount));
  return /*#__PURE__*/React.createElement(MD.Card, {
    padding: 16
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 10,
      marginBottom: 12
    }
  }, /*#__PURE__*/React.createElement(MD.CategoryIcon, {
    category: "\u0414\u043E\u0445\u043E\u0434",
    icon: "briefcase",
    size: 36
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 16,
      fontWeight: 600
    }
  }, "\u0414\u043E\u0445\u043E\u0434\u044B"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, "\u0437\u0430\u0440\u043F\u043B\u0430\u0442\u044B, \u043F\u043E\u0434\u0440\u0430\u0431\u043E\u0442\u043A\u0430, \u0440\u0430\u0437\u043E\u0432\u044B\u0435"))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "1fr 1fr",
      gap: 12,
      marginBottom: 14
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, "\u041F\u043E\u043B\u0443\u0447\u0435\u043D\u043E"), /*#__PURE__*/React.createElement(MD.Amount, {
    value: rec,
    size: 22,
    tone: "income",
    sign: "auto"
  })), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, "\u041E\u0436\u0438\u0434\u0430\u0435\u0442\u0441\u044F"), /*#__PURE__*/React.createElement(MD.Amount, {
    value: exp,
    size: 22,
    tone: "forecast"
  }))), /*#__PURE__*/React.createElement(MD.ProgressBar, {
    value: rec,
    max: rec + exp,
    tone: "success",
    height: 6,
    label: "Прогноз " + fmt(rec + exp) + " BYN",
    showPercent: true
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 10,
      marginTop: 14
    }
  }, active.map(i => /*#__PURE__*/React.createElement("div", {
    key: i.id,
    style: {
      display: "grid",
      gridTemplateColumns: "minmax(0,1fr) auto",
      gap: "4px 12px",
      alignItems: "center"
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14,
      color: i.received ? "var(--text-primary)" : "var(--text-tertiary)"
    }
  }, i.title, i.received ? "" : " · ожидается"), /*#__PURE__*/React.createElement(MD.Amount, {
    value: i.amount,
    size: "xs",
    tone: i.received ? "default" : "forecast"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      gridColumn: "1 / -1",
      height: 4,
      borderRadius: 2,
      background: "var(--surface-sunken)"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: i.amount / max * 100 + "%",
      height: "100%",
      borderRadius: 2,
      background: i.received ? "var(--money-income)" : "var(--border-strong)"
    }
  }))))), /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 12,
      paddingTop: 10,
      borderTop: "1px solid var(--border-subtle)",
      fontSize: 12,
      color: "var(--text-tertiary)",
      fontFeatureSettings: "var(--num-features)"
    }
  }, "\u0412 \u0444\u0435\u0432\u0440\u0430\u043B\u0435: ", fmt(prev), " BYN \xB7 \u043E\u0436\u0438\u0434\u0430\u0435\u043C\u044B\u0435 \u0434\u0435\u043D\u044C\u0433\u0438 \u043D\u0435 \u0432\u0445\u043E\u0434\u044F\u0442 \u0432 \u0434\u043D\u0435\u0432\u043D\u043E\u0439 \u043B\u0438\u043C\u0438\u0442"));
}
function MobileHome({
  data,
  sum,
  onTab,
  onPay
}) {
  const deficit = sum.free < 0;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 12,
      padding: "14px 16px",
      borderRadius: "var(--radius-lg)",
      background: deficit ? "var(--danger)" : "var(--accent)",
      color: "var(--text-on-accent)"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      opacity: 0.85
    }
  }, deficit ? "Дефицит до конца месяца" : "Можно тратить в день"), /*#__PURE__*/React.createElement(MD.Amount, {
    value: deficit ? -sum.free : sum.dailyLimit,
    size: 30,
    tone: "inherit"
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: "right",
      fontSize: 12,
      lineHeight: "17px",
      opacity: 0.9,
      fontFeatureSettings: "var(--num-features)"
    }
  }, "\u0441\u0432\u043E\u0431\u043E\u0434\u043D\u043E ", fmt(sum.free, {
    cents: false
  }), /*#__PURE__*/React.createElement("br", null), sum.daysLeft, " \u0434\u043D. \u0434\u043E \u043A\u043E\u043D\u0446\u0430")), sum.overdue > 0 && /*#__PURE__*/React.createElement(MD.Alert, {
    tone: "warning",
    title: "Просрочено платежей: " + sum.overdue,
    action: /*#__PURE__*/React.createElement(MD.Button, {
      size: "sm",
      variant: "ghost",
      onClick: () => onTab("monthly")
    }, "\u041E\u0442\u043A\u0440\u044B\u0442\u044C")
  }), /*#__PURE__*/React.createElement(PassiveCard, {
    data: data,
    onTab: onTab
  }), /*#__PURE__*/React.createElement(CategoryDonut, {
    data: data
  }), /*#__PURE__*/React.createElement(IncomeCard, {
    data: data
  }));
}
function MobileDaily({
  data,
  onDelete
}) {
  const days = {};
  data.daily.forEach(d => (days[d.day] = days[d.day] || []).push(d));
  const keys = Object.keys(days).map(Number).sort((a, b) => b - a);
  const total = data.daily.reduce((a, x) => a + Math.round(x.amount * 100), 0) / 100;
  const WDN = ["вс", "пн", "вт", "ср", "чт", "пт", "сб"];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(MD.Card, {
    padding: 16,
    style: {
      display: "flex",
      justifyContent: "space-between",
      alignItems: "center"
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-secondary)"
    }
  }, "\u041F\u043E\u0432\u0441\u0435\u0434\u043D\u0435\u0432\u043D\u044B\u0435 \u0437\u0430 \u043C\u0430\u0440\u0442"), /*#__PURE__*/React.createElement(MD.Amount, {
    value: total,
    size: 22
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: "right"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-secondary)"
    }
  }, "\u0421\u0435\u0433\u043E\u0434\u043D\u044F"), /*#__PURE__*/React.createElement(MD.Amount, {
    value: (days[12] || []).reduce((a, x) => a + x.amount, 0),
    size: "sm"
  }))), /*#__PURE__*/React.createElement(MD.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, keys.length === 0 && /*#__PURE__*/React.createElement(MD.EmptyState, {
    compact: true,
    icon: "receipt",
    title: "\u0420\u0430\u0441\u0445\u043E\u0434\u043E\u0432 \u043F\u043E\u043A\u0430 \u043D\u0435\u0442",
    text: "\u041D\u0430\u0436\u043C\u0438\u0442\u0435 \xAB\u0420\u0430\u0441\u0445\u043E\u0434\xBB, \u0432\u0432\u0435\u0434\u0438\u0442\u0435 \u0441\u0443\u043C\u043C\u0443 \u0438 \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u043A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044E."
  }), keys.map(d => /*#__PURE__*/React.createElement("div", {
    key: d
  }, /*#__PURE__*/React.createElement(MD.DayHeader, {
    label: (d === 12 ? "Сегодня, " : d === 11 ? "Вчера, " : WDN[new Date(2026, 2, d).getDay()] + ", ") + d + " марта",
    total: days[d].reduce((a, x) => a + Math.round(x.amount * 100), 0) / 100
  }), days[d].map((t, i) => /*#__PURE__*/React.createElement(MD.TransactionRow, {
    key: t.id,
    title: t.title,
    category: t.category,
    article: t.article,
    amount: t.amount,
    original: t.original,
    divider: i < days[d].length - 1,
    onClick: () => onDelete(t)
  }))))));
}
function AddExpenseSheet({
  articles,
  onClose,
  onSave
}) {
  const [amount, setAmount] = React.useState("");
  const [cur, setCur] = React.useState("BYN");
  const [cat, setCat] = React.useState("Продукты");
  const [title, setTitle] = React.useState("");
  const [article, setArticle] = React.useState("");
  const rate = {
    BYN: 1,
    USD: 3.1,
    EUR: 3.38,
    RUB: 0.0352
  }[cur];
  const num = parseMoney(amount);
  const save = () => onSave({
    id: "n" + Date.now(),
    day: 12,
    title: title || cat,
    category: cat,
    article: article || undefined,
    amount: Math.round(num * rate * 100) / 100,
    original: cur !== "BYN" ? {
      amount: num,
      currency: cur,
      rate
    } : undefined
  });
  return /*#__PURE__*/React.createElement(Sheet, {
    title: "\u041D\u043E\u0432\u044B\u0439 \u0440\u0430\u0441\u0445\u043E\u0434",
    subtitle: "\u0441\u0435\u0433\u043E\u0434\u043D\u044F, 12 \u043C\u0430\u0440\u0442\u0430",
    onClose: onClose,
    footer: /*#__PURE__*/React.createElement(MD.Button, {
      size: "lg",
      fullWidth: true,
      icon: "check",
      disabled: !num,
      onClick: save
    }, "\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C")
  }, /*#__PURE__*/React.createElement(MD.MoneyInput, {
    size: "lg",
    value: amount,
    onChange: setAmount,
    currency: cur,
    onCurrencyChange: setCur,
    baseCurrency: "BYN",
    rate: String(rate).replace(".", ","),
    autoFocus: true
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(4, 1fr)",
      gap: 6
    }
  }, DAILY_CATS.map(c => /*#__PURE__*/React.createElement("button", {
    key: c,
    type: "button",
    onClick: () => setCat(c),
    style: {
      display: "flex",
      flexDirection: "column",
      alignItems: "center",
      gap: 6,
      padding: "8px 2px",
      borderRadius: 12,
      cursor: "pointer",
      border: "1px solid " + (c === cat ? "var(--accent)" : "transparent"),
      background: c === cat ? "var(--accent-soft)" : "transparent",
      color: "var(--text-secondary)",
      fontSize: 11,
      lineHeight: "13px",
      minHeight: 72
    }
  }, /*#__PURE__*/React.createElement(MD.CategoryIcon, {
    category: c,
    size: 36
  }), c))), /*#__PURE__*/React.createElement(MD.Input, {
    placeholder: "\u041E\u043F\u0438\u0441\u0430\u043D\u0438\u0435 (\u043D\u0435\u043E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u043E)",
    value: title,
    onChange: e => setTitle(e.target.value)
  }), /*#__PURE__*/React.createElement(MD.Select, {
    label: "\u0421\u0442\u0430\u0442\u044C\u044F \u0431\u044E\u0434\u0436\u0435\u0442\u0430",
    value: article,
    onChange: setArticle,
    placeholder: "\u0411\u0435\u0437 \u0441\u0442\u0430\u0442\u044C\u0438",
    options: articles.map(a => a.name)
  }));
}
Object.assign(window, {
  MobileHome,
  MobileDaily,
  AddExpenseSheet
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/m-daily.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/m-monthly.jsx
try { (() => {
const MM = window.DesignSystem_429cd3;
const ARTICLE_ICONS = ["car", "trees", "house", "baby", "paw-print", "sprout", "graduation-cap", "heart-pulse", "plane", "dumbbell", "smartphone", "gift"];
const ARTICLE_COLORS = ["var(--cat-1)", "var(--cat-2)", "var(--cat-3)", "var(--cat-4)", "var(--cat-5)", "var(--cat-6)", "var(--cat-7)", "var(--cat-12)"];
const ALL_CATS = Object.keys(MM.CATEGORY_PRESETS).filter(c => c !== "Доход" && c !== "Депозит");
const kop = x => Math.round(x * 100);
function MobileMonthly({
  data,
  onPay,
  onAddPayment,
  onArticle
}) {
  const [filter, setFilter] = React.useState("all");
  const items = data.monthly;
  const total = items.filter(m => !m.paused).reduce((a, m) => a + kop(m.amount), 0) / 100;
  const paid = items.filter(m => m.status === "paid").reduce((a, m) => a + kop(m.amount), 0) / 100;
  const groups = data.articles.map(a => ({
    a,
    list: items.filter(m => m.article === a.name)
  }));
  const loose = items.filter(m => !data.articles.some(a => a.name === m.article));
  if (loose.length) groups.push({
    a: {
      id: "none",
      name: "Без статьи",
      icon: "circle-ellipsis",
      color: "var(--cat-10)"
    },
    list: loose
  });
  const show = m => filter === "all" || (filter === "open" ? m.status !== "paid" : m.status === "paid");
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(MM.Card, {
    padding: 16,
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(3, 1fr)",
      gap: 8
    }
  }, [["План", total], ["Оплачено", paid], ["Осталось", (kop(total) - kop(paid)) / 100]].map(([l, v]) => /*#__PURE__*/React.createElement("div", {
    key: l,
    style: {
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, l), /*#__PURE__*/React.createElement(MM.Amount, {
    value: v,
    size: "sm",
    cents: false
  })))), /*#__PURE__*/React.createElement(MM.SegmentedControl, {
    fullWidth: true,
    size: "sm",
    value: filter,
    onChange: setFilter,
    options: [{
      value: "all",
      label: "Все"
    }, {
      value: "open",
      label: "К оплате"
    }, {
      value: "paid",
      label: "Оплачено"
    }]
  }), groups.map(({
    a,
    list
  }) => {
    const dailyFact = data.daily.filter(d => d.article === a.name).reduce((s, d) => s + kop(d.amount), 0);
    const paidA = list.filter(m => m.status === "paid").reduce((s, m) => s + kop(m.amount), 0);
    const openA = list.filter(m => m.status !== "paid" && !m.paused).reduce((s, m) => s + kop(m.amount), 0);
    const visible = list.filter(show);
    return /*#__PURE__*/React.createElement(MM.Card, {
      key: a.id,
      padding: 0,
      style: {
        overflow: "hidden"
      }
    }, /*#__PURE__*/React.createElement("div", {
      onClick: a.id !== "none" ? () => onArticle(a) : undefined,
      style: {
        display: "flex",
        alignItems: "center",
        gap: 12,
        padding: "14px 16px",
        cursor: a.id !== "none" ? "pointer" : undefined
      }
    }, /*#__PURE__*/React.createElement(MM.CategoryIcon, {
      icon: a.icon,
      color: a.color,
      size: 40
    }), /*#__PURE__*/React.createElement("div", {
      style: {
        flex: 1,
        minWidth: 0
      }
    }, /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 16,
        fontWeight: 600
      }
    }, a.name), /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 13,
        color: "var(--text-tertiary)"
      }
    }, list.length, " \u043F\u043B\u0430\u0442\u0435\u0436", list.length === 1 ? "" : list.length > 1 && list.length < 5 ? "а" : "ей", a.limit ? " · лимит " + fmt(a.limit, {
      cents: false
    }) + " BYN" : "")), /*#__PURE__*/React.createElement(MM.Amount, {
      value: (paidA + openA + dailyFact) / 100,
      size: "sm",
      cents: false
    }), a.id !== "none" && /*#__PURE__*/React.createElement(MM.Icon, {
      name: "chevron-right",
      size: 18,
      style: {
        color: "var(--text-tertiary)"
      }
    })), a.limit > 0 && /*#__PURE__*/React.createElement("div", {
      style: {
        padding: "0 16px 12px"
      }
    }, /*#__PURE__*/React.createElement(MM.ProgressBar, {
      value: (paidA + dailyFact) / 100,
      reserved: openA / 100,
      max: a.limit,
      height: 6,
      label: dailyFact ? "вкл. повседневные " + fmt(dailyFact / 100) : "оплачено " + fmt(paidA / 100),
      showPercent: true
    })), visible.map(m => /*#__PURE__*/React.createElement(ListRow, {
      key: m.id,
      category: m.category,
      title: m.title + (m.paused ? " · пауза" : ""),
      sub: m.paused ? "приостановлен" : (m.meter && m.meter.cur ? fmt(m.meter.cur - m.meter.prev, {
        cents: false
      }) + " " + m.meter.unit + " · " : "") + dueText(m) + (m.source ? " · из «" + m.source + "»" : ""),
      subTone: m.status === "overdue" ? "var(--status-overdue-fg)" : null,
      right: /*#__PURE__*/React.createElement(MM.Amount, {
        value: m.amount,
        size: "sm",
        tone: m.status === "paid" || m.paused ? "muted" : "default",
        strike: m.paused
      }),
      badge: !m.paused && /*#__PURE__*/React.createElement(MM.Badge, {
        status: m.status,
        size: "sm"
      }),
      onClick: () => onPay(m, "monthly")
    })), list.length === 0 && /*#__PURE__*/React.createElement("div", {
      style: {
        padding: "4px 16px 12px",
        fontSize: 13,
        color: "var(--text-tertiary)",
        borderTop: "1px solid var(--border-subtle)",
        paddingTop: 12
      }
    }, "\u041F\u043B\u0430\u0442\u0435\u0436\u0435\u0439 \u043F\u043E\u043A\u0430 \u043D\u0435\u0442. \u0414\u043E\u0431\u0430\u0432\u044C\u0442\u0435 \u043F\u0435\u0440\u0432\u044B\u0439 \u2014 \u043E\u043D \u0431\u0443\u0434\u0435\u0442 \u043F\u043E\u0432\u0442\u043E\u0440\u044F\u0442\u044C\u0441\u044F \u043A\u0430\u0436\u0434\u044B\u0439 \u043C\u0435\u0441\u044F\u0446."), /*#__PURE__*/React.createElement("div", {
      style: {
        borderTop: "1px solid var(--border-subtle)",
        padding: 6
      }
    }, /*#__PURE__*/React.createElement(MM.Button, {
      variant: "ghost",
      size: "sm",
      icon: "plus",
      onClick: () => onAddPayment(a.id === "none" ? "" : a.name),
      style: {
        color: "var(--accent-soft-text)"
      }
    }, "\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C \u043F\u043B\u0430\u0442\u0451\u0436")));
  }), /*#__PURE__*/React.createElement(MM.Button, {
    variant: "secondary",
    size: "lg",
    icon: "folder-plus",
    fullWidth: true,
    onClick: () => onArticle(null)
  }, "\u041D\u043E\u0432\u0430\u044F \u0441\u0442\u0430\u0442\u044C\u044F \u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)",
      textAlign: "center",
      padding: "0 16px"
    }
  }, "\u0421\u0442\u0430\u0442\u044C\u044F \u0433\u0440\u0443\u043F\u043F\u0438\u0440\u0443\u0435\u0442 \u043F\u043B\u0430\u0442\u0435\u0436\u0438 \u0438 \u0437\u0430\u0434\u0430\u0451\u0442 \u043B\u0438\u043C\u0438\u0442. \u041A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044F \u043D\u0443\u0436\u043D\u0430 \u0434\u043B\u044F \u0441\u0442\u0430\u0442\u0438\u0441\u0442\u0438\u043A\u0438."));
}
function ArticleSheet({
  article,
  onClose,
  onSave,
  onArchive
}) {
  const [name, setName] = React.useState(article ? article.name : "");
  const [icon, setIcon] = React.useState(article ? article.icon : "trees");
  const [color, setColor] = React.useState(article ? article.color : "var(--cat-12)");
  const [limit, setLimit] = React.useState(article && article.limit ? String(article.limit) : "");
  return /*#__PURE__*/React.createElement(Sheet, {
    title: article ? "Статья «" + article.name + "»" : "Новая статья",
    subtitle: "\u041D\u0430\u043F\u0440\u0438\u043C\u0435\u0440: \u0414\u0435\u0440\u0435\u0432\u043D\u044F, \u0410\u0432\u0442\u043E\u043C\u043E\u0431\u0438\u043B\u044C, \u0414\u0435\u0442\u0438, \u0416\u0438\u0432\u043E\u0442\u043D\u044B\u0435",
    onClose: onClose,
    footer: /*#__PURE__*/React.createElement(React.Fragment, null, article && /*#__PURE__*/React.createElement(MM.Button, {
      variant: "ghost",
      icon: "archive",
      onClick: onArchive
    }, "\u0412 \u0430\u0440\u0445\u0438\u0432"), /*#__PURE__*/React.createElement(MM.Button, {
      size: "lg",
      fullWidth: true,
      icon: "check",
      disabled: !name.trim(),
      onClick: () => onSave({
        id: article ? article.id : "a" + Date.now(),
        name: name.trim(),
        icon,
        color,
        limit: parseMoney(limit)
      })
    }, article ? "Сохранить" : "Создать статью"))
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(MM.CategoryIcon, {
    icon: icon,
    color: color,
    size: 48
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement(MM.Input, {
    placeholder: "\u041D\u0430\u0437\u0432\u0430\u043D\u0438\u0435 \u0441\u0442\u0430\u0442\u044C\u0438",
    value: name,
    onChange: e => setName(e.target.value),
    autoFocus: !article
  }))), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 500,
      color: "var(--text-secondary)",
      marginBottom: 8
    }
  }, "\u0418\u043A\u043E\u043D\u043A\u0430"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(6, 1fr)",
      gap: 6
    }
  }, ARTICLE_ICONS.map(ic => /*#__PURE__*/React.createElement("button", {
    key: ic,
    type: "button",
    onClick: () => setIcon(ic),
    style: {
      height: 48,
      borderRadius: 12,
      border: "1px solid " + (ic === icon ? "var(--accent)" : "var(--border-subtle)"),
      background: ic === icon ? "var(--accent-soft)" : "transparent",
      color: ic === icon ? "var(--accent-soft-text)" : "var(--text-secondary)",
      display: "flex",
      alignItems: "center",
      justifyContent: "center",
      cursor: "pointer"
    }
  }, /*#__PURE__*/React.createElement(MM.Icon, {
    name: ic,
    size: 22
  }))))), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 500,
      color: "var(--text-secondary)",
      marginBottom: 8
    }
  }, "\u0426\u0432\u0435\u0442"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 10
    }
  }, ARTICLE_COLORS.map(c => /*#__PURE__*/React.createElement("button", {
    key: c,
    type: "button",
    "aria-label": "\u0426\u0432\u0435\u0442",
    onClick: () => setColor(c),
    style: {
      width: 32,
      height: 32,
      borderRadius: "50%",
      background: c,
      cursor: "pointer",
      border: 0,
      boxShadow: c === color ? "0 0 0 2px var(--surface-card), 0 0 0 4px " + c : "none"
    }
  })))), /*#__PURE__*/React.createElement(MM.MoneyInput, {
    label: "\u041C\u0435\u0441\u044F\u0447\u043D\u044B\u0439 \u043B\u0438\u043C\u0438\u0442 (\u043D\u0435\u043E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u043E)",
    value: limit,
    onChange: setLimit,
    currencies: ["BYN"]
  }));
}
function PaymentSheet({
  kind,
  articles,
  preset,
  passives = [],
  monthly = [],
  onClose,
  onSave
}) {
  const util = kind === "utilities" || preset === "ЖКХ";
  const [title, setTitle] = React.useState("");
  const [amount, setAmount] = React.useState("");
  const [day, setDay] = React.useState(util ? "25" : "15");
  const [cat, setCat] = React.useState(util ? "ЖКХ" : "Прочее");
  const [article, setArticle] = React.useState(preset || "");
  const [repeat, setRepeat] = React.useState(true);
  const [meter, setMeter] = React.useState(false);
  const [source, setSource] = React.useState("main");
  const save = () => onSave({
    id: "x" + Date.now(),
    title: title.trim(),
    category: cat,
    amount: parseMoney(amount),
    due: Number(day),
    status: "pending",
    article: article || undefined,
    repeat,
    meter: meter ? {
      prev: 0,
      cur: 0,
      tariff: 0,
      unit: "ед."
    } : undefined,
    fundedBy: source !== "main" ? source : undefined,
    source: source !== "main" ? (passives.find(p => p.id === source) || {}).title : undefined
  });
  return /*#__PURE__*/React.createElement(Sheet, {
    title: util ? "Новая коммунальная услуга" : "Новый ежемесячный платёж",
    subtitle: repeat ? "Появится с марта и в следующих месяцах" : "Только в марте",
    onClose: onClose,
    footer: /*#__PURE__*/React.createElement(MM.Button, {
      size: "lg",
      fullWidth: true,
      icon: "check",
      disabled: !title.trim() || !parseMoney(amount),
      onClick: save
    }, "\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C")
  }, /*#__PURE__*/React.createElement(MM.Input, {
    label: "\u041D\u0430\u0437\u0432\u0430\u043D\u0438\u0435",
    placeholder: util ? "Например, Электроэнергия" : "Например, Свет в деревне",
    value: title,
    onChange: e => setTitle(e.target.value)
  }), /*#__PURE__*/React.createElement(MM.MoneyInput, {
    label: "\u0421\u0443\u043C\u043C\u0430",
    value: amount,
    onChange: setAmount,
    currencies: ["BYN", "USD", "EUR"]
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "1fr 1.4fr",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(MM.Select, {
    label: "\u0421\u0440\u043E\u043A \u043E\u043F\u043B\u0430\u0442\u044B",
    value: day,
    onChange: setDay,
    options: Array.from({
      length: 28
    }, (_, i) => ({
      value: String(i + 1),
      label: "до " + (i + 1) + "-го"
    }))
  }), /*#__PURE__*/React.createElement(MM.Select, {
    label: "\u041A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044F",
    value: cat,
    onChange: setCat,
    options: ALL_CATS
  })), /*#__PURE__*/React.createElement(MM.Select, {
    label: "\u0421\u0442\u0430\u0442\u044C\u044F \u0431\u044E\u0434\u0436\u0435\u0442\u0430",
    value: article,
    onChange: setArticle,
    placeholder: "\u0411\u0435\u0437 \u0441\u0442\u0430\u0442\u044C\u0438",
    options: articles.map(a => a.name)
  }), /*#__PURE__*/React.createElement(SourceField, {
    value: source,
    onChange: setSource,
    passives: passives,
    monthly: monthly,
    amount: parseMoney(amount)
  }), /*#__PURE__*/React.createElement(MM.Switch, {
    checked: repeat,
    onChange: setRepeat,
    label: "\u041F\u043E\u0432\u0442\u043E\u0440\u044F\u0442\u044C \u043A\u0430\u0436\u0434\u044B\u0439 \u043C\u0435\u0441\u044F\u0446",
    description: "\u041F\u0440\u043E\u0448\u043B\u044B\u0435 \u043C\u0435\u0441\u044F\u0446\u044B \u043D\u0435 \u0438\u0437\u043C\u0435\u043D\u044F\u0442\u0441\u044F"
  }), util && /*#__PURE__*/React.createElement(MM.Switch, {
    checked: meter,
    onChange: setMeter,
    label: "\u0412\u0432\u043E\u0434\u0438\u0442\u044C \u043F\u043E\u043A\u0430\u0437\u0430\u043D\u0438\u044F \u0441\u0447\u0451\u0442\u0447\u0438\u043A\u0430",
    description: "\u0421\u0443\u043C\u043C\u0430 = (\u0442\u0435\u043A\u0443\u0449\u0435\u0435 \u2212 \u043F\u0440\u0435\u0434\u044B\u0434\u0443\u0449\u0435\u0435) \xD7 \u0442\u0430\u0440\u0438\u0444"
  }));
}
function sourceOptions(passives, monthly, itemId) {
  return [{
    value: "main",
    label: "Основной бюджет"
  }].concat(passives.filter(p => p.payout === "выплата" && !p.paused).map(p => {
    const used = monthly.filter(m => m.fundedBy === p.id && m.id !== itemId && !m.paused).reduce((a, m) => a + Math.round(m.amount * 100), 0);
    const free = (Math.round(toByn(p) * 100) - used) / 100;
    return {
      value: p.id,
      label: p.title + " · свободно " + fmt(free),
      free
    };
  }));
}
function SourceField({
  value,
  onChange,
  passives,
  monthly,
  item,
  amount
}) {
  const opts = sourceOptions(passives, monthly, item && item.id);
  const o = opts.find(x => x.value === value);
  const short = o && o.free != null && amount > o.free ? Math.round((amount - o.free) * 100) / 100 : 0;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 8
    }
  }, /*#__PURE__*/React.createElement(MM.Select, {
    label: "\u0418\u0441\u0442\u043E\u0447\u043D\u0438\u043A \u043E\u043F\u043B\u0430\u0442\u044B",
    value: value,
    onChange: onChange,
    options: opts,
    hint: "\u041F\u043B\u0430\u0442\u0451\u0436 \u043E\u0441\u0442\u0430\u0451\u0442\u0441\u044F \u0432 \u043E\u0431\u0449\u0435\u0439 \u0441\u0443\u043C\u043C\u0435 \u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432"
  }), short > 0 && /*#__PURE__*/React.createElement(MM.Alert, {
    tone: "warning",
    title: "Не хватает " + fmt(short) + " BYN"
  }, "\u0421\u0432\u043E\u0431\u043E\u0434\u043D\u044B\u0439 \u043E\u0441\u0442\u0430\u0442\u043E\u043A \u044D\u0442\u043E\u0433\u043E \u0434\u043E\u0445\u043E\u0434\u0430 \u043C\u0435\u043D\u044C\u0448\u0435 \u0441\u0443\u043C\u043C\u044B \u043F\u043B\u0430\u0442\u0435\u0436\u0430. \u0420\u0430\u0437\u043D\u0438\u0446\u0430 \u0431\u0443\u0434\u0435\u0442 \u043E\u043F\u043B\u0430\u0447\u0435\u043D\u0430 \u0438\u0437 \u043E\u0441\u043D\u043E\u0432\u043D\u043E\u0433\u043E \u0431\u044E\u0434\u0436\u0435\u0442\u0430."));
}
function PaySheet({
  item,
  passives = [],
  monthly = [],
  onClose,
  onPay,
  onPause,
  onDelete,
  onSource
}) {
  const m = item.meter;
  const [prev, setPrev] = React.useState(m ? String(m.prev) : "");
  const [cur, setCur] = React.useState(m ? String(m.cur) : "");
  const [tariff, setTariff] = React.useState(m ? String(m.tariff).replace(".", ",") : "");
  const calc = m ? Math.max(0, Math.round((parseMoney(cur) - parseMoney(prev)) * parseMoney(tariff) * 100) / 100) : null;
  const [amount, setAmount] = React.useState(String(item.amount).replace(".", ","));
  const [source, setSource] = React.useState(item.fundedBy || "main");
  const [confirm, setConfirm] = React.useState(false);
  const paid = item.status === "paid";
  React.useEffect(() => {
    if (calc != null) setAmount(String(calc).replace(".", ","));
  }, [prev, cur, tariff]);
  if (confirm) return /*#__PURE__*/React.createElement(Sheet, {
    title: "Удалить «" + item.title + "»?",
    onClose: onClose,
    footer: /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement(MM.Button, {
      variant: "secondary",
      fullWidth: true,
      onClick: () => setConfirm(false)
    }, "\u041E\u0442\u043C\u0435\u043D\u0430"), /*#__PURE__*/React.createElement(MM.Button, {
      variant: "danger",
      fullWidth: true,
      icon: "trash-2",
      onClick: onDelete
    }, "\u0423\u0434\u0430\u043B\u0438\u0442\u044C"))
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      lineHeight: "22px",
      color: "var(--text-secondary)"
    }
  }, "\u041F\u043B\u0430\u0442\u0451\u0436 \u0438\u0441\u0447\u0435\u0437\u043D\u0435\u0442 \u0441 \u043C\u0430\u0440\u0442\u0430 \u0438 \u0438\u0437 \u0431\u0443\u0434\u0443\u0449\u0438\u0445 \u043C\u0435\u0441\u044F\u0446\u0435\u0432. \u042F\u043D\u0432\u0430\u0440\u044C \u0438 \u0444\u0435\u0432\u0440\u0430\u043B\u044C \u043D\u0435 \u0438\u0437\u043C\u0435\u043D\u044F\u0442\u0441\u044F."));
  return /*#__PURE__*/React.createElement(Sheet, {
    title: item.title,
    subtitle: (item.article ? item.article + " · " : "") + dueText(item),
    onClose: onClose,
    footer: paid ? /*#__PURE__*/React.createElement(MM.Button, {
      variant: "secondary",
      size: "lg",
      fullWidth: true,
      onClick: onClose
    }, "\u0417\u0430\u043A\u0440\u044B\u0442\u044C") : /*#__PURE__*/React.createElement(MM.Button, {
      size: "lg",
      fullWidth: true,
      icon: "check",
      onClick: () => onPay(parseMoney(amount), source)
    }, "\u041E\u0442\u043C\u0435\u0442\u0438\u0442\u044C \u043E\u043F\u043B\u0430\u0442\u0443")
  }, m && /*#__PURE__*/React.createElement(MM.Card, {
    variant: "sunken",
    padding: 14,
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 600,
      color: "var(--text-secondary)"
    }
  }, "\u041F\u043E\u043A\u0430\u0437\u0430\u043D\u0438\u044F \u0441\u0447\u0451\u0442\u0447\u0438\u043A\u0430, ", m.unit), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "1fr 1fr 1fr",
      gap: 8
    }
  }, /*#__PURE__*/React.createElement(MM.Input, {
    size: "sm",
    label: "\u041F\u0440\u0435\u0434\u044B\u0434\u0443\u0449\u0435\u0435",
    value: prev,
    onChange: e => setPrev(e.target.value)
  }), /*#__PURE__*/React.createElement(MM.Input, {
    size: "sm",
    label: "\u0422\u0435\u043A\u0443\u0449\u0435\u0435",
    value: cur,
    onChange: e => setCur(e.target.value)
  }), /*#__PURE__*/React.createElement(MM.Input, {
    size: "sm",
    label: "\u0422\u0430\u0440\u0438\u0444",
    value: tariff,
    onChange: e => setTariff(e.target.value)
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-secondary)",
      fontFeatureSettings: "var(--num-features)"
    }
  }, "\u0420\u0430\u0441\u0445\u043E\u0434 ", fmt(parseMoney(cur) - parseMoney(prev), {
    cents: false
  }), " ", m.unit, " \u2192 ", /*#__PURE__*/React.createElement("b", {
    style: {
      color: "var(--text-primary)"
    }
  }, fmt(calc), " BYN"))), /*#__PURE__*/React.createElement(SourceField, {
    value: source,
    onChange: v => {
      setSource(v);
      onSource && onSource(v);
    },
    passives: passives,
    monthly: monthly,
    item: item,
    amount: parseMoney(amount)
  }), paid ? /*#__PURE__*/React.createElement(MM.Alert, {
    tone: "success",
    title: "Оплачено " + fmt(item.amount) + " BYN"
  }, item.paidOn || "в марте") : /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement(MM.MoneyInput, {
    label: m ? "Сумма к оплате" : "Фактическая сумма",
    value: amount,
    onChange: setAmount,
    currencies: ["BYN"]
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, "\u0418\u0437\u043C\u0435\u043D\u0435\u043D\u0438\u0435 \u0441\u0443\u043C\u043C\u044B \u043A\u0430\u0441\u0430\u0435\u0442\u0441\u044F \u0442\u043E\u043B\u044C\u043A\u043E \u043C\u0430\u0440\u0442\u0430. \u0428\u0430\u0431\u043B\u043E\u043D \u0438 \u043F\u0440\u043E\u0448\u043B\u044B\u0435 \u043C\u0435\u0441\u044F\u0446\u044B \u043D\u0435 \u043C\u0435\u043D\u044F\u044E\u0442\u0441\u044F.")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 8
    }
  }, /*#__PURE__*/React.createElement(MM.Button, {
    variant: "ghost",
    size: "sm",
    icon: item.paused ? "play" : "pause",
    onClick: onPause
  }, item.paused ? "Возобновить" : "Приостановить"), /*#__PURE__*/React.createElement(MM.Button, {
    variant: "ghost",
    size: "sm",
    icon: "trash-2",
    onClick: () => setConfirm(true),
    style: {
      color: "var(--danger)"
    }
  }, "\u0423\u0434\u0430\u043B\u0438\u0442\u044C")));
}
Object.assign(window, {
  MobileMonthly,
  ArticleSheet,
  PaymentSheet,
  PaySheet
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/m-monthly.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/m-passive.jsx
try { (() => {
const MP = window.DesignSystem_429cd3;
const PASSIVE_TYPES = {
  deposit: ["Депозит", "landmark"],
  rent: ["Аренда", "key-round"],
  other: ["Другое", "sparkles"]
};
const toByn = p => Math.round(p.amount * (p.currency === "BYN" ? 1 : p.fx || 1) * 100) / 100;
const kp = x => Math.round(x * 100);
function passiveStats(data) {
  const live = data.passive.filter(p => !p.paused);
  const pay = live.filter(p => p.payout === "выплата");
  const monthly = pay.reduce((a, p) => a + kp(toByn(p)), 0) / 100;
  const received = pay.filter(p => p.received).reduce((a, p) => a + kp(toByn(p)), 0) / 100;
  const covered = data.monthly.filter(m => m.fundedBy && !m.paused).reduce((a, m) => a + kp(m.amount), 0) / 100;
  const capitalized = live.filter(p => p.payout === "капитализация");
  return {
    monthly,
    received,
    expected: (kp(monthly) - kp(received)) / 100,
    covered,
    free: (kp(monthly) - kp(covered)) / 100,
    capitalized
  };
}
function MobilePassive({
  data,
  onEdit,
  onConfirm
}) {
  const s = passiveStats(data);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(MP.Card, {
    padding: 16
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-secondary)"
    }
  }, "\u041F\u0430\u0441\u0441\u0438\u0432\u043D\u044B\u0439 \u0434\u043E\u0445\u043E\u0434 \u0432 \u043C\u0435\u0441\u044F\u0446"), /*#__PURE__*/React.createElement(MP.Amount, {
    value: s.monthly,
    size: 28,
    tone: "income",
    sign: "auto"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "1fr 1fr",
      gap: 12,
      marginTop: 14
    }
  }, [["Получено", s.received, "default"], ["Ожидается", s.expected, "forecast"], ["На платежи", s.covered, "default"], ["Свободно", s.free, s.free < 0 ? "deficit" : "default"]].map(([l, v, t]) => /*#__PURE__*/React.createElement("div", {
    key: l
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, l), /*#__PURE__*/React.createElement(MP.Amount, {
    value: v,
    size: "sm",
    tone: t
  })))), s.free < 0 && /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 12
    }
  }, /*#__PURE__*/React.createElement(MP.Alert, {
    tone: "danger",
    title: "Распределено больше, чем приносит: " + fmt(-s.free) + " BYN"
  }, "\u0420\u0430\u0437\u043D\u0438\u0446\u0430 \u0431\u0443\u0434\u0435\u0442 \u043E\u043F\u043B\u0430\u0447\u0435\u043D\u0430 \u0438\u0437 \u043E\u0441\u043D\u043E\u0432\u043D\u043E\u0433\u043E \u0431\u044E\u0434\u0436\u0435\u0442\u0430."))), data.passive.length === 0 && /*#__PURE__*/React.createElement(MP.Card, null, /*#__PURE__*/React.createElement(MP.EmptyState, {
    icon: "landmark",
    title: "\u0418\u0441\u0442\u043E\u0447\u043D\u0438\u043A\u043E\u0432 \u043F\u043E\u043A\u0430 \u043D\u0435\u0442",
    text: "\u0414\u043E\u0431\u0430\u0432\u044C\u0442\u0435 \u0434\u0435\u043F\u043E\u0437\u0438\u0442, \u0430\u0440\u0435\u043D\u0434\u0443 \u0438\u043B\u0438 \u0434\u0440\u0443\u0433\u043E\u0439 \u0440\u0435\u0433\u0443\u043B\u044F\u0440\u043D\u044B\u0439 \u0434\u043E\u0445\u043E\u0434, \u043A\u043E\u0442\u043E\u0440\u044B\u0439 \u043D\u0435 \u0442\u0440\u0435\u0431\u0443\u0435\u0442 \u0440\u0430\u0431\u043E\u0442\u044B."
  })), data.passive.map(p => {
    const [tl, ic] = PASSIVE_TYPES[p.type] || PASSIVE_TYPES.other;
    const cov = data.monthly.filter(m => m.fundedBy === p.id && !m.paused);
    const covSum = cov.reduce((a, m) => a + kp(m.amount), 0) / 100;
    const byn = toByn(p);
    const cap = p.payout === "капитализация";
    return /*#__PURE__*/React.createElement(MP.Card, {
      key: p.id,
      padding: 0,
      style: {
        overflow: "hidden",
        opacity: p.paused ? 0.6 : 1
      }
    }, /*#__PURE__*/React.createElement("div", {
      onClick: () => onEdit(p),
      style: {
        display: "flex",
        alignItems: "center",
        gap: 12,
        padding: "14px 16px",
        cursor: "pointer"
      }
    }, /*#__PURE__*/React.createElement(MP.CategoryIcon, {
      icon: ic,
      color: "var(--cat-1)",
      size: 40
    }), /*#__PURE__*/React.createElement("div", {
      style: {
        flex: 1,
        minWidth: 0
      }
    }, /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 16,
        fontWeight: 600,
        whiteSpace: "nowrap",
        overflow: "hidden",
        textOverflow: "ellipsis"
      }
    }, p.title), /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 13,
        color: "var(--text-tertiary)",
        whiteSpace: "nowrap",
        overflow: "hidden",
        textOverflow: "ellipsis"
      }
    }, [tl, p.bank, p.type === "deposit" && p.rate ? String(p.rate).replace(".", ",") + "% годовых" : null, cap ? "капитализация" : p.day + "-го числа"].filter(Boolean).join(" · "))), /*#__PURE__*/React.createElement("div", {
      style: {
        display: "flex",
        flexDirection: "column",
        alignItems: "flex-end",
        gap: 4
      }
    }, /*#__PURE__*/React.createElement(MP.Amount, {
      value: p.amount,
      currency: p.currency,
      size: "sm",
      tone: p.received ? "income" : "forecast",
      sign: "auto"
    }), p.paused ? /*#__PURE__*/React.createElement(MP.Badge, {
      status: "cancelled",
      size: "sm"
    }, "\u041F\u0430\u0443\u0437\u0430") : /*#__PURE__*/React.createElement(MP.Badge, {
      status: p.received ? "paid" : "expected",
      size: "sm"
    }, p.received ? cap ? "Начислено" : "Получено" : "Ожидается"))), p.type === "deposit" && p.capital > 0 && /*#__PURE__*/React.createElement("div", {
      style: {
        display: "flex",
        justifyContent: "space-between",
        padding: "0 16px 12px",
        fontSize: 13,
        color: "var(--text-secondary)"
      }
    }, /*#__PURE__*/React.createElement("span", null, "\u041A\u0430\u043F\u0438\u0442\u0430\u043B"), /*#__PURE__*/React.createElement(MP.Amount, {
      value: p.capital,
      currency: p.currency,
      size: "xs"
    })), !cap && /*#__PURE__*/React.createElement("div", {
      style: {
        padding: "0 16px 12px"
      }
    }, /*#__PURE__*/React.createElement(MP.ProgressBar, {
      value: covSum,
      max: byn,
      height: 6,
      tone: covSum > byn ? "danger" : "accent",
      label: cov.length ? "Покрывает: " + cov.map(m => m.title).join(", ") : "Не привязан к платежам",
      showPercent: cov.length > 0
    })), cap && /*#__PURE__*/React.createElement("div", {
      style: {
        padding: "0 16px 12px",
        fontSize: 12,
        color: "var(--text-tertiary)"
      }
    }, "\u041F\u0440\u043E\u0446\u0435\u043D\u0442\u044B \u043F\u0440\u0438\u0431\u0430\u0432\u043B\u044F\u044E\u0442\u0441\u044F \u043A \u0432\u043A\u043B\u0430\u0434\u0443: \u044D\u0442\u043E \u0434\u043E\u0445\u043E\u0434, \u043D\u043E \u043D\u0435 \u0441\u0432\u043E\u0431\u043E\u0434\u043D\u044B\u0435 \u0434\u0435\u043D\u044C\u0433\u0438 \u0432 \u0431\u044E\u0434\u0436\u0435\u0442\u0435."), !p.received && !p.paused && /*#__PURE__*/React.createElement("div", {
      style: {
        borderTop: "1px solid var(--border-subtle)",
        padding: 6,
        display: "flex"
      }
    }, /*#__PURE__*/React.createElement(MP.Button, {
      variant: "ghost",
      size: "sm",
      icon: "check",
      onClick: () => onConfirm(p),
      style: {
        color: "var(--accent-soft-text)"
      }
    }, cap ? "Подтвердить начисление" : "Подтвердить получение")));
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)",
      textAlign: "center",
      padding: "0 16px"
    }
  }, "\u041F\u043E\u043A\u0430 \u0434\u043E\u0445\u043E\u0434 \u043D\u0435 \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0451\u043D, \u043E\u043D \u0441\u0447\u0438\u0442\u0430\u0435\u0442\u0441\u044F \u043E\u0436\u0438\u0434\u0430\u0435\u043C\u044B\u043C \u0438 \u043D\u0435 \u0432\u0445\u043E\u0434\u0438\u0442 \u0432 \u0434\u043D\u0435\u0432\u043D\u043E\u0439 \u043B\u0438\u043C\u0438\u0442."));
}
function PassiveSheet({
  item,
  monthly,
  passives,
  onClose,
  onSave,
  onDelete
}) {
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
  const covList = item ? monthly.filter(m => m.fundedBy === item.id && !m.paused) : [];
  const [confirmDel, setConfirmDel] = React.useState(false);
  const isDep = type === "deposit";
  React.useEffect(() => {
    if (!isDep) return;
    const c = parseMoney(capital),
      r = parseMoney(rate);
    if (c && r) setAmount(String(Math.round(c * r / 100 / 12 * 100) / 100).replace(".", ","));
  }, [capital, rate, type]);
  const fxNum = currency === "BYN" ? 1 : parseMoney(fx);
  const bynAmount = Math.round(parseMoney(amount) * fxNum * 100) / 100;
  const save = () => onSave({
    id: item ? item.id : "pp" + Date.now(),
    type,
    title: title.trim(),
    bank: bank.trim() || null,
    capital: parseMoney(capital),
    rate: parseMoney(rate),
    amount: parseMoney(amount),
    currency,
    fx: fxNum,
    day: Number(day),
    payout,
    auto,
    paused,
    received: item ? item.received : false
  }, payout === "выплата" ? null : []);
  const label = t => /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 500,
      color: "var(--text-secondary)",
      marginBottom: 8
    }
  }, t);
  if (confirmDel) return /*#__PURE__*/React.createElement(Sheet, {
    title: "Удалить «" + item.title + "»?",
    onClose: onClose,
    footer: /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement(MP.Button, {
      variant: "secondary",
      fullWidth: true,
      onClick: () => setConfirmDel(false)
    }, "\u041E\u0442\u043C\u0435\u043D\u0430"), /*#__PURE__*/React.createElement(MP.Button, {
      variant: "danger",
      fullWidth: true,
      icon: "trash-2",
      onClick: onDelete
    }, "\u0423\u0434\u0430\u043B\u0438\u0442\u044C"))
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      lineHeight: "22px",
      color: "var(--text-secondary)"
    }
  }, "\u041E\u0436\u0438\u0434\u0430\u0435\u043C\u044B\u0439 \u0434\u043E\u0445\u043E\u0434 \u043F\u0435\u0440\u0435\u0441\u0442\u0430\u043D\u0435\u0442 \u0441\u043E\u0437\u0434\u0430\u0432\u0430\u0442\u044C\u0441\u044F \u0441 \u043C\u0430\u0440\u0442\u0430. \u041F\u043E\u043B\u0443\u0447\u0435\u043D\u043D\u044B\u0435 \u0440\u0430\u043D\u0435\u0435 \u0441\u0443\u043C\u043C\u044B \u043E\u0441\u0442\u0430\u043D\u0443\u0442\u0441\u044F \u0432 \u0438\u0441\u0442\u043E\u0440\u0438\u0438, \u043F\u043B\u0430\u0442\u0435\u0436\u0438 \u0432\u0435\u0440\u043D\u0443\u0442\u0441\u044F \u043D\u0430 \u043E\u0441\u043D\u043E\u0432\u043D\u043E\u0439 \u0431\u044E\u0434\u0436\u0435\u0442."));
  return /*#__PURE__*/React.createElement(Sheet, {
    title: item ? item.title : "Новый источник дохода",
    subtitle: "\u041F\u0430\u0441\u0441\u0438\u0432\u043D\u044B\u0439 \u0434\u043E\u0445\u043E\u0434",
    onClose: onClose,
    footer: /*#__PURE__*/React.createElement(React.Fragment, null, item && /*#__PURE__*/React.createElement(MP.IconButton, {
      icon: "trash-2",
      label: "\u0423\u0434\u0430\u043B\u0438\u0442\u044C",
      variant: "secondary",
      size: "lg",
      onClick: () => setConfirmDel(true)
    }), /*#__PURE__*/React.createElement(MP.Button, {
      size: "lg",
      fullWidth: true,
      icon: "check",
      disabled: !title.trim() || !parseMoney(amount),
      onClick: save
    }, item ? "Сохранить" : "Добавить"))
  }, /*#__PURE__*/React.createElement("div", null, label("Тип"), /*#__PURE__*/React.createElement(MP.SegmentedControl, {
    fullWidth: true,
    value: type,
    onChange: setType,
    options: Object.entries(PASSIVE_TYPES).map(([v, [l]]) => ({
      value: v,
      label: l
    }))
  })), /*#__PURE__*/React.createElement(MP.Input, {
    label: "\u041D\u0430\u0437\u0432\u0430\u043D\u0438\u0435",
    placeholder: isDep ? "Например, Резервный вклад" : type === "rent" ? "Например, Аренда гаража" : "Например, Дивиденды",
    value: title,
    onChange: e => setTitle(e.target.value)
  }), isDep && /*#__PURE__*/React.createElement(MP.Input, {
    label: "\u0411\u0430\u043D\u043A (\u043D\u0435\u043E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u043E)",
    value: bank,
    onChange: e => setBank(e.target.value)
  }), isDep && /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement(MP.MoneyInput, {
    label: "\u041A\u0430\u043F\u0438\u0442\u0430\u043B",
    value: capital,
    onChange: setCapital,
    currency: currency,
    onCurrencyChange: setCurrency
  }), /*#__PURE__*/React.createElement(MP.Input, {
    label: "\u0421\u0442\u0430\u0432\u043A\u0430, % \u0433\u043E\u0434\u043E\u0432\u044B\u0445",
    placeholder: "\u041D\u0430\u043F\u0440\u0438\u043C\u0435\u0440, 10",
    suffix: "%",
    inputMode: "decimal",
    value: rate,
    onChange: e => setRate(e.target.value)
  })), isDep && /*#__PURE__*/React.createElement("div", null, label("Проценты"), /*#__PURE__*/React.createElement(MP.SegmentedControl, {
    fullWidth: true,
    value: payout,
    onChange: setPayout,
    options: [{
      value: "выплата",
      label: "Выплачиваются"
    }, {
      value: "капитализация",
      label: "Капитализируются"
    }]
  })), /*#__PURE__*/React.createElement(MP.MoneyInput, {
    label: isDep ? "Доход в месяц (рассчитан, можно изменить)" : "Сумма в месяц",
    value: amount,
    onChange: setAmount,
    currency: currency,
    onCurrencyChange: setCurrency,
    baseCurrency: "BYN",
    rate: currency === "BYN" ? null : fx
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: currency === "BYN" ? "1fr" : "1fr 1fr",
      gap: 12
    }
  }, currency !== "BYN" && /*#__PURE__*/React.createElement(MP.Input, {
    label: "\u041A\u0443\u0440\u0441",
    suffix: "BYN за 1 " + currency,
    value: fx,
    onChange: e => setFx(e.target.value)
  }), /*#__PURE__*/React.createElement(MP.Select, {
    label: payout === "капитализация" ? "День начисления" : "День выплаты",
    value: day,
    onChange: setDay,
    options: Array.from({
      length: 28
    }, (_, i) => ({
      value: String(i + 1),
      label: i + 1 + "-го числа"
    }))
  })), /*#__PURE__*/React.createElement(MP.Switch, {
    checked: auto,
    onChange: setAuto,
    label: "\u041E\u0436\u0438\u0434\u0430\u0442\u044C \u043A\u0430\u0436\u0434\u044B\u0439 \u043C\u0435\u0441\u044F\u0446",
    description: "\u0421\u043E\u0437\u0434\u0430\u0432\u0430\u0442\u044C \u043E\u0436\u0438\u0434\u0430\u0435\u043C\u044B\u0439 \u0434\u043E\u0445\u043E\u0434; \u0432 \u0431\u044E\u0434\u0436\u0435\u0442 \u043F\u043E\u043F\u0430\u0434\u0451\u0442 \u043F\u043E\u0441\u043B\u0435 \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u044F"
  }), item && /*#__PURE__*/React.createElement(MP.Switch, {
    checked: paused,
    onChange: setPaused,
    label: "\u041F\u0440\u0438\u043E\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C",
    description: "\u041D\u0430\u043F\u0440\u0438\u043C\u0435\u0440, \u0432\u043A\u043B\u0430\u0434 \u0437\u0430\u043A\u0440\u044B\u0442 \u0438\u043B\u0438 \u0430\u0440\u0435\u043D\u0434\u0430 \u043F\u0440\u0435\u0440\u0432\u0430\u043D\u0430"
  }), payout === "выплата" ? /*#__PURE__*/React.createElement("div", null, label("Покрывает платежи"), covList.length === 0 ? /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)"
    }
  }, "\u041F\u043E\u043A\u0430 \u043D\u0438 \u043E\u0434\u0438\u043D \u043F\u043B\u0430\u0442\u0451\u0436 \u043D\u0435 \u043E\u043F\u043B\u0430\u0447\u0438\u0432\u0430\u0435\u0442\u0441\u044F \u0438\u0437 \u044D\u0442\u043E\u0433\u043E \u0434\u043E\u0445\u043E\u0434\u0430.") : /*#__PURE__*/React.createElement(MP.Card, {
    variant: "sunken",
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, covList.map((m, i) => /*#__PURE__*/React.createElement("div", {
    key: m.id,
    style: {
      display: "flex",
      alignItems: "center",
      gap: 10,
      padding: "10px 14px",
      borderTop: i ? "1px solid var(--border-subtle)" : "none"
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      fontSize: 14
    }
  }, m.title), /*#__PURE__*/React.createElement(MP.Amount, {
    value: m.amount,
    size: "xs"
  })))), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)",
      marginTop: 8
    }
  }, "\u0418\u0441\u0442\u043E\u0447\u043D\u0438\u043A \u043E\u043F\u043B\u0430\u0442\u044B \u0432\u044B\u0431\u0438\u0440\u0430\u0435\u0442\u0441\u044F \u0432 \u043D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0430\u0445 \u043F\u043B\u0430\u0442\u0435\u0436\u0430 \u0432 \xAB\u0415\u0436\u0435\u043C\u0435\u0441\u044F\u0447\u043D\u044B\u0445\xBB.")) : /*#__PURE__*/React.createElement(MP.Alert, {
    tone: "info"
  }, "\u041F\u0440\u0438 \u043A\u0430\u043F\u0438\u0442\u0430\u043B\u0438\u0437\u0430\u0446\u0438\u0438 \u043F\u0440\u043E\u0446\u0435\u043D\u0442\u044B \u043E\u0441\u0442\u0430\u044E\u0442\u0441\u044F \u043D\u0430 \u0432\u043A\u043B\u0430\u0434\u0435 \u0438 \u043D\u0435 \u043C\u043E\u0433\u0443\u0442 \u043F\u043E\u043A\u0440\u044B\u0432\u0430\u0442\u044C \u043F\u043B\u0430\u0442\u0435\u0436\u0438."));
}
function PassiveCard({
  data,
  onTab
}) {
  const s = passiveStats(data);
  const cov = data.monthly.filter(m => m.fundedBy && !m.paused);
  const capUsd = s.capitalized.reduce((a, p) => a + p.amount, 0);
  return /*#__PURE__*/React.createElement(MP.Card, {
    padding: 16
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 10,
      marginBottom: 12
    }
  }, /*#__PURE__*/React.createElement(MP.CategoryIcon, {
    category: "\u0414\u0435\u043F\u043E\u0437\u0438\u0442",
    size: 36
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 16,
      fontWeight: 600
    }
  }, "\u041F\u0430\u0441\u0441\u0438\u0432\u043D\u044B\u0439 \u0434\u043E\u0445\u043E\u0434"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, data.passive.filter(p => !p.paused).length, " \u0438\u0441\u0442\u043E\u0447\u043D\u0438\u043A\u0430")), /*#__PURE__*/React.createElement(MP.IconButton, {
    icon: "chevron-right",
    label: "\u041F\u0430\u0441\u0441\u0438\u0432\u043D\u044B\u0439 \u0434\u043E\u0445\u043E\u0434",
    size: "sm",
    onClick: () => onTab("passive")
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "1fr 1fr",
      gap: 12,
      marginBottom: 14
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, "\u0412 \u043C\u0435\u0441\u044F\u0446"), /*#__PURE__*/React.createElement(MP.Amount, {
    value: s.monthly,
    size: 22,
    tone: "income",
    sign: "auto"
  })), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-secondary)"
    }
  }, "\u041F\u043E\u043B\u0443\u0447\u0435\u043D\u043E"), /*#__PURE__*/React.createElement(MP.Amount, {
    value: s.received,
    size: 22
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      height: 10,
      borderRadius: 5,
      overflow: "hidden",
      background: "var(--surface-sunken)",
      gap: 2
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: Math.min(s.covered / (s.monthly || 1), 1) * 100 + "%",
      background: s.free < 0 ? "var(--danger)" : "var(--accent)"
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      background: "var(--teal-200)"
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 8,
      marginTop: 12,
      fontSize: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      width: 8,
      height: 8,
      borderRadius: 2,
      background: "var(--accent)"
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      color: "var(--text-secondary)"
    }
  }, "\u041F\u043E\u043A\u0440\u044B\u0432\u0430\u0435\u0442 \u043F\u043B\u0430\u0442\u0435\u0436\u0438"), /*#__PURE__*/React.createElement(MP.Amount, {
    value: s.covered,
    size: "xs"
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      width: 8,
      height: 8,
      borderRadius: 2,
      background: "var(--teal-200)"
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      color: "var(--text-secondary)"
    }
  }, "\u0421\u0432\u043E\u0431\u043E\u0434\u043D\u044B\u0439 \u043E\u0441\u0442\u0430\u0442\u043E\u043A"), /*#__PURE__*/React.createElement(MP.Amount, {
    value: s.free,
    size: "xs",
    tone: s.free < 0 ? "deficit" : "default"
  })), capUsd > 0 && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8
    }
  }, /*#__PURE__*/React.createElement(MP.Icon, {
    name: "refresh-cw",
    size: 12,
    style: {
      color: "var(--text-tertiary)"
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      color: "var(--text-secondary)"
    }
  }, "\u041A\u0430\u043F\u0438\u0442\u0430\u043B\u0438\u0437\u0430\u0446\u0438\u044F"), /*#__PURE__*/React.createElement(MP.Amount, {
    value: capUsd,
    currency: s.capitalized[0].currency,
    size: "xs",
    tone: "forecast"
  }))), cov.length > 0 && /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 14,
      paddingTop: 12,
      borderTop: "1px solid var(--border-subtle)"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "space-between",
      alignItems: "baseline",
      marginBottom: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      fontWeight: 600,
      letterSpacing: "var(--ls-caps)",
      textTransform: "uppercase",
      color: "var(--text-tertiary)"
    }
  }, "\u041E\u043F\u043B\u0430\u0447\u0438\u0432\u0430\u0435\u0442\u0441\u044F \u0438\u0437 \u043F\u0430\u0441\u0441\u0438\u0432\u0430 \xB7 ", cov.length), /*#__PURE__*/React.createElement(MP.Amount, {
    value: s.covered,
    size: "xs"
  })), cov.map(m => /*#__PURE__*/React.createElement("div", {
    key: m.id,
    style: {
      display: "flex",
      alignItems: "center",
      gap: 10,
      minHeight: 40
    }
  }, /*#__PURE__*/React.createElement(MP.CategoryIcon, {
    category: m.category,
    size: 28
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 14,
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, m.title), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, "\u0438\u0437 \xAB", m.source, "\xBB")), /*#__PURE__*/React.createElement(MP.Amount, {
    value: m.amount,
    size: "xs",
    tone: m.status === "paid" ? "muted" : "default"
  }), /*#__PURE__*/React.createElement(MP.Badge, {
    status: m.status,
    size: "sm",
    dot: false
  }, m.status === "paid" ? "Оплачено" : "до " + m.due)))));
}
Object.assign(window, {
  MobilePassive,
  PassiveSheet,
  PassiveCard,
  toByn
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/m-passive.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/m-screens.jsx
try { (() => {
const MX = window.DesignSystem_429cd3;
function MobileMore({
  onTab,
  sum,
  data
}) {
  const rows = [["income", "arrow-down-left", "Доходы", "получено " + fmt(sum.received) + " · ожидается " + fmt(sum.expected)], ["planned", "calendar-check", "Запланированные расходы", "осталось " + fmt(sum.leftPlanned) + " BYN"], ["deposits", "wallet-cards", "Счета и накопления", "наличные, накопительные счета"], ["stats", "chart-pie", "Статистика", "сравнение месяцев, категории"], ["settings", "settings", "Настройки", "валюты, категории, резервная копия"]];
  return /*#__PURE__*/React.createElement(MX.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, rows.map(([id, icon, t, s], i) => /*#__PURE__*/React.createElement("div", {
    key: id,
    onClick: () => onTab(id),
    style: {
      display: "flex",
      alignItems: "center",
      gap: 14,
      minHeight: 64,
      padding: "10px 16px",
      borderTop: i ? "1px solid var(--border-subtle)" : "none",
      cursor: "pointer"
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      width: 40,
      height: 40,
      borderRadius: 12,
      background: "var(--surface-sunken)",
      color: "var(--text-secondary)",
      display: "flex",
      alignItems: "center",
      justifyContent: "center"
    }
  }, /*#__PURE__*/React.createElement(MX.Icon, {
    name: icon,
    size: 20
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      fontWeight: 500
    }
  }, t), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)",
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, s)), /*#__PURE__*/React.createElement(MX.Icon, {
    name: "chevron-right",
    size: 18,
    style: {
      color: "var(--text-tertiary)"
    }
  }))));
}
function MobileIncome({
  data,
  onConfirm
}) {
  const rec = data.incomes.filter(i => i.received),
    exp = data.incomes.filter(i => !i.received);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(SectionTitle, null, "\u041F\u043E\u043B\u0443\u0447\u0435\u043D\u043E"), /*#__PURE__*/React.createElement(MX.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, rec.map((i, k) => /*#__PURE__*/React.createElement(MX.TransactionRow, {
    key: i.id,
    income: true,
    title: i.title,
    article: i.date,
    time: i.regular ? "регулярный" : "разовый",
    amount: i.amount,
    original: i.original,
    divider: k < rec.length - 1
  }))), /*#__PURE__*/React.createElement(SectionTitle, null, "\u041E\u0436\u0438\u0434\u0430\u0435\u0442\u0441\u044F"), /*#__PURE__*/React.createElement(MX.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, exp.length === 0 && /*#__PURE__*/React.createElement(MX.EmptyState, {
    compact: true,
    icon: "circle-check",
    title: "\u0412\u0441\u0451 \u043F\u043E\u043B\u0443\u0447\u0435\u043D\u043E"
  }), exp.map((i, k) => /*#__PURE__*/React.createElement(ListRow, {
    key: i.id,
    category: "\u0414\u043E\u0445\u043E\u0434",
    icon: "clock",
    color: "var(--text-tertiary)",
    title: i.title,
    sub: "ожидается " + i.date,
    divider: k > 0,
    right: /*#__PURE__*/React.createElement(MX.Amount, {
      value: i.amount,
      size: "sm",
      tone: "forecast",
      approx: true
    }),
    badge: /*#__PURE__*/React.createElement(MX.Button, {
      size: "sm",
      variant: "soft",
      onClick: () => onConfirm(i)
    }, "\u041F\u043E\u043B\u0443\u0447\u0435\u043D\u043E")
  }))));
}
function MobilePlanned({
  data,
  onPay
}) {
  return /*#__PURE__*/React.createElement(MX.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, data.planned.map((p, i) => /*#__PURE__*/React.createElement(ListRow, {
    key: p.id,
    category: p.category,
    title: p.title,
    divider: i > 0,
    sub: p.paid ? "оплачено " + fmt(p.paid) + " из " + fmt(p.amount) : p.date + (p.article ? " · " + p.article : ""),
    right: /*#__PURE__*/React.createElement(MX.Amount, {
      value: p.amount - p.paid,
      size: "sm",
      tone: p.status === "moved" ? "muted" : "default"
    }),
    badge: /*#__PURE__*/React.createElement(MX.Badge, {
      status: p.status,
      size: "sm"
    }),
    onClick: () => onPay(p)
  })));
}
function MobileStats({
  data
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(MX.Card, {
    title: "\u0414\u043E\u0445\u043E\u0434\u044B \u0438 \u0440\u0430\u0441\u0445\u043E\u0434\u044B"
  }, /*#__PURE__*/React.createElement(MX.BarChart, {
    height: 150,
    activeIndex: 5,
    data: data.months.map(m => ({
      label: m.label,
      values: [m.income, m.expense]
    }))
  })), /*#__PURE__*/React.createElement(MX.Card, {
    title: "\u0414\u043D\u0435\u0432\u043D\u043E\u0439 \u043B\u0438\u043C\u0438\u0442",
    subtitle: "\u043F\u0443\u043D\u043A\u0442\u0438\u0440 \u2014 \u043F\u0440\u043E\u0433\u043D\u043E\u0437"
  }, /*#__PURE__*/React.createElement(MX.LineChart, {
    height: 110,
    points: [64, 61, 63, 58, 57, 55, 56, 52, 53, 51, 50, 50, 49, 50, 48, 47],
    forecastFrom: 11,
    baseline: 50,
    labels: ["1", "10", "20", "31"]
  })));
}
Object.assign(window, {
  MobileMore,
  MobileIncome,
  MobilePlanned,
  MobileStats
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/m-screens.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile/m-ui.jsx
try { (() => {
const MU = window.DesignSystem_429cd3;
const parseMoney = v => Math.round((parseFloat(String(v || "").replace(/\s|\u202f/g, "").replace(",", ".")) || 0) * 100) / 100;
const fmt = (v, o) => MU.FormatMoney(v, o);
function AppBar({
  title,
  month,
  onMonth,
  onBack,
  action
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 4,
      minHeight: 56,
      padding: "4px 4px 4px " + (onBack ? 4 : 16) + "px",
      background: "var(--bg-app)",
      position: "sticky",
      top: 0,
      zIndex: 4
    }
  }, onBack && /*#__PURE__*/React.createElement(MU.IconButton, {
    icon: "arrow-left",
    label: "\u041D\u0430\u0437\u0430\u0434",
    onClick: onBack
  }), /*#__PURE__*/React.createElement("h2", {
    style: {
      flex: 1,
      fontSize: 22,
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, title), action, onMonth && /*#__PURE__*/React.createElement(MU.MonthSwitcher, {
    size: "sm",
    value: month,
    onChange: onMonth
  }));
}
function TabBar({
  tab,
  onTab,
  badges = {}
}) {
  const items = [["daily", "wallet", "Повседневные"], ["monthly", "repeat", "Ежемесячные"], ["home", "house", "Главная"], ["passive", "landmark", "Пассивный"], ["more", "menu", "Ещё"]];
  return /*#__PURE__*/React.createElement("nav", {
    style: {
      position: "absolute",
      left: 0,
      right: 0,
      bottom: 0,
      height: 80,
      background: "var(--surface-card)",
      borderTop: "1px solid var(--border-subtle)",
      display: "flex",
      alignItems: "center",
      zIndex: 5
    }
  }, items.map(([id, icon, label]) => {
    const on = tab === id || id === "more" && ["income", "planned", "deposits", "stats", "settings"].includes(tab);
    if (id === "home") return /*#__PURE__*/React.createElement("button", {
      key: id,
      type: "button",
      onClick: () => onTab(id),
      style: {
        flex: 1,
        minWidth: 0,
        height: 72,
        border: 0,
        background: "transparent",
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        justifyContent: "flex-end",
        gap: 4,
        paddingBottom: 6,
        cursor: "pointer",
        color: on ? "var(--accent-soft-text)" : "var(--text-secondary)",
        fontSize: 11,
        fontWeight: 600
      }
    }, /*#__PURE__*/React.createElement("span", {
      style: {
        width: 52,
        height: 52,
        marginTop: -22,
        borderRadius: 18,
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        background: on ? "var(--accent)" : "var(--surface-card)",
        color: on ? "var(--text-on-accent)" : "var(--accent)",
        border: on ? "none" : "1px solid var(--border-default)",
        boxShadow: "var(--shadow-md)",
        transition: "background var(--dur-base) var(--ease-out)"
      }
    }, /*#__PURE__*/React.createElement(MU.Icon, {
      name: icon,
      size: 26
    })), label);
    return /*#__PURE__*/React.createElement("button", {
      key: id,
      type: "button",
      onClick: () => onTab(id),
      style: {
        flex: 1,
        minWidth: 0,
        height: 64,
        border: 0,
        background: "transparent",
        display: "flex",
        flexDirection: "column",
        alignItems: "center",
        justifyContent: "center",
        gap: 4,
        cursor: "pointer",
        color: on ? "var(--text-primary)" : "var(--text-secondary)",
        fontSize: 11,
        fontWeight: on ? 600 : 500
      }
    }, /*#__PURE__*/React.createElement("span", {
      style: {
        position: "relative",
        width: 56,
        height: 32,
        borderRadius: 16,
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        background: on ? "var(--accent-soft-hover)" : "transparent",
        color: on ? "var(--accent-soft-text)" : "inherit"
      }
    }, /*#__PURE__*/React.createElement(MU.Icon, {
      name: icon,
      size: 22
    }), badges[id] > 0 && /*#__PURE__*/React.createElement("span", {
      style: {
        position: "absolute",
        top: 2,
        right: 10,
        minWidth: 16,
        height: 16,
        padding: "0 4px",
        borderRadius: 8,
        background: "var(--danger)",
        color: "#fff",
        fontSize: 10,
        fontWeight: 700,
        display: "flex",
        alignItems: "center",
        justifyContent: "center"
      }
    }, badges[id])), /*#__PURE__*/React.createElement("span", {
      style: {
        maxWidth: "100%",
        overflow: "hidden",
        textOverflow: "ellipsis",
        whiteSpace: "nowrap",
        padding: "0 2px"
      }
    }, label));
  }));
}
function Fab({
  label,
  icon = "plus",
  onClick
}) {
  return /*#__PURE__*/React.createElement("button", {
    type: "button",
    onClick: onClick,
    style: {
      position: "absolute",
      right: 16,
      bottom: 96,
      zIndex: 6,
      height: 56,
      padding: "0 20px 0 16px",
      borderRadius: 16,
      border: 0,
      background: "var(--accent)",
      color: "var(--text-on-accent)",
      display: "flex",
      alignItems: "center",
      gap: 10,
      boxShadow: "var(--shadow-md)",
      cursor: "pointer",
      fontSize: 15,
      fontWeight: 600
    }
  }, /*#__PURE__*/React.createElement(MU.Icon, {
    name: icon,
    size: 24
  }), label);
}
function Sheet({
  title,
  subtitle,
  onClose,
  children,
  footer
}) {
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClose,
    style: {
      position: "absolute",
      inset: 0,
      zIndex: 20,
      background: "var(--surface-overlay)",
      display: "flex",
      alignItems: "flex-end"
    }
  }, /*#__PURE__*/React.createElement("div", {
    onClick: e => e.stopPropagation(),
    style: {
      width: "100%",
      maxHeight: "92%",
      background: "var(--surface-card)",
      borderRadius: "var(--radius-xl) var(--radius-xl) 0 0",
      display: "flex",
      flexDirection: "column",
      boxShadow: "var(--shadow-lg)"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 32,
      height: 4,
      borderRadius: 2,
      background: "var(--border-strong)",
      alignSelf: "center",
      margin: "12px 0 4px",
      flex: "none"
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8,
      padding: "8px 8px 8px 20px",
      flex: "none"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 18,
      fontWeight: 600
    }
  }, title), subtitle && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)"
    }
  }, subtitle)), /*#__PURE__*/React.createElement(MU.IconButton, {
    icon: "x",
    label: "\u0417\u0430\u043A\u0440\u044B\u0442\u044C",
    onClick: onClose
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      overflowY: "auto",
      padding: "4px 20px 16px",
      display: "flex",
      flexDirection: "column",
      gap: 14
    }
  }, children), footer && /*#__PURE__*/React.createElement("div", {
    style: {
      padding: "12px 20px 20px",
      borderTop: "1px solid var(--border-subtle)",
      display: "flex",
      gap: 8,
      flex: "none"
    }
  }, footer)));
}
function ListRow({
  category,
  icon,
  color,
  title,
  sub,
  subTone,
  right,
  badge,
  onClick,
  divider = true
}) {
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClick,
    style: {
      display: "flex",
      alignItems: "center",
      gap: 12,
      minHeight: 64,
      padding: "10px 16px",
      borderTop: divider ? "1px solid var(--border-subtle)" : "none",
      cursor: onClick ? "pointer" : undefined
    }
  }, /*#__PURE__*/React.createElement(MU.CategoryIcon, {
    category: category,
    icon: icon,
    color: color,
    size: 40
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 15,
      lineHeight: "20px",
      fontWeight: 500,
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, title), sub && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      lineHeight: "18px",
      color: subTone || "var(--text-tertiary)",
      whiteSpace: "nowrap",
      overflow: "hidden",
      textOverflow: "ellipsis"
    }
  }, sub)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      alignItems: "flex-end",
      gap: 4,
      flex: "none"
    }
  }, right, badge));
}
function SectionTitle({
  children,
  action
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      alignItems: "center",
      justifyContent: "space-between",
      padding: "8px 4px 0"
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      fontWeight: 600,
      letterSpacing: "var(--ls-caps)",
      textTransform: "uppercase",
      color: "var(--text-tertiary)"
    }
  }, children), action);
}
const dueText = m => m.status === "paid" ? "оплачено" + (m.paidOn ? " " + m.paidOn : "") : (m.status === "overdue" ? "просрочено с " : "до ") + m.due + " марта";
Object.assign(window, {
  AppBar,
  TabBar,
  Fab,
  Sheet,
  ListRow,
  SectionTitle,
  parseMoney,
  fmt,
  dueText
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile/m-ui.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Analytics.jsx
try { (() => {
const DS2 = window.DesignSystem_429cd3;
function Analytics({
  data,
  sum
}) {
  const [period, setPeriod] = React.useState("6m");
  const cats = [["Ипотека", 820], ["Кредит и авто", 705], ["Продукты", 220.7], ["Ремонт", 180], ["Кафе и рестораны", 7.5], ["Прочее", 166.8]];
  const top = [["Продукты", 220.7, 198.2], ["Автомобиль", 95, 140], ["Лекарства", 24.1, 61.3], ["Праздники", 45, 0], ["Транспорт", 20, 34.5]];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 12,
      flexWrap: "wrap",
      alignItems: "center"
    }
  }, /*#__PURE__*/React.createElement(DS2.SegmentedControl, {
    size: "sm",
    value: period,
    onChange: setPeriod,
    options: [{
      value: "1m",
      label: "Месяц"
    }, {
      value: "6m",
      label: "6 месяцев"
    }, {
      value: "1y",
      label: "Год"
    }]
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 200
    }
  }, /*#__PURE__*/React.createElement(DS2.Select, {
    size: "sm",
    value: "",
    placeholder: "\u0412\u0441\u0435 \u043A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u0438",
    options: ["Продукты", "Автомобиль", "ЖКХ"]
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 200
    }
  }, /*#__PURE__*/React.createElement(DS2.Select, {
    size: "sm",
    value: "",
    placeholder: "\u0412\u0441\u0435 \u0441\u0442\u0430\u0442\u044C\u0438",
    options: ["Автомобиль", "Дети", "Дом"]
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(340px, 1fr))",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(DS2.Card, {
    title: "\u0414\u043E\u0445\u043E\u0434\u044B \u0438 \u0440\u0430\u0441\u0445\u043E\u0434\u044B",
    subtitle: "\u041E\u043A\u0442\u044F\u0431\u0440\u044C 2025 \u2014 \u043C\u0430\u0440\u0442 2026"
  }, /*#__PURE__*/React.createElement(DS2.BarChart, {
    height: 180,
    activeIndex: 5,
    data: data.months.map(m => ({
      label: m.label,
      values: [m.income, m.expense]
    }))
  })), /*#__PURE__*/React.createElement(DS2.Card, {
    title: "\u0414\u043D\u0435\u0432\u043D\u043E\u0439 \u043B\u0438\u043C\u0438\u0442",
    subtitle: "\u041C\u0430\u0440\u0442 \xB7 \u043F\u0443\u043D\u043A\u0442\u0438\u0440 \u2014 \u043F\u0440\u043E\u0433\u043D\u043E\u0437"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 24,
      marginBottom: 12
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, "\u0421\u0435\u0433\u043E\u0434\u043D\u044F"), /*#__PURE__*/React.createElement(DS2.Amount, {
    value: sum.dailyLimit,
    size: "md"
  })), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 12,
      color: "var(--text-tertiary)"
    }
  }, "\u0421\u0440\u0435\u0434\u043D\u0438\u0439 \u0440\u0430\u0441\u0445\u043E\u0434 \u0432 \u0434\u0435\u043D\u044C"), /*#__PURE__*/React.createElement(DS2.Amount, {
    value: 37.08,
    size: "md"
  }))), /*#__PURE__*/React.createElement(DS2.LineChart, {
    height: 120,
    points: [64, 61, 63, 58, 57, 55, 56, 52, 53, 51, 50, 50, 49, 50, 48, 47],
    forecastFrom: 11,
    baseline: 50,
    labels: ["1 мар", "10", "20", "31 мар"]
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(340px, 1fr))",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(DS2.Card, {
    title: "\u0421\u0442\u0440\u0443\u043A\u0442\u0443\u0440\u0430 \u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 24,
      alignItems: "center",
      flexWrap: "wrap"
    }
  }, /*#__PURE__*/React.createElement(DS2.DonutChart, {
    size: 160,
    segments: cats.map(([l, v], i) => ({
      label: l,
      value: v,
      color: "var(--cat-" + [1, 10, 5, 9, 2, 12][i] + ")"
    })),
    centerValue: "58%",
    centerLabel: "\u043E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u044B\u0435"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 160,
      display: "flex",
      flexDirection: "column",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(DS2.ProgressBar, {
    value: 58,
    max: 100,
    tone: "accent",
    label: "\u041E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u044B\u0435 \xB7 58%"
  }), /*#__PURE__*/React.createElement(DS2.ProgressBar, {
    value: 42,
    max: 100,
    tone: "neutral",
    label: "\u041D\u0435\u043E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u044B\u0435 \xB7 42%"
  })))), /*#__PURE__*/React.createElement(DS2.Card, {
    title: "\u0418\u0437\u043C\u0435\u043D\u0435\u043D\u0438\u0435 \u043F\u043E \u043A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044F\u043C",
    subtitle: "\u041C\u0430\u0440\u0442 \u043A \u0444\u0435\u0432\u0440\u0430\u043B\u044E, \u043F\u043E\u0432\u0441\u0435\u0434\u043D\u0435\u0432\u043D\u044B\u0435 \u0440\u0430\u0441\u0445\u043E\u0434\u044B",
    padding: 0
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      padding: "0 0 8px"
    }
  }, top.map(([c, now, prev]) => {
    const diff = Math.round((now - prev) * 100) / 100;
    return /*#__PURE__*/React.createElement("div", {
      key: c,
      style: {
        display: "flex",
        alignItems: "center",
        gap: 12,
        padding: "10px 20px"
      }
    }, /*#__PURE__*/React.createElement(DS2.CategoryIcon, {
      category: c,
      size: 32
    }), /*#__PURE__*/React.createElement("span", {
      style: {
        flex: 1,
        fontSize: 14
      }
    }, c), /*#__PURE__*/React.createElement(DS2.Amount, {
      value: now,
      size: "xs"
    }), /*#__PURE__*/React.createElement("span", {
      className: "num",
      style: {
        width: 96,
        textAlign: "right",
        fontSize: 13,
        color: diff > 0 ? "var(--status-overdue-fg)" : "var(--status-paid-fg)"
      }
    }, diff > 0 ? "+" : diff < 0 ? "\u2212" : "", DS2.FormatMoney(Math.abs(diff))));
  })))));
}
Object.assign(window, {
  Analytics
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Analytics.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Daily.jsx
try { (() => {
const DD = window.DesignSystem_429cd3;
const QUICK_CATS = ["Продукты", "Кафе и рестораны", "Транспорт", "Лекарства", "Автомобиль", "Бытовая химия", "Развлечения", "Прочее"];
const WD = ["вс", "пн", "вт", "ср", "чт", "пт", "сб"];
function QuickAdd({
  onAdd
}) {
  const [amount, setAmount] = React.useState("");
  const [cat, setCat] = React.useState("Продукты");
  const [title, setTitle] = React.useState("");
  const [cur, setCur] = React.useState("BYN");
  const num = parseFloat(String(amount).replace(",", ".")) || 0;
  const rate = cur === "USD" ? 3.1 : cur === "EUR" ? 3.38 : cur === "RUB" ? 0.0352 : 1;
  const save = () => {
    if (!num) return;
    const byn = Math.round(num * rate * 100) / 100;
    onAdd({
      id: "n" + Date.now(),
      day: 12,
      title: title || cat,
      category: cat,
      amount: byn,
      original: cur !== "BYN" ? {
        amount: num,
        currency: cur,
        rate
      } : undefined
    });
    setAmount("");
    setTitle("");
  };
  return /*#__PURE__*/React.createElement(DD.Card, {
    padding: 20,
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "minmax(0,1.3fr) minmax(0,1fr)",
      gap: 12,
      alignItems: "start"
    }
  }, /*#__PURE__*/React.createElement(DD.MoneyInput, {
    size: "lg",
    value: amount,
    onChange: setAmount,
    currency: cur,
    onCurrencyChange: setCur,
    baseCurrency: "BYN",
    rate: String(rate).replace(".", ",")
  }), /*#__PURE__*/React.createElement(DD.Input, {
    size: "lg",
    placeholder: "\u041E\u043F\u0438\u0441\u0430\u043D\u0438\u0435 (\u043D\u0435\u043E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u043D\u043E)",
    value: title,
    onChange: e => setTitle(e.target.value)
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 8,
      flexWrap: "wrap",
      alignItems: "center"
    }
  }, QUICK_CATS.map(c => {
    const on = c === cat;
    return /*#__PURE__*/React.createElement("button", {
      key: c,
      type: "button",
      onClick: () => setCat(c),
      style: {
        display: "inline-flex",
        alignItems: "center",
        gap: 8,
        height: 40,
        padding: "0 12px 0 4px",
        borderRadius: 999,
        cursor: "pointer",
        fontSize: 14,
        fontWeight: 500,
        border: "1px solid " + (on ? "var(--accent)" : "var(--border-subtle)"),
        background: on ? "var(--accent-soft)" : "var(--surface-card)",
        color: on ? "var(--accent-soft-text)" : "var(--text-primary)"
      }
    }, /*#__PURE__*/React.createElement(DD.CategoryIcon, {
      category: c,
      size: 30
    }), c);
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }), /*#__PURE__*/React.createElement(DD.Button, {
    size: "lg",
    icon: "check",
    onClick: save,
    disabled: !num
  }, "\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C")));
}
function Daily({
  data,
  onAdd,
  onDelete
}) {
  const days = {};
  data.daily.forEach(d => (days[d.day] = days[d.day] || []).push(d));
  const keys = Object.keys(days).map(Number).sort((a, b) => b - a);
  const label = d => (d === 12 ? "Сегодня, " : d === 11 ? "Вчера, " : WD[new Date(2026, 2, d).getDay()] + ", ") + d + " марта";
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(QuickAdd, {
    onAdd: onAdd
  }), /*#__PURE__*/React.createElement(DD.Card, {
    padding: 0,
    style: {
      overflow: "hidden",
      paddingBottom: 4
    }
  }, keys.length === 0 && /*#__PURE__*/React.createElement(DD.EmptyState, {
    icon: "receipt",
    title: "\u0420\u0430\u0441\u0445\u043E\u0434\u043E\u0432 \u043F\u043E\u043A\u0430 \u043D\u0435\u0442",
    text: "\u0412\u0432\u0435\u0434\u0438\u0442\u0435 \u0441\u0443\u043C\u043C\u0443 \u0438 \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \u043A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044E \u2014 \u044D\u0442\u043E\u0433\u043E \u0434\u043E\u0441\u0442\u0430\u0442\u043E\u0447\u043D\u043E."
  }), keys.map(d => /*#__PURE__*/React.createElement("div", {
    key: d
  }, /*#__PURE__*/React.createElement(DD.DayHeader, {
    label: label(d),
    total: days[d].reduce((a, x) => a + Math.round(x.amount * 100), 0) / 100
  }), days[d].map((t, i) => /*#__PURE__*/React.createElement(DD.TransactionRow, {
    key: t.id,
    title: t.title,
    category: t.category,
    article: t.article,
    amount: t.amount,
    original: t.original,
    divider: i < days[d].length - 1,
    onClick: () => onDelete(t)
  }))))));
}
Object.assign(window, {
  Daily
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Daily.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Dashboard.jsx
try { (() => {
const D = window.DesignSystem_429cd3;
function MetricGroup({
  title,
  rows
}) {
  return /*#__PURE__*/React.createElement(D.Card, {
    padding: 20,
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 600,
      color: "var(--text-secondary)"
    }
  }, title), rows.map(([label, value, tone, strong]) => /*#__PURE__*/React.createElement("div", {
    key: label,
    style: {
      display: "flex",
      justifyContent: "space-between",
      alignItems: "baseline",
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14,
      color: strong ? "var(--text-primary)" : "var(--text-secondary)",
      fontWeight: strong ? 500 : 400
    }
  }, label), /*#__PURE__*/React.createElement(D.Amount, {
    value: value,
    tone: tone || "default",
    size: strong ? "md" : "sm"
  }))));
}
function Dashboard({
  data,
  sum,
  onNav,
  onPay
}) {
  const upcoming = data.monthly.concat(data.utilities).filter(m => m.status !== "paid").sort((a, b) => (a.status === "overdue" ? -1 : 0) - (b.status === "overdue" ? -1 : 0) || a.due - b.due).slice(0, 5);
  const cats = {};
  data.monthly.filter(m => m.status === "paid").forEach(m => cats[m.category] = (cats[m.category] || 0) + m.amount);
  data.daily.forEach(d => cats[d.category] = (cats[d.category] || 0) + d.amount);
  data.planned.forEach(p => p.paid && (cats[p.category] = (cats[p.category] || 0) + p.paid));
  const sorted = Object.entries(cats).sort((a, b) => b[1] - a[1]);
  const top = sorted.slice(0, 5).concat(sorted.length > 5 ? [["Прочее", sorted.slice(5).reduce((a, x) => a + x[1], 0)]] : []);
  const segs = top.map(([k, v]) => ({
    label: k,
    value: v,
    color: (D.CATEGORY_PRESETS[k] || D.CATEGORY_PRESETS["Прочее"]).color
  }));
  const deficit = sum.free < 0;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 16
    }
  }, deficit && /*#__PURE__*/React.createElement(D.Alert, {
    tone: "danger",
    title: "Дефицит " + D.FormatMoney(-sum.free) + " BYN"
  }, "\u041E\u0431\u044F\u0437\u0430\u0442\u0435\u043B\u044C\u0441\u0442\u0432\u0430 \u0438 \u0437\u0430\u043F\u043B\u0430\u043D\u0438\u0440\u043E\u0432\u0430\u043D\u043D\u044B\u0435 \u043F\u043E\u043A\u0443\u043F\u043A\u0438 \u043F\u0440\u0435\u0432\u044B\u0448\u0430\u044E\u0442 \u0434\u043E\u0441\u0442\u0443\u043F\u043D\u044B\u0435 \u0434\u0435\u043D\u044C\u0433\u0438. \u041F\u0435\u0440\u0435\u043D\u0435\u0441\u0438\u0442\u0435 \u0447\u0430\u0441\u0442\u044C \u043F\u043E\u043A\u0443\u043F\u043E\u043A \u0438\u043B\u0438 \u0443\u043C\u0435\u043D\u044C\u0448\u0438\u0442\u0435 \u0440\u0435\u0437\u0435\u0440\u0432."), sum.overdue > 0 && !deficit && /*#__PURE__*/React.createElement(D.Alert, {
    tone: "warning",
    title: sum.overdue === 1 ? "1 платёж просрочен" : sum.overdue + " платежа просрочены",
    action: /*#__PURE__*/React.createElement(D.Button, {
      size: "sm",
      variant: "ghost",
      onClick: () => onNav("monthly")
    }, "\u041E\u0442\u043A\u0440\u044B\u0442\u044C")
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(280px, 1fr))",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(D.StatCard, {
    variant: "hero",
    label: "\u041C\u043E\u0436\u043D\u043E \u0442\u0440\u0430\u0442\u0438\u0442\u044C \u0432 \u0434\u0435\u043D\u044C",
    value: Math.max(sum.dailyLimit, 0),
    caption: deficit ? "Свободных денег нет" : "Свободно " + D.FormatMoney(sum.free) + " BYN на " + sum.daysLeft + " дней"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 10,
      paddingTop: 12,
      borderTop: "1px solid rgba(255,255,255,.2)",
      display: "flex",
      justifyContent: "space-between",
      fontSize: 13
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      opacity: 0.85
    }
  }, "\u0421 \u0443\u0447\u0451\u0442\u043E\u043C \u043E\u0436\u0438\u0434\u0430\u0435\u043C\u044B\u0445 \u0434\u043E\u0445\u043E\u0434\u043E\u0432"), /*#__PURE__*/React.createElement(D.Amount, {
    value: sum.dailyForecast,
    tone: "inherit",
    size: "sm"
  }))), /*#__PURE__*/React.createElement(D.StatCard, {
    label: "\u0414\u043E\u0441\u0442\u0443\u043F\u043D\u043E \u0441\u0435\u0439\u0447\u0430\u0441",
    value: sum.available,
    caption: "Прогноз на конец месяца: " + D.FormatMoney(sum.endForecast) + " BYN"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 12
    }
  }, /*#__PURE__*/React.createElement(D.ProgressBar, {
    value: sum.spent,
    reserved: sum.toPay,
    max: sum.planTotal,
    label: "Бюджет выполнен на " + sum.execution + "%"
  })))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(240px, 1fr))",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(MetricGroup, {
    title: "\u0414\u043E\u0445\u043E\u0434\u044B",
    rows: [["Получено", sum.received, "income"], ["Ожидается", sum.expected, "forecast"], ["Прогноз", sum.incomeForecast, null, true]]
  }), /*#__PURE__*/React.createElement(MetricGroup, {
    title: "\u0420\u0430\u0441\u0445\u043E\u0434\u044B",
    rows: [["Потрачено", sum.spent], ["Предстоит оплатить", sum.toPay], ["План на месяц", sum.planTotal, null, true]]
  }), /*#__PURE__*/React.createElement(MetricGroup, {
    title: "\u041E\u0441\u0442\u0430\u0442\u043A\u0438",
    rows: [["Обязательные платежи", sum.unpaidMandatory], ["Запланированные покупки", sum.leftPlanned], ["Свободно после обязательств", sum.free, sum.free < 0 ? "deficit" : "default", true]]
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(340px, 1fr))",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(D.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "space-between",
      alignItems: "center",
      padding: "16px 16px 8px"
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 17,
      fontWeight: 600
    }
  }, "\u0411\u043B\u0438\u0436\u0430\u0439\u0448\u0438\u0435 \u043F\u043B\u0430\u0442\u0435\u0436\u0438"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)"
    }
  }, "\u041D\u0435 \u043E\u043F\u043B\u0430\u0447\u0435\u043D\u043E: ", sum.unpaidCount)), /*#__PURE__*/React.createElement(D.Button, {
    variant: "ghost",
    size: "sm",
    iconRight: "chevron-right",
    onClick: () => onNav("monthly")
  }, "\u0412\u0441\u0435")), upcoming.map((m, i) => /*#__PURE__*/React.createElement(D.PaymentRow, {
    key: m.id,
    title: m.title,
    category: m.category,
    dueDate: (m.status === "overdue" ? "просрочено с " : "до ") + m.due + " марта",
    amount: m.amount,
    status: m.status,
    source: m.source,
    divider: i < upcoming.length - 1,
    onClick: () => onPay(m)
  }))), /*#__PURE__*/React.createElement(D.Card, {
    title: "\u0420\u0430\u0441\u0445\u043E\u0434\u044B \u043F\u043E \u043A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044F\u043C",
    subtitle: "\u0424\u0430\u043A\u0442\u0438\u0447\u0435\u0441\u043A\u0438 \u043E\u043F\u043B\u0430\u0447\u0435\u043D\u043E \u0432 \u043C\u0430\u0440\u0442\u0435"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 24,
      alignItems: "center",
      flexWrap: "wrap"
    }
  }, /*#__PURE__*/React.createElement(D.DonutChart, {
    size: 168,
    segments: segs,
    centerValue: D.FormatMoney(sum.spent, {
      cents: false
    }),
    centerLabel: "BYN"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 160,
      display: "flex",
      flexDirection: "column",
      gap: 10
    }
  }, segs.map(s => /*#__PURE__*/React.createElement("div", {
    key: s.label,
    style: {
      display: "flex",
      alignItems: "center",
      gap: 8,
      fontSize: 14
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      width: 8,
      height: 8,
      borderRadius: 2,
      background: s.color
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1,
      color: "var(--text-secondary)"
    }
  }, s.label), /*#__PURE__*/React.createElement(D.Amount, {
    value: s.value,
    size: "xs",
    cents: false
  }))))))));
}
Object.assign(window, {
  Dashboard
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Dashboard.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Deposits.jsx
try { (() => {
const DA = window.DesignSystem_429cd3;
function Deposits({
  data
}) {
  const covered = data.monthly.filter(m => m.source);
  const used = covered.reduce((a, m) => a + m.amount, 0);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(260px, 1fr))",
      gap: 16
    }
  }, data.deposits.map(d => /*#__PURE__*/React.createElement(DA.Card, {
    key: d.id,
    interactive: true,
    padding: 20,
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      gap: 12,
      alignItems: "center"
    }
  }, /*#__PURE__*/React.createElement(DA.CategoryIcon, {
    category: "\u0414\u0435\u043F\u043E\u0437\u0438\u0442",
    icon: d.rate ? "landmark" : "piggy-bank",
    size: 40
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontWeight: 600
    }
  }, d.title), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)"
    }
  }, d.bank || "Без банка"))), /*#__PURE__*/React.createElement(DA.Amount, {
    value: d.capital,
    currency: d.currency,
    size: "lg"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "1fr 1fr",
      gap: "8px 12px",
      fontSize: 13
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      color: "var(--text-tertiary)"
    }
  }, "\u0421\u0442\u0430\u0432\u043A\u0430"), /*#__PURE__*/React.createElement("span", {
    className: "num"
  }, d.rate ? String(d.rate).replace(".", ",") + "% годовых" : "—"), /*#__PURE__*/React.createElement("span", {
    style: {
      color: "var(--text-tertiary)"
    }
  }, "\u0412\u044B\u043F\u043B\u0430\u0442\u0430"), /*#__PURE__*/React.createElement("span", null, d.payout), /*#__PURE__*/React.createElement("span", {
    style: {
      color: "var(--text-tertiary)"
    }
  }, "\u041E\u043A\u043E\u043D\u0447\u0430\u043D\u0438\u0435"), /*#__PURE__*/React.createElement("span", null, d.ends || "бессрочно")), d.interest > 0 && /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      justifyContent: "space-between",
      alignItems: "center",
      paddingTop: 12,
      borderTop: "1px solid var(--border-subtle)",
      fontSize: 13
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      color: "var(--text-secondary)"
    }
  }, "\u041F\u0440\u043E\u0446\u0435\u043D\u0442\u044B \u0432 \u043C\u0435\u0441\u044F\u0446"), /*#__PURE__*/React.createElement(DA.Amount, {
    value: d.interest,
    currency: d.currency,
    tone: "income",
    size: "sm"
  }))))), /*#__PURE__*/React.createElement(DA.Card, {
    title: "\u041F\u043E\u043A\u0440\u044B\u0442\u0438\u0435 \u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432 \u0434\u043E\u0445\u043E\u0434\u043E\u043C \u043E\u0442 \u0434\u0435\u043F\u043E\u0437\u0438\u0442\u0430",
    subtitle: "\u0420\u0435\u0437\u0435\u0440\u0432\u043D\u044B\u0439 \u0432\u043A\u043B\u0430\u0434 \xB7 \u043F\u0440\u043E\u0446\u0435\u043D\u0442\u044B \u0437\u0430 \u043C\u0430\u0440\u0442"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(3, 1fr)",
      gap: 16,
      marginBottom: 16
    }
  }, [["Получено процентов", 100, "income"], ["Направлено на платежи", used], ["Свободный остаток", 100 - used, "default"]].map(([l, v, t]) => /*#__PURE__*/React.createElement("div", {
    key: l
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-secondary)",
      marginBottom: 2
    }
  }, l), /*#__PURE__*/React.createElement(DA.Amount, {
    value: v,
    size: "md",
    tone: t
  })))), /*#__PURE__*/React.createElement(DA.ProgressBar, {
    value: used,
    max: 100,
    tone: "accent"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 12,
      borderTop: "1px solid var(--border-subtle)"
    }
  }, covered.map((m, i) => /*#__PURE__*/React.createElement(DA.PaymentRow, {
    key: m.id,
    title: m.title,
    category: m.category,
    dueDate: "до " + m.due + " марта",
    amount: m.amount,
    status: m.status,
    divider: i < covered.length - 1
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-tertiary)",
      marginTop: 8
    }
  }, "\u042D\u0442\u0438 \u043F\u043B\u0430\u0442\u0435\u0436\u0438 \u043E\u0441\u0442\u0430\u044E\u0442\u0441\u044F \u0432 \u043E\u0431\u0449\u0435\u0439 \u0441\u0442\u0430\u0442\u0438\u0441\u0442\u0438\u043A\u0435 \u0440\u0430\u0441\u0445\u043E\u0434\u043E\u0432 \u2014 \u0438\u0441\u0442\u043E\u0447\u043D\u0438\u043A \u043B\u0438\u0448\u044C \u043F\u043E\u043A\u0430\u0437\u044B\u0432\u0430\u0435\u0442, \u043E\u0442\u043A\u0443\u0434\u0430 \u0432\u0437\u044F\u043B\u0438\u0441\u044C \u0434\u0435\u043D\u044C\u0433\u0438.")));
}
Object.assign(window, {
  Deposits
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Deposits.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Payments.jsx
try { (() => {
const DP = window.DesignSystem_429cd3;
function Summary({
  items
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "grid",
      gridTemplateColumns: "repeat(auto-fit, minmax(180px, 1fr))",
      gap: 16
    }
  }, items.map(([label, v, tone]) => /*#__PURE__*/React.createElement(DP.Card, {
    key: label,
    padding: 16
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      color: "var(--text-secondary)",
      marginBottom: 4
    }
  }, label), /*#__PURE__*/React.createElement(DP.Amount, {
    value: v,
    size: 22,
    tone: tone
  }))));
}
function Payments({
  kind,
  data,
  onPay
}) {
  const [tab, setTab] = React.useState("all");
  const list = kind === "planned" ? data.planned : kind === "utilities" ? data.utilities : data.monthly;
  const filt = list.filter(x => tab === "all" || (tab === "open" ? x.status !== "paid" && x.status !== "moved" : x.status === tab));
  const c = x => Math.round(x * 100);
  const total = list.filter(x => x.status !== "moved").reduce((a, x) => a + c(x.amount), 0) / 100;
  const paid = list.reduce((a, x) => a + c(kind === "planned" ? x.paid : x.status === "paid" ? x.amount : 0), 0) / 100;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: "flex",
      flexDirection: "column",
      gap: 16
    }
  }, /*#__PURE__*/React.createElement(Summary, {
    items: [["План", total], ["Оплачено", paid, "muted"], ["Осталось оплатить", Math.round((total - paid) * 100) / 100]]
  }), kind === "utilities" && /*#__PURE__*/React.createElement(DP.Alert, {
    tone: "info"
  }, "\u041A\u043E\u043C\u043C\u0443\u043D\u0430\u043B\u044C\u043D\u044B\u0435 \u043F\u043B\u0430\u0442\u0435\u0436\u0438 \u0432\u0445\u043E\u0434\u044F\u0442 \u0432 \u043A\u0430\u0442\u0435\u0433\u043E\u0440\u0438\u044E \u0416\u041A\u0425. \u0418\u043D\u0442\u0435\u0440\u043D\u0435\u0442 \u0443\u0447\u0438\u0442\u044B\u0432\u0430\u0435\u0442\u0441\u044F \u0432 \u0435\u0436\u0435\u043C\u0435\u0441\u044F\u0447\u043D\u044B\u0445 \u0440\u0430\u0441\u0445\u043E\u0434\u0430\u0445 \u0438 \u0437\u0434\u0435\u0441\u044C \u043D\u0435 \u0434\u0443\u0431\u043B\u0438\u0440\u0443\u0435\u0442\u0441\u044F."), /*#__PURE__*/React.createElement(DP.Card, {
    padding: 0,
    style: {
      overflow: "hidden"
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      padding: "4px 16px 0"
    }
  }, /*#__PURE__*/React.createElement(DP.Tabs, {
    value: tab,
    onChange: setTab,
    items: [{
      value: "all",
      label: "Все",
      count: list.length
    }, {
      value: "open",
      label: "К оплате",
      count: list.filter(x => x.status !== "paid" && x.status !== "moved").length
    }, {
      value: "paid",
      label: "Оплачено"
    }].concat(kind === "planned" ? [{
      value: "moved",
      label: "Перенесено"
    }] : [{
      value: "overdue",
      label: "Просрочено"
    }])
  })), filt.length === 0 && /*#__PURE__*/React.createElement(DP.EmptyState, {
    compact: true,
    icon: "circle-check",
    title: "\u0417\u0434\u0435\u0441\u044C \u043F\u0443\u0441\u0442\u043E",
    text: "\u041D\u0435\u0442 \u043F\u043B\u0430\u0442\u0435\u0436\u0435\u0439 \u0441 \u0442\u0430\u043A\u0438\u043C \u0441\u0442\u0430\u0442\u0443\u0441\u043E\u043C."
  }), filt.map((m, i) => /*#__PURE__*/React.createElement(DP.PaymentRow, {
    key: m.id,
    title: m.title,
    category: m.category,
    dueDate: kind === "planned" ? m.date : (m.status === "overdue" ? "просрочено с " : m.status === "paid" ? "оплачено " : "до ") + m.due + " марта",
    meta: kind === "planned" ? m.paid ? "оплачено " + DP.FormatMoney(m.paid) + " из " + DP.FormatMoney(m.amount) : "приоритет: " + m.priority.toLowerCase() : m.meter || m.article,
    amount: m.amount,
    status: m.status,
    source: m.source,
    divider: i < filt.length - 1,
    onClick: () => onPay(m, kind)
  }))));
}
function PayDialog({
  item,
  onClose,
  onConfirm,
  onMove
}) {
  const [amount, setAmount] = React.useState(String(item.amount - (item.paid || 0)).replace(".", ","));
  const planned = item.paid !== undefined;
  return /*#__PURE__*/React.createElement(DP.Dialog, {
    title: item.title,
    description: planned ? "Оплата создаст связанную фактическую операцию, расход не будет посчитан дважды." : "Сумма в шаблоне не изменится — только запись за март.",
    onClose: onClose,
    actions: /*#__PURE__*/React.createElement(React.Fragment, null, planned && /*#__PURE__*/React.createElement(DP.Button, {
      variant: "ghost",
      icon: "calendar-arrow-up",
      onClick: onMove
    }, "\u041F\u0435\u0440\u0435\u043D\u0435\u0441\u0442\u0438 \u043D\u0430 \u0430\u043F\u0440\u0435\u043B\u044C"), /*#__PURE__*/React.createElement(DP.Button, {
      variant: "secondary",
      onClick: onClose
    }, "\u041E\u0442\u043C\u0435\u043D\u0430"), /*#__PURE__*/React.createElement(DP.Button, {
      icon: "check",
      onClick: () => onConfirm(parseFloat(amount.replace(",", ".")) || 0)
    }, "\u041E\u0442\u043C\u0435\u0442\u0438\u0442\u044C \u043E\u043F\u043B\u0430\u0442\u0443"))
  }, /*#__PURE__*/React.createElement(DP.MoneyInput, {
    label: "\u0424\u0430\u043A\u0442\u0438\u0447\u0435\u0441\u043A\u0430\u044F \u0441\u0443\u043C\u043C\u0430",
    value: amount,
    onChange: setAmount,
    currencies: ["BYN"]
  }), /*#__PURE__*/React.createElement(DP.Select, {
    label: "\u0418\u0441\u0442\u043E\u0447\u043D\u0438\u043A \u0444\u0438\u043D\u0430\u043D\u0441\u0438\u0440\u043E\u0432\u0430\u043D\u0438\u044F",
    value: item.source ? "dep" : "main",
    options: [{
      value: "main",
      label: "Основной бюджет"
    }, {
      value: "dep",
      label: "Проценты по депозиту"
    }]
  }));
}
Object.assign(window, {
  Payments,
  PayDialog
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Payments.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/Shell.jsx
try { (() => {
const {
  NavItem,
  MonthSwitcher,
  Button,
  IconButton
} = window.DesignSystem_429cd3;
const NAV = [{
  id: "home",
  icon: "layout-dashboard",
  label: "Главная"
}, {
  id: "income",
  icon: "arrow-down-left",
  label: "Доходы"
}, {
  id: "monthly",
  icon: "repeat",
  label: "Ежемесячные"
}, {
  id: "planned",
  icon: "calendar-check",
  label: "Запланированные"
}, {
  id: "daily",
  icon: "wallet",
  label: "Повседневные"
}, {
  id: "utilities",
  icon: "plug-zap",
  label: "Коммунальные"
}, {
  id: "deposits",
  icon: "landmark",
  label: "Активы и депозиты"
}, {
  id: "stats",
  icon: "chart-pie",
  label: "Статистика"
}, {
  id: "settings",
  icon: "settings",
  label: "Настройки"
}];
function Sidebar({
  screen,
  onNav,
  counts,
  collapsed,
  dark,
  onTheme
}) {
  return /*#__PURE__*/React.createElement("aside", {
    style: {
      width: collapsed ? 72 : "var(--sidebar-w)",
      flex: "none",
      height: "100vh",
      position: "sticky",
      top: 0,
      borderRight: "1px solid var(--border-subtle)",
      background: "var(--surface-card)",
      display: "flex",
      flexDirection: "column",
      padding: collapsed ? "20px 12px" : "20px 16px",
      gap: 4
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      height: 40,
      display: "flex",
      alignItems: "center",
      padding: collapsed ? 0 : "0 12px",
      justifyContent: collapsed ? "center" : "flex-start",
      marginBottom: 16,
      fontSize: collapsed ? 15 : 17,
      fontWeight: 600,
      letterSpacing: "var(--ls-tight)",
      whiteSpace: "nowrap"
    }
  }, collapsed ? "СБ" : "Семейный Бюджет"), NAV.map(n => /*#__PURE__*/React.createElement(NavItem, {
    key: n.id,
    icon: n.icon,
    label: n.label,
    collapsed: collapsed,
    active: screen === n.id,
    onClick: () => onNav(n.id),
    count: counts[n.id],
    countTone: n.id === "monthly" && counts.monthlyOverdue ? "danger" : "neutral"
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }), /*#__PURE__*/React.createElement(NavItem, {
    icon: dark ? "sun" : "moon",
    label: dark ? "Светлая тема" : "Тёмная тема",
    collapsed: collapsed,
    onClick: onTheme
  }));
}
function PageHeader({
  title,
  period,
  onPeriod,
  onAdd,
  children
}) {
  return /*#__PURE__*/React.createElement("header", {
    style: {
      display: "flex",
      alignItems: "center",
      gap: 16,
      flexWrap: "wrap",
      marginBottom: 24
    }
  }, /*#__PURE__*/React.createElement("h1", {
    style: {
      flex: 1,
      minWidth: 200
    }
  }, title), children, /*#__PURE__*/React.createElement(MonthSwitcher, {
    value: period,
    onChange: onPeriod
  }), onAdd && /*#__PURE__*/React.createElement(Button, {
    icon: "plus",
    onClick: onAdd
  }, "\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C \u0440\u0430\u0441\u0445\u043E\u0434"));
}
Object.assign(window, {
  Sidebar,
  PageHeader,
  NAV
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/Shell.jsx", error: String((e && e.message) || e) }); }

// ui_kits/web/data.js
try { (() => {
// Mock data — март 2026, «сегодня» = 12 марта. Суммы в BYN, если не указано иное.
window.BUDGET_DATA = {
  today: {
    year: 2026,
    month: 2,
    day: 12,
    daysInMonth: 31
  },
  base: "BYN",
  incomes: [{
    id: "i1",
    title: "Зарплата мужа",
    amount: 2800,
    currency: "BYN",
    date: "5 марта",
    received: true,
    regular: true
  }, {
    id: "i2",
    title: "Зарплата жены",
    amount: 1550,
    currency: "BYN",
    original: {
      amount: 500,
      currency: "USD",
      rate: "3,10"
    },
    date: "7 марта",
    received: true,
    regular: true
  }, {
    id: "i3",
    title: "Подработка",
    amount: 650,
    currency: "BYN",
    date: "10 марта",
    received: true,
    regular: false
  }, {
    id: "i4",
    title: "Проценты по депозиту",
    amount: 100,
    currency: "BYN",
    date: "25 марта",
    received: false,
    regular: true,
    deposit: true
  }, {
    id: "i5",
    title: "Премия",
    amount: 1100,
    currency: "BYN",
    date: "28 марта",
    received: false,
    regular: false
  }],
  monthly: [{
    id: "m1",
    title: "Ипотека",
    category: "Ипотека",
    amount: 820,
    due: 5,
    status: "paid",
    paidOn: "5 марта"
  }, {
    id: "m2",
    title: "Мобильная связь",
    category: "Прочее",
    amount: 30,
    due: 8,
    status: "paid",
    source: "из депозита"
  }, {
    id: "m3",
    title: "Подписки",
    category: "Развлечения",
    amount: 25,
    due: 9,
    status: "paid"
  }, {
    id: "m4",
    title: "Секция плавания",
    category: "Спорт",
    amount: 120,
    due: 10,
    status: "overdue"
  }, {
    id: "m5",
    title: "Интернет",
    category: "ЖКХ",
    amount: 40,
    due: 15,
    status: "pending",
    source: "из депозита"
  }, {
    id: "m6",
    title: "Кредит за автомобиль",
    category: "Автомобиль",
    amount: 610,
    due: 18,
    status: "pending",
    article: "Автомобиль"
  }, {
    id: "m7",
    title: "Детский сад",
    category: "Образование",
    amount: 260,
    due: 20,
    status: "pending",
    article: "Дети"
  }, {
    id: "m8",
    title: "Английский для детей",
    category: "Образование",
    amount: 300,
    due: 28,
    status: "pending",
    article: "Дети"
  }],
  utilities: [{
    id: "u1",
    title: "Квартплата",
    category: "ЖКХ",
    amount: 145,
    due: 25,
    status: "pending"
  }, {
    id: "u2",
    title: "Отопление",
    category: "ЖКХ",
    amount: 180,
    due: 25,
    status: "pending"
  }, {
    id: "u3",
    title: "Электроэнергия",
    category: "ЖКХ",
    amount: 62,
    due: 25,
    status: "pending",
    meter: "4 812 → 5 034 кВт·ч × 0,28"
  }, {
    id: "u4",
    title: "Вода",
    category: "ЖКХ",
    amount: 45,
    due: 25,
    status: "pending",
    meter: "312 → 321 м³ × 5,00"
  }, {
    id: "u5",
    title: "Газ",
    category: "ЖКХ",
    amount: 38,
    due: 25,
    status: "pending"
  }],
  planned: [{
    id: "p1",
    title: "Стол на кухню",
    category: "Ремонт",
    amount: 360,
    paid: 180,
    date: "до 20 марта",
    status: "partial",
    priority: "Средний",
    article: "Дом"
  }, {
    id: "p2",
    title: "Зимняя куртка ребёнку",
    category: "Одежда",
    amount: 280,
    paid: 0,
    date: "до 22 марта",
    status: "planned",
    priority: "Высокий",
    article: "Дети"
  }, {
    id: "p3",
    title: "Подарок маме",
    category: "Подарки",
    amount: 150,
    paid: 0,
    date: "29 марта",
    status: "planned",
    priority: "Высокий"
  }, {
    id: "p4",
    title: "Шиномонтаж",
    category: "Автомобиль",
    amount: 90,
    paid: 0,
    date: "до 31 марта",
    status: "planned",
    priority: "Низкий",
    article: "Автомобиль"
  }, {
    id: "p5",
    title: "Новый пылесос",
    category: "Гаджеты",
    amount: 420,
    paid: 0,
    date: "апрель",
    status: "moved",
    priority: "Низкий"
  }],
  daily: [{
    id: "d1",
    day: 12,
    title: "Кофе",
    category: "Кафе и рестораны",
    amount: 7.5
  }, {
    id: "d2",
    day: 12,
    title: "Такси",
    category: "Транспорт",
    amount: 20,
    original: {
      amount: 6.45,
      currency: "USD",
      rate: 3.1
    }
  }, {
    id: "d3",
    day: 11,
    title: "Продукты",
    category: "Продукты",
    amount: 86.4
  }, {
    id: "d4",
    day: 11,
    title: "Аптека",
    category: "Лекарства",
    amount: 24.1
  }, {
    id: "d5",
    day: 10,
    title: "Топливо",
    category: "Автомобиль",
    amount: 95,
    article: "Автомобиль"
  }, {
    id: "d6",
    day: 9,
    title: "Продукты",
    category: "Продукты",
    amount: 112.3
  }, {
    id: "d7",
    day: 8,
    title: "Цветы",
    category: "Праздники",
    amount: 45
  }, {
    id: "d8",
    day: 6,
    title: "Бытовая химия",
    category: "Бытовая химия",
    amount: 32.7
  }, {
    id: "d9",
    day: 3,
    title: "Продукты",
    category: "Продукты",
    amount: 22
  }],
  deposits: [{
    id: "dp1",
    title: "Резервный вклад",
    bank: "Беларусбанк",
    currency: "BYN",
    capital: 12000,
    rate: 10,
    payout: "ежемесячно",
    interest: 100,
    ends: "14 ноября 2026",
    topUp: true
  }, {
    id: "dp2",
    title: "Валютный вклад",
    bank: "Приорбанк",
    currency: "USD",
    capital: 3000,
    rate: 2.5,
    payout: "капитализация",
    interest: 6.25,
    ends: "2 февраля 2027",
    topUp: false
  }, {
    id: "dp3",
    title: "Наличные накопления",
    bank: null,
    currency: "USD",
    capital: 1500,
    rate: 0,
    payout: "—",
    interest: 0,
    ends: null,
    topUp: true
  }],
  months: [{
    label: "Окт",
    income: 4800,
    expense: 4210
  }, {
    label: "Ноя",
    income: 4850,
    expense: 4530
  }, {
    label: "Дек",
    income: 6200,
    expense: 5940
  }, {
    label: "Янв",
    income: 5050,
    expense: 4320
  }, {
    label: "Фев",
    income: 5100,
    expense: 4610
  }, {
    label: "Мар",
    income: 5000,
    expense: 1500
  }]
};

// Fallback if the bundle predates the FormatMoney export.
(function () {
  const ns = window.DesignSystem_429cd3;
  if (ns && !ns.FormatMoney) {
    ns.FormatMoney = function (value, o) {
      o = o || {};
      const cents = o.cents !== false;
      const n = Number(value) || 0;
      const abs = Math.abs(n).toLocaleString("ru-RU", {
        minimumFractionDigits: cents ? 2 : 0,
        maximumFractionDigits: cents ? 2 : 0
      });
      return (n < 0 ? "\u2212" : o.sign === "always" && n > 0 ? "+" : "") + abs;
    };
  }
})();

// Exact arithmetic in kopecks; returns BYN numbers.
window.computeBudget = function (s) {
  const c = x => Math.round(x * 100);
  const sum = (arr, f) => arr.reduce((a, x) => a + c(f(x)), 0);
  const received = sum(s.incomes.filter(i => i.received), i => i.amount);
  const expected = sum(s.incomes.filter(i => !i.received), i => i.amount);
  const mandatory = s.monthly.concat(s.utilities);
  const paidMandatory = sum(mandatory.filter(m => m.status === "paid"), m => m.amount);
  const unpaidMandatory = sum(mandatory.filter(m => m.status !== "paid" && m.status !== "cancelled"), m => m.amount);
  const activePlanned = s.planned.filter(p => p.status !== "moved" && p.status !== "cancelled");
  const paidPlanned = sum(activePlanned, p => p.paid);
  const leftPlanned = sum(activePlanned, p => p.amount - p.paid);
  const daily = sum(s.daily, d => d.amount);
  const spent = paidMandatory + paidPlanned + daily;
  const available = received - spent;
  const reserve = c(s.reserve || 0);
  const free = available - unpaidMandatory - leftPlanned - reserve;
  const daysLeft = s.today.daysInMonth - s.today.day + 1;
  const b = x => x / 100;
  return {
    received: b(received),
    expected: b(expected),
    incomeForecast: b(received + expected),
    spent: b(spent),
    toPay: b(unpaidMandatory + leftPlanned),
    unpaidMandatory: b(unpaidMandatory),
    leftPlanned: b(leftPlanned),
    planTotal: b(spent + unpaidMandatory + leftPlanned),
    available: b(available),
    endForecast: b(received + expected - spent - unpaidMandatory - leftPlanned),
    free: b(free),
    reserve: b(reserve),
    daysLeft,
    dailyLimit: b(Math.floor(free / daysLeft)),
    dailyForecast: b(Math.floor((free + expected) / daysLeft)),
    overdue: mandatory.filter(m => m.status === "overdue").length,
    unpaidCount: mandatory.filter(m => m.status !== "paid").length,
    execution: Math.round(spent / (spent + unpaidMandatory + leftPlanned) * 100)
  };
};
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/web/data.js", error: String((e && e.message) || e) }); }

__ds_ns.BarChart = __ds_scope.BarChart;

__ds_ns.DonutChart = __ds_scope.DonutChart;

__ds_ns.LineChart = __ds_scope.LineChart;

__ds_ns.Badge = __ds_scope.Badge;

__ds_ns.Button = __ds_scope.Button;

__ds_ns.Card = __ds_scope.Card;

__ds_ns.Icon = __ds_scope.Icon;

__ds_ns.IconButton = __ds_scope.IconButton;

__ds_ns.Alert = __ds_scope.Alert;

__ds_ns.Dialog = __ds_scope.Dialog;

__ds_ns.EmptyState = __ds_scope.EmptyState;

__ds_ns.Toast = __ds_scope.Toast;

__ds_ns.Tooltip = __ds_scope.Tooltip;

__ds_ns.FormatMoney = __ds_scope.FormatMoney;

__ds_ns.Amount = __ds_scope.Amount;

__ds_ns.CATEGORY_PRESETS = __ds_scope.CATEGORY_PRESETS;

__ds_ns.CategoryIcon = __ds_scope.CategoryIcon;

__ds_ns.DayHeader = __ds_scope.DayHeader;

__ds_ns.MONTHS_RU = __ds_scope.MONTHS_RU;

__ds_ns.MonthSwitcher = __ds_scope.MonthSwitcher;

__ds_ns.PaymentRow = __ds_scope.PaymentRow;

__ds_ns.ProgressBar = __ds_scope.ProgressBar;

__ds_ns.StatCard = __ds_scope.StatCard;

__ds_ns.TransactionRow = __ds_scope.TransactionRow;

__ds_ns.Checkbox = __ds_scope.Checkbox;

__ds_ns.Input = __ds_scope.Input;

__ds_ns.MoneyInput = __ds_scope.MoneyInput;

__ds_ns.SegmentedControl = __ds_scope.SegmentedControl;

__ds_ns.Select = __ds_scope.Select;

__ds_ns.Switch = __ds_scope.Switch;

__ds_ns.NavItem = __ds_scope.NavItem;

__ds_ns.Tabs = __ds_scope.Tabs;

})();
