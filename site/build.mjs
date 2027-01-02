import { cp, mkdir, rm } from "node:fs/promises";

const fonts = {
  "inter.woff2": "node_modules/@fontsource-variable/inter/files/inter-latin-wght-normal.woff2",
  "inter-license.txt": "node_modules/@fontsource-variable/inter/LICENSE",
  "jetbrains-mono.woff2": "node_modules/@fontsource-variable/jetbrains-mono/files/jetbrains-mono-latin-wght-normal.woff2",
  "jetbrains-mono-license.txt": "node_modules/@fontsource-variable/jetbrains-mono/LICENSE",
};

await rm("dist", { recursive: true, force: true });
await mkdir("dist/fonts", { recursive: true });
await cp("src/index.html", "dist/index.html");
await cp("src/assets", "dist/assets", { recursive: true });
await cp("../docs/logo.svg", "dist/assets/logo.svg");
for (const [name, source] of Object.entries(fonts)) {
  await cp(source, `dist/fonts/${name}`);
}
