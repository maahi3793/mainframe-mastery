       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB09L01.
      *PRINT THE THREE ORIGINAL OPENING ACCOUNT ROWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01  WS-END                   PIC X VALUE 'N'.
       01  WS-FAILED                PIC X VALUE 'N'.
       01  WS-PHASE                 PIC X(5).
       01  OUT-SQLCODE              PIC +9(10).
       01  HV-ACCOUNT               PIC X(5).
       01  HV-NAME                  PIC X(20).
       01  HV-BALANCE               PIC S9(7)V99 COMP-3.
       01  OUT-BALANCE              PIC -(7)9.99.
       01  OUT-COUNT                PIC 9(5) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN.
           EXEC SQL
               DECLARE ACCOUNT_ROWS CURSOR FOR
                   SELECT ACCOUNT_ID, ACCOUNT_NAME, OPENING_BALANCE
                   FROM BANK_ACCOUNT
                   ORDER BY ACCOUNT_ID
           END-EXEC
           MOVE 'OPEN' TO WS-PHASE
           EXEC SQL OPEN ACCOUNT_ROWS END-EXEC
           IF SQLCODE = ZERO AND SQLWARN0 = SPACE
               DISPLAY 'ACCOUNT_ID|ACCOUNT_NAME|OPENING_BALANCE'
               PERFORM UNTIL WS-END = 'Y' OR WS-FAILED = 'Y'
                   PERFORM READ-ROW
               END-PERFORM
               PERFORM CLOSE-CURSOR
           ELSE
               PERFORM REPORT-SQL-ERROR
           END-IF
           IF WS-FAILED = 'Y'
               MOVE 12 TO RETURN-CODE
           ELSE
               PERFORM WRITE-SUMMARY
               MOVE ZERO TO RETURN-CODE
           END-IF
           GOBACK.
       READ-ROW.
           MOVE 'FETCH' TO WS-PHASE
           EXEC SQL
               FETCH ACCOUNT_ROWS
                   INTO :HV-ACCOUNT, :HV-NAME, :HV-BALANCE
           END-EXEC
           EVALUATE TRUE
               WHEN SQLCODE = 100
                   MOVE 'Y' TO WS-END
               WHEN SQLCODE = ZERO AND SQLWARN0 = SPACE
                   PERFORM PROCESS-ROW
               WHEN OTHER
                   PERFORM REPORT-SQL-ERROR
           END-EVALUATE.
       PROCESS-ROW.
           ADD 1 TO OUT-COUNT
           MOVE HV-BALANCE TO OUT-BALANCE
           DISPLAY HV-ACCOUNT '|' FUNCTION TRIM(HV-NAME)
               '|' FUNCTION TRIM(OUT-BALANCE).
       WRITE-SUMMARY.
           DISPLAY 'END|' OUT-COUNT.
       CLOSE-CURSOR.
           MOVE 'CLOSE' TO WS-PHASE
           EXEC SQL CLOSE ACCOUNT_ROWS END-EXEC
           IF SQLCODE NOT = ZERO OR SQLWARN0 NOT = SPACE
               PERFORM REPORT-SQL-ERROR
           END-IF.
       REPORT-SQL-ERROR.
           MOVE SQLCODE TO OUT-SQLCODE
           DISPLAY 'SQL-ERROR|' FUNCTION TRIM(WS-PHASE)
               '|' OUT-SQLCODE '|' SQLSTATE '|' SQLWARN0
           MOVE 'Y' TO WS-FAILED.
       END PROGRAM DB09L01.
