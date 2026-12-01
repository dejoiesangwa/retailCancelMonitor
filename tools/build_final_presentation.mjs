// Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
// Project: Retail Cancellation Monitor | Phase VII presentation builder
import fs from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";

const workspaceDir = process.cwd();
const RUNTIME_PYTHON = "C:/Users/mahor/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe";
process.env.RUNTIME_NODE_MODULES = "C:/Users/mahor/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules";
process.env.CODEX_PRIMARY_RUNTIME_NODE_MODULES = process.env.RUNTIME_NODE_MODULES;
const ARTIFACT = "C:/Users/mahor/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/@oai/artifact-tool/dist/artifact_tool.mjs";
const SKILL_DIR = "C:/Users/mahor/.codex/plugins/cache/openai-primary-runtime/presentations/26.1130.11929/skills/presentations";
const { Presentation, PresentationFile } = await import(pathToFileURL(ARTIFACT).href);
const {
  finalizePresentation,
  makeSpeakerNotesParagraphs,
  resolvePresentationFont,
} = await import(pathToFileURL(path.join(SKILL_DIR, "container_tools/artifact_tool_utils.mjs")).href);

const OUT_DIR = path.join(workspaceDir, "docs", "presentation");
const BUILD_DIR = path.join(workspaceDir, "tmp", "final-presentation");
const FINAL_PPTX = path.join(OUT_DIR, "I_202521SEN209_Dejoie_RetailCancellationMonitor_presentation.pptx");
await fs.mkdir(OUT_DIR, { recursive: true });
await fs.mkdir(BUILD_DIR, { recursive: true });

const W = 1280;
const H = 720;
const FONT = resolvePresentationFont();
const C = {
  navy: "#071A2D", navy2: "#0E2B43", teal: "#1C8B8F", mint: "#61D5C7",
  gold: "#F4C95D", white: "#FFFFFF", ice: "#EAF3F7", slate: "#9FB7C7",
  ink: "#173044", red: "#D96666", green: "#4C9A68", purple: "#665091",
};

const img = (relative) => path.join(workspaceDir, relative);
async function imageBytes(relative) {
  const bytes = await fs.readFile(img(relative));
  return bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
}
const ASSET = {
  erd: await imageBytes("docs/design/erd.png"),
  process: await imageBytes("docs/business_process/business_process.png"),
  phase5: await imageBytes("screenshots/phase5/phase5_tests.png"),
  phase6: await imageBytes("screenshots/phase6/phase6_trigger_tests.png"),
  dashboard: await imageBytes("screenshots/innovation/01_dashboard_overview.png"),
  pipeline: await imageBytes("docs/pipeline/data_pipeline.png"),
};

function shape(slide, name, geometry, position, fill, lineFill = "none", lineWidth = 0) {
  return slide.shapes.add({
    name, geometry, position, fill,
    line: { style: "solid", fill: lineFill, width: lineWidth },
  });
}

function textBox(slide, name, text, position, options = {}) {
  const box = shape(slide, name, "textbox", position, options.fill ?? "none", options.lineFill ?? "none", options.lineWidth ?? 0);
  box.text = text;
  box.text.style = {
    fontFamily: FONT,
    fontSize: options.fontSize ?? "18pt",
    color: options.color ?? C.ink,
    bold: options.bold ?? false,
    italic: options.italic ?? false,
    alignment: options.alignment ?? "left",
    verticalAlignment: options.verticalAlignment ?? "middle",
    ...(options.margin !== undefined ? { margin: options.margin } : {}),
  };
  return box;
}

function addHeader(slide, kicker, title, number) {
  slide.background.fill = C.ice;
  shape(slide, "header band", "rect", { left: 0, top: 0, width: W, height: 118 }, C.navy);
  textBox(slide, "section kicker", kicker.toUpperCase(), { left: 58, top: 22, width: 700, height: 28 }, { fontSize: "11pt", bold: true, color: C.mint });
  textBox(slide, "slide title", title, { left: 58, top: 50, width: 1080, height: 56 }, { fontSize: "28pt", bold: true, color: C.white });
  textBox(slide, "slide number", String(number).padStart(2, "0"), { left: 1160, top: 46, width: 64, height: 42 }, { fontSize: "18pt", bold: true, color: C.gold, alignment: "right" });
  shape(slide, "footer rule", "rect", { left: 58, top: 676, width: 1164, height: 2 }, C.teal);
  textBox(slide, "footer identity", "DEJOIE SANGWA  •  202521SEN209  •  GROUP I", { left: 58, top: 684, width: 760, height: 22 }, { fontSize: "8pt", bold: true, color: C.slate });
  textBox(slide, "footer course", "INSY 8311  •  RETAIL CANCELLATION MONITOR", { left: 820, top: 684, width: 402, height: 22 }, { fontSize: "8pt", color: C.slate, alignment: "right" });
}

