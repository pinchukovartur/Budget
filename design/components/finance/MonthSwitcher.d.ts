import * as React from "react";

/**
 * ‹ Месяц Год › control with month-grid popover; sits top of every screen.
 */
export interface MonthSwitcherProps {
  value?: { year: number;
  month: number };
  onChange?: (v: { year: number;
  month: number }) => void;
  size?: 'sm'|'md';
}

export declare function MonthSwitcher(props: MonthSwitcherProps): JSX.Element;
