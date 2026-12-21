-- REFERENCE DDL, not executed by the local exercises.
-- Requires a Db2 subsystem, authorization and site storage choices.
CREATE TABLE TRAINING.BANK_ACCOUNT
(
    ACCOUNT_ID   CHAR(5)       NOT NULL,
    ACCOUNT_NAME VARCHAR(20),
    BALANCE      DECIMAL(9,2)  NOT NULL,
    CONSTRAINT BANK_ACCOUNT_PK PRIMARY KEY (ACCOUNT_ID),
    CONSTRAINT BANK_BALANCE_CK CHECK (BALANCE >= 0)
);

CREATE TABLE TRAINING.BANK_EVENT
(
    BATCH_ID     CHAR(8)       NOT NULL,
    TXN_ID       CHAR(8)       NOT NULL,
    OPERATION    CHAR(1)       NOT NULL,
    FROM_ACCOUNT CHAR(5)       NOT NULL,
    TO_ACCOUNT   CHAR(5),
    AMOUNT       DECIMAL(9,2)  NOT NULL,
    CONSTRAINT BANK_EVENT_PK PRIMARY KEY (BATCH_ID, TXN_ID),
    CONSTRAINT BANK_OPERATION_CK CHECK (OPERATION IN ('D','W','T')),
    CONSTRAINT BANK_AMOUNT_CK CHECK (AMOUNT > 0)
);

-- A unique event key alone does not post a transfer atomically.
-- Choose the real idempotency-key scope with the upstream contract.
-- Ledger insertion and both balance updates belong in one unit of work.
-- DDL does not supply locking, authorization or application orchestration.
