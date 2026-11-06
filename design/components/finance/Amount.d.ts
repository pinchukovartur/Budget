import * as React from "react";

/**
 * Formatted money value — the only way to print a sum.
 */
export interface AmountProps {
  value?: number;
  currency?: string;
  tone?: 'default'|'income'|'expense'|'deficit'|'forecast'|'muted'|'inherit';
  size?: 'xs'|'sm'|'md'|'lg'|'xl'|number;
  sign?: 'auto'|'always'|'none';
  cents?: boolean;
  approx?: boolean;
  strike?: boolean;
  showCurrency?: boolean;
  weight?: number;
  style?: React.CSSProperties;
}

export declare function Amount(props: AmountProps): JSX.Element;
