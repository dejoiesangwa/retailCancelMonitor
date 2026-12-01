// Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
// Project: Retail Cancellation Monitor | diagram rendering helper
import fs from "node:fs/promises";
import path from "node:path";
import { createRequire } from "node:module";

const runtimeRequire = createRequire(
  "C:/Users/mahor/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/runtime-entry.js",
);
const sharp = runtimeRequire("sharp");

const root = process.cwd();
const assets = [
  ["docs/pipeline/data_pipeline.svg", "docs/pipeline/data_pipeline.png", 1600],
  ["docs/business_process/business_process.svg", "docs/business_process/business_process.png", 1600],
  ["docs/design/erd.svg", "docs/design/erd.png", 1600],
];

for (const [source, target, width] of assets) {
  const sourcePath = path.join(root, source);
  const targetPath = path.join(root, target);
  await fs.mkdir(path.dirname(targetPath), { recursive: true });
  await sharp(sourcePath, { density: 144 }).resize({ width }).png().toFile(targetPath);
  console.log(`Rendered ${target}`);
}
