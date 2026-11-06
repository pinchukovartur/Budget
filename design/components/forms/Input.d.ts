import * as React from "react";

/**
 * Text field with label, hint, error, leading icon and suffix.
 */
export interface InputProps {
  label?: string;
  hint?: string;
  error?: string;
  icon?: string;
  suffix?: string;
  size?: 'sm'|'md'|'lg';
  disabled?: boolean;
  value?: string;
  placeholder?: string;
  onChange?: (e: any) => void;
  style?: React.CSSProperties;
}

export declare function Input(props: InputProps): JSX.Element;
