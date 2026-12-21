-- B1 Check the target and committed value before A2.
SELECT ACCOUNT_ID, BALANCE
    FROM M11_WAIT_ACCT
    WHERE ACCOUNT_ID = '10001'
    WITH CS;
ROLLBACK;
-- B2 Try the same key from B while A2 is still pending.
UPDATE M11_WAIT_ACCT
    SET BALANCE = BALANCE - 5.00
    WHERE ACCOUNT_ID = '10001';
-- B3 Read B's pending change only if B2 succeeded after A3.
SELECT ACCOUNT_ID, BALANCE
    FROM M11_WAIT_ACCT
    WHERE ACCOUNT_ID = '10001'
    WITH CS;
-- B4 Roll back after recording B2's result, even on failure.
ROLLBACK;
-- B5 Check the full committed snapshot after A3 and B4.
SELECT ACCOUNT_ID, BALANCE
    FROM M11_WAIT_ACCT
    ORDER BY ACCOUNT_ID
    WITH CS;
-- B6 End the read unit after saving the baseline output.
ROLLBACK;