function addBulletList(slide, items, left, top, width, options = {}) {
  const gap = options.gap ?? 62;
  items.forEach((item, i) => {
    shape(slide, `bullet dot ${i + 1}`, "ellipse", { left, top: top + i * gap + 9, width: 16, height: 16 }, options.dotColor ?? C.teal);
    textBox(slide, `bullet ${i + 1}`, item, { left: left + 30, top: top + i * gap, width: width - 30, height: gap - 6 }, { fontSize: options.fontSize ?? "17pt", color: options.color ?? C.ink, bold: options.bold ?? false });
  });
}

function addMetric(slide, value, label, left, top, color = C.teal) {
  shape(slide, `metric ${label}`, "roundRect", { left, top, width: 210, height: 110 }, C.white, "#C6D7E1", 1);
  const valueSize = String(value).length > 8 ? "20pt" : "25pt";
  textBox(slide, `metric value ${label}`, value, { left: left + 18, top: top + 13, width: 174, height: 46 }, { fontSize: valueSize, bold: true, color });
  textBox(slide, `metric label ${label}`, label, { left: left + 18, top: top + 64, width: 174, height: 28 }, { fontSize: "11pt", bold: true, color: C.slate });
}

function setNotes(slide, cues, sources = []) {
  slide.speakerNotes.text = makeSpeakerNotesParagraphs({ cues, sources });
  slide.speakerNotes.setVisible(true);
}

const presentation = Presentation.create({ slideSize: { width: W, height: H } });

// 1. Title
{
  const slide = presentation.slides.add();
  slide.background.fill = C.navy;
  shape(slide, "accent block", "rect", { left: 0, top: 0, width: 38, height: H }, C.teal);
  shape(slide, "gold square", "rect", { left: 1018, top: 88, width: 126, height: 126 }, C.gold);
  shape(slide, "teal square", "rect", { left: 1080, top: 150, width: 126, height: 126 }, C.teal);
  textBox(slide, "cover kicker", "FINAL EXAM CAPSTONE  •  INSY 8311", { left: 80, top: 78, width: 760, height: 32 }, { fontSize: "13pt", bold: true, color: C.mint });
  textBox(slide, "cover title", "Retail Cancellation\nMonitor", { left: 80, top: 136, width: 820, height: 198 }, { fontSize: "44pt", bold: true, color: C.white });
  textBox(slide, "cover subtitle", "Oracle PL/SQL data quality, cancellation monitoring and secure auditing", { left: 84, top: 350, width: 850, height: 76 }, { fontSize: "19pt", color: C.slate });
  shape(slide, "cover rule", "rect", { left: 82, top: 460, width: 1030, height: 3 }, C.teal);
  textBox(slide, "student identity", "Dejoie Sangwa  •  202521SEN209  •  Group I", { left: 82, top: 486, width: 900, height: 42 }, { fontSize: "18pt", bold: true, color: C.white });
  textBox(slide, "course identity", "Instructor: Eric Maniraguha  •  Academic Year 2026–2027", { left: 82, top: 534, width: 900, height: 34 }, { fontSize: "13pt", color: C.slate });
  textBox(slide, "github", "github.com/dejoiesangwa/retailCancelMonitor", { left: 82, top: 612, width: 900, height: 32 }, { fontSize: "12pt", bold: true, color: C.gold });
  setNotes(slide, ["Introduce the project in one sentence: trustworthy sales reporting requires separating cancellations and proving data quality.", "State the student identity and that the live database is the named project PDB."], ["GitHub repository: https://github.com/dejoiesangwa/retailCancelMonitor"]);
}

