-- B1 Read the committed value after A1 and before A2.
SELECT ACCOUNT_ID, BALANCE
    FROM M11_UR_ACCT
    WHERE ACCOUNT_ID = '10001'
    WITH CS;
ROLLBACK;
-- B2 Sample the pending balance only while A2 is held open.
SELECT ACCOUNT_ID, BALANCE
    FROM M11_UR_ACCT
    WHERE ACCOUNT_ID = '10001'
    WITH UR;
ROLLBACK;
-- B3 Check the full committed snapshot after A3.
SELECT ACCOUNT_ID, BALANCE
    FROM M11_UR_ACCT
    ORDER BY ACCOUNT_ID
    WITH CS;
-- B4 End the read unit after saving the baseline output.
ROLLBACK;
