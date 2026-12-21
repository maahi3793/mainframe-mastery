-- A1 Create and commit the private opening-balance snapshot.
CREATE TABLE M11_UR_ACCT (
    ACCOUNT_ID CHAR(5) NOT NULL PRIMARY KEY,
    BALANCE DECIMAL(9,2) NOT NULL
);
INSERT INTO M11_UR_ACCT (ACCOUNT_ID, BALANCE)
    SELECT ACCOUNT_ID, OPENING_BALANCE FROM BANK_ACCOUNT;
COMMIT;
-- A2 Run after B1. Confirm one updated row and leave it pending.
UPDATE M11_UR_ACCT
    SET BALANCE = BALANCE + 25.00
    WHERE ACCOUNT_ID = '10001';
-- A3 Run after B2 completes or the approved observation limit ends.
ROLLBACK;
