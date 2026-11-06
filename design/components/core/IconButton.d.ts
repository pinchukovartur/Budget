import * as React from "react";

/**
 * Square icon-only button for toolbars, row actions and month arrows.
 */
export interface IconButtonProps {
  icon: string;
  label: string;
  variant?: 'ghost'|'secondary'|'soft'|'primary';
  size?: 'sm'|'md'|'lg';
  round?: boolean;
  disabled?: boolean;
  onClick?: (e: any) => void;
  style?: React.CSSProperties;
}

export declare function IconButton(props: IconButtonProps): JSX.Element;
