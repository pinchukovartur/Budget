import * as React from "react";

/**
 * Surface container for dashboard blocks and lists.
 */
export interface CardProps {
  variant?: 'default'|'sunken'|'outline'|'accent';
  padding?: number|string;
  title?: React.ReactNode;
  subtitle?: React.ReactNode;
  action?: React.ReactNode;
  interactive?: boolean;
  onClick?: () => void;
  children?: React.ReactNode;
  style?: React.CSSProperties;
}

export declare function Card(props: CardProps): JSX.Element;
