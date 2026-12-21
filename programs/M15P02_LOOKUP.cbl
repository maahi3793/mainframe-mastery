      *> ============================================================
      *> Module 15: local file-backed account lookup boundary.
      *> This is NOT Db2, SQLCA, embedded SQL, or a database driver.
      *> Master: id5 + name20 + balance9 implied cents = 34 bytes.
      *> Requests: one five-digit account ID per physical line.
      *> Return 0 clean, 4 not found, 8 invalid data, 12 I/O/CLI.
      *> Sorted unique nonempty master, at most 100 accounts.
      *> Validate master and open requests before replacing output.
      *> Compile: cobc -x -Wall -debug M15P02_LOOKUP.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M15P02-LOOKUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCOUNT-INPUT ASSIGN TO "lookup-accounts.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-ACCOUNT-STATUS.
           SELECT REQUEST-INPUT ASSIGN TO "lookup-requests.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REQUEST-STATUS.
           SELECT LOOKUP-REPORT ASSIGN TO "lookup-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REPORT-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  ACCOUNT-INPUT
           RECORD IS VARYING FROM 1 TO 256
               DEPENDING ON WS-ACCOUNT-LENGTH.
       01  ACCOUNT-RECORD PIC X(256).
       FD  REQUEST-INPUT
           RECORD IS VARYING FROM 1 TO 256
               DEPENDING ON WS-REQUEST-LENGTH.
       01  REQUEST-RECORD PIC X(256).
       FD  LOOKUP-REPORT.
       01  REPORT-RECORD PIC X(132).
       WORKING-STORAGE SECTION.
       01  WS-ARG-COUNT BINARY-LONG.
       01  WS-ACCOUNT-LENGTH BINARY-LONG.
       01  WS-REQUEST-LENGTH BINARY-LONG.
       01  WS-ACCOUNT-STATUS PIC XX.
       01  WS-REQUEST-STATUS PIC XX.
       01  WS-REPORT-STATUS PIC XX.
       01  WS-ACCOUNT-OPEN PIC X VALUE "N".
       01  WS-REQUEST-OPEN PIC X VALUE "N".
       01  WS-REPORT-OPEN PIC X VALUE "N".
       01  WS-ACCOUNT-END PIC X VALUE "N".
       01  WS-REQUEST-END PIC X VALUE "N".
       01  WS-RC PIC 99 VALUE ZERO.
       01  WS-ACCOUNT-COUNT BINARY-LONG VALUE ZERO.
       01  WS-PREVIOUS-ID PIC 9(5) VALUE ZERO.
       01  WS-INDEX BINARY-LONG.
       01  WS-FOUND-INDEX BINARY-LONG.
       01  WS-REQUEST-ID PIC 9(5).
       01  WS-REQUEST-COUNT PIC 9(7) VALUE ZERO.
       01  WS-FOUND-COUNT PIC 9(7) VALUE ZERO.
       01  WS-NOTFOUND-COUNT PIC 9(7) VALUE ZERO.
       01  WS-INVALID-COUNT PIC 9(7) VALUE ZERO.
       01  WS-COUNT-EDIT PIC ZZZZZZ9.
       01  WS-MONEY PIC $$,$$$,$$9.99.
       01  WS-LINE PIC X(132).
       01  WS-REASON PIC X(60) VALUE SPACES.
      *> Whole-record MOVE preserves untrusted numeric bytes.
       01  WS-ACCOUNT-BUFFER PIC X(256).
       01  WS-ACCOUNT-VIEW REDEFINES WS-ACCOUNT-BUFFER.
           05 IN-ACCOUNT-ID PIC 9(5).
           05 IN-ACCOUNT-NAME PIC X(20).
           05 IN-BALANCE PIC 9(7)V99.
           05 FILLER PIC X(222).
       01  WS-ACCOUNTS.
           05 WS-ACCOUNT OCCURS 100 TIMES.
               10 TABLE-ID PIC 9(5).
               10 TABLE-NAME PIC X(20).
               10 TABLE-BALANCE PIC 9(7)V99 COMP-3.
       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M15P02_LOOKUP (no arguments)"
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF
           OPEN INPUT ACCOUNT-INPUT
           IF WS-ACCOUNT-STATUS NOT = "00"
               DISPLAY "ACCOUNT OPEN failed " WS-ACCOUNT-STATUS
               MOVE 12 TO WS-RC
           ELSE
               MOVE "Y" TO WS-ACCOUNT-OPEN
               PERFORM 1000-READ-ACCOUNT
                   UNTIL WS-ACCOUNT-END = "Y" OR WS-RC >= 8
               PERFORM 9100-CLOSE-ACCOUNTS
               IF WS-RC = ZERO AND WS-ACCOUNT-COUNT = ZERO
                   DISPLAY "ACCOUNT MASTER MUST NOT BE EMPTY"
                   MOVE 8 TO WS-RC
               END-IF
           END-IF
           IF WS-RC = ZERO
               OPEN INPUT REQUEST-INPUT
               IF WS-REQUEST-STATUS NOT = "00"
                   DISPLAY "REQUEST OPEN failed " WS-REQUEST-STATUS
                   MOVE 12 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REQUEST-OPEN
                   OPEN OUTPUT LOOKUP-REPORT
                   IF WS-REPORT-STATUS NOT = "00"
                       DISPLAY "REPORT OPEN failed " WS-REPORT-STATUS
                       MOVE 12 TO WS-RC
                   ELSE
                       MOVE "Y" TO WS-REPORT-OPEN
                       MOVE "LOCAL ACCOUNT LOOKUP REPORT"
                           TO WS-LINE
                       PERFORM 8000-WRITE-LINE
                       PERFORM 3000-READ-REQUEST
                           UNTIL WS-REQUEST-END = "Y" OR WS-RC = 12
                       IF WS-RC NOT = 12
                           PERFORM 7000-SUMMARY
                       END-IF
                   END-IF
               END-IF
           END-IF
           PERFORM 9000-CLOSE-FILES
           MOVE WS-RC TO RETURN-CODE
           GOBACK.
       1000-READ-ACCOUNT.
           READ ACCOUNT-INPUT
           EVALUATE WS-ACCOUNT-STATUS
               WHEN "00"
                   MOVE ACCOUNT-RECORD TO WS-ACCOUNT-BUFFER
                   PERFORM 2000-VALIDATE-ACCOUNT
               WHEN "04"
                   DISPLAY "ACCOUNT PHYSICAL LENGTH INVALID"
                   MOVE 8 TO WS-RC
               WHEN "10" MOVE "Y" TO WS-ACCOUNT-END
               WHEN OTHER
                   DISPLAY "ACCOUNT READ failed " WS-ACCOUNT-STATUS
                   MOVE 12 TO WS-RC
           END-EVALUATE.
       2000-VALIDATE-ACCOUNT.
           MOVE SPACES TO WS-REASON
           EVALUATE TRUE
               WHEN WS-ACCOUNT-LENGTH NOT = 34
                   MOVE "ACCOUNT MUST HAVE 34 CHARACTERS"
                       TO WS-REASON
               WHEN IN-ACCOUNT-ID IS NOT NUMERIC
                   MOVE "ACCOUNT ID MUST BE NUMERIC" TO WS-REASON
               WHEN IN-ACCOUNT-ID = ZERO
                   MOVE "ACCOUNT ID MUST BE POSITIVE" TO WS-REASON
               WHEN IN-BALANCE IS NOT NUMERIC
                   MOVE "ACCOUNT BALANCE MUST BE DIGITS" TO WS-REASON
               WHEN IN-ACCOUNT-NAME = SPACES
                   MOVE "ACCOUNT NAME MUST NOT BE BLANK" TO WS-REASON
               WHEN WS-ACCOUNT-COUNT >= 100
                   MOVE "ACCOUNT TABLE LIMIT IS 100" TO WS-REASON
               WHEN IN-ACCOUNT-ID <= WS-PREVIOUS-ID
                   MOVE "ACCOUNT IDS MUST INCREASE UNIQUELY"
                       TO WS-REASON
           END-EVALUATE
           IF WS-REASON NOT = SPACES
               DISPLAY FUNCTION TRIM(WS-REASON)
               MOVE 8 TO WS-RC
           ELSE
               ADD 1 TO WS-ACCOUNT-COUNT
               MOVE IN-ACCOUNT-ID TO TABLE-ID(WS-ACCOUNT-COUNT)
               MOVE IN-ACCOUNT-NAME TO TABLE-NAME(WS-ACCOUNT-COUNT)
               MOVE IN-BALANCE TO TABLE-BALANCE(WS-ACCOUNT-COUNT)
               MOVE IN-ACCOUNT-ID TO WS-PREVIOUS-ID
           END-IF.
       3000-READ-REQUEST.
           READ REQUEST-INPUT
           EVALUATE WS-REQUEST-STATUS
               WHEN "00"
                   ADD 1 TO WS-REQUEST-COUNT
                   IF WS-REQUEST-LENGTH = 5
                       AND REQUEST-RECORD(1:5) IS NUMERIC
                       MOVE REQUEST-RECORD(1:5) TO WS-REQUEST-ID
                       PERFORM 4000-LOOKUP
                   ELSE
                       PERFORM 5000-INVALID-REQUEST
                   END-IF
               WHEN "04"
                   ADD 1 TO WS-REQUEST-COUNT
                   PERFORM 5000-INVALID-REQUEST
               WHEN "10" MOVE "Y" TO WS-REQUEST-END
               WHEN OTHER
                   DISPLAY "REQUEST READ failed " WS-REQUEST-STATUS
                   MOVE 12 TO WS-RC
           END-EVALUATE.
       4000-LOOKUP.
           MOVE ZERO TO WS-FOUND-INDEX
           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > WS-ACCOUNT-COUNT
                   OR WS-FOUND-INDEX NOT = ZERO
               IF TABLE-ID(WS-INDEX) = WS-REQUEST-ID
                   MOVE WS-INDEX TO WS-FOUND-INDEX
               END-IF
           END-PERFORM
           MOVE SPACES TO WS-LINE
           IF WS-FOUND-INDEX = ZERO
               ADD 1 TO WS-NOTFOUND-COUNT
               IF WS-RC < 4 MOVE 4 TO WS-RC END-IF
               STRING "REQUEST " WS-REQUEST-ID " STATUS NOT-FOUND"
                   INTO WS-LINE
               END-STRING
           ELSE
               ADD 1 TO WS-FOUND-COUNT
               MOVE TABLE-BALANCE(WS-FOUND-INDEX) TO WS-MONEY
               STRING "REQUEST " WS-REQUEST-ID
                   " STATUS FOUND BALANCE " WS-MONEY INTO WS-LINE
               END-STRING
           END-IF
           PERFORM 8000-WRITE-LINE.
       5000-INVALID-REQUEST.
           ADD 1 TO WS-INVALID-COUNT
           IF WS-RC < 8 MOVE 8 TO WS-RC END-IF
           MOVE SPACES TO WS-LINE
           STRING "REQUEST LINE " WS-REQUEST-COUNT
               " STATUS INVALID | "
               FUNCTION TRIM(REQUEST-RECORD TRAILING) INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE.
       7000-SUMMARY.
           MOVE WS-REQUEST-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "REQUESTS: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-FOUND-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "FOUND: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-NOTFOUND-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "NOT FOUND: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-INVALID-COUNT TO WS-COUNT-EDIT
           MOVE SPACES TO WS-LINE
           STRING "INVALID: " WS-COUNT-EDIT INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE SPACES TO WS-LINE
           STRING "RETURN CODE: " WS-RC INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           DISPLAY "LOOKUP COMPLETE: REQUESTS=" WS-REQUEST-COUNT
               " FOUND=" WS-FOUND-COUNT
               " NOT-FOUND=" WS-NOTFOUND-COUNT
               " INVALID=" WS-INVALID-COUNT.
       8000-WRITE-LINE.
           IF WS-RC NOT = 12
               MOVE WS-LINE TO REPORT-RECORD
               WRITE REPORT-RECORD
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed " WS-REPORT-STATUS
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.
       9000-CLOSE-FILES.
           PERFORM 9100-CLOSE-ACCOUNTS
           IF WS-REQUEST-OPEN = "Y"
               CLOSE REQUEST-INPUT
               IF WS-REQUEST-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF
           IF WS-REPORT-OPEN = "Y"
               CLOSE LOOKUP-REPORT
               IF WS-REPORT-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.
       9100-CLOSE-ACCOUNTS.
           IF WS-ACCOUNT-OPEN = "Y"
               CLOSE ACCOUNT-INPUT
               MOVE "N" TO WS-ACCOUNT-OPEN
               IF WS-ACCOUNT-STATUS NOT = "00"
                   MOVE 12 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M15P02-LOOKUP.