// 2. Problem
{
  const slide = presentation.slides.add(); addHeader(slide, "Why this project", "The raw file can overstate retail performance", 2);
  textBox(slide, "problem statement", "A transaction export mixes completed sales with cancellations, missing IDs, duplicates and invalid values.", { left: 72, top: 150, width: 1138, height: 70 }, { fontSize: "25pt", bold: true, color: C.navy });
  addBulletList(slide, [
    "Summing every row hides the difference between gross sales and cancellation value.",
    "Silent cleaning removes evidence; direct reporting cannot explain which rows were excluded.",
    "Rules implemented only in a UI can be bypassed by another client.",
  ], 82, 254, 720, { gap: 78, fontSize: "18pt" });
  shape(slide, "risk panel", "roundRect", { left: 860, top: 246, width: 320, height: 270 }, C.navy2);
  textBox(slide, "risk label", "CORE RISK", { left: 892, top: 274, width: 250, height: 34 }, { fontSize: "12pt", bold: true, color: C.mint });
  textBox(slide, "risk number", "£ ?", { left: 892, top: 320, width: 250, height: 80 }, { fontSize: "44pt", bold: true, color: C.gold });
  textBox(slide, "risk copy", "A total is not trustworthy until its cancellations and quality exceptions are visible.", { left: 892, top: 414, width: 244, height: 72 }, { fontSize: "17pt", color: C.white });
  setNotes(slide, ["Explain the business problem before the technology.", "Use the word cancellation, not return: UCI only documents the C-prefix cancellation signal."], ["UCI Online Retail: https://archive.ics.uci.edu/dataset/352/online%2Bretail"]);
}

// 3. Solution and objectives
{
  const slide = presentation.slides.add(); addHeader(slide, "Proposed solution", "Keep the rules in Oracle and the interface small", 3);
  const cards = [
    ["1", "Preserve", "Exact 1,000-row CSV and source hashes"],
    ["2", "Validate", "All-text staging with counted issues"],
    ["3", "Normalize", "3NF tables with named constraints"],
    ["4", "Protect", "Calendar triggers, audit and least privilege"],
  ];
  cards.forEach((c, i) => {
    const left = 64 + i * 298;
    shape(slide, `objective card ${i + 1}`, "roundRect", { left, top: 164, width: 264, height: 210 }, i % 2 ? C.white : "#DCEEF0", "#B7CDD7", 1);
    shape(slide, `objective number ${i + 1}`, "ellipse", { left: left + 22, top: 184, width: 48, height: 48 }, i % 2 ? C.teal : C.navy);
    textBox(slide, `objective digit ${i + 1}`, c[0], { left: left + 22, top: 184, width: 48, height: 48 }, { fontSize: "16pt", bold: true, color: C.white, alignment: "center" });
    textBox(slide, `objective title ${i + 1}`, c[1], { left: left + 24, top: 250, width: 216, height: 38 }, { fontSize: "21pt", bold: true, color: C.navy });
    textBox(slide, `objective copy ${i + 1}`, c[2], { left: left + 24, top: 300, width: 216, height: 54 }, { fontSize: "14pt", color: C.ink });
  });
  shape(slide, "ownership arrow", "roundRect", { left: 94, top: 430, width: 1092, height: 144 }, C.navy2);
  textBox(slide, "oracle ownership", "ORACLE PL/SQL", { left: 126, top: 454, width: 250, height: 36 }, { fontSize: "14pt", bold: true, color: C.mint });
  textBox(slide, "oracle role", "Business rules • transactions • security • audit", { left: 126, top: 492, width: 460, height: 45 }, { fontSize: "19pt", bold: true, color: C.white });
  textBox(slide, "python ownership", "PYTHON", { left: 704, top: 454, width: 170, height: 36 }, { fontSize: "14pt", bold: true, color: C.gold });
  textBox(slide, "python role", "Source transport • read-only presentation", { left: 704, top: 492, width: 420, height: 45 }, { fontSize: "19pt", bold: true, color: C.white });
  setNotes(slide, ["Emphasize the boundary: Python does not own cancellation or validation rules.", "The four objectives make the project explainable in the oral defense."]);
}

