// Erases TypeScript's types from one file and writes the JavaScript that is left, with the
// code's own text and line numbers kept (Node's module.stripTypeScriptTypes, 22.13 or later).
// build_modules.rb, beside it, runs it for every module; by hand, from the repository root:
//
//   node script/port_tools/liquid-glass/strip_types.mjs IN.ts OUT.js
import { stripTypeScriptTypes } from "node:module"
import { readFileSync, writeFileSync } from "node:fs"
const [input, output] = process.argv.slice(2)
writeFileSync(output, stripTypeScriptTypes(readFileSync(input, "utf8"), { mode: "strip" }))
