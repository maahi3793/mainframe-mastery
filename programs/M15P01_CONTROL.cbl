      *> ============================================================
      *> Module 15: local batch-control and external-binding lab.
      *> BATCHIN is a REQUIRED environment path, not a z/OS DD.
      *> H + batch8; D + id5 + cents9; T + count5 + cents11.
      *> Return 0 clean, 8 invalid controls, 12 I/O/CLI/binding.
      *> Missing input preserves control-report.txt. Ordinary input
      *> basename control-report.txt is reserved; avoid file aliases.
      *> Compile fixed format: cobc -x -Wall -debug source.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M15P01-CONTROL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BATCH-INPUT ASSIGN TO DYNAMIC WS-INPUT-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-IN-STATUS.
           SELECT CONTROL-REPORT ASSIGN TO "control-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-OUT-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  BATCH-INPUT
           RECORD IS VARYING FROM 1 TO 256
               DEPENDING ON WS-INPUT-LENGTH.
       01  BATCH-RECORD PIC X(256).
       FD  CONTROL-REPORT.
       01  REPORT-RECORD PIC X(132).
       WORKING-STORAGE SECTION.
       01  WS-INPUT-PATH PIC X(256) VALUE SPACES.
       01  WS-BASENAME PIC X(256).
       01  WS-PATH-INDEX BINARY-LONG.
       01  WS-NAME-START BINARY-LONG VALUE 1.
       01  WS-ARG-COUNT BINARY-LONG.
       01  WS-INPUT-LENGTH BINARY-LONG.
       01  WS-IN-STATUS PIC XX.
       01  WS-OUT-STATUS PIC XX.
       01  WS-IN-OPEN PIC X VALUE "N".
       01  WS-OUT-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
       01  WS-HEADER PIC X VALUE "N".
       01  WS-TRAILER PIC X VALUE "N".
       01  WS-TRAILER-VALID PIC X VALUE "N".
       01  WS-RC PIC 99 VALUE ZERO.
       01  WS-LINE-NUMBER PIC 9(7) VALUE ZERO.
       01  WS-DETAIL-COUNT PIC 9(7) VALUE ZERO.
       01  WS-ERROR-COUNT PIC 9(7) VALUE ZERO.
       01  WS-EXPECTED-COUNT PIC 9(5) VALUE ZERO.
       01  WS-TOTAL PIC 9(15)V99 COMP-3 VALUE ZERO.
       01  WS-EXPECTED-TOTAL PIC 9(9)V99 COMP-3 VALUE ZERO.
       01  WS-BATCH-ID PIC X(8) VALUE SPACES.
       01  WS-REASON PIC X(60) VALUE SPACES.
       01  WS-LINE PIC X(132).
       01  WS-MONEY PIC $$$,$$$,$$$,$$$,$$$,$$9.99.
       01  WS-COUNT-EDIT PIC ZZZZZZ9.
      *> Group MOVE retains input bytes; no numeric conversion occurs.
       01  WS-BUFFER PIC X(256).
       01  WS-DETAIL REDEFINES WS-BUFFER.
           05 DTL-TYPE PIC X.
           05 DTL-ID PIC 9(5).
           05 DTL-AMOUNT PIC 9(7)V99.
           05 FILLER PIC X(241).
       01  WS-TRAILER-VIEW REDEFINES WS-BUFFER.
           05 TRL-TYPE PIC X.
           05 TRL-COUNT PIC 9(5).
           05 TRL-TOTAL PIC 9(9)V99.
           05 FILLER PIC X(239).
       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M15P01_CONTROL (no arguments)"
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF
           ACCEPT WS-INPUT-PATH FROM ENVIRONMENT "BATCHIN"
               ON EXCEPTION MOVE SPACES TO WS-INPUT-PATH
           END-ACCEPT
           IF WS-INPUT-PATH = SPACES
               DISPLAY "BATCHIN environment path is required"
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF
           PERFORM 1000-CHECK-RESERVED-NAME
           IF WS-RC = ZERO
               OPEN INPUT BATCH-INPUT
               IF WS-IN-STATUS = "00"
                   MOVE "Y" TO WS-IN-OPEN
                   OPEN OUTPUT CONTROL-REPORT
                   IF WS-OUT-STATUS = "00"
                       MOVE "Y" TO WS-OUT-OPEN
                       MOVE "BATCH CONTROL REPORT" TO WS-LINE
                       PERFORM 8000-WRITE-LINE
                       PERFORM 2000-READ-RECORD
                           UNTIL WS-EOF = "Y" OR WS-RC = 12
                       IF WS-RC NOT = 12
                           PERFORM 6000-RECONCILE
                           PERFORM 7000-SUMMARY
                       END-IF
                   ELSE
                       DISPLAY "REPORT OPEN failed " WS-OUT-STATUS
                       MOVE 12 TO WS-RC
                   END-IF
               ELSE
                   DISPLAY "INPUT OPEN failed " WS-IN-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           PERFORM 9000-CLOSE-FILES
           MOVE WS-RC TO RETURN-CODE
           GOBACK.
       1000-CHECK-RESERVED-NAME.
           PERFORM VARYING WS-PATH-INDEX FROM 1 BY 1
               UNTIL WS-PATH-INDEX > 256
               IF WS-INPUT-PATH(WS-PATH-INDEX:1) = "/"
                   OR WS-INPUT-PATH(WS-PATH-INDEX:1) = X"5C"
                   COMPUTE WS-NAME-START = WS-PATH-INDEX + 1
               END-IF
           END-PERFORM
           IF WS-NAME-START <= 256
               MOVE FUNCTION UPPER-CASE(
                   WS-INPUT-PATH(WS-NAME-START:)) TO WS-BASENAME
               IF WS-BASENAME = "CONTROL-REPORT.TXT"
                   DISPLAY "Reserved input basename"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.
       2000-READ-RECORD.
           READ BATCH-INPUT
           EVALUATE WS-IN-STATUS
               WHEN "00"
                   ADD 1 TO WS-LINE-NUMBER
                   MOVE BATCH-RECORD TO WS-BUFFER
                   IF WS-TRAILER = "Y"
                       MOVE "DATA AFTER TRAILER" TO WS-REASON
                       PERFORM 5000-CONTROL-ERROR
                   ELSE
                       EVALUATE WS-BUFFER(1:1)
                           WHEN "H" PERFORM 3000-HEADER
                           WHEN "D" PERFORM 4000-DETAIL
                           WHEN "T" PERFORM 4500-TRAILER
                           WHEN OTHER
                               MOVE "UNKNOWN RECORD TYPE"
                                   TO WS-REASON
                               PERFORM 5000-CONTROL-ERROR
                       END-EVALUATE
                   END-IF
               WHEN "04"
                   ADD 1 TO WS-LINE-NUMBER
                   MOVE "INVALID PHYSICAL LENGTH" TO WS-REASON
                   PERFORM 5000-CONTROL-ERROR
               WHEN "10" MOVE "Y" TO WS-EOF
               WHEN OTHER
                   DISPLAY "INPUT READ failed " WS-IN-STATUS
                   MOVE 12 TO WS-RC
           END-EVALUATE.
       3000-HEADER.
           EVALUATE TRUE
               WHEN WS-HEADER = "Y"
                   MOVE "DUPLICATE HEADER" TO WS-REASON
               WHEN WS-LINE-NUMBER NOT = 1
                   MOVE "HEADER MUST BE FIRST" TO WS-REASON
               WHEN WS-INPUT-LENGTH NOT = 9
                   MOVE "HEADER MUST HAVE NINE CHARACTERS"
                       TO WS-REASON
               WHEN WS-BUFFER(2:8) IS NOT NUMERIC
                   MOVE "NONNUMERIC BATCH ID" TO WS-REASON
               WHEN OTHER
                   MOVE "Y" TO WS-HEADER
                   MOVE WS-BUFFER(2:8) TO WS-BATCH-ID
                   MOVE SPACES TO WS-REASON
           END-EVALUATE
           IF WS-REASON NOT = SPACES
               PERFORM 5000-CONTROL-ERROR
           END-IF.
       4000-DETAIL.
           EVALUATE TRUE
               WHEN WS-HEADER NOT = "Y"
                   MOVE "DETAIL BEFORE HEADER" TO WS-REASON
               WHEN WS-INPUT-LENGTH NOT = 15
                   MOVE "DETAIL MUST HAVE FIFTEEN CHARACTERS"
                       TO WS-REASON
               WHEN DTL-ID IS NOT NUMERIC
                   MOVE "NONNUMERIC DETAIL ID" TO WS-REASON
               WHEN DTL-AMOUNT IS NOT NUMERIC
                   MOVE "NONNUMERIC DETAIL AMOUNT" TO WS-REASON
               WHEN OTHER
                   ADD 1 TO WS-DETAIL-COUNT
                   ADD DTL-AMOUNT TO WS-TOTAL
                   MOVE SPACES TO WS-REASON
           END-EVALUATE
           IF WS-REASON NOT = SPACES
               PERFORM 5000-CONTROL-ERROR
           END-IF.
       4500-TRAILER.
           MOVE "Y" TO WS-TRAILER
           EVALUATE TRUE
               WHEN WS-HEADER NOT = "Y"
                   MOVE "TRAILER BEFORE HEADER" TO WS-REASON
               WHEN WS-INPUT-LENGTH NOT = 17
                   MOVE "TRAILER MUST HAVE SEVENTEEN CHARACTERS"
                       TO WS-REASON
               WHEN TRL-COUNT IS NOT NUMERIC
                   MOVE "NONNUMERIC TRAILER COUNT" TO WS-REASON
               WHEN TRL-TOTAL IS NOT NUMERIC
                   MOVE "NONNUMERIC TRAILER TOTAL" TO WS-REASON
               WHEN OTHER
                   MOVE "Y" TO WS-TRAILER-VALID
                   MOVE TRL-COUNT TO WS-EXPECTED-COUNT
                   MOVE TRL-TOTAL TO WS-EXPECTED-TOTAL
                   MOVE SPACES TO WS-REASON
           END-EVALUATE
           IF WS-REASON NOT = SPACES
               PERFORM 5000-CONTROL-ERROR
           END-IF.
       5000-CONTROL-ERROR.
           IF WS-RC NOT = 12
               ADD 1 TO WS-ERROR-COUNT
               MOVE 8 TO WS-RC
               MOVE SPACES TO WS-LINE
               STRING "LINE " WS-LINE-NUMBER " "
                   FUNCTION TRIM(WS-REASON) INTO WS-LINE
               END-STRING
               PERFORM 8000-WRITE-LINE
           END-IF.
       6000-RECONCILE.
           IF WS-HEADER NOT = "Y"
               MOVE "MISSING VALID HEADER" TO WS-REASON
               PERFORM 5000-CONTROL-ERROR
           END-IF
           IF WS-TRAILER NOT = "Y"
               MOVE "MISSING TRAILER" TO WS-REASON
               PERFORM 5000-CONTROL-ERROR
           END-IF
           IF WS-TRAILER-VALID = "Y"
               IF WS-DETAIL-COUNT NOT = WS-EXPECTED-COUNT
                   MOVE "TRAILER COUNT MISMATCH" TO WS-REASON
                   PERFORM 5000-CONTROL-ERROR
               END-IF
               IF WS-TOTAL NOT = WS-EXPECTED-TOTAL
                   MOVE "TRAILER TOTAL MISMATCH" TO WS-REASON
                   PERFORM 5000-CONTROL-ERROR
               END-IF
           END-IF.
       7000-SUMMARY.
           MOVE SPACES TO WS-LINE
           STRING "BATCH ID: " WS-BATCH-ID INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-DETAIL-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "DETAIL COUNT: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-TOTAL TO WS-MONEY
           MOVE SPACES TO WS-LINE
           STRING "COMPUTED TOTAL: " WS-MONEY INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-EXPECTED-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "TRAILER COUNT: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-EXPECTED-TOTAL TO WS-MONEY
           MOVE SPACES TO WS-LINE
           STRING "TRAILER TOTAL: " WS-MONEY INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-ERROR-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "CONTROL ERRORS: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           IF WS-RC = ZERO
               MOVE "VALIDATED OK" TO WS-LINE
               DISPLAY "CONTROL VALIDATED OK"
           ELSE
               MOVE "CONTROL VALIDATION FAILED" TO WS-LINE
               DISPLAY "CONTROL VALIDATION FAILED"
           END-IF
           PERFORM 8000-WRITE-LINE.
       8000-WRITE-LINE.
           IF WS-RC NOT = 12
               MOVE WS-LINE TO REPORT-RECORD
               WRITE REPORT-RECORD
               IF WS-OUT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed " WS-OUT-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.
       9000-CLOSE-FILES.
           IF WS-IN-OPEN = "Y"
               CLOSE BATCH-INPUT
               IF WS-IN-STATUS NOT = "00" MOVE 12 TO WS-RC END-IF
           END-IF
           IF WS-OUT-OPEN = "Y"
               CLOSE CONTROL-REPORT
               IF WS-OUT-STATUS NOT = "00" MOVE 12 TO WS-RC END-IF
           END-IF.
       END PROGRAM M15P01-CONTROL.
