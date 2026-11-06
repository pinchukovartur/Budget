import * as React from "react";

/**
 * Placeholder for empty lists with a hint and one action.
 */
export interface EmptyStateProps {
  icon?: string;
  title?: string;
  text?: string;
  action?: React.ReactNode;
  compact?: boolean;
}

export declare function EmptyState(props: EmptyStateProps): JSX.Element;
