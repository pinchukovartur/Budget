import * as React from "react";

/**
 * Tinted icon tile identifying a category.
 */
export interface CategoryIconProps {
  category?: string;
  icon?: string;
  color?: string;
  size?: number;
}

export declare function CategoryIcon(props: CategoryIconProps): JSX.Element;
