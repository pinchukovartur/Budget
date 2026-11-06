import * as React from "react";

/**
 * Instant on/off setting (settings rows, pause a template).
 */
export interface SwitchProps {
  checked?: boolean;
  onChange?: (v: boolean) => void;
  label?: string;
  description?: string;
  disabled?: boolean;
}

export declare function Switch(props: SwitchProps): JSX.Element;
