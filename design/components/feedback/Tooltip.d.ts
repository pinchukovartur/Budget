import * as React from "react";

/**
 * Hover hint explaining a number or formula.
 */
export interface TooltipProps {
  content: React.ReactNode;
  children?: React.ReactNode;
  placement?: 'top'|'bottom';
  forceOpen?: boolean;
}

export declare function Tooltip(props: TooltipProps): JSX.Element;
