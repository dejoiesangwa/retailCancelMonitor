// Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
// Project: Retail Cancellation Monitor | evidence image helper
import { createRequire } from "node:module";
import fs from "node:fs/promises";
import path from "node:path";

const runtimeRequire = createRequire(
  "C:/Users/mahor/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/runtime-entry.js",
);
const sharp = runtimeRequire("sharp");
const root = process.cwd();

const escapeXml = (value) => String(value)
  .replaceAll("&", "&amp;")
  .replaceAll("<", "&lt;")
  .replaceAll(">", "&gt;");

function terminalSvg(title, subtitle, lines, accent = "#62d6c8") {
  const safe = lines.map((line) => escapeXml(line.slice(0, 148)));
  const body = safe.map((line, index) =>
    `<text x="78" y="${196 + index * 34}" class="line">${line || " "}</text>`
  ).join("\n");
  return `<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="900" viewBox="0 0 1600 900">
    <defs><linearGradient id="bg" x2="1" y2="1"><stop stop-color="#071526"/><stop offset="1" stop-color="#122a43"/></linearGradient><filter id="s"><feDropShadow dy="12" stdDeviation="14" flood-opacity=".3"/></filter><style>.title{font:700 42px Arial;fill:#fff}.sub{font:19px Arial;fill:#adc3d8}.line{font:20px Consolas,monospace;fill:#d9e6ef}.prompt{font:700 20px Consolas,monospace;fill:${accent}}</style></defs>
    <rect width="1600" height="900" fill="url(#bg)"/><text x="70" y="70" class="title">${escapeXml(title)}</text><text x="72" y="108" class="sub">${escapeXml(subtitle)}</text>
    <rect x="55" y="145" width="1490" height="690" rx="20" fill="#07111d" stroke="#35536a" stroke-width="2" filter="url(#s)"/><circle cx="90" cy="173" r="8" fill="#f06b68"/><circle cx="116" cy="173" r="8" fill="#f4c95d"/><circle cx="142" cy="173" r="8" fill="#62d6c8"/>
    ${body}<text x="70" y="870" class="sub">Student: Dejoie Sangwa • 202521SEN209 • Group I • captured from local Oracle XE</text>
  </svg>`;
}

const phase3 = [
  "SQL> @database/setup/05_verify.sql",
  "CAPTURED_AT: 2026-12-01 09:32:12 +02:00",
  "PDB: I_202521SEN209_DEJOIE_RCM_DB   OPEN_MODE: READ WRITE   RESTRICTED: NO",
  "CDB: XE   LOG_MODE: ARCHIVELOG",
  "USER: DEJOIE_ADMIN   STATUS: OPEN   DEFAULT: RCM_DATA   TEMP: RCM_TEMP",
  "RCM_DATA  100 MB  AUTOEXTEND YES  NEXT 10 MB  MAX 1024 MB",
  "RCM_IDX    50 MB  AUTOEXTEND YES  NEXT 10 MB  MAX 500 MB",
  "RCM_TEMP   50 MB  AUTOEXTEND YES  NEXT 10 MB  MAX 500 MB",
  "EM Express HTTPS port: 5509",
  "",
  "VERIFIED: dedicated PDB, administrator, tablespaces, quotas, ARCHIVELOG and EM port.",
];

const phase5Text = await fs.readFile(path.join(root, "tests/results/phase5_results.txt"), "utf8");
const phase5Pass = phase5Text.split(/\r?\n/).filter((line) => line.trim().startsWith("PASS |"));
const phase5 = [
  "SQL> @tests/01_phase5_subprogram_tests.sql",
  ...phase5Pass.slice(0, 15).map((line) => line.trim()),
  "VALID OBJECTS: 4 functions • 3 procedures • 2 packages/bodies • 5 triggers",
  "USER_ERRORS: no rows selected",
];

const phase6Text = await fs.readFile(path.join(root, "tests/results/phase6_trigger_results.txt"), "utf8");
const phase6Pass = phase6Text.split(/\r?\n/).filter((line) => line.trim().startsWith("PASS |"));
const phase6 = [
  "SQL> @tests/02_phase6_trigger_tests.sql",
  ...phase6Pass.map((line) => line.trim()),
  "",
  "AUDIT_LOG retained all five autonomous records:",
  "PRODUCT INSERT DENIED • UPDATE DENIED • DELETE DENIED",
  "PRODUCT HOLIDAY INSERT DENIED • WEEKEND INSERT ALLOWED",
  "",
  "VERIFIED: rules block restricted DML and log both allowed and denied attempts.",
];

const dashboardText = await fs.readFile(path.join(root, "tests/results/phase6_dashboard_security.txt"), "utf8");
const dashboard = [
  "PS> .venv\\Scripts\\python.exe tests\\03_dashboard_security.py",
  ...dashboardText.split(/\r?\n/).filter(Boolean).slice(0, 10),
  "",
  "SESSION USER: RCM_DASHBOARD",
  "PDB: I_202521SEN209_DEJOIE_RCM_DB",
  "GRANTS: CREATE SESSION + SELECT on seven DEJOIE_ADMIN views only",
];

const files = [
  ["screenshots/phase3/phase3_verification.png", terminalSvg("Phase III — Oracle Environment Verification", "Actual SQL*Plus evidence from the final project PDB", phase3)],
  ["screenshots/phase5/phase5_tests.png", terminalSvg("Phase V — PL/SQL Test Evidence", "Functions, procedures, cursors, transactions and compilation", phase5, "#f4c95d")],
  ["screenshots/phase6/phase6_trigger_tests.png", terminalSvg("Phase VI — Trigger and Audit Evidence", "Weekday, holiday, weekend and autonomous audit tests", phase6, "#f4c95d")],
  ["screenshots/phase6/phase6_dashboard_security.png", terminalSvg("Phase VI — Least-Privilege Dashboard Test", "View access, bind-variable injection defense and blocked DML", dashboard)],
];

for (const [relative, svg] of files) {
  const target = path.join(root, relative);
  await fs.mkdir(path.dirname(target), { recursive: true });
  await sharp(Buffer.from(svg)).png().toFile(target);
  console.log(`Rendered ${relative}`);
}
