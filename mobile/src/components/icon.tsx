import React from "react";
import { View } from "react-native";
import Svg, {
  Circle,
  Ellipse,
  Line,
  Path,
  Polygon,
  Polyline,
  Rect,
} from "react-native-svg";
import { iconData, type IconElement, type IconName } from "./icon-data";
import { useTheme } from "./theme";

export type { IconName };

// Um elemento do desenho Lucide. `currentColor` (preenchimento de alguns pontos) vira a cor do ícone.
function Shape({ element, color }: { element: IconElement; color: string }) {
  const attrs = Object.fromEntries(
    Object.entries(element.attrs).map(([key, value]) => [
      key,
      value === "currentColor" ? color : value,
    ]),
  );
  switch (element.tag) {
    case "path":
      return <Path {...attrs} />;
    case "circle":
      return <Circle {...attrs} />;
    case "rect":
      return <Rect {...attrs} />;
    case "line":
      return <Line {...attrs} />;
    case "polyline":
      return <Polyline {...attrs} />;
    case "polygon":
      return <Polygon {...attrs} />;
    case "ellipse":
      return <Ellipse {...attrs} />;
  }
}

// Ícone decorativo (o texto ao lado ou o rótulo do botão diz o que é): fica fora do leitor de tela.
export function Icon({
  name,
  size = 20,
  color,
  strokeWidth = 1.75,
}: {
  name: IconName;
  size?: number;
  color?: string;
  strokeWidth?: number;
}) {
  const { palette } = useTheme();
  const stroke = color ?? palette.ink;
  return (
    <View
      accessible={false}
      importantForAccessibility="no-hide-descendants"
      accessibilityElementsHidden
      pointerEvents="none"
    >
      <Svg
        width={size}
        height={size}
        viewBox="0 0 24 24"
        fill="none"
        stroke={stroke}
        strokeWidth={strokeWidth}
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        {(iconData[name] as readonly IconElement[]).map((element, index) => (
          <Shape key={index} element={element} color={stroke} />
        ))}
      </Svg>
    </View>
  );
}
