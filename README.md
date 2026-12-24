# OCC7-3 · Lenovo Exclusive Store database (WIA2001 Assignment 2)

The Oracle implementation of our Assignment 1 design: 9 tables in 5 modules
(Customer, Purchase, Inventory, Staff, Return & Refund) for the Lenovo Exclusive
Store, Mid Valley Megamall. The full plan, including the setup steps, is in
`docs/OCC7-3_Assignment2_Plan.docx`.

**Due:** Week 14 · report `OCC7-3.pdf` + video (7 minutes or less) + peer evaluation form, submitted by the group leader on SPECTRUM.

## Status

All seven scripts are finished and run together, and every screenshot is in
`screenshots/`. The SQL files `01`, `02`, `04`, `05` and `06` changed in the latest
update, so **pull, then run `00_run_all.sql` again** before using your database.

## Team and file owners

Only the owner edits a file. Everyone else leaves a comment or sends the fix to the owner.

| Member | Matric no. | Owns | Checks |
| --- | --- | --- | --- |
| Yong Jun Onn (leader) | 25057268 | `00_run_all.sql`, `01_ddl.sql`, `05_views_triggers.sql`, this README | `02_seed.sql` |
| Peng Yi Hao | 25064447 | `02_seed.sql` | `03_dml.sql` |
| Chu Xuan Pei | 25068908 | `03_dml.sql` | `04_queries.sql` |
| Kan Hoi Yeng (Janesa) | 25069318 | `04_queries.sql` | `06_tests.sql` |
| Yughendraa Karmukilan | 25060111 | `06_tests.sql`, compiling `challenge_log.md` | `01_ddl.sql`, `05_views_triggers.sql` |

## One-time setup (every member, on their own laptop)

Each member has their own Oracle database on their own laptop. Nothing is shared
except the files in this folder. The full steps, with what you should see at each
one, are in the plan, section "Environment setup (step 2)":

1. Install **Oracle AI Database 26ai Free** (Windows 64-bit) from oracle.com/database/free/get-started.
2. Install **SQL Developer 26.2** (the x64 zip with Java included) from oracle.com/database/sqldeveloper/technologies/download.
3. Connect as SYSTEM: localhost, port 1521, **service name** FREEPDB1.
4. As SYSTEM, create your own `lenovo_store` user (script in step 2d of the plan, with your own password).
5. Connect as `lenovo_store` and run the step 2e check. Post the screenshot in the group chat.

Setup done (leader ticks off):

- [x] Yong Jun Onn
- [x] Chu Xuan Pei
- [x] Kan Hoi Yeng (Janesa)
- [x] Peng Yi Hao
- [x] Yughendraa Karmukilan

## Folder layout

| File / folder | What it is |
| --- | --- |
| `00_run_all.sql` | Rebuilds everything from scratch: 01 → 05 → 02, then prints row counts |
| `01_ddl.sql` | DROP and CREATE of the 9 tables, all constraints, ALTER examples |
| `02_seed.sql` | Sample data (INSERT) |
| `03_dml.sql` | D01–D07, business scenarios: sale, receiving stock, refund, price change, deactivating staff, deletes |
| `04_queries.sql` | Q1–Q11, at least one per user requirement |
| `05_views_triggers.sql` | 3 views for calculated values; 4 triggers for cross-table rules |
| `06_tests.sql` | T01–T22: 16 tests that must be refused with an error, 6 that must pass (T09, T10, T14, T15, T16, T22) |
| `challenge_log.md` | Every error we hit and how we fixed it (goes into the report) |
| `screenshots/tables/` | One screenshot per filled table, named `STAFF.png`, `CUSTOMER.png`, … Long tables continue in `SERIAL_UNIT_2.png` and `PURCHASE_LINE_2.png` |
| `screenshots/dml/` | Before/after screenshots of the `03` scenarios, named `D01.png`, `D02.png`, … |
| `screenshots/queries/` | One screenshot per query, named `Q01.png`, `Q02.png`, … Q8 is `Q08a.png` and `Q08b.png` |
| `screenshots/tests/` | One screenshot per test, named `T01.png`, `T02.png`, … T22 is `T22a.png` and `T22b.png` |
| `docs/` | The Assignment 2 plan |

## How to run

