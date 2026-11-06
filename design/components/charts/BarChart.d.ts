import * as React from "react";

/**
 * Grouped bars for month-over-month comparison.
 */
export interface BarChartProps {
  data?: Array<{ label: string;
  values: number[] }>;
  series?: Array<{ name: string;
  color: string }>;
  height?: number;
  activeIndex?: number;
  legend?: boolean;
}

export declare function BarChart(props: BarChartProps): JSX.Element;
