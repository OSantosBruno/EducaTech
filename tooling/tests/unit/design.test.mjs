import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { generated, iconModulePath } from "../../scripts/icons.mjs";

const read = (path) => readFile(new URL(`../../../${path}`, import.meta.url), "utf8");
const camel = (name) => name.replace(/-([a-z0-9])/g, (_, c) => c.toUpperCase());

// Web e app compartilham a mesma identidade: qualquer cor, tamanho, espaço ou raio diferente é erro.
test("tokens da Web e do app têm os mesmos valores", async () => {
  const css = await read("frontend/tokens.css");
  const ts = await read("mobile/src/components/tokens.ts");
  const cssBlock = (selector) => css.slice(css.indexOf(`${selector} {`)).split("\n}")[0];
  const webPairs = (body) =>
    Object.fromEntries(
      [...body.matchAll(/--(color|text|space|radius)-([a-z0-9-]+):\s*([^;]+);/g)].map(([, group, name, value]) => [
        `${group}.${camel(name)}`,
        value.trim().toLowerCase(),
      ]),
    );
  const block = (name) => ts.match(new RegExp(`export const ${name} = \\{([^}]*)\\}`))[1];
  const pairs = (group, body) =>
    [...body.matchAll(/"?([a-zA-Z0-9]+)"?:\s*"?([#a-z0-9]+)"?/g)].map(([, key, value]) => [
      `${group}.${key}`,
      group === "color" ? value.toLowerCase() : `${value}px`,
    ]);
  const web = webPairs(cssBlock(":root"));
  const app = Object.fromEntries([
    ...pairs("color", block("colors")),
    ...pairs("text", block("text")),
    ...pairs("space", block("space")),
    ...pairs("radius", block("radius")),
  ]);
  assert.equal(Object.keys(web).length, 40, "25 cores, 5 tamanhos, 7 espaços e 3 raios");
  assert.deepEqual(app, web);
  // Tema escuro: as mesmas 17 cores de função nas duas plataformas.
  const webDark = webPairs(cssBlock(':root[data-theme="dark"]'));
  assert.equal(Object.keys(webDark).length, 17);
  assert.deepEqual(Object.fromEntries(pairs("color", block("darkColors"))), webDark);
});

test("ícones do app foram gerados a partir do sprite atual da Web", async () => {
  assert.equal(await readFile(iconModulePath, "utf8"), await generated(), "Rode: node tooling/scripts/icons.mjs");
});