- Always work in the **`lenovo_store`** connection, never as SYSTEM.
- Open files with File → Open from this folder. Run a whole file with **F5** (Run Script); Ctrl+Enter runs only one statement.
- To get a clean database with the same data as everyone else, run **`00_run_all.sql`**.
- `03_dml.sql`, `04_queries.sql` and `06_tests.sql` are run on their own, after a rebuild.

## Screenshots for the report

All 54 are taken. If a script changes, retake the ones it affects, following the steps below.
The setup check from step 2e goes in the group chat only, not here.

| Owner | Folder | What to capture | Count |
| --- | --- | --- | --- |
| Peng Yi Hao | `screenshots/tables/` | `SELECT * FROM <table>;` for each of the 9 tables (`STAFF`, `CUSTOMER`, `SUPPLIER`, `INVENTORY`, `SERIAL_UNIT`, `SUPPLY_ORDER`, `PURCHASE`, `PURCHASE_LINE`, `RETURN_REFUND`), plus `ROW_COUNTS.png` of the row counts at the end of `00_run_all.sql`. `SERIAL_UNIT` and `PURCHASE_LINE` take two each | 12 |
| Chu Xuan Pei | `screenshots/dml/` | Each scenario in `03`: the value before, the statement, the value after. For example, a sale: `QtyOnHand` before, the INSERTs, `QtyOnHand` after. Same for receiving a supply order, approving a refund, the price change, deactivating staff and the deletes | 7 |
| Kan Hoi Yeng (Janesa) | `screenshots/queries/` | Q1–Q11, each showing the SQL and its result grid. Q8 takes two | 12 |
| Yughendraa Karmukilan | `screenshots/tests/` | T01–T22, each showing the statement and the error or result. For T09, T10, T15 and T16, show the before and after values too. T22 takes two | 23 |

How to retake them, so they all match:

1. **Rebuild first.** Run `00_run_all.sql` just before, so everyone's data comes from the same seed.
2. **Connected as `lenovo_store`**, never SYSTEM, with the connection name visible in the shot.
3. **SQL and output in the same shot.** A result with no query above it proves nothing. Paste only the statements into the `lenovo_store` worksheet, **without the `--` comments**.
4. **Errors: run with F5** so the Script Output shows the full `ORA-xxxxx` message with the constraint or trigger name. **Queries: Ctrl+Enter** so the result shows as a grid.
5. **Win+Shift+S**, capture the whole SQL Developer window. Don't cut off error text. Cropping is done later in the report.
6. **PNG only**, named exactly as in the table above, committed to this folder (not only sent in the group chat).

## Rules

1. One owner per file. Don't edit someone else's file; message them instead.
2. Any column or table change goes through Yong Jun Onn, so `01_ddl.sql` stays the single source of the design.
3. Before pushing or uploading a change, rebuild with `00_run_all.sql` and make sure it still runs.
4. Never put a password in any file in this folder.
5. Every error you hit goes into `challenge_log.md`, with its fix.
6. 15-minute check-in twice a week until all scripts run together.

## Decisions

All settled, and the scripts follow them.

| Question | Decision |
| --- | --- |
| Everyone on 26ai Free + SQL Developer 26.2? Fallback for anyone who can't install? | Yes, everyone is on both. No fallback needed |
| Can a serial unit be sold more than once (SERIAL_UNIT to PURCHASE_LINE 0..1 or 0..N)? | Yes, 0..N. A resaleable return goes back to 'In stock' and can be sold again |
| Which return reasons does BR6 allow? | Defective, Wrong item, Damaged |
| ReorderLevel limited to 3–5? | Yes (`ck_inv_reorder`) |
| Whose laptop runs the live demo in the video? | Yong Jun Onn's |

## Timeline (due Week 14)

| Milestone | Owner | Done |
| --- | --- | --- |
| Everyone's setup checked (step 2e screenshot) | All | Yes |
| Design frozen at the step 1 meeting | All | Yes |
| `01_ddl.sql` runs cleanly | Yong Jun Onn | Yes |
| `02`–`05` written and run with `00_run_all.sql` (`03` is tested once `02` has data) | Owners | Yes |
| `06_tests.sql` run on a clean rebuild, screenshots taken | Yughendraa Karmukilan | Yes |
| Video recorded and edited (7 minutes or less) | All / Yughendraa Karmukilan | Yes |
| Report sections merged into `OCC7-3.pdf` | Yong Jun Onn | Yes |
| Submitted with peer evaluation form | Yong Jun Onn | Yes |
