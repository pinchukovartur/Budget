import * as React from "react";

/**
 * Category share donut with centre total.
 */
export interface DonutChartProps {
  segments?: Array<{ label: string;
  value: number;
  color: string }>;
  size?: number;
  thickness?: number;
  centerLabel?: string;
  centerValue?: string;
  gap?: number;
}

export declare function DonutChart(props: DonutChartProps): JSX.Element;
