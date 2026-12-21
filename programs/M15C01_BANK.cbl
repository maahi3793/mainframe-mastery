      *> ============================================================
      *> Module 15 capstone: checked, single-process banking proposals.
      *> Build: cobc -x -Wall -debug -I programs/copybooks
      *>        -o M15C01_BANK programs/M15C01_BANK.cbl
      *> Input: bank-accounts.txt (34), bank-transactions.txt (28).
      *> Master: account5 + name20 + balance9 implied cents.
      *> Txn: ID8 + type1 + from5 + to5 + amount9 implied cents.
      *> D/W use FROM and require TO=00000. T uses distinct accounts.
      *> Return: 0 clean, 4 rejects, 8 integrity, 12 I/O/SORT/CALL/CLI.
      *> Original files are never rewritten. Output is a PROPOSAL.
      *> No durable commit, crash recovery or cross-run idempotency.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M15C01-BANK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MASTER-IN ASSIGN TO "bank-accounts.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-MASTER-STATUS.
           SELECT TXN-IN ASSIGN TO "bank-transactions.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-TXN-STATUS.
           SELECT REPORT-OUT ASSIGN TO "bank-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REPORT-STATUS.
           SELECT REJECT-OUT ASSIGN TO "bank-rejects.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REJECT-STATUS.
           SELECT AUDIT-OUT ASSIGN TO "bank-audit.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-AUDIT-STATUS.
           SELECT MASTER-OUT ASSIGN TO "bank-accounts-proposed.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-PROPOSED-STATUS.
           SELECT TXN-SORT ASSIGN TO "bank-sort-work".
       DATA DIVISION.
       FILE SECTION.
       FD  MASTER-IN
           RECORD VARYING FROM 1 TO 256
               DEPENDING ON WS-MASTER-LENGTH.
       01  MASTER-IN-RECORD PIC X(256).
       FD  TXN-IN
           RECORD VARYING FROM 1 TO 256
               DEPENDING ON WS-TXN-LENGTH.
       01  TXN-IN-RECORD PIC X(256).
       FD  REPORT-OUT.
       01  REPORT-RECORD PIC X(132).
       FD  REJECT-OUT.
       01  REJECT-RECORD PIC X(400).
       FD  AUDIT-OUT.
       01  AUDIT-RECORD PIC X(256).
       FD  MASTER-OUT.
       01  PROPOSED-RECORD PIC X(34).
       SD  TXN-SORT.
       01  SORT-RECORD.
           05  SORT-ID PIC 9(8).
           05  SORT-LINE PIC 9(7).
           05  SORT-RAW PIC X(28).
       WORKING-STORAGE SECTION.
       01  WS-ARGUMENTS BINARY-LONG.
       01  WS-RC PIC 99 VALUE ZERO.
       01  WS-MASTER-LENGTH BINARY-LONG.
       01  WS-TXN-LENGTH BINARY-LONG.
       01  WS-MASTER-STATUS PIC XX.
       01  WS-TXN-STATUS PIC XX.
       01  WS-REPORT-STATUS PIC XX.
       01  WS-REJECT-STATUS PIC XX.
       01  WS-AUDIT-STATUS PIC XX.
       01  WS-PROPOSED-STATUS PIC XX.
       01  WS-MASTER-OPEN PIC X VALUE "N".
       01  WS-TXN-OPEN PIC X VALUE "N".
       01  WS-REPORT-OPEN PIC X VALUE "N".
       01  WS-REJECT-OPEN PIC X VALUE "N".
       01  WS-AUDIT-OPEN PIC X VALUE "N".
       01  WS-PROPOSED-OPEN PIC X VALUE "N".
       01  WS-MASTER-END PIC X VALUE "N".
       01  WS-TXN-END PIC X VALUE "N".
       01  WS-SORT-END PIC X VALUE "N".
       01  WS-ACCOUNT-COUNT BINARY-LONG VALUE ZERO.
       01  WS-I BINARY-LONG.
       01  WS-FOUND BINARY-LONG.
       01  WS-FROM-INDEX BINARY-LONG.
       01  WS-TO-INDEX BINARY-LONG.
       01  WS-SEARCH-ID PIC 9(5).
       01  WS-PREVIOUS-ID PIC 9(5) VALUE ZERO.
       01  WS-ACCOUNTS.
           05  WS-ACCOUNT OCCURS 100 TIMES.
               10  AC-ID PIC 9(5).
               10  AC-NAME PIC X(20).
               10  AC-BALANCE PIC 9(7)V99 COMP-3.
       01  WS-MASTER-BUFFER PIC X(34).
       01  WS-MASTER-VIEW REDEFINES WS-MASTER-BUFFER.
           05  IN-ACCOUNT PIC 9(5).
           05  IN-NAME PIC X(20).
           05  IN-BALANCE PIC 9(7)V99.
       01  WS-PENDING.
           05  PENDING-ID PIC 9(8).
           05  PENDING-LINE PIC 9(7).
           05  PENDING-RAW PIC X(28).
       01  WS-HAVE-PENDING PIC X VALUE "N".
       01  WS-DUPLICATE PIC X VALUE "N".
       01  WS-TXN-BUFFER PIC X(28).
       01  WS-TXN-VIEW REDEFINES WS-TXN-BUFFER.
           05  TX-ID PIC 9(8).
           05  TX-TYPE PIC X.
           05  TX-FROM PIC 9(5).
           05  TX-TO PIC 9(5).
           05  TX-AMOUNT PIC 9(7)V99.
       01  WS-VALID PIC X.
       01  WS-RESPONSE-VALID PIC X.
       01  WS-READ-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-RELEASED PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-RETURNED PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-ACCEPTED PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-REJECTED PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-SOURCE-LINE PIC 9(7).
       01  WS-SOURCE-RAW PIC X(256).
       01  WS-REASON PIC X(80).
       01  WS-OPENING PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-CLOSING PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-DEPOSITS PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-WITHDRAWALS PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-TRANSFERS PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-COUNT-DISPLAY PIC ZZZZZZ9.
       01  WS-TOTAL-DISPLAY PIC $$$,$$$,$$$,$$$,$$$,$$9.99.
       01  WS-MONEY PIC $$,$$$,$$9.99.
       01  WS-BEFORE-MONEY PIC $$,$$$,$$9.99.
       01  WS-AFTER-MONEY PIC $$,$$$,$$9.99.
       01  WS-REPORT-LINE PIC X(132).
       01  WS-PROPOSED.
           05  OUT-ACCOUNT PIC 9(5).
           05  OUT-NAME PIC X(20).
           05  OUT-BALANCE PIC 9(7)V99.
           COPY "M15-POST.cpy"
               REPLACING ==POST-REQUEST== BY ==WS-POST-REQUEST==
                         ==POST-RESPONSE== BY ==WS-POST-RESPONSE==.
       01  WS-CALL-STATUS BINARY-LONG.
       01  WS-CALL-FAILED PIC X.
       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARGUMENTS FROM ARGUMENT-NUMBER
           IF WS-ARGUMENTS NOT = ZERO
               DISPLAY "Usage: M15C01_BANK (no arguments)"
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF
           PERFORM 1000-LOAD-MASTER
           IF WS-RC < 8
               MOVE ZERO TO SORT-RETURN
               SORT TXN-SORT
                   ON ASCENDING KEY SORT-ID SORT-LINE
                   INPUT PROCEDURE 2000-INPUT-PROCEDURE
                   OUTPUT PROCEDURE 5000-OUTPUT-PROCEDURE
               IF SORT-RETURN NOT = ZERO
                   DISPLAY "SORT failed: " SORT-RETURN
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           PERFORM 9000-CLOSE-FILES
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-LOAD-MASTER.
           OPEN INPUT MASTER-IN
           IF WS-MASTER-STATUS NOT = "00"
               DISPLAY "MASTER OPEN failed: " WS-MASTER-STATUS
               MOVE 12 TO WS-RC
           ELSE
               MOVE "Y" TO WS-MASTER-OPEN
               PERFORM UNTIL WS-MASTER-END = "Y" OR WS-RC >= 8
                   READ MASTER-IN
                   EVALUATE WS-MASTER-STATUS
                       WHEN "00" PERFORM 1100-CHECK-MASTER
                       WHEN "04" PERFORM 1190-BAD-MASTER
                       WHEN "10" MOVE "Y" TO WS-MASTER-END
                       WHEN OTHER
                           DISPLAY "MASTER READ failed: "
                               WS-MASTER-STATUS
                           MOVE 12 TO WS-RC
                   END-EVALUATE
               END-PERFORM
               CLOSE MASTER-IN
               MOVE "N" TO WS-MASTER-OPEN
               IF WS-MASTER-STATUS NOT = "00"
                   DISPLAY "MASTER CLOSE failed: " WS-MASTER-STATUS
                   MOVE 12 TO WS-RC
               END-IF
               IF WS-RC < 8 AND WS-ACCOUNT-COUNT = ZERO
                   PERFORM 1190-BAD-MASTER
               END-IF
           END-IF.

       1100-CHECK-MASTER.
           IF WS-MASTER-LENGTH NOT = 34
               PERFORM 1190-BAD-MASTER
           ELSE
      *> Group move preserves bytes; validate before numeric use.
               MOVE MASTER-IN-RECORD(1:34) TO WS-MASTER-BUFFER
               EVALUATE TRUE
                   WHEN IN-ACCOUNT IS NOT NUMERIC
                   WHEN IN-BALANCE IS NOT NUMERIC
                       PERFORM 1190-BAD-MASTER
                   WHEN IN-ACCOUNT = ZERO
                   WHEN IN-ACCOUNT <= WS-PREVIOUS-ID
                   WHEN WS-ACCOUNT-COUNT >= 100
                       PERFORM 1190-BAD-MASTER
                   WHEN OTHER
                       ADD 1 TO WS-ACCOUNT-COUNT
                       MOVE IN-ACCOUNT TO AC-ID(WS-ACCOUNT-COUNT)
                       MOVE IN-NAME TO AC-NAME(WS-ACCOUNT-COUNT)
                       MOVE IN-BALANCE
                           TO AC-BALANCE(WS-ACCOUNT-COUNT)
                       ADD IN-BALANCE TO WS-OPENING
                       MOVE IN-ACCOUNT TO WS-PREVIOUS-ID
               END-EVALUATE
           END-IF.

       1190-BAD-MASTER.
           DISPLAY "INVALID MASTER: length/digits/order/capacity"
           MOVE 8 TO WS-RC.

       2000-INPUT-PROCEDURE.
      *> SORT owns its SD. Application owns the external FD files.
           OPEN INPUT TXN-IN
           IF WS-TXN-STATUS NOT = "00"
               DISPLAY "TRANSACTION OPEN failed: " WS-TXN-STATUS
               MOVE 12 TO WS-RC
           ELSE
               MOVE "Y" TO WS-TXN-OPEN
               OPEN OUTPUT REJECT-OUT
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT OPEN failed: " WS-REJECT-STATUS
                   MOVE 12 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REJECT-OPEN
                   PERFORM UNTIL WS-TXN-END = "Y" OR WS-RC >= 8
                       READ TXN-IN
                       EVALUATE WS-TXN-STATUS
                           WHEN "00"
                           WHEN "04"
                               IF WS-READ-COUNT >= 9999999
                                   DISPLAY "TRANSACTION LIMIT"
                                   MOVE 8 TO WS-RC
                               ELSE
                                   ADD 1 TO WS-READ-COUNT
                                   PERFORM 2100-CHECK-INPUT
                               END-IF
                           WHEN "10" MOVE "Y" TO WS-TXN-END
                           WHEN OTHER
                               DISPLAY "TRANSACTION READ failed: "
                                   WS-TXN-STATUS
                               MOVE 12 TO WS-RC
                       END-EVALUATE
                   END-PERFORM
               END-IF
               CLOSE TXN-IN
               MOVE "N" TO WS-TXN-OPEN
               IF WS-TXN-STATUS NOT = "00"
                   DISPLAY "TRANSACTION CLOSE failed: "
                       WS-TXN-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.

       2100-CHECK-INPUT.
           MOVE WS-READ-COUNT TO WS-SOURCE-LINE
           MOVE TXN-IN-RECORD TO WS-SOURCE-RAW
           EVALUATE TRUE
               WHEN WS-TXN-STATUS = "04"
               WHEN WS-TXN-LENGTH NOT = 28
                   MOVE "INVALID TRANSACTION LENGTH" TO WS-REASON
                   PERFORM 8000-REJECT
               WHEN TXN-IN-RECORD(1:8) IS NOT NUMERIC
                   MOVE "NONNUMERIC TRANSACTION ID" TO WS-REASON
                   PERFORM 8000-REJECT
               WHEN TXN-IN-RECORD(1:8) = "00000000"
                   MOVE "ZERO TRANSACTION ID" TO WS-REASON
                   PERFORM 8000-REJECT
               WHEN OTHER
      *> Only ID is used as a numeric key. Other raw bytes stay raw
      *> until AFTER grouping, so malformed duplicates are ambiguous.
                   MOVE TXN-IN-RECORD(1:8) TO SORT-ID
                   MOVE WS-READ-COUNT TO SORT-LINE
                   MOVE TXN-IN-RECORD(1:28) TO SORT-RAW
                   RELEASE SORT-RECORD
                   IF SORT-RETURN = ZERO
                       ADD 1 TO WS-RELEASED
                   ELSE
                       DISPLAY "RELEASE failed"
                       MOVE 12 TO WS-RC
                   END-IF
           END-EVALUATE.

       5000-OUTPUT-PROCEDURE.
           IF SORT-RETURN NOT = ZERO MOVE 12 TO WS-RC END-IF
           IF WS-RC < 8
               PERFORM 5100-OPEN-OUTPUTS
               IF WS-RC < 8
                   MOVE "BANKING ACCOUNT PROPOSAL" TO WS-REPORT-LINE
                   PERFORM 8500-WRITE-REPORT
                   PERFORM UNTIL WS-SORT-END = "Y" OR WS-RC >= 8
                       RETURN TXN-SORT
                           AT END MOVE "Y" TO WS-SORT-END
                           NOT AT END
                               ADD 1 TO WS-RETURNED
                               PERFORM 5200-GROUP-TRANSACTIONS
                       END-RETURN
                       IF SORT-RETURN NOT = ZERO
                           DISPLAY "RETURN failed: " SORT-RETURN
                           MOVE 12 TO WS-RC
                       END-IF
                   END-PERFORM
                   IF WS-RC < 8 AND WS-HAVE-PENDING = "Y"
                       AND WS-DUPLICATE = "N"
                       PERFORM 6000-POST-PENDING
                   END-IF
                   IF WS-RC < 8 PERFORM 7000-RECONCILE END-IF
                   IF WS-RC < 8
                       PERFORM 7200-WRITE-PROPOSED
                       IF WS-RC < 8 PERFORM 7300-SUMMARY END-IF
                   END-IF
               END-IF
           END-IF.

       5100-OPEN-OUTPUTS.
           OPEN OUTPUT REPORT-OUT
           IF WS-REPORT-STATUS = "00"
               MOVE "Y" TO WS-REPORT-OPEN
           ELSE
               DISPLAY "REPORT OPEN failed: " WS-REPORT-STATUS
               MOVE 12 TO WS-RC
           END-IF
           IF WS-RC < 8
               OPEN OUTPUT AUDIT-OUT
               IF WS-AUDIT-STATUS = "00"
                   MOVE "Y" TO WS-AUDIT-OPEN
               ELSE
                   DISPLAY "AUDIT OPEN failed: " WS-AUDIT-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           IF WS-RC < 8
               OPEN OUTPUT MASTER-OUT
               IF WS-PROPOSED-STATUS = "00"
                   MOVE "Y" TO WS-PROPOSED-OPEN
               ELSE
                   DISPLAY "PROPOSED OPEN failed: "
                       WS-PROPOSED-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.

       5200-GROUP-TRANSACTIONS.
      *> Hold one unique candidate until its whole ID group is known.
      *> On the second equal ID reject both, then reject each extra.
           IF WS-HAVE-PENDING = "N"
               MOVE SORT-RECORD TO WS-PENDING
               MOVE "Y" TO WS-HAVE-PENDING
               MOVE "N" TO WS-DUPLICATE
           ELSE
               IF SORT-ID = PENDING-ID
                   MOVE "DUPLICATE TRANSACTION ID" TO WS-REASON
                   IF WS-DUPLICATE = "N"
                       MOVE PENDING-LINE TO WS-SOURCE-LINE
                       MOVE PENDING-RAW TO WS-SOURCE-RAW
                       PERFORM 8000-REJECT
                   END-IF
                   MOVE "Y" TO WS-DUPLICATE
                   MOVE SORT-LINE TO WS-SOURCE-LINE
                   MOVE SORT-RAW TO WS-SOURCE-RAW
                   PERFORM 8000-REJECT
               ELSE
                   IF WS-DUPLICATE = "N"
                       PERFORM 6000-POST-PENDING
                   END-IF
                   MOVE SORT-RECORD TO WS-PENDING
                   MOVE "N" TO WS-DUPLICATE
               END-IF
           END-IF.

       6000-POST-PENDING.
           IF WS-RC < 8
               MOVE PENDING-RAW TO WS-TXN-BUFFER
               MOVE PENDING-LINE TO WS-SOURCE-LINE
               MOVE PENDING-RAW TO WS-SOURCE-RAW
               MOVE "Y" TO WS-VALID
               EVALUATE TRUE
                   WHEN TX-FROM IS NOT NUMERIC
                   WHEN TX-TO IS NOT NUMERIC
                   WHEN TX-AMOUNT IS NOT NUMERIC
                       MOVE "NONNUMERIC TRANSACTION DATA"
                           TO WS-REASON
                       MOVE "N" TO WS-VALID
                   WHEN TX-TYPE NOT = "D" AND NOT = "W"
                       AND NOT = "T"
                       MOVE "UNKNOWN OPERATION" TO WS-REASON
                       MOVE "N" TO WS-VALID
                   WHEN TX-TYPE NOT = "T" AND TX-TO NOT = ZERO
                       MOVE "DEPOSIT/WITHDRAWAL TO MUST BE ZERO"
                           TO WS-REASON
                       MOVE "N" TO WS-VALID
                   WHEN TX-TYPE = "T" AND TX-FROM = TX-TO
                       MOVE "TRANSFER ACCOUNTS MUST DIFFER"
                           TO WS-REASON
                       MOVE "N" TO WS-VALID
               END-EVALUATE
               IF WS-VALID = "Y" PERFORM 6100-LOCATE END-IF
               IF WS-VALID = "Y"
                   PERFORM 6300-CALL-POSTER
               ELSE
                   PERFORM 8000-REJECT
               END-IF
           END-IF.

       6100-LOCATE.
           MOVE TX-FROM TO WS-SEARCH-ID
           PERFORM 6200-SEARCH
           MOVE WS-FOUND TO WS-FROM-INDEX
           MOVE ZERO TO WS-TO-INDEX
           IF WS-FROM-INDEX = ZERO
               MOVE "PRIMARY ACCOUNT NOT FOUND" TO WS-REASON
               MOVE "N" TO WS-VALID
           ELSE
               IF TX-TYPE = "T"
                   MOVE TX-TO TO WS-SEARCH-ID
                   PERFORM 6200-SEARCH
                   MOVE WS-FOUND TO WS-TO-INDEX
                   IF WS-TO-INDEX = ZERO
                       MOVE "DESTINATION ACCOUNT NOT FOUND"
                           TO WS-REASON
                       MOVE "N" TO WS-VALID
                   END-IF
               END-IF
           END-IF.

       6200-SEARCH.
           MOVE ZERO TO WS-FOUND
           PERFORM VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > WS-ACCOUNT-COUNT OR WS-FOUND NOT = ZERO
               IF AC-ID(WS-I) = WS-SEARCH-ID
                   MOVE WS-I TO WS-FOUND
               END-IF
           END-PERFORM.

       6300-CALL-POSTER.
           INITIALIZE WS-POST-REQUEST WS-POST-RESPONSE
           MOVE TX-TYPE TO PR-TYPE
           MOVE TX-AMOUNT TO PR-AMOUNT
           MOVE AC-BALANCE(WS-FROM-INDEX) TO PR-FROM-BALANCE
           IF TX-TYPE = "T"
               MOVE AC-BALANCE(WS-TO-INDEX) TO PR-TO-BALANCE
           END-IF
           MOVE "N" TO WS-CALL-FAILED
           CALL "M15POST" USING BY CONTENT WS-POST-REQUEST
               BY REFERENCE WS-POST-RESPONSE
               RETURNING WS-CALL-STATUS
               ON EXCEPTION
                   DISPLAY "POSTING CALL failed"
                   MOVE "Y" TO WS-CALL-FAILED
                   MOVE 12 TO WS-RC
           END-CALL
           IF WS-CALL-FAILED NOT = "Y"
               EVALUATE TRUE
                   WHEN WS-CALL-STATUS = ZERO
                       AND PS-STATUS = "00"
                       PERFORM 6400-CHECK-CANDIDATES
                       IF WS-RESPONSE-VALID = "Y"
                           PERFORM 6500-APPLY-AND-AUDIT
                       ELSE
                           DISPLAY "POSTING RESPONSE INCONSISTENT"
                           MOVE 8 TO WS-RC
                       END-IF
                   WHEN WS-CALL-STATUS = 1
                       EVALUATE PS-STATUS
                           WHEN "10" WHEN "11" WHEN "12"
                           WHEN "13" WHEN "14"
                               MOVE PS-MESSAGE TO WS-REASON
                               PERFORM 8000-REJECT
                           WHEN OTHER
                               MOVE 8 TO WS-RC
                       END-EVALUATE
                   WHEN OTHER MOVE 8 TO WS-RC
               END-EVALUATE
           END-IF.

       6400-CHECK-CANDIDATES.
           MOVE "Y" TO WS-RESPONSE-VALID
           IF PS-FROM-AFTER IS NOT NUMERIC
               OR PS-TO-AFTER IS NOT NUMERIC
               MOVE "N" TO WS-RESPONSE-VALID
           ELSE
               EVALUATE PR-TYPE
                   WHEN "D"
                       IF PS-FROM-AFTER NOT =
                           PR-FROM-BALANCE + PR-AMOUNT
                           OR PS-TO-AFTER NOT = PR-TO-BALANCE
                           MOVE "N" TO WS-RESPONSE-VALID
                       END-IF
                   WHEN "W"
                       IF PS-FROM-AFTER NOT =
                           PR-FROM-BALANCE - PR-AMOUNT
                           OR PS-TO-AFTER NOT = PR-TO-BALANCE
                           MOVE "N" TO WS-RESPONSE-VALID
                       END-IF
                   WHEN "T"
                       IF PS-FROM-AFTER NOT =
                           PR-FROM-BALANCE - PR-AMOUNT
                           OR PS-TO-AFTER NOT =
                           PR-TO-BALANCE + PR-AMOUNT
                           MOVE "N" TO WS-RESPONSE-VALID
                       END-IF
               END-EVALUATE
           END-IF.

       6500-APPLY-AND-AUDIT.
      *> Both candidates were checked before either table item changes.
           MOVE PS-FROM-AFTER TO AC-BALANCE(WS-FROM-INDEX)
           IF TX-TYPE = "T"
               MOVE PS-TO-AFTER TO AC-BALANCE(WS-TO-INDEX)
           END-IF
           ADD 1 TO WS-ACCEPTED
           EVALUATE TX-TYPE
               WHEN "D" ADD TX-AMOUNT TO WS-DEPOSITS
               WHEN "W" ADD TX-AMOUNT TO WS-WITHDRAWALS
               WHEN "T" ADD TX-AMOUNT TO WS-TRANSFERS
           END-EVALUATE
           MOVE TX-AMOUNT TO WS-MONEY
           MOVE PR-FROM-BALANCE TO WS-BEFORE-MONEY
           MOVE PS-FROM-AFTER TO WS-AFTER-MONEY
           MOVE SPACES TO AUDIT-RECORD
           STRING "TXN=" TX-ID " TYPE=" TX-TYPE
               " FROM=" TX-FROM " TO=" TX-TO
               " AMOUNT=" WS-MONEY
               " FROM-BEFORE=" WS-BEFORE-MONEY
               " FROM-AFTER=" WS-AFTER-MONEY
               INTO AUDIT-RECORD
           END-STRING
           WRITE AUDIT-RECORD
           IF WS-AUDIT-STATUS NOT = "00"
               DISPLAY "AUDIT WRITE failed: " WS-AUDIT-STATUS
               MOVE 12 TO WS-RC
           END-IF.

       7000-RECONCILE.
           MOVE ZERO TO WS-CLOSING
           PERFORM VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > WS-ACCOUNT-COUNT
               ADD AC-BALANCE(WS-I) TO WS-CLOSING
           END-PERFORM
           IF WS-RETURNED NOT = WS-RELEASED
               OR WS-READ-COUNT NOT = WS-ACCEPTED + WS-REJECTED
               OR WS-CLOSING NOT =
                   WS-OPENING + WS-DEPOSITS - WS-WITHDRAWALS
               DISPLAY "BANK RECONCILIATION FAILED"
               MOVE 8 TO WS-RC
           END-IF.

       7200-WRITE-PROPOSED.
           PERFORM VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > WS-ACCOUNT-COUNT OR WS-RC >= 8
               MOVE AC-ID(WS-I) TO OUT-ACCOUNT
               MOVE AC-NAME(WS-I) TO OUT-NAME
               MOVE AC-BALANCE(WS-I) TO OUT-BALANCE
               MOVE WS-PROPOSED TO PROPOSED-RECORD
               WRITE PROPOSED-RECORD
               IF WS-PROPOSED-STATUS NOT = "00"
                   DISPLAY "PROPOSED WRITE failed: "
                       WS-PROPOSED-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-PERFORM.

       7300-SUMMARY.
           MOVE WS-READ-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "READ RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-ACCEPTED TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "ACCEPTED RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-REJECTED TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "REJECTED RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-OPENING TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "OPENING TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-DEPOSITS TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "DEPOSIT TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-WITHDRAWALS TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "WITHDRAWAL TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-TRANSFERS TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "TRANSFER TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE WS-CLOSING TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "CLOSING TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE END-STRING
           PERFORM 8500-WRITE-REPORT
           MOVE "RECONCILIATION: OK" TO WS-REPORT-LINE
           PERFORM 8500-WRITE-REPORT
           IF WS-RC = ZERO
               MOVE "VALIDATED OK" TO WS-REPORT-LINE
               DISPLAY "BANK VALIDATED OK"
           ELSE
               MOVE "PROPOSAL WITH REJECTS" TO WS-REPORT-LINE
               DISPLAY "BANK PROPOSAL WITH REJECTS"
           END-IF
           PERFORM 8500-WRITE-REPORT.

       8000-REJECT.
           IF WS-RC < 8
               ADD 1 TO WS-REJECTED
               MOVE 4 TO WS-RC
               MOVE SPACES TO REJECT-RECORD
               STRING "LINE " WS-SOURCE-LINE " "
                   FUNCTION TRIM(WS-REASON) " | "
                   FUNCTION TRIM(WS-SOURCE-RAW TRAILING)
                   INTO REJECT-RECORD END-STRING
               WRITE REJECT-RECORD
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT WRITE failed: " WS-REJECT-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.

       8500-WRITE-REPORT.
           IF WS-RC < 8
               MOVE WS-REPORT-LINE TO REPORT-RECORD
               WRITE REPORT-RECORD
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed: " WS-REPORT-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.

       9000-CLOSE-FILES.
           IF WS-MASTER-OPEN = "Y"
               CLOSE MASTER-IN
               IF WS-MASTER-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           IF WS-TXN-OPEN = "Y"
               CLOSE TXN-IN
               IF WS-TXN-STATUS NOT = "00" MOVE 12 TO WS-RC END-IF
           END-IF
           IF WS-REJECT-OPEN = "Y"
               CLOSE REJECT-OUT
               IF WS-REJECT-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           IF WS-REPORT-OPEN = "Y"
               CLOSE REPORT-OUT
               IF WS-REPORT-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           IF WS-AUDIT-OPEN = "Y"
               CLOSE AUDIT-OUT
               IF WS-AUDIT-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           IF WS-PROPOSED-OPEN = "Y"
               CLOSE MASTER-OUT
               IF WS-PROPOSED-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M15C01-BANK.

      *> Separate helper in the same source, not a contained program.
      *> No caller balance is changed here: return BOTH candidates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M15POST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FROM-CANDIDATE PIC S9(11)V99 COMP-3.
       01  WS-TO-CANDIDATE PIC S9(11)V99 COMP-3.
       LINKAGE SECTION.
           COPY "M15-POST.cpy"
               REPLACING ==POST-REQUEST== BY ==LK-POST-REQUEST==
                         ==POST-RESPONSE== BY ==LK-POST-RESPONSE==.
       PROCEDURE DIVISION USING LK-POST-REQUEST LK-POST-RESPONSE.
       0000-POST-CANDIDATES.
           INITIALIZE LK-POST-RESPONSE
           MOVE "00" TO PS-STATUS
           MOVE "OK" TO PS-MESSAGE
           EVALUATE TRUE
               WHEN PR-AMOUNT IS NOT NUMERIC
               WHEN PR-FROM-BALANCE IS NOT NUMERIC
               WHEN PR-TO-BALANCE IS NOT NUMERIC
                   MOVE "14" TO PS-STATUS
                   MOVE "INVALID PACKED INPUT" TO PS-MESSAGE
               WHEN PR-AMOUNT = ZERO
                   MOVE "11" TO PS-STATUS
                   MOVE "AMOUNT MUST BE POSITIVE" TO PS-MESSAGE
               WHEN PR-TYPE NOT = "D" AND NOT = "W" AND NOT = "T"
                   MOVE "10" TO PS-STATUS
                   MOVE "UNKNOWN OPERATION" TO PS-MESSAGE
           END-EVALUATE
           IF PS-STATUS = "00"
               MOVE PR-FROM-BALANCE TO WS-FROM-CANDIDATE
               MOVE PR-TO-BALANCE TO WS-TO-CANDIDATE
               EVALUATE PR-TYPE
                   WHEN "D"
                       ADD PR-AMOUNT TO WS-FROM-CANDIDATE
                   WHEN "W"
                       SUBTRACT PR-AMOUNT FROM WS-FROM-CANDIDATE
                   WHEN "T"
                       SUBTRACT PR-AMOUNT FROM WS-FROM-CANDIDATE
                       ADD PR-AMOUNT TO WS-TO-CANDIDATE
               END-EVALUATE
               EVALUATE TRUE
                   WHEN WS-FROM-CANDIDATE < ZERO
                       MOVE "12" TO PS-STATUS
                       MOVE "INSUFFICIENT FUNDS" TO PS-MESSAGE
                   WHEN WS-FROM-CANDIDATE > 9999999.99
                   WHEN WS-TO-CANDIDATE > 9999999.99
                       MOVE "13" TO PS-STATUS
                       MOVE "BALANCE CAPACITY EXCEEDED" TO PS-MESSAGE
                   WHEN OTHER
                       MOVE WS-FROM-CANDIDATE TO PS-FROM-AFTER
                       MOVE WS-TO-CANDIDATE TO PS-TO-AFTER
               END-EVALUATE
           END-IF
           IF PS-STATUS = "00"
               MOVE ZERO TO RETURN-CODE
           ELSE
               MOVE 1 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM M15POST.