// 4. Data and design
{
  const slide = presentation.slides.add(); addHeader(slide, "Data and database design", "A controlled sample with complete invoice boundaries", 4);
  slide.images.add({ blob: ASSET.erd, contentType: "image/png", alt: "Retail Cancellation Monitor entity relationship diagram", fit: "contain", position: { left: 55, top: 142, width: 760, height: 480 } });
  addMetric(slide, "1,000", "staged rows", 840, 158, C.teal);
  addMetric(slide, "21", "complete invoices", 1055, 158, C.purple);
  addMetric(slide, "994", "loaded lines", 840, 286, C.green);
  addMetric(slide, "5 + 1", "duplicates + rejected", 1055, 286, C.red);
  shape(slide, "design note", "roundRect", { left: 840, top: 430, width: 425, height: 158 }, C.white, "#C6D7E1", 1);
  textBox(slide, "design note title", "3NF CORE", { left: 864, top: 448, width: 180, height: 28 }, { fontSize: "12pt", bold: true, color: C.teal });
  textBox(slide, "design note body", "COUNTRY • CUSTOMER • PRODUCT\nINVOICE • INVOICE_ITEM\n\nSupport tables preserve lineage, quality and audit evidence.", { left: 864, top: 478, width: 370, height: 92 }, { fontSize: "14pt", color: C.ink });
  setNotes(slide, ["State that all 1,000 rows are staged, then reconcile 994 + 5 + 1.", "Point out the nullable customer reference and the invoice-to-item cascade."], ["Dataset: https://doi.org/10.24432/C5BW33", "ERD source: docs/diagrams/erd.mmd"]);
}

// 5. Business process
{
  const slide = presentation.slides.add(); addHeader(slide, "Business process", "One traceable path from source to analyst", 5);
  slide.images.add({ blob: ASSET.process, contentType: "image/png", alt: "Retail sales and cancellation integrity business process", fit: "contain", position: { left: 48, top: 132, width: 1184, height: 520 } });
  setNotes(slide, ["Walk left to right: operator, Python transport, Oracle PL/SQL, retail analyst.", "Explain the two row outcomes: valid/warning rows load; rejected/duplicate rows retain issue evidence."], ["Editable process: https://github.com/dejoiesangwa/retailCancelMonitor/blob/main/docs/business_process/business_process.drawio"]);
}

// 6. PL/SQL
{
  const slide = presentation.slides.add(); addHeader(slide, "PL/SQL implementation", "Reusable subprograms with explicit transaction ownership", 6);
  slide.images.add({ blob: ASSET.phase5, contentType: "image/png", alt: "Phase V PL/SQL test output", fit: "contain", position: { left: 52, top: 146, width: 664, height: 470 } });
  const items = [
    ["1 package", "validation + normalized batch load"],
    ["3 procedures", "IN, OUT, IN OUT and caller rollback"],
    ["4 functions", "rates, totals, customer value, calendar"],
    ["Cursors + bulk SQL", "explicit cursor, BULK COLLECT and FORALL"],
    ["4 window analyses", "rank, LAG, running total and share"],
  ];
  items.forEach((it, i) => {
    const top = 154 + i * 88;
    shape(slide, `plsql card ${i + 1}`, "roundRect", { left: 756, top, width: 466, height: 72 }, i === 0 ? "#DCEEF0" : C.white, "#C5D6E0", 1);
    textBox(slide, `plsql count ${i + 1}`, it[0], { left: 780, top: top + 10, width: 162, height: 28 }, { fontSize: "15pt", bold: true, color: i === 0 ? C.teal : C.navy });
    textBox(slide, `plsql detail ${i + 1}`, it[1], { left: 780, top: top + 38, width: 410, height: 24 }, { fontSize: "11pt", color: C.slate });
  });
  setNotes(slide, ["Open the package during the live defense and point to SAVEPOINT, BULK COLLECT, FORALL and the exception handler.", "All 16 assessed objects are VALID and USER_ERRORS is empty."], ["Oracle PL/SQL packages: https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/plsql-packages.html"]);
}

