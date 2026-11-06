import * as React from "react";

/**
 * Budget / limit execution bar with optional reserved (committed) segment.
 */
export interface ProgressBarProps {
  value?: number;
  reserved?: number;
  max?: number;
  tone?: 'auto'|'accent'|'warning'|'danger'|'success'|'neutral';
  height?: number;
  label?: React.ReactNode;
  showPercent?: boolean;
}

export declare function ProgressBar(props: ProgressBarProps): JSX.Element;
