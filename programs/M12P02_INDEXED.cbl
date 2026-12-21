      *> ============================================================
      *> Module : 12 - File Handling
      *> Program: M12P02_INDEXED
      *> Purpose: Deterministic indexed-file CRUD and sequential scan.
      *> Compile: cobc -x -Wall -debug M12P02_INDEXED.cbl
      *> WARNING: OPEN OUTPUT replaces demo-customers.idx in cwd.
      *> Use a practice directory; this file is disposable demo data.
      *> Expected statuses: 00 success, 22 duplicate, 23 missing,
      *>                    10 end of sequential scan.
      *> Return : 0 = all demonstrations passed, 2 = unexpected I/O
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12P02-INDEXED.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CUSTOMER-FILE ASSIGN TO "demo-customers.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS CUSTOMER-ID
               FILE STATUS IS WS-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  CUSTOMER-FILE.
       01  CUSTOMER-RECORD.
           05  CUSTOMER-ID PIC 9(5).
           05  CUSTOMER-NAME PIC X(20).
           05  CUSTOMER-BALANCE PIC 9(7)V99.

       WORKING-STORAGE SECTION.
       01  WS-FILE-STATUS PIC XX.
       01  WS-EXPECTED PIC XX VALUE "00".
       01  WS-OPERATION PIC X(30).
       01  WS-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-SCAN-COUNT PIC 9(3) VALUE ZERO.
       01  WS-MONEY PIC $$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== INDEXED CUSTOMER CRUD DEMO ==="
           DISPLAY "Replacing disposable demo-customers.idx"
           OPEN OUTPUT CUSTOMER-FILE
           MOVE "OPEN OUTPUT" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE "Y" TO WS-OPEN
           PERFORM 1000-SEED-CUSTOMERS
           CLOSE CUSTOMER-FILE
           MOVE "N" TO WS-OPEN
           MOVE "CLOSE AFTER SEED" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS

           OPEN I-O CUSTOMER-FILE
           MOVE "OPEN I-O" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE "Y" TO WS-OPEN
           PERFORM 2000-DUPLICATE-KEY
           PERFORM 3000-READ-AND-REWRITE
           PERFORM 4000-MISSING-KEY
           PERFORM 5000-DELETE-CUSTOMER
           PERFORM 6000-SCAN-CUSTOMERS

           CLOSE CUSTOMER-FILE
           MOVE "N" TO WS-OPEN
           MOVE "CLOSE FINAL" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           DISPLAY "INDEXED DEMO PASSED"
           MOVE ZERO TO RETURN-CODE
           GOBACK.

       1000-SEED-CUSTOMERS.
           MOVE 10001 TO CUSTOMER-ID
           MOVE "Grace Hopper" TO CUSTOMER-NAME
           MOVE 1250.00 TO CUSTOMER-BALANCE
           WRITE CUSTOMER-RECORD
           MOVE "WRITE 10001" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE 10002 TO CUSTOMER-ID
           MOVE "Alan Turing" TO CUSTOMER-NAME
           MOVE 250.50 TO CUSTOMER-BALANCE
           WRITE CUSTOMER-RECORD
           MOVE "WRITE 10002" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE 10003 TO CUSTOMER-ID
           MOVE "Ada Lovelace" TO CUSTOMER-NAME
           MOVE 3000.00 TO CUSTOMER-BALANCE
           WRITE CUSTOMER-RECORD
           MOVE "WRITE 10003" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS.

       2000-DUPLICATE-KEY.
           MOVE 10001 TO CUSTOMER-ID
           MOVE "Duplicate attempt" TO CUSTOMER-NAME
           WRITE CUSTOMER-RECORD
           MOVE "22" TO WS-EXPECTED
           MOVE "DUPLICATE WRITE" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE "00" TO WS-EXPECTED.

       3000-READ-AND-REWRITE.
           MOVE 10002 TO CUSTOMER-ID
           READ CUSTOMER-FILE KEY IS CUSTOMER-ID
           MOVE "READ 10002" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           ADD 100.00 TO CUSTOMER-BALANCE
           REWRITE CUSTOMER-RECORD
           MOVE "REWRITE 10002" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
      *> Read back from disk to verify the replacement, not just RAM.
           MOVE SPACES TO CUSTOMER-RECORD
           MOVE 10002 TO CUSTOMER-ID
           READ CUSTOMER-FILE KEY IS CUSTOMER-ID
           MOVE "READ BACK 10002" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           IF CUSTOMER-BALANCE NOT = 350.50
               DISPLAY "Unexpected rewritten balance"
               PERFORM 9000-FAIL
           END-IF
           MOVE CUSTOMER-BALANCE TO WS-MONEY
           DISPLAY "UPDATED 10002 BALANCE " WS-MONEY.

       4000-MISSING-KEY.
           MOVE 99999 TO CUSTOMER-ID
           READ CUSTOMER-FILE KEY IS CUSTOMER-ID
           MOVE "23" TO WS-EXPECTED
           MOVE "READ MISSING 99999" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE "00" TO WS-EXPECTED.

       5000-DELETE-CUSTOMER.
           MOVE 10001 TO CUSTOMER-ID
           DELETE CUSTOMER-FILE RECORD
           MOVE "DELETE 10001" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           READ CUSTOMER-FILE KEY IS CUSTOMER-ID
           MOVE "23" TO WS-EXPECTED
           MOVE "READ DELETED 10001" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           MOVE "00" TO WS-EXPECTED.

       6000-SCAN-CUSTOMERS.
           MOVE ZERO TO CUSTOMER-ID
           START CUSTOMER-FILE KEY IS GREATER THAN CUSTOMER-ID
           MOVE "START KEY > 00000" TO WS-OPERATION
           PERFORM 8000-EXPECT-STATUS
           PERFORM 6100-READ-NEXT UNTIL WS-EOF = "Y"
           IF WS-SCAN-COUNT NOT = 2
               DISPLAY "Unexpected final record count"
               PERFORM 9000-FAIL
           END-IF
           DISPLAY "SCAN COUNT=" WS-SCAN-COUNT.

       6100-READ-NEXT.
           READ CUSTOMER-FILE NEXT RECORD
           EVALUATE WS-FILE-STATUS
               WHEN "00"
                   ADD 1 TO WS-SCAN-COUNT
                   MOVE CUSTOMER-BALANCE TO WS-MONEY
                   DISPLAY "SCAN " CUSTOMER-ID " "
                       CUSTOMER-NAME " BALANCE " WS-MONEY
               WHEN "10"
                   MOVE "Y" TO WS-EOF
                   DISPLAY "READ NEXT status=10 (EOF)"
               WHEN OTHER
                   MOVE "READ NEXT" TO WS-OPERATION
                   PERFORM 8000-EXPECT-STATUS
           END-EVALUATE.

       8000-EXPECT-STATUS.
           DISPLAY FUNCTION TRIM(WS-OPERATION)
               " status=" WS-FILE-STATUS
           IF WS-FILE-STATUS NOT = WS-EXPECTED
               DISPLAY "Expected status " WS-EXPECTED
               PERFORM 9000-FAIL
           END-IF.

       9000-FAIL.
           IF WS-OPEN = "Y"
               CLOSE CUSTOMER-FILE
               IF WS-FILE-STATUS NOT = "00"
                   DISPLAY "CLOSE ON ERROR status=" WS-FILE-STATUS
               END-IF
           END-IF
           MOVE 2 TO RETURN-CODE
           GOBACK.
       END PROGRAM M12P02-INDEXED.
