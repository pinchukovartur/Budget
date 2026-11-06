import * as React from "react";

/**
 * Status pill for payments and plans (оплачено, ожидает, просрочено…).
 */
export interface BadgeProps {
  status?: 'paid'|'pending'|'overdue'|'planned'|'partial'|'moved'|'cancelled'|'expected';
  dot?: boolean;
  size?: 'sm'|'md';
  children?: React.ReactNode;
  style?: React.CSSProperties;
}

export declare function Badge(props: BadgeProps): JSX.Element;
