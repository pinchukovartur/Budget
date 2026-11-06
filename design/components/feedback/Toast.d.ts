import * as React from "react";

/**
 * Short post-action confirmation, usually with undo.
 */
export interface ToastProps {
  message: React.ReactNode;
  icon?: string;
  actionLabel?: string;
  onAction?: () => void;
  tone?: 'default'|'danger';
}

export declare function Toast(props: ToastProps): JSX.Element;
