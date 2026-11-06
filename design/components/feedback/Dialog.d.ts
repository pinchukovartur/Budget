import * as React from "react";

/**
 * Modal for forms and confirmations of destructive actions.
 */
export interface DialogProps {
  open?: boolean;
  onClose?: () => void;
  title?: React.ReactNode;
  description?: React.ReactNode;
  children?: React.ReactNode;
  actions?: React.ReactNode;
  width?: number;
  inline?: boolean;
}

export declare function Dialog(props: DialogProps): JSX.Element;
