import { readFile, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";

// Fonte única dos ícones: frontend/assets/icons.svg (sprite da Web). O app usa os mesmos desenhos por meio do
// módulo gerado aqui, porque o Metro não lê arquivos SVG sem um pacote extra.
// Uso: node tooling/scripts/icons.mjs  (o teste unitário avisa quando o módulo está desatualizado)
const sprite = fileURLToPath(new URL("../../frontend/assets/icons.svg", import.meta.url));
const target = fileURLToPath(new URL("../../mobile/src/components/icon-data.ts", import.meta.url));

export function iconModule(svg) {
  const icons = [];
  for (const [, id, body] of svg.matchAll(/<symbol id="([a-z0-9-]+)" viewBox="0 0 24 24">(.*?)<\/symbol>/g)) {
    const elements = [...body.matchAll(/<(path|circle|rect|line|polyline|polygon|ellipse)\s([^>]*?)\s*\/>/g)].map(
      ([, tag, attributes]) => {
        const attrs = Object.fromEntries([...attributes.matchAll(/([a-z0-9-]+)="([^"]*)"/g)].map(([, k, v]) => [k, v]));
        return `{ tag: "${tag}", attrs: ${JSON.stringify(attrs)} }`;
      },
    );
    icons.push(`  "${id}": [${elements.join(", ")}],`);
  }
  return `// Gerado por tooling/scripts/icons.mjs a partir de frontend/assets/icons.svg. Não edite à mão.
// Ícones Lucide v0.468.0, licença ISC (frontend/assets/icons-LICENSE.txt).
export type IconTag = "path" | "circle" | "rect" | "line" | "polyline" | "polygon" | "ellipse";
export interface IconElement {
  tag: IconTag;
  attrs: Record<string, string>;
}
export const iconData = {
${icons.join("\n")}
} satisfies Record<string, IconElement[]>;
export type IconName = keyof typeof iconData;
`;
}

export async function generated() {
  return iconModule(await readFile(sprite, "utf8"));
}
export const iconModulePath = target;

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  await writeFile(target, await generated());
  console.log(`Ícones do app atualizados em ${target}`);
}
