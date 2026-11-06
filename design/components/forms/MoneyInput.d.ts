import * as React from "react";

/**
 * Amount entry with currency chip and live conversion line. Use size="lg" for quick add.
 * @startingPoint section="Forms" subtitle="Quick-add amount entry with currency" viewport="700x330"
 */
export interface MoneyInputProps {
  label?: string;
  value?: string;
  onChange?: (raw: string) => void;
  currency?: string;
  currencies?: string[];
  onCurrencyChange?: (c: string) => void;
  baseCurrency?: string;
  rate?: string|number;
  size?: 'md'|'lg';
  autoFocus?: boolean;
  placeholder?: string;
}

export declare function MoneyInput(props: MoneyInputProps): JSX.Element;
