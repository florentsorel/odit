import { access, readFile } from "node:fs/promises";

// The site loads nothing from another server, and every file it asks for exists.
const html = await readFile("dist/index.html", "utf8");
const css = await readFile("dist/style.css", "utf8");

const loaded = [
  ...[...html.matchAll(/<(?:link|script|img|source|iframe)\b[^>]*?\s(?:href|src)="([^"]+)"/g)].map((match) => match[1]),
  ...[...html.matchAll(/\ssrcset="([^"]+)"/g)].flatMap((match) => match[1].split(",").map((entry) => entry.trim().split(" ")[0])),
  ...[...css.matchAll(/url\(["']?([^"')]+)["']?\)/g)].map((match) => match[1]),
];

const remote = loaded.filter((url) => /^(?:https?:)?\/\//.test(url));
if (remote.length > 0 || /@import\s+(?:url\()?["']?https?:/.test(css)) {
  throw new Error(`Loaded from another server: ${remote.join(", ")}`);
}
for (const url of loaded.filter((url) => !url.startsWith("data:"))) {
  await access(`dist/${url}`);
}
console.log(`${loaded.length} files, all served by the site itself`);