// 7. Triggers, security, audit
{
  const slide = presentation.slides.add(); addHeader(slide, "Triggers, security and auditing", "Denied changes still leave durable evidence", 7);
  slide.images.add({ blob: ASSET.phase6, contentType: "image/png", alt: "Phase VI trigger and audit test evidence", fit: "contain", position: { left: 48, top: 142, width: 750, height: 490 } });
  const guards = [
    ["CALENDAR", "Monday–Friday or HOLIDAYS → deny", C.red],
    ["AUDIT", "Autonomous transaction logs ALLOWED / DENIED", C.gold],
    ["ACCESS", "RCM_DASHBOARD reads seven views only", C.teal],
    ["INJECTION", "Exact invoice search uses bind variables", C.green],
  ];
  guards.forEach((g, i) => {
    const top = 162 + i * 104;
    shape(slide, `guard ${i + 1}`, "roundRect", { left: 830, top, width: 390, height: 82 }, C.white, "#C5D6E0", 1);
    shape(slide, `guard accent ${i + 1}`, "rect", { left: 830, top, width: 10, height: 82 }, g[2]);
    textBox(slide, `guard label ${i + 1}`, g[0], { left: 862, top: top + 10, width: 315, height: 26 }, { fontSize: "12pt", bold: true, color: g[2] });
    textBox(slide, `guard copy ${i + 1}`, g[1], { left: 862, top: top + 38, width: 325, height: 32 }, { fontSize: "13pt", color: C.ink });
  });
  setNotes(slide, ["Show one weekday denial, one holiday denial and one weekend allowance.", "Explain PRAGMA AUTONOMOUS_TRANSACTION: the forbidden DML rolls back but the DENIED audit row stays."], ["Oracle PL/SQL triggers: https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/plsql-triggers.html"]);
}

// 8. Innovation
{
  const slide = presentation.slides.add(); addHeader(slide, "Innovation — live demonstration", "Sales and Cancellation Integrity Dashboard", 8);
  shape(slide, "live badge", "roundRect", { left: 936, top: 146, width: 274, height: 50 }, C.red);
  textBox(slide, "live badge text", "SWITCH TO LIVE APP", { left: 950, top: 154, width: 246, height: 34 }, { fontSize: "14pt", bold: true, color: C.white, alignment: "center" });
  slide.images.add({ blob: ASSET.dashboard, contentType: "image/png", alt: "Live Retail Cancellation Monitor dashboard", fit: "contain", position: { left: 42, top: 138, width: 850, height: 500 } });
  addMetric(slide, "£16,671.51", "gross sales", 936, 224, C.teal);
  addMetric(slide, "£56.15", "cancellation value", 936, 350, C.red);
  addMetric(slide, "£16,615.36", "signed net", 936, 476, C.green);
  textBox(slide, "innovation note", "Python reads protected Oracle views.\nPL/SQL remains the source of truth.", { left: 924, top: 602, width: 288, height: 54 }, { fontSize: "12pt", bold: true, color: C.navy, alignment: "center" });
  setNotes(slide, ["Switch to http://127.0.0.1:8501 now.", "Show the PDB/user caption, KPI cards, Data quality tab and Security tab.", "Enter ' OR 1=1 -- in the exact invoice field; it returns no rows because the value is bound."], ["Streamlit documentation: https://docs.streamlit.io/", "python-oracledb: https://python-oracledb.readthedocs.io/en/stable/"]);
}

// 9. Results/pipeline
{
  const slide = presentation.slides.add(); addHeader(slide, "Results and complete pipeline", "Every phase ends in verifiable evidence", 9);
  slide.images.add({ blob: ASSET.pipeline, contentType: "image/png", alt: "Eight-stage data pipeline", fit: "contain", position: { left: 42, top: 138, width: 840, height: 474 } });
  addMetric(slide, "0", "invalid PL/SQL objects", 934, 152, C.green);
  addMetric(slide, "3", "lookup consistent gets", 934, 280, C.teal);
  addMetric(slide, "1,549", "analytics consistent gets", 934, 408, C.purple);
  shape(slide, "tkprof note", "roundRect", { left: 920, top: 548, width: 294, height: 86 }, C.navy2);
  textBox(slide, "tkprof note text", "Two SQL Trace/TKPROF workloads\ncompared and preserved in trace/", { left: 940, top: 562, width: 254, height: 58 }, { fontSize: "12pt", bold: true, color: C.white, alignment: "center" });
  setNotes(slide, ["Follow the numbered pipeline from source to final results.", "The indexed lookup is cheap; the grouped window workload is heavier but still fast for 1,000 rows.", "All outputs are committed, including raw TKPROF files and exact test text."], ["Pipeline source: docs/pipeline/data_pipeline.mmd"]);
}

