import * as React from "react";

/**
 * Trend line for balance and daily-limit dynamics, with dashed forecast tail.
 */
export interface LineChartProps {
  points?: number[];
  forecastFrom?: number;
  height?: number;
  color?: string;
  baseline?: number;
  labels?: string[];
}

export declare function LineChart(props: LineChartProps): JSX.Element;
