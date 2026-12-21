      *> ============================================================
      *> Module : 12 - File Handling (CUMULATIVE M1-M12)
      *> Program: M12C01_BATCH
      *> Purpose: Real H/D/T batch with validation and reconciliation.
      *> Compile: cobc -x -Wall -debug M12C01_BATCH.cbl
      *> Input  : transactions.txt, or one command-line path argument
      *> Header : H + date 8 digits + batch ID 10 characters = 19
      *> Detail : D + customer ID 5 digits + cents 9 digits = 15
      *> Trailer: T + detail count 5 digits + cents 11 digits = 17
      *> Output : batch-report.txt and rejects.txt in current dir
      *> Returns: 0 = validated, 1 = invalid input, 2 = I/O error
      *> Input OPEN must succeed before either output is replaced.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12C01-BATCH.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TRANSACTION-FILE ASSIGN TO DYNAMIC WS-INPUT-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-IN-STATUS.
           SELECT REPORT-FILE ASSIGN TO "batch-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REPORT-STATUS.
           SELECT REJECT-FILE ASSIGN TO "rejects.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REJECT-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  TRANSACTION-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-RECORD-LENGTH.
       01  TRANSACTION-RECORD PIC X(256).
       FD  REPORT-FILE.
       01  REPORT-RECORD PIC X(120).
       FD  REJECT-FILE.
       01  REJECT-RECORD PIC X(400).

       WORKING-STORAGE SECTION.
       01  WS-INPUT-PATH PIC X(256) VALUE "transactions.txt".
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-PATH-IDX BINARY-LONG.
       01  WS-NAME-START BINARY-LONG VALUE 1.
       01  WS-BASE-NAME PIC X(256).
       01  WS-RECORD-LENGTH BINARY-LONG.
       01  WS-IN-STATUS PIC XX.
       01  WS-REPORT-STATUS PIC XX.
       01  WS-REJECT-STATUS PIC XX.
       01  WS-IN-OPEN PIC X VALUE "N".
       01  WS-REPORT-OPEN PIC X VALUE "N".
       01  WS-REJECT-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
           88  END-OF-INPUT VALUE "Y".
       01  WS-SEEN-HEADER PIC X VALUE "N".
       01  WS-SEEN-TRAILER PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-LINE-NO PIC 9(7) VALUE ZERO.
       01  WS-ERROR-COUNT PIC 9(7) VALUE ZERO.
       01  WS-DETAIL-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-TOTAL PIC S9(13)V99 COMP-3 VALUE ZERO.
       01  WS-EXPECTED-COUNT PIC 9(5) VALUE ZERO.
       01  WS-EXPECTED-TOTAL PIC 9(9)V99 COMP-3 VALUE ZERO.
       01  WS-TRAILER-VALID PIC X VALUE "N".
       01  WS-REASON PIC X(60).
       01  WS-LINE PIC X(120).
       01  WS-BATCH-ID PIC X(10) VALUE SPACES.

      *> A shared byte buffer with three views (Module 11).
      *> Check physical length and numeric class before using a view.
       01  WS-BUFFER PIC X(256).
       01  WS-HEADER REDEFINES WS-BUFFER.
           05  HDR-TYPE PIC X.
           05  HDR-DATE PIC 9(8).
           05  HDR-BATCH PIC X(10).
           05  FILLER PIC X(237).
       01  WS-DETAIL REDEFINES WS-BUFFER.
           05  DTL-TYPE PIC X.
           05  DTL-CUSTOMER PIC 9(5).
           05  DTL-AMOUNT PIC 9(7)V99.
           05  FILLER PIC X(241).
       01  WS-TRAILER REDEFINES WS-BUFFER.
           05  TRL-TYPE PIC X.
           05  TRL-COUNT PIC 9(5).
           05  TRL-TOTAL PIC 9(9)V99.
           05  FILLER PIC X(239).

       01  WS-MONEY PIC $$,$$$,$$9.99.
       01  WS-TOTAL-DISPLAY PIC $$,$$$,$$$,$$$,$$9.99.
       01  WS-COUNT-DISPLAY PIC ZZZZZZ9.

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT > 1
               DISPLAY "Usage: M12C01_BATCH [input-path]"
               MOVE 2 TO RETURN-CODE
               GOBACK
           END-IF
           IF WS-ARG-COUNT = 1
               ACCEPT WS-INPUT-PATH FROM ARGUMENT-VALUE
           END-IF
           PERFORM 1100-CHECK-INPUT-NAME

           OPEN INPUT TRANSACTION-FILE
           IF WS-IN-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-IN-STATUS
                   " " FUNCTION TRIM(WS-INPUT-PATH)
               MOVE 2 TO RETURN-CODE
               GOBACK
           END-IF
           MOVE "Y" TO WS-IN-OPEN
           PERFORM 1000-OPEN-OUTPUTS
           IF WS-RC NOT = 2
               MOVE "H/D/T BATCH REPORT" TO WS-LINE
               PERFORM 8000-WRITE-REPORT
               PERFORM 2000-READ-AND-PROCESS
                   UNTIL END-OF-INPUT
               IF WS-RC NOT = 2
                   PERFORM 4000-RECONCILE
                   PERFORM 5000-SUMMARY
               END-IF
           END-IF
           PERFORM 9000-CLOSE-FILES
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-OPEN-OUTPUTS.
           OPEN OUTPUT REPORT-FILE
           IF WS-REPORT-STATUS NOT = "00"
               DISPLAY "REPORT OPEN failed: " WS-REPORT-STATUS
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-REPORT-OPEN
               OPEN OUTPUT REJECT-FILE
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT OPEN failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REJECT-OPEN
               END-IF
           END-IF.

       1100-CHECK-INPUT-NAME.
      *> Output basenames are reserved to prevent input truncation.
           PERFORM VARYING WS-PATH-IDX FROM 1 BY 1
               UNTIL WS-PATH-IDX > 256
               IF WS-INPUT-PATH(WS-PATH-IDX:1) = "/" OR X"5C"
                   COMPUTE WS-NAME-START = WS-PATH-IDX + 1
               END-IF
           END-PERFORM
           IF WS-NAME-START <= 256
               MOVE FUNCTION LOWER-CASE
                   (WS-INPUT-PATH(WS-NAME-START:)) TO WS-BASE-NAME
               IF WS-BASE-NAME = "batch-report.txt" OR "rejects.txt"
                   DISPLAY "Input uses reserved output filename"
                   MOVE 2 TO RETURN-CODE
                   GOBACK
               END-IF
           END-IF.

       2000-READ-AND-PROCESS.
           READ TRANSACTION-FILE
           EVALUATE WS-IN-STATUS
               WHEN "00"
                   ADD 1 TO WS-LINE-NO
                   MOVE TRANSACTION-RECORD TO WS-BUFFER
                   PERFORM 3000-DISPATCH
               WHEN "04"
                   ADD 1 TO WS-LINE-NO
                   MOVE TRANSACTION-RECORD TO WS-BUFFER
                   MOVE "INVALID PHYSICAL RECORD LENGTH"
                       TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN "10"
                   SET END-OF-INPUT TO TRUE
               WHEN OTHER
                   DISPLAY "INPUT READ failed: " WS-IN-STATUS
                   MOVE 2 TO WS-RC
                   SET END-OF-INPUT TO TRUE
           END-EVALUATE.

       3000-DISPATCH.
           IF WS-SEEN-TRAILER = "Y"
               MOVE "DATA AFTER TRAILER" TO WS-REASON
               PERFORM 7000-REJECT
           ELSE
               EVALUATE WS-BUFFER(1:1)
                   WHEN "H" PERFORM 3100-HEADER
                   WHEN "D" PERFORM 3200-DETAIL
                   WHEN "T" PERFORM 3300-TRAILER
                   WHEN OTHER
                       MOVE "UNKNOWN RECORD TYPE" TO WS-REASON
                       PERFORM 7000-REJECT
               END-EVALUATE
           END-IF.

       3100-HEADER.
           EVALUATE TRUE
               WHEN WS-SEEN-HEADER = "Y"
                   MOVE "DUPLICATE HEADER" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN WS-LINE-NO NOT = 1
                   MOVE "HEADER MUST BE FIRST" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN WS-RECORD-LENGTH NOT = 19
                   MOVE "INVALID HEADER LENGTH" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN HDR-DATE IS NOT NUMERIC
                   MOVE "NONNUMERIC HEADER DATE" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN HDR-BATCH = SPACES
                   MOVE "BLANK BATCH ID" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN OTHER
                   MOVE "Y" TO WS-SEEN-HEADER
                   MOVE HDR-BATCH TO WS-BATCH-ID
                   MOVE SPACES TO WS-LINE
                   STRING "BATCH " HDR-BATCH " DATE " HDR-DATE
                       INTO WS-LINE
                   END-STRING
                   PERFORM 8000-WRITE-REPORT
           END-EVALUATE.

       3200-DETAIL.
           EVALUATE TRUE
               WHEN WS-SEEN-HEADER NOT = "Y"
                   MOVE "DETAIL BEFORE VALID HEADER" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN WS-RECORD-LENGTH NOT = 15
                   MOVE "INVALID DETAIL LENGTH" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN DTL-CUSTOMER IS NOT NUMERIC
                   MOVE "NONNUMERIC CUSTOMER ID" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN DTL-AMOUNT IS NOT NUMERIC
                   MOVE "NONNUMERIC DETAIL AMOUNT" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN OTHER
                   ADD 1 TO WS-DETAIL-COUNT
                   ADD DTL-AMOUNT TO WS-TOTAL
                   MOVE DTL-AMOUNT TO WS-MONEY
                   MOVE SPACES TO WS-LINE
                   STRING "DETAIL " DTL-CUSTOMER " AMOUNT "
                       WS-MONEY INTO WS-LINE
                   END-STRING
                   PERFORM 8000-WRITE-REPORT
           END-EVALUATE.

       3300-TRAILER.
      *> Even an invalid trailer ends the detail part of the batch.
           MOVE "Y" TO WS-SEEN-TRAILER
           EVALUATE TRUE
               WHEN WS-SEEN-HEADER NOT = "Y"
                   MOVE "TRAILER BEFORE VALID HEADER" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN WS-RECORD-LENGTH NOT = 17
                   MOVE "INVALID TRAILER LENGTH" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN TRL-COUNT IS NOT NUMERIC
                   MOVE "NONNUMERIC TRAILER COUNT" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN TRL-TOTAL IS NOT NUMERIC
                   MOVE "NONNUMERIC TRAILER TOTAL" TO WS-REASON
                   PERFORM 7000-REJECT
               WHEN OTHER
                   MOVE "Y" TO WS-TRAILER-VALID
                   MOVE TRL-COUNT TO WS-EXPECTED-COUNT
                   MOVE TRL-TOTAL TO WS-EXPECTED-TOTAL
           END-EVALUATE.

       4000-RECONCILE.
      *> EOF is normal. Missing structural records are data errors.
           MOVE "<EOF>" TO WS-BUFFER
           IF WS-SEEN-HEADER NOT = "Y"
               MOVE "MISSING VALID HEADER" TO WS-REASON
               PERFORM 7000-REJECT
           END-IF
           IF WS-SEEN-TRAILER NOT = "Y"
               MOVE "MISSING TRAILER" TO WS-REASON
               PERFORM 7000-REJECT
           END-IF
           IF WS-TRAILER-VALID = "Y"
               IF WS-DETAIL-COUNT NOT = WS-EXPECTED-COUNT
                   MOVE "TRAILER COUNT MISMATCH" TO WS-REASON
                   PERFORM 7000-REJECT
               END-IF
               IF WS-TOTAL NOT = WS-EXPECTED-TOTAL
                   MOVE "TRAILER TOTAL MISMATCH" TO WS-REASON
                   PERFORM 7000-REJECT
               END-IF
           END-IF.

       5000-SUMMARY.
           MOVE WS-DETAIL-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-LINE
           STRING "VALID DETAILS: " WS-COUNT-DISPLAY INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-REPORT
           MOVE WS-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-LINE
           STRING "COMPUTED TOTAL: " WS-TOTAL-DISPLAY INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-REPORT
           MOVE WS-ERROR-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-LINE
           STRING "VALIDATION ERRORS: " WS-COUNT-DISPLAY
               INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-REPORT
           IF WS-RC = ZERO
               MOVE "VALIDATED OK" TO WS-LINE
               DISPLAY "VALIDATED OK"
           ELSE
               MOVE "VALIDATION FAILED - SEE rejects.txt"
                   TO WS-LINE
               DISPLAY "VALIDATION FAILED"
           END-IF
           PERFORM 8000-WRITE-REPORT.

       7000-REJECT.
           IF WS-RC NOT = 2
               ADD 1 TO WS-ERROR-COUNT
               MOVE 1 TO WS-RC
               MOVE SPACES TO REJECT-RECORD
               STRING "LINE " WS-LINE-NO " "
                   FUNCTION TRIM(WS-REASON) " | "
                   FUNCTION TRIM(WS-BUFFER TRAILING)
                   INTO REJECT-RECORD
               END-STRING
               WRITE REJECT-RECORD
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT WRITE failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
                   SET END-OF-INPUT TO TRUE
               END-IF
           END-IF.

       8000-WRITE-REPORT.
           IF WS-RC NOT = 2
               MOVE WS-LINE TO REPORT-RECORD
               WRITE REPORT-RECORD
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
                   SET END-OF-INPUT TO TRUE
               END-IF
           END-IF.

       9000-CLOSE-FILES.
           IF WS-IN-OPEN = "Y"
               CLOSE TRANSACTION-FILE
               IF WS-IN-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-IN-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF
           IF WS-REPORT-OPEN = "Y"
               CLOSE REPORT-FILE
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT CLOSE failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF
           IF WS-REJECT-OPEN = "Y"
               CLOSE REJECT-FILE
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT CLOSE failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M12C01-BATCH.
