# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor | Phase VI report builder
"""Build the final Phase VI PDF report from verified project evidence."""

from __future__ import annotations

from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import inch, mm
from reportlab.platypus import (
    Image,
    KeepTogether,
    PageBreak,
    Paragraph,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
)

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs" / "phase6_report.pdf"

NAVY = colors.HexColor("#0B1F33")
TEAL = colors.HexColor("#16858A")
GOLD = colors.HexColor("#F4C95D")
SLATE = colors.HexColor("#496579")
PALE = colors.HexColor("#EAF2F6")
INK = colors.HexColor("#183044")

styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name="CoverTitle", parent=styles["Title"], fontName="Helvetica-Bold", fontSize=30, leading=35, textColor=colors.white, alignment=TA_CENTER, spaceAfter=16))
styles.add(ParagraphStyle(name="CoverSub", parent=styles["Normal"], fontName="Helvetica", fontSize=14, leading=20, textColor=colors.HexColor("#D5E6F0"), alignment=TA_CENTER))
styles.add(ParagraphStyle(name="H1x", parent=styles["Heading1"], fontName="Helvetica-Bold", fontSize=20, leading=24, textColor=NAVY, spaceBefore=4, spaceAfter=10))
styles.add(ParagraphStyle(name="H2x", parent=styles["Heading2"], fontName="Helvetica-Bold", fontSize=14, leading=18, textColor=TEAL, spaceBefore=8, spaceAfter=6))
styles.add(ParagraphStyle(name="Bodyx", parent=styles["BodyText"], fontName="Helvetica", fontSize=10.2, leading=14.5, textColor=INK, alignment=TA_LEFT, spaceAfter=7))
styles.add(ParagraphStyle(name="Smallx", parent=styles["BodyText"], fontName="Helvetica", fontSize=8.5, leading=11, textColor=SLATE, spaceAfter=4))
styles.add(ParagraphStyle(name="Callout", parent=styles["BodyText"], fontName="Helvetica-Bold", fontSize=10.4, leading=14.5, textColor=NAVY, backColor=PALE, borderColor=TEAL, borderWidth=1, borderPadding=8, spaceBefore=6, spaceAfter=9))
styles.add(ParagraphStyle(name="Captionx", parent=styles["BodyText"], fontName="Helvetica-Oblique", fontSize=8.5, leading=11, textColor=SLATE, alignment=TA_CENTER, spaceBefore=3, spaceAfter=8))


def p(text: str, style: str = "Bodyx") -> Paragraph:
    return Paragraph(text, styles[style])


def bullet(text: str) -> Paragraph:
    return Paragraph(f"• {text}", styles["Bodyx"])


def evidence_image(relative: str, caption: str, width: float = 178 * mm) -> list:
    image_path = ROOT / relative
    im = Image(str(image_path))
    ratio = im.imageHeight / im.imageWidth
    im.drawWidth = width
    im.drawHeight = width * ratio
    return [im, p(caption, "Captionx")]


def header_footer(canvas, doc) -> None:
    canvas.saveState()
    if doc.page > 1:
        canvas.setFillColor(NAVY)
        canvas.rect(0, A4[1] - 15 * mm, A4[0], 15 * mm, fill=1, stroke=0)
        canvas.setFillColor(colors.white)
        canvas.setFont("Helvetica-Bold", 8.5)
        canvas.drawString(18 * mm, A4[1] - 9.5 * mm, "RETAIL CANCELLATION MONITOR  •  PHASE VI")
        canvas.setFillColor(SLATE)
        canvas.setFont("Helvetica", 8)
        canvas.drawString(18 * mm, 10 * mm, "Dejoie Sangwa  •  202521SEN209  •  Group I")
        canvas.drawRightString(A4[0] - 18 * mm, 10 * mm, f"Page {doc.page}")
    canvas.restoreState()


story = []

