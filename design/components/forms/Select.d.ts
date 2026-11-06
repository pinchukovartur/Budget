import * as React from "react";

/**
 * Native select styled to match inputs.
 */
export interface SelectProps {
  label?: string;
  hint?: string;
  options?: Array<string|{value:string;label:string}>;
  value?: string;
  onChange?: (v: string) => void;
  size?: 'sm'|'md'|'lg';
  placeholder?: string;
  disabled?: boolean;
  style?: React.CSSProperties;
}

export declare function Select(props: SelectProps): JSX.Element;
