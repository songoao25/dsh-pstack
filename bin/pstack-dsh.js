#!/usr/bin/env node
// pstack for DeepSeek Harness — npm installer.
//
//   npx @songoao25/dsh-pstack              copy 60 skills into ~/.dsh/skills
//   npx @songoao25/dsh-pstack --link       symlink instead of copying
//   npx @songoao25/dsh-pstack --list       show install state
//   npx @songoao25/dsh-pstack --uninstall  remove only pstack-managed copies
//   npx @songoao25/dsh-pstack --force      replace conflicting entries
//   npx @songoao25/dsh-pstack --dest DIR   install somewhere else
//
// Mirrors install.sh semantics: never touches skill directories that
// pstack did not install (copies need the .pstack-owned marker).
"use strict";
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");

const PKG_ROOT = path.join(__dirname, "..");
const SRC = path.join(PKG_ROOT, "skills");
const MARKER = ".pstack-owned";

const args = process.argv.slice(2);
let mode = "copy"; // copy | link
let action = "install";
let dest = path.join(process.env.DSH_HOME || path.join(os.homedir(), ".dsh"), "skills");
let force = false;

for (let i = 0; i < args.length; i++) {
  const a = args[i];
  if (a === "--copy") mode = "copy";
  else if (a === "--link") mode = "link";
  else if (a === "--list") action = "list";
  else if (a === "--uninstall") action = "uninstall";
  else if (a === "--force") force = true;
  else if (a === "--dest") {
    if (!args[i + 1]) { console.error("error: --dest needs a directory"); process.exit(2); }
    dest = path.resolve(args[++i]);
  } else if (a === "-h" || a === "--help") {
    console.log([
      "pstack-dsh — install pstack for DeepSeek Harness (DSH)",
      "",
      "  npx @songoao25/dsh-pstack [--link|--copy] [--force]",
      "  npx @songoao25/dsh-pstack --list | --uninstall [--dest DIR]",
      "",
      "Default: copy 60 skills into $DSH_HOME/skills (~/.dsh/skills).",
      "Then open a new DSH session and run /setup-pstack, then /poteto-mode.",
    ].join("\n"));
    process.exit(0);
  } else {
    console.error("unknown option: " + a);
    process.exit(2);
  }
}

function skillNames() {
  return fs.readdirSync(SRC, { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name)
    .sort();
}

function stateOf(name) {
  const target = path.join(dest, name);
  let st;
  try { st = fs.lstatSync(target); } catch { return "missing"; }
  if (st.isSymbolicLink()) {
    return fs.readlinkSync(target) === path.join(SRC, name) ? "linked" : "foreign-link";
  }
  if (st.isDirectory()) {
    return fs.existsSync(path.join(target, MARKER)) ? "copied" : "foreign-dir";
  }
  return "foreign";
}

function copyDir(src, dst) {
  fs.mkdirSync(dst, { recursive: true });
  for (const entry of fs.readdirSync(src, { withFileTypes: true })) {
    const s = path.join(src, entry.name);
    const d = path.join(dst, entry.name);
    if (entry.isDirectory()) copyDir(s, d);
    else if (entry.isSymbolicLink()) {
      const linkTarget = fs.readlinkSync(s);
      try { fs.symlinkSync(linkTarget, d); }
      catch { fs.copyFileSync(fs.realpathSync(s), d); }
    } else if (entry.isFile()) fs.copyFileSync(s, d);
  }
}

const names = skillNames();

if (action === "list") {
  console.log("source: " + SRC);
  console.log("dest:   " + dest);
  for (const n of names) console.log("  " + n.padEnd(40) + " " + stateOf(n));
  process.exit(0);
}

fs.mkdirSync(dest, { recursive: true });
let skipped = 0;

for (const n of names) {
  const target = path.join(dest, n);
  const state = stateOf(n);
  const occupied = state !== "missing";

  if (action === "uninstall") {
    if (state === "linked") { fs.unlinkSync(target); console.log("unlinked " + target); }
    else if (state === "copied") { fs.rmSync(target, { recursive: true, force: true }); console.log("removed  " + target); }
    else if (occupied) console.error("skip     " + target + " (not managed by pstack)");
    continue;
  }

  // install
  if (occupied) {
    const ours = state === "linked" || state === "copied";
    const wantFresh = (state === "linked" && mode === "copy") || (state === "copied" && mode === "link");
    if (ours && !wantFresh) { console.log("ok      " + n); continue; }
    if (force) {
      fs.rmSync(target, { recursive: true, force: true });
    } else {
      console.error("skip    " + n + " (" + target + " exists; rerun with --force to replace)");
      skipped++;
      continue;
    }
  }

  if (mode === "copy") {
    copyDir(path.join(SRC, n), target);
    fs.writeFileSync(path.join(target, MARKER), "");
    console.log("copied  " + n);
  } else {
    fs.symlinkSync(path.join(SRC, n), target, "dir");
    console.log("linked  " + n);
  }
}

if (action === "install") {
  if (skipped > 0) {
    console.error("\nFinished with skipped entries; resolve the paths above and rerun.");
    process.exit(1);
  }
  console.log("\nDone. Open a new DSH session; skills are invoked as /<name>.");
  console.log("First run /setup-pstack, then /poteto-mode.");
}
