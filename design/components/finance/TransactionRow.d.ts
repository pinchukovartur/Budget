import * as React from "react";

/**
 * Everyday expense or income line inside a day group.
 */
export interface TransactionRowProps {
  title?: string;
  category?: string;
  article?: string;
  amount?: number;
  currency?: string;
  income?: boolean;
  original?: { amount: number;
  currency: string;
  rate: number|string };
  time?: string;
  onClick?: () => void;
  divider?: boolean;
}

export declare function TransactionRow(props: TransactionRowProps): JSX.Element;