# Cover
cover = Table([[p("Phase VI — Advanced Programming and Auditing", "CoverTitle")],
               [p("Triggers, calendar restrictions, autonomous auditing, security and SQL Trace/TKPROF", "CoverSub")],
               [Spacer(1, 22 * mm)],
               [p("Retail Cancellation Monitor", "CoverTitle")],
               [p("Dejoie Sangwa  |  Student ID: 202521SEN209  |  Group I", "CoverSub")],
               [p("INSY 8311 — Database Development with PL/SQL", "CoverSub")],
               [p("Instructor: Eric Maniraguha  |  1 December 2026", "CoverSub")]], colWidths=[175 * mm], rowHeights=[None] * 7)
cover.setStyle(TableStyle([
    ("BACKGROUND", (0, 0), (-1, -1), NAVY),
    ("BOX", (0, 0), (-1, -1), 0, NAVY),
    ("TOPPADDING", (0, 0), (-1, -1), 12),
    ("BOTTOMPADDING", (0, 0), (-1, -1), 12),
    ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
]))
story += [Spacer(1, 16 * mm), cover, Spacer(1, 8 * mm), p("PDB: <b>I_202521SEN209_DEJOIE_RCM_DB</b>  |  Repository: github.com/dejoiesangwa/retailCancelMonitor", "Captionx"), PageBreak()]

story += [p("Implementation summary", "H1x"),
          p("This report answers all eight questions from the lecturer's Phase VI brief and links each answer to working code or captured evidence. The rule is implemented for protected retail tables: direct INSERT, UPDATE, or DELETE is denied on Monday–Friday and on registered holidays; weekend attempts are allowed. Every attempt is saved with ALLOWED or DENIED status."),
          p("Verified scope", "H2x"),
          bullet("HOLIDAYS and AUDIT_LOG tables; one NLS-independent calendar function."),
          bullet("Simple triggers on PRODUCT and INVOICE_ITEM; one compound trigger on INVOICE; an invoice-type consistency trigger; an audit trigger."),
          bullet("An autonomous audit procedure that survives the rollback of a denied statement."),
          bullet("Two SQL Trace/TKPROF workloads: indexed invoice lookup and cancellation analytics."),
          bullet("A least-privilege RCM_DASHBOARD user and bind-variable SQL-injection test."),
          bullet("A session-scoped administrator-only test date for deterministic weekday, weekend, and holiday tests."),
          p("Test reconciliation", "H2x"),
          p("The final project database contains exactly 1,000 staged rows: 994 loaded lines, 5 later exact duplicates, and 1 rejected row. The security tests do not change those business totals because test DML is either blocked or rolled back."),
          p("All required Phase VI tests passed, and the audit log retained all five trigger-test attempts.", "Callout")]
story += evidence_image("screenshots/phase3/phase3_verification.png", "Figure 1. Final PDB, ARCHIVELOG, user, tablespaces and EM Express verification.", 170 * mm)
story.append(PageBreak())

