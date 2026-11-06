import * as React from "react";

/**
 * Compact row for monthly, planned and utility payments: sum, due date, status.
 */
export interface PaymentRowProps {
  title: string;
  category?: string;
  meta?: string;
  dueDate?: string;
  amount?: number;
  factAmount?: number;
  currency?: string;
  status?: 'paid'|'pending'|'overdue'|'planned'|'partial'|'moved'|'cancelled'|'expected';
  source?: string;
  onClick?: () => void;
  action?: React.ReactNode;
  divider?: boolean;
}

export declare function PaymentRow(props: PaymentRowProps): JSX.Element;
