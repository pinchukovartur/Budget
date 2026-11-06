import * as React from "react";

/**
 * Sidebar navigation entry with optional counter.
 */
export interface NavItemProps {
  icon: string;
  label: string;
  active?: boolean;
  count?: number;
  countTone?: 'neutral'|'danger';
  onClick?: () => void;
  collapsed?: boolean;
}

export declare function NavItem(props: NavItemProps): JSX.Element;
