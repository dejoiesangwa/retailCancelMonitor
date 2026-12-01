// Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
// Project: Retail Cancellation Monitor | dashboard screenshot helper
import { createRequire } from "node:module";
import fs from "node:fs/promises";
import path from "node:path";

const runtimeRequire = createRequire(
  "C:/Users/mahor/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/runtime-entry.js",
);
const { chromium } = runtimeRequire("playwright");
const root = process.cwd();
const output = path.join(root, "screenshots", "innovation");
await fs.mkdir(output, { recursive: true });

const browser = await chromium.launch({
  headless: true,
  executablePath: "C:/Program Files/Google/Chrome/Application/chrome.exe",
});
const page = await browser.newPage({ viewport: { width: 1500, height: 980 }, deviceScaleFactor: 1 });
await page.goto("http://127.0.0.1:8501", { waitUntil: "domcontentloaded", timeout: 120000 });
await page.waitForTimeout(15000);
console.log((await page.locator("body").innerText()).slice(0, 2000));
await page.screenshot({ path: path.join(output, "01_dashboard_overview.png"), fullPage: true });

const securityTab = page.getByRole("tab", { name: "Security" });
if (await securityTab.count()) {
  await securityTab.click();
  await page.waitForTimeout(3000);
  await page.evaluate(() => window.scrollTo(0, 0));
  await page.screenshot({ path: path.join(output, "02_dashboard_security.png") });
}

await browser.close();
console.log("Captured innovation dashboard screenshots.");
