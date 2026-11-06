import * as React from "react";

/**
 * 2–4 mutually exclusive options: expense/income, period, view mode.
 */
export interface SegmentedControlProps {
  options?: Array<string|{value:string;label:string}>;
  value?: string;
  onChange?: (v: string) => void;
  size?: 'sm'|'md';
  fullWidth?: boolean;
}

export declare function SegmentedControl(props: SegmentedControlProps): JSX.Element;
