       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB09L02.
      *PRESERVE RAW SOURCE IDENTITY AND NULL AMOUNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01  WS-END                   PIC X VALUE 'N'.
       01  WS-FAILED                PIC X VALUE 'N'.
       01  WS-PHASE                 PIC X(5).
       01  OUT-SQLCODE              PIC +9(10).
       01  HV-SOURCE-LINE           PIC S9(9) COMP-5.
       01  HV-TXN-ID                PIC X(8).
       01  HV-AMOUNT                PIC S9(7)V99 COMP-3.
       01  HV-AMOUNT-IND            PIC S9(4) COMP-5.
       01  OUT-SOURCE-LINE          PIC 9(7).
       01  OUT-AMOUNT               PIC -(7)9.99.
       01  OUT-ROWS                 PIC 9(5) VALUE ZERO.
       01  OUT-NULLS                PIC 9(5) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN.
           EXEC SQL
               DECLARE INPUT_SAMPLES CURSOR FOR
                   SELECT SOURCE_LINE, TXN_ID, AMOUNT
                   FROM BANK_TXN
                   WHERE SOURCE_LINE IN (7, 8, 9, 12)
                   ORDER BY SOURCE_LINE
           END-EXEC
           MOVE 'OPEN' TO WS-PHASE
           EXEC SQL OPEN INPUT_SAMPLES END-EXEC
           IF SQLCODE = ZERO AND SQLWARN0 = SPACE
               DISPLAY 'SOURCE_LINE|TXN_ID|AMOUNT'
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
               FETCH INPUT_SAMPLES
                   INTO :HV-SOURCE-LINE, :HV-TXN-ID,
                        :HV-AMOUNT :HV-AMOUNT-IND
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
           MOVE HV-SOURCE-LINE TO OUT-SOURCE-LINE
           EVALUATE HV-AMOUNT-IND
               WHEN -1
                   ADD 1 TO OUT-NULLS
                   ADD 1 TO OUT-ROWS
                   DISPLAY OUT-SOURCE-LINE '|' HV-TXN-ID '|NULL'
               WHEN ZERO
                   ADD 1 TO OUT-ROWS
                   MOVE HV-AMOUNT TO OUT-AMOUNT
                   DISPLAY OUT-SOURCE-LINE '|' HV-TXN-ID '|'
                       FUNCTION TRIM(OUT-AMOUNT)
               WHEN OTHER
                   DISPLAY 'INVALID-INDICATOR|' OUT-SOURCE-LINE
                   MOVE 'Y' TO WS-FAILED
           END-EVALUATE.
       WRITE-SUMMARY.
           DISPLAY 'END|' OUT-ROWS '|' OUT-NULLS.
       CLOSE-CURSOR.
           MOVE 'CLOSE' TO WS-PHASE
           EXEC SQL CLOSE INPUT_SAMPLES END-EXEC
           IF SQLCODE NOT = ZERO OR SQLWARN0 NOT = SPACE
               PERFORM REPORT-SQL-ERROR
           END-IF.
       REPORT-SQL-ERROR.
           MOVE SQLCODE TO OUT-SQLCODE
           DISPLAY 'SQL-ERROR|' FUNCTION TRIM(WS-PHASE)
               '|' OUT-SQLCODE '|' SQLSTATE '|' SQLWARN0
           MOVE 'Y' TO WS-FAILED.
       END PROGRAM DB09L02.
