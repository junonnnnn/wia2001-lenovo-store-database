# Challenge log

Add a row every time something breaks, even small things. The report's
"Challenges" section is written from this log, so write the error exactly as
Oracle showed it, and what actually fixed it.

| # | Date | Who | File | Error (as shown) | Cause | Fix |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2026-12-14 | Yong Jun Onn | 00_run_all.sql | SP2-0310: unable to open file `01_ddl.sql`, then ORA-00942: table or view does not exist | `@@` could not find the other scripts, because the file was not opened from its folder. No tables were created, so the row counts failed too | Ran it by its full path (`@"D:\...\00_run_all.sql"`) with F5 |
| 2 | 2026-12-14 | Yong Jun Onn | 05_views_triggers.sql | No error shown; found when checking the code before running it | The triggers look up a key with SELECT INTO before the foreign key is checked, so a wrong StaffID would give ORA-01403 (no data found) instead of the foreign-key error | Added `EXCEPTION WHEN NO_DATA_FOUND THEN NULL` to three triggers, so test T03 gives ORA-02291 |
| 3 | 2026-12-20 | Yughendraa | setup | ORA-01918: user 'LENOVO_STORE' does not exist (on ALTER USER) | The CREATE USER statement hadn't run before GRANT and ALTER | Ran CREATE USER alone, then GRANT, then ALTER |
| 4 | 2026-12-20 | Yughendraa | 06_tests.sql | Unknown Command (T01) | The highlight started at the test name, not at the `--` comment line | Highlighted from the first `--` line down to the ROLLBACK |
| 5 | 2026-12-20 | Yughendraa | 06_tests.sql | 0 rows updated (T06, expected ORA-02290) | The ZT test rows had been deleted by the SECTION 99 clean-up, probably from running the whole file | Ran SECTION 99, re-ran SECTION 0 (test data), then re-ran T06 |
| 6 | 2026-12-20 | Yughendraa | 06_tests.sql | ORA-00001: unique constraint (PK_PURCHASE) violated (T22 insert) | A half-run of T22 left the test sale uncommitted in the session | Ran ROLLBACK, then re-ran the whole T22 block |
| 7 | 2026-12-20 | Yughendraa | 06_tests.sql | Old output showing in screenshots | Script Output wasn't cleared between tests | Clicked the eraser before each test |
| 8 | 2026-12-22 | Yong Jun Onn | 04_queries.sql (Q8), 06_tests.sql (T22) | No error shown; found when reviewing the query: an approved refund of RM 4,299 would be missing from the net sales report | Q8 used a LEFT JOIN from the sales days, so a refund on a day with no sales was dropped | Changed it to a FULL OUTER JOIN and wrapped both dates in NVL |
