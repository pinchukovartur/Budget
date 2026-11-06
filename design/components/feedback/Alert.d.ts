import * as React from "react";

/**
 * Inline banner for deficit, overdue payments, over-allocation.
 */
export interface AlertProps {
  tone?: 'danger'|'warning'|'info'|'success';
  title?: React.ReactNode;
  children?: React.ReactNode;
  action?: React.ReactNode;
  icon?: string;
}

export declare function Alert(props: AlertProps): JSX.Element;
