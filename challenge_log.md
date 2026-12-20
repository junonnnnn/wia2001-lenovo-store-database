# Challenge log

Add a row every time something breaks, even small things. The report's
"Challenges" section is written from this log, so write the error exactly as
Oracle showed it, and what actually fixed it.

|#|Date|Who|File|Error (as shown)|Cause|Fix|
|-|-|-|-|-|-|-|
|e.g.|2026-12-15|Yong Jun Onn|01\_ddl.sql|ORA-00942: table or view does not exist (on DROP TABLE)|First run, the tables don't exist yet|Expected; no fix needed. Delete this example row once real ones are added|
||2026-12-20|Yughendraa|setup|ORA-01918: user 'LENOVO\_STORE' does not exist (on ALTER USER) |The CREATE USER statement hadn't run before GRANT and ALTER|Ran CREATE USER alone, then GRANT, then ALTER|
|<br />|2026-12-20|Yughendraa|06\_tests.sql|Unknown Command (T01)|The highlight started at the test name, not at the -- comment line |Highlighted from the first -- line down to the ROLLBACK|
||2026-12-20|Yughendraa|06\_tests.sql|0 rows updated (T06, expected ORA-02290)|The ZT test rows had been deleted by the SECTION 99 clean-up, probably from running the whole file|Ran SECTION 99, re-ran SECTION 0 (test data), then re-ran T06|
||2026-12-20|Yughendraa|06\_tests.sql|ORA-00001: unique constraint (PK\_PURCHASE) violated (T22 insert)|A half-run of T22 left the test sale uncommitted in the session|Ran ROLLBACK;, then re-ran the whole T22 block|
||2026-12-20|Yughendraa|06\_tests.sql|Old output showing in screenshots \| Script Output wasn't cleared between tests |Script Output wasn't cleared between tests|Clicked the eraser before each test|



