import * as React from "react";

/**
 * Dashboard metric card; variant="hero" for the daily limit.
 * @startingPoint section="Finance" subtitle="Dashboard metrics and daily limit" viewport="700x400"
 */
export interface StatCardProps {
  label?: React.ReactNode;
  value?: number;
  currency?: string;
  tone?: string;
  caption?: React.ReactNode;
  icon?: string;
  variant?: 'default'|'hero';
  size?: string;
  children?: React.ReactNode;
  style?: React.CSSProperties;
}

export declare function StatCard(props: StatCardProps): JSX.Element;
