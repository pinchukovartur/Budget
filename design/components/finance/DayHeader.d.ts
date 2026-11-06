import * as React from "react";

/**
 * Day separator with day total for the everyday list.
 */
export interface DayHeaderProps {
  label: string;
  total?: number;
  currency?: string;
  sticky?: boolean;
}

export declare function DayHeader(props: DayHeaderProps): JSX.Element;