story += [p("1. Holidays", "H1x"),
          p("<b>Question:</b> How does the function decide which holidays belong to the upcoming month, and what happens at the end of a month or a year?"),
          p("The administrator populates HOLIDAYS with official dates for the upcoming month. The boundary is expressed as a half-open interval: <font name='Courier'>holiday_date &gt;= TRUNC(ADD_MONTHS(SYSDATE,1),'MM')</font> and <font name='Courier'>holiday_date &lt; TRUNC(ADD_MONTHS(SYSDATE,2),'MM')</font>. ADD_MONTHS handles short months and automatically rolls December into January of the next year. For the examination date in December 2026, the stored examples are 1 and 2 January 2027."),
          p("PKG_RETAIL_SECURITY.IS_RESTRICTED_DAY evaluates the supplied/effective date. It calculates ISO weekday number using <font name='Courier'>date - TRUNC(date,'IW') + 1</font>, which does not depend on the session language. Monday–Friday returns 1 immediately; on a weekend, the function checks whether that exact date exists in HOLIDAYS. It does not invent or download holidays."),
          p("This division is intentional: calendar maintenance decides which official dates are stored; the function answers one clear question for any candidate date.", "Callout"),
          p("2. Triggers", "H1x"),
          p("<b>Question:</b> Why did you need a compound trigger? What problem would you face if you used only simple triggers?"),
          p("INVOICE can be changed by one statement affecting several rows. The compound trigger calculates the operation and restriction once in BEFORE STATEMENT, blocks a forbidden statement before any row change, and writes one ALLOWED audit record in AFTER STATEMENT. Shared trigger state keeps the operation and system-action flag consistent for the statement."),
          p("Using only row-level simple triggers would repeat the same date lookup and audit work for every affected invoice. A multi-row UPDATE could create many duplicate audit rows and partial audit behavior. Statement-level logic is therefore clearer and cheaper for INVOICE, while simple triggers are sufficient for the smaller PRODUCT and INVOICE_ITEM guards."),
          p("Oracle documents compound triggers as useful where one DML statement affects many rows and statement/row timing points need shared state.", "Smallx")]
story += evidence_image("screenshots/phase6/phase6_trigger_tests.png", "Figure 2. Weekday, public-holiday and weekend trigger tests with audit outcome.")
story.append(PageBreak())

story += [p("3. Auditing", "H1x"),
          p("<b>Question:</b> When an action is denied, the change is cancelled. How do you make sure the denied attempt is still saved in the audit log?"),
          p("PKG_RETAIL_SECURITY.LOG_ATTEMPT declares <font name='Courier'>PRAGMA AUTONOMOUS_TRANSACTION</font>. It inserts the table, operation, record key, result, message, user and timestamp, then commits that small audit transaction. The guard trigger then raises ORA-20060/ORA-20061. Oracle rolls back the caller's forbidden DML, but the already committed autonomous audit row remains. If audit persistence itself fails, the logger rolls back and raises a separate clear error; the system does not silently lose evidence."),
          p("The audit table records both DENIED and ALLOWED. The test output shows three denied weekday operations, one denied holiday insert, and one allowed weekend insert under DEJOIE_ADMIN.", "Callout"),
          p("4. Performance", "H1x"),
          p("<b>Question:</b> Using TKPROF, how do the transactions differ in parse, execute and fetch counts and times? What would you change?"),
          p("The valid measured blocks in the two TKPROF files are compared below."),
          Table([
              ["Measure", "Indexed lookup", "Cancellation analytics"],
              ["Parse calls", "1", "1"], ["Execute calls", "1", "1"], ["Fetch calls", "2", "2"],
              ["CPU seconds", "0.00", "0.03"], ["Elapsed seconds", "0.00", "0.12"],
              ["Physical reads", "0", "0"], ["Consistent gets", "3", "1,549"], ["Rows returned", "1", "15"],
          ], colWidths=[60 * mm, 52 * mm, 58 * mm], style=TableStyle([
              ("BACKGROUND", (0, 0), (-1, 0), NAVY), ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
              ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"), ("FONTNAME", (0, 1), (0, -1), "Helvetica-Bold"),
              ("GRID", (0, 0), (-1, -1), .5, colors.HexColor("#A9BBC6")), ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, PALE]),
              ("ALIGN", (1, 1), (-1, -1), "RIGHT"), ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
              ("FONTSIZE", (0, 0), (-1, -1), 9), ("LEADING", (0, 0), (-1, -1), 11),
          ])), Spacer(1, 3 * mm),
          p("The unique lookup uses UQ_INVOICE_NO and needs only three consistent gets. The analytics query joins 994 normalized lines, groups 813 product codes and sorts for DENSE_RANK, so it performs 1,549 consistent gets. Both remain memory-only and fast at this scale. No change is necessary for 1,000 rows; for a much larger workload I would refresh a product-cancellation materialized summary rather than denormalize the transaction tables."),
          p("The raw analytics TKPROF preserves one transient ORA-44201 parse entry followed immediately by the successful measured statement. The table above uses the successful parse/execute/fetch block and does not hide the raw event.", "Smallx")]
