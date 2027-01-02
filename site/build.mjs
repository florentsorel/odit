import { cp, mkdir, rm } from "node:fs/promises";

const fonts = {
  "bricolage-grotesque.woff2": "node_modules/@fontsource-variable/bricolage-grotesque/files/bricolage-grotesque-latin-opsz-normal.woff2",
  "bricolage-grotesque-license.txt": "node_modules/@fontsource-variable/bricolage-grotesque/LICENSE",
  "instrument-sans.woff2": "node_modules/@fontsource-variable/instrument-sans/files/instrument-sans-latin-wght-normal.woff2",
  "instrument-sans-license.txt": "node_modules/@fontsource-variable/instrument-sans/LICENSE",
};

await rm("dist", { recursive: true, force: true });
await mkdir("dist/fonts", { recursive: true });
await cp("src/index.html", "dist/index.html");
await cp("src/assets", "dist/assets", { recursive: true });
await cp("../docs/logo.svg", "dist/assets/logo.svg");
for (const [name, source] of Object.entries(fonts)) {
  await cp(source, `dist/fonts/${name}`);
}
