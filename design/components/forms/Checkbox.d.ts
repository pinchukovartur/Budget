import * as React from "react";

/**
 * Boolean choice in forms and filters.
 */
export interface CheckboxProps {
  checked?: boolean;
  onChange?: (v: boolean) => void;
  label?: string;
  description?: string;
  disabled?: boolean;
}

export declare function Checkbox(props: CheckboxProps): JSX.Element;
