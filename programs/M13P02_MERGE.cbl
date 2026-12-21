      *> ============================================================
      *> Module : 13 - Sorting and Merging
      *> Program: M13P02_MERGE
      *> Compile: cobc -x -Wall -debug M13P02_MERGE.cbl
      *> Input  : branch-east.txt and branch-west.txt in cwd
      *> Output : branches-merged.txt (replaced after validation)
      *> Layout : customer 5 + date 8 + sequence 3 + amount 9 = 25
      *> Keys   : customer/date/sequence, all ASCENDING
      *> Each input must already be sorted by the same composite key.
      *> Duplicate keys are retained; no aggregation or deduplication.
      *> Dates need eight digits; calendar dates are not checked.
      *> Returns: 0 success, 1 invalid data/order, 2 I/O/CLI/failure
      *> One or both input files may be empty.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M13P02-MERGE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> One dynamic preflight FD validates each source independently.
           SELECT CHECK-FILE ASSIGN TO DYNAMIC WS-CHECK-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-CHECK-STATUS.
           SELECT EAST-FILE ASSIGN TO "branch-east.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-EAST-STATUS.
           SELECT WEST-FILE ASSIGN TO "branch-west.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-WEST-STATUS.
           SELECT OUTPUT-FILE ASSIGN TO "branches-merged.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-OUTPUT-STATUS.
           SELECT MERGE-FILE ASSIGN TO "branch-merge-work"
               FILE STATUS IS WS-MERGE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  CHECK-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-CHECK-LENGTH.
       01  CHECK-RECORD PIC X(256).
       FD  EAST-FILE.
       01  EAST-RECORD PIC X(25).
       FD  WEST-FILE.
       01  WEST-RECORD PIC X(25).
       FD  OUTPUT-FILE.
       01  OUTPUT-RECORD PIC X(25).

      *> MERGE uses an SD, but never explicitly OPENs that SD.
       SD  MERGE-FILE.
       01  MERGE-RECORD.
           05  MERGE-CUSTOMER PIC 9(5).
           05  MERGE-DATE PIC 9(8).
           05  MERGE-SEQUENCE PIC 9(3).
           05  MERGE-AMOUNT PIC 9(7)V99.

       WORKING-STORAGE SECTION.
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-CHECK-PATH PIC X(30).
       01  WS-CHECK-LENGTH BINARY-LONG.
       01  WS-CHECK-STATUS PIC XX VALUE "00".
       01  WS-EAST-STATUS PIC XX VALUE "00".
       01  WS-WEST-STATUS PIC XX VALUE "00".
       01  WS-OUTPUT-STATUS PIC XX VALUE "00".
       01  WS-MERGE-STATUS PIC XX VALUE "00".
       01  WS-CHECK-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
       01  WS-HAVE-PREVIOUS PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-LINE-NO PIC 9(7) VALUE ZERO.
       01  WS-TOTAL-COUNT PIC 9(7) VALUE ZERO.
       01  WS-CURRENT-KEY PIC X(16).
       01  WS-PREVIOUS-KEY PIC X(16).
       01  WS-REASON PIC X(50).
       01  WS-TRANSACTION.
           05  IN-CUSTOMER PIC 9(5).
           05  IN-DATE PIC 9(8).
           05  IN-SEQUENCE PIC 9(3).
           05  IN-AMOUNT PIC 9(7)V99.

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M13P02_MERGE (no arguments)"
               MOVE 2 TO WS-RC
           ELSE
               MOVE "branch-east.txt" TO WS-CHECK-PATH
               PERFORM 1000-PREFLIGHT
               IF WS-RC = ZERO
                   MOVE "branch-west.txt" TO WS-CHECK-PATH
                   PERFORM 1000-PREFLIGHT
               END-IF
               IF WS-RC = ZERO
                   PERFORM 3500-CHECK-OUTPUT
               END-IF
               IF WS-RC = ZERO
                   PERFORM 4000-MERGE-BRANCHES
               END-IF
           END-IF
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-PREFLIGHT.
      *> Reset prior-key state for EACH source, not across sources.
           MOVE ZERO TO WS-LINE-NO
           MOVE "N" TO WS-EOF WS-HAVE-PREVIOUS
           MOVE SPACES TO WS-PREVIOUS-KEY
           OPEN INPUT CHECK-FILE
           IF WS-CHECK-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-CHECK-STATUS " "
                   FUNCTION TRIM(WS-CHECK-PATH)
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-CHECK-OPEN
               PERFORM 2000-READ-AND-CHECK UNTIL WS-EOF = "Y"
               PERFORM 9000-CLOSE-CHECK
           END-IF.

       2000-READ-AND-CHECK.
           READ CHECK-FILE
           EVALUATE WS-CHECK-STATUS
               WHEN "00"
                   ADD 1 TO WS-LINE-NO
                   PERFORM 3000-VALIDATE-TRANSACTION
               WHEN "04"
                   ADD 1 TO WS-LINE-NO
                   MOVE "INVALID PHYSICAL LENGTH" TO WS-REASON
                   PERFORM 3200-INVALID-INPUT
               WHEN "10"
                   MOVE "Y" TO WS-EOF
               WHEN OTHER
                   DISPLAY "INPUT READ failed: " WS-CHECK-STATUS
                   MOVE 2 TO WS-RC
                   MOVE "Y" TO WS-EOF
           END-EVALUATE.

       3000-VALIDATE-TRANSACTION.
           IF WS-CHECK-LENGTH NOT = 25
               MOVE "EXPECTED 25 CHARACTERS" TO WS-REASON
               PERFORM 3200-INVALID-INPUT
           ELSE
               MOVE CHECK-RECORD(1:25) TO WS-TRANSACTION
               IF IN-CUSTOMER IS NOT NUMERIC
                   OR IN-DATE IS NOT NUMERIC
                   OR IN-SEQUENCE IS NOT NUMERIC
                   OR IN-AMOUNT IS NOT NUMERIC
                   MOVE "ALL FIELDS MUST CONTAIN DIGITS"
                       TO WS-REASON
                   PERFORM 3200-INVALID-INPUT
               ELSE
                   PERFORM 3100-CHECK-KEY-ORDER
               END-IF
           END-IF.

       3100-CHECK-KEY-ORDER.
      *> Equal-width digit strings compare in numeric key order.
      *> Equality is allowed: MERGE retains duplicate records.
           MOVE CHECK-RECORD(1:16) TO WS-CURRENT-KEY
           IF WS-HAVE-PREVIOUS = "Y"
               AND WS-CURRENT-KEY < WS-PREVIOUS-KEY
               MOVE "INPUT IS NOT IN ASCENDING KEY ORDER"
                   TO WS-REASON
               PERFORM 3200-INVALID-INPUT
           ELSE
               MOVE WS-CURRENT-KEY TO WS-PREVIOUS-KEY
               MOVE "Y" TO WS-HAVE-PREVIOUS
               ADD 1 TO WS-TOTAL-COUNT
           END-IF.

       3200-INVALID-INPUT.
           DISPLAY "INVALID INPUT " FUNCTION TRIM(WS-CHECK-PATH)
               " line " WS-LINE-NO ": "
               FUNCTION TRIM(WS-REASON)
           MOVE 1 TO WS-RC
           MOVE "Y" TO WS-EOF.

       3500-CHECK-OUTPUT.
      *> Check GIVING's destination after BOTH inputs pass preflight.
      *> This explicit OPEN replaces valid-run output. CLOSE before
      *> MERGE so its automatic GIVING OPEN has a closed FD.
           OPEN OUTPUT OUTPUT-FILE
           IF WS-OUTPUT-STATUS NOT = "00"
               DISPLAY "OUTPUT OPEN failed: " WS-OUTPUT-STATUS
               MOVE 2 TO WS-RC
           ELSE
               CLOSE OUTPUT-FILE
               IF WS-OUTPUT-STATUS NOT = "00"
                   DISPLAY "OUTPUT CLOSE failed: " WS-OUTPUT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       4000-MERGE-BRANCHES.
      *> Both preflight handles are closed before implicit USING OPEN.
      *> MERGE assumes sorted inputs; it does not sort bad inputs.
           MOVE ZERO TO SORT-RETURN
           MERGE MERGE-FILE
               ON ASCENDING KEY MERGE-CUSTOMER
                   MERGE-DATE MERGE-SEQUENCE
               USING EAST-FILE WEST-FILE
               GIVING OUTPUT-FILE
           IF SORT-RETURN NOT = ZERO
               OR WS-MERGE-STATUS NOT = "00"
               OR WS-EAST-STATUS NOT = "00"
               OR WS-WEST-STATUS NOT = "00"
               OR WS-OUTPUT-STATUS NOT = "00"
               DISPLAY "MERGE FAILED: SORT-RETURN=" SORT-RETURN
               DISPLAY "  SD=" WS-MERGE-STATUS
                   " EAST=" WS-EAST-STATUS " WEST=" WS-WEST-STATUS
                   " OUTPUT=" WS-OUTPUT-STATUS
               MOVE 2 TO WS-RC
           ELSE
               DISPLAY "MERGE COMPLETE: records=" WS-TOTAL-COUNT
               DISPLAY "KEYS: CUSTOMER, DATE, SEQUENCE ASC"
               DISPLAY "OUTPUT: branches-merged.txt"
           END-IF.

       9000-CLOSE-CHECK.
           IF WS-CHECK-OPEN = "Y"
               CLOSE CHECK-FILE
               MOVE "N" TO WS-CHECK-OPEN
               IF WS-CHECK-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-CHECK-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M13P02-MERGE.
