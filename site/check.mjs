import { access, readFile } from "node:fs/promises";

// The site loads nothing from another server, and every file it asks for exists.
// Links (<a>) and <meta> tags are not loaded by the page.
const html = (await readFile("dist/index.html", "utf8")).replace(/<(?:a|meta)\b[^>]*>/gi, "");
const css = (await readFile("dist/style.css", "utf8")).replace(/\/\*[\s\S]*?\*\//g, "");

const remote = [html, css].flatMap((text) => text.match(/(?:https?:)?\/\/[^\s"'<>)]+/gi) ?? []);
if (remote.length > 0) {
  throw new Error(`Loaded from another server: ${remote.join(", ")}`);
}

const loaded = [
  ...[...html.matchAll(/\s(?:href|src|poster|data)=["']?([^"'\s>]+)/gi)].map((match) => match[1]),
  ...[...html.matchAll(/\s(?:image)?srcset=["']([^"']+)["']/gi)].flatMap((match) =>
    match[1].split(",").map((entry) => entry.trim().split(" ")[0]),
  ),
  ...[...(html + css).matchAll(/url\(["']?([^"')]+)["']?\)/gi)].map((match) => match[1]),
].filter((url) => !/^(?:data:|#)/.test(url));

const absolute = loaded.filter((url) => url.startsWith("/"));
if (absolute.length > 0) {
  throw new Error(`Not under /odit/: ${absolute.join(", ")}`);
}
for (const url of loaded) {
  await access(`dist/${url}`);
}
console.log(`${loaded.length} files, all served by the site itself`);