story.append(PageBreak())

story += [p("5. Access control", "H1x"),
          p("<b>Question:</b> Who can do what, and how is it enforced?"),
          Table([
              [p("Principal", "Smallx"), p("Allowed", "Smallx"), p("Blocked / controlled", "Smallx")],
              [p("SYSDBA", "Smallx"), p("PDB, users, tablespaces, ARCHIVELOG and grants", "Smallx"), p("Used only for installation", "Smallx")],
              [p("DEJOIE_ADMIN", "Smallx"), p("Owns schema, package, tests and controlled loads", "Smallx"), p("Direct business DML still passes the trigger calendar rules", "Smallx")],
              [p("RCM_DASHBOARD", "Smallx"), p("CREATE SESSION and SELECT on seven reporting views", "Smallx"), p("No base-table DML and no package execution", "Smallx")],
          ], colWidths=[34 * mm, 72 * mm, 64 * mm], style=TableStyle([
              ("BACKGROUND", (0, 0), (-1, 0), NAVY), ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
              ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"), ("GRID", (0, 0), (-1, -1), .5, colors.HexColor("#A9BBC6")),
              ("VALIGN", (0, 0), (-1, -1), "TOP"), ("FONTSIZE", (0, 0), (-1, -1), 8.5), ("LEADING", (0, 0), (-1, -1), 11),
              ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, PALE]),
          ])), Spacer(1, 4 * mm),
          p("Oracle object privileges enforce the boundary. The dashboard owner is validated as an identifier before view qualification. Passwords remain in ignored local configuration and are not committed."),
          p("6. SQL injection", "H1x"),
          p("<b>Question:</b> Where could injection happen, how did you test it, and how did you prevent it?"),
          p("The exposed input is the dashboard's exact invoice search. Concatenating that value into SQL would allow a payload such as <font name='Courier'>' OR 1=1 --</font> to change the WHERE clause. The app instead sends it as <font name='Courier'>:invoice_search</font>; Oracle parses the SQL separately and treats the payload as a literal value. The security test submits that exact payload and receives zero rows. It then attempts direct PRODUCT DML as RCM_DASHBOARD and Oracle blocks it."),
          p("Table/view owner text cannot be bound, so DASHBOARD_ORACLE_OWNER is restricted by a strict Oracle-identifier regular expression before interpolation. No user text is used as executable SQL.", "Callout")]
story += evidence_image("screenshots/phase6/phase6_dashboard_security.png", "Figure 3. Least-privilege, injection-payload and blocked-DML tests.")
story.append(PageBreak())

story += [p("7. Testing date-dependent behavior", "H1x"),
          p("<b>Question:</b> How did you test weekend and holiday behavior on a normal weekday?"),
          p("PKG_RETAIL_SECURITY contains a session package variable G_TEST_DATE. Only DEJOIE_ADMIN may call SET_TEST_DATE; CLEAR_TEST_DATE restores SYSDATE. EFFECTIVE_DATE returns the override only for that session, so production sessions and the read-only dashboard are unaffected."),
          p("The test selects deterministic dates rather than waiting for the calendar:"),
          bullet("Monday 7 December 2026: INSERT, UPDATE and DELETE are denied."),
          bullet("Friday 1 January 2027: the date is also stored in HOLIDAYS and is denied."),
          bullet("Saturday 5 December 2026: INSERT is allowed, audited, and then rolled back by the test."),
          p("An ISO-week calculation makes the results independent of NLS_DATE_LANGUAGE. The test always clears the override in normal and exception paths."),
          p("8. Feedback", "H1x"),
          p("<b>What worked well.</b> Centralizing the calendar and autonomous logger in one package kept all trigger messages consistent. The deterministic test-date hook made every branch repeatable. Separating RCM_DASHBOARD from DEJOIE_ADMIN made access control visible rather than theoretical."),
          p("<b>What was difficult.</b> Logging a denied action is not ordinary trigger auditing because the caller's rollback would remove the log. SQL Trace also includes recursive/administrative statements, so the correct business block had to be isolated before comparison. A transient ORA-44201 parse entry appeared in the analytics trace even though Oracle immediately executed the same statement successfully; I preserved and explained it."),
          p("<b>What I would improve.</b> With more time, I would maintain the official Rwanda holiday list through a reviewed annual seed file, add a dedicated loader role separate from the schema owner, automate TKPROF extraction, and add a scheduler for materialized analytics only after testing with a larger dataset."),
          p("The phase improved the project most by proving that security is an observable database behavior: the rule blocks changes, the audit survives the block, and a low-privilege user still receives the reporting value it needs.", "Callout")]
