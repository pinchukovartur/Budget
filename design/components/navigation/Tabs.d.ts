import * as React from "react";

/**
 * Section tabs (underline) or filter chips (pill).
 */
export interface TabsProps {
  items?: Array<{ value: string;
  label: string;
  count?: number }>;
  value?: string;
  onChange?: (v: string) => void;
  variant?: 'underline'|'pill';
}

export declare function Tabs(props: TabsProps): JSX.Element;
