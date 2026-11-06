import * as React from "react";

/**
 * Primary text action. One primary per view; secondary/ghost for the rest.
 * @startingPoint section="Core" subtitle="Buttons: primary, secondary, soft, ghost, danger" viewport="700x300"
 */
export interface ButtonProps {
  variant?: 'primary'|'secondary'|'soft'|'ghost'|'danger';
  size?: 'sm'|'md'|'lg';
  icon?: string;
  iconRight?: string;
  fullWidth?: boolean;
  disabled?: boolean;
  type?: 'button'|'submit';
  children?: React.ReactNode;
  onClick?: (e: any) => void;
  style?: React.CSSProperties;
}

export declare function Button(props: ButtonProps): JSX.Element;
