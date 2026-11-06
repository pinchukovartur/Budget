import * as React from "react";

/**
 * Lucide outline icon (CSS-masked, inherits currentColor). Use for every glyph in the UI.
 */
export interface IconProps {
  name: string;
  size?: number;
  color?: string;
  label?: string;
  style?: React.CSSProperties;
}

export declare function Icon(props: IconProps): JSX.Element;