// 10. Conclusion
{
  const slide = presentation.slides.add(); addHeader(slide, "Conclusion and future work", "Simple, accurate, manageable and explainable", 10);
  const checks = [
    ["✓", "Accurate", "1,000 rows reconcile exactly"],
    ["✓", "Database-led", "Rules and transactions stay in PL/SQL"],
    ["✓", "Secure", "Calendar guards, audit and least privilege"],
    ["✓", "Demonstrable", "Live dashboard + preserved evidence"],
  ];
  checks.forEach((c, i) => {
    const top = 156 + i * 112;
    shape(slide, `check circle ${i + 1}`, "ellipse", { left: 82, top, width: 60, height: 60 }, C.teal);
    textBox(slide, `check mark ${i + 1}`, c[0], { left: 82, top, width: 60, height: 60 }, { fontSize: "23pt", bold: true, color: C.white, alignment: "center" });
    textBox(slide, `check label ${i + 1}`, c[1], { left: 166, top: top - 2, width: 220, height: 34 }, { fontSize: "20pt", bold: true, color: C.navy });
    textBox(slide, `check detail ${i + 1}`, c[2], { left: 166, top: top + 34, width: 470, height: 32 }, { fontSize: "14pt", color: C.slate });
  });
  shape(slide, "future panel", "roundRect", { left: 712, top: 160, width: 500, height: 430 }, C.navy2);
  textBox(slide, "future title", "FUTURE WORK", { left: 750, top: 192, width: 410, height: 36 }, { fontSize: "14pt", bold: true, color: C.gold });
  addBulletList(slide, [
    "Reviewed annual Rwanda holiday seed",
    "Dedicated loader role",
    "Scheduled loads and larger-period comparison",
    "Materialized analytics only when volume justifies it",
  ], 752, 252, 410, { gap: 70, fontSize: "16pt", color: C.white, dotColor: C.mint });
  textBox(slide, "closing line", "The result is trustworthy because the value, the rule and the evidence live together.", { left: 80, top: 620, width: 1130, height: 42 }, { fontSize: "20pt", bold: true, color: C.teal, alignment: "center" });
  setNotes(slide, ["Close by returning to the project constraints: simple enough to explain, complete enough to prove.", "Invite questions and keep the SQL*Plus and dashboard windows ready."], ["Repository: https://github.com/dejoiesangwa/retailCancelMonitor"]);
}

// Draft renders and export
async function writeBlob(filePath, blob) {
  await fs.writeFile(filePath, new Uint8Array(await blob.arrayBuffer()));
}

for (const [index, slide] of presentation.slides.items.entries()) {
  const png = await presentation.export({ slide, format: "png", scale: 1 });
  await writeBlob(path.join(BUILD_DIR, `slide-${String(index + 1).padStart(2, "0")}.png`), png);
}
const montage = await presentation.export({ format: "webp", montage: true });
await writeBlob(path.join(BUILD_DIR, "montage.webp"), montage);

const candidatePath = path.join(BUILD_DIR, "candidate.pptx");
await (await PresentationFile.exportPptx(presentation)).save(candidatePath);

const requirements = {
  explicitTotalSlideCount: 10,
  requiredNativeTableOwnerSlides: [],
  requiredNativeChartOwnerSlides: [],
};
const fontPolicy = { basis: "default" };
const result = await finalizePresentation({
  ...requirements,
  workspaceDir,
  candidatePath,
  finalPath: FINAL_PPTX,
  pythonExecutable: RUNTIME_PYTHON,
  integrityValidatorPath: path.join(SKILL_DIR, "container_tools/inspect_presentation_package_integrity.py"),
  layoutValidatorPath: path.join(SKILL_DIR, "container_tools/inspect_presentation_layout_geometry.py"),
  layoutArgs: ["--expected-slide-size-emu", "12192000,6858000", "--validate-bullet-geometry"],
  fontPolicy,
  verifyArtifactToolImport: true,
  receiptPath: path.join(BUILD_DIR, "final-presentation.validation.json"),
});
console.log(JSON.stringify({ final: FINAL_PPTX, font: FONT, result }, null, 2));
