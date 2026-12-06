// Sanity checks for the static site: needs no browser and no network.
// Fails if the inline script has a syntax error or a file the page needs is missing.
import { readFileSync, existsSync } from "node:fs";

const html = readFileSync("index.html", "utf8");
let failed = false;
const fail = m => { console.error("FAIL: " + m); failed = true; };

// Every <script> without a src is inline code: it must at least parse.
const inline = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/g)].map(m => m[1]);
if (!inline.length) fail("no inline script found");
inline.forEach((code, i) => { try { new Function(code); } catch (e) { fail(`inline script ${i}: ${e.message}`); } });

// Local files the page references must exist.
for (const m of html.matchAll(/(?:src|href)="(vendor\/[^"]+)"/g))
  if (!existsSync(m[1])) fail("missing " + m[1]);

if (failed) process.exit(1);
console.log("ok: inline scripts parse; vendored files present");
