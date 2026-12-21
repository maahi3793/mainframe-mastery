-- B1 Update the right account after A2 succeeds.
UPDATE M11_CYCLE_RIGHT
    SET BALANCE = BALANCE + 25.00
    WHERE ACCOUNT_ID = '20002';
-- B2 While A3 is waiting, request A's resource.
UPDATE M11_CYCLE_LEFT
    SET BALANCE = BALANCE - 5.00
    WHERE ACCOUNT_ID = '10001';
-- B3 When B2 returns, capture its outcome and roll back.
ROLLBACK;
-- B4 After A4 and B3, combine and check the committed snapshot.
SELECT ACCOUNT_ID, BALANCE FROM M11_CYCLE_LEFT
UNION ALL
SELECT ACCOUNT_ID, BALANCE FROM M11_CYCLE_RIGHT
ORDER BY ACCOUNT_ID
WITH CS;
-- B5 End the read unit after saving the baseline output.
ROLLBACK;