story.append(PageBreak())

story += [p("Evidence appendix", "H1x"),
          p("The following live dashboard screenshot shows the read-only session identity and business results. The source values reconcile to the final Oracle load."),
          *evidence_image("screenshots/innovation/01_dashboard_overview.png", "Figure 4. Live Streamlit dashboard connected as RCM_DASHBOARD to the named project PDB.", 175 * mm),
          Spacer(1, 3 * mm),
          p("Required test evidence is also preserved as text in tests/results, and full TKPROF files are committed under trace/. No screenshot replaces the raw result files.", "Smallx")]
story.append(PageBreak())

story += [p("Deliverables and references", "H1x"),
          p("Repository deliverables", "H2x"),
          bullet("plsql/triggers/ — security package, simple triggers, compound trigger, audit trigger."),
          bullet("queries/02_audit_log_queries.sql and queries/03_sql_injection_demo.sql."),
          bullet("trace/lookup_tkprof.txt, trace/analytics_tkprof.txt, and trace/comparison.md."),
          bullet("tests/ and screenshots/ — exact outputs and visual evidence."),
          bullet("docs/phase6_report.pdf — this report."),
          p("References", "H2x"),
          p("Maniraguha, E. (2026). <i>Phase VI — Advanced Programming and Auditing</i> [Final-exam capstone instructions]. AUCA Faculty of Information Technology."),
          p("Oracle. (2021). <i>Oracle Database PL/SQL Language Reference, 21c: PL/SQL triggers</i>. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/plsql-triggers.html"),
          p("Oracle. (2021). <i>Oracle Database Performance Tuning Guide: SQL Trace and TKPROF</i>. https://docs.oracle.com/en/database/oracle/oracle-database/21/tgsql/"),
          p("Oracle. (2025). <i>python-oracledb documentation</i>. https://python-oracledb.readthedocs.io/en/stable/"),
          p("Source code repository: https://github.com/dejoiesangwa/retailCancelMonitor"),
          Spacer(1, 10 * mm),
          p("Final conclusion", "H2x"),
          p("Phase VI is complete: the required calendar rule is enforced, every allowed or denied attempt is auditable, two traced workloads are compared, SQL injection is demonstrated and prevented, access control is applied, and every behavior is repeatably tested in the final named PDB."),
          p("Report generated from the verified repository evidence on 1 December 2026.", "Captionx")]

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
doc = SimpleDocTemplate(
    str(OUTPUT), pagesize=A4, rightMargin=16 * mm, leftMargin=16 * mm,
    topMargin=21 * mm, bottomMargin=17 * mm, title="Retail Cancellation Monitor — Phase VI Report",
    author="Dejoie Sangwa", subject="INSY 8311 Phase VI",
)
doc.build(story, onFirstPage=header_footer, onLaterPages=header_footer)
print(f"Created {OUTPUT}")
