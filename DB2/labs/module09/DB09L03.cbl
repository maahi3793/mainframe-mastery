       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB09L03.
      *SCAN HELD INPUT AND RECONCILE ACCEPTED CONTROLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01  WS-END                   PIC X VALUE 'N'.
       01  WS-FAILED                PIC X VALUE 'N'.
       01  WS-PHASE                 PIC X(5).
       01  OUT-SQLCODE              PIC +9(10).
       01  HV-SOURCE-LINE           PIC S9(9) COMP-5.
       01  HV-OPERATION             PIC X.
       01  HV-STATUS                PIC X.
       01  HV-AMOUNT                PIC S9(7)V99 COMP-3.
       01  HV-AMOUNT-IND            PIC S9(4) COMP-5.
       01  WS-ROWS                  PIC 9(5) VALUE ZERO.
       01  WS-ACCEPTED              PIC 9(5) VALUE ZERO.
       01  WS-REJECTED              PIC 9(5) VALUE ZERO.
       01  WS-DEPOSITS              PIC S9(11)V99 COMP-3 VALUE ZERO.
       01  WS-WITHDRAWALS           PIC S9(11)V99 COMP-3 VALUE ZERO.
       01  WS-TRANSFERS             PIC S9(11)V99 COMP-3 VALUE ZERO.
       01  WS-NET                   PIC S9(11)V99 COMP-3.
       01  OUT-LINE                 PIC 9(7).
       01  OUT-DEPOSITS             PIC -(11)9.99.
       01  OUT-WITHDRAWALS          PIC -(11)9.99.
       01  OUT-TRANSFERS            PIC -(11)9.99.
       01  OUT-NET                  PIC -(11)9.99.
       PROCEDURE DIVISION.
       MAIN.
           EXEC SQL
               DECLARE CONTROL_ROWS CURSOR FOR
                   SELECT T.SOURCE_LINE, T.OPERATION,
                          COALESCE(O.STATUS, '?'), T.AMOUNT
                   FROM BANK_TXN AS T
                   LEFT OUTER JOIN BANK_OUTCOME AS O
                       ON O.SOURCE_LINE = T.SOURCE_LINE
                   ORDER BY T.SOURCE_LINE
           END-EXEC
           MOVE 'OPEN' TO WS-PHASE
           EXEC SQL OPEN CONTROL_ROWS END-EXEC
           IF SQLCODE = ZERO AND SQLWARN0 = SPACE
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
               FETCH CONTROL_ROWS
                   INTO :HV-SOURCE-LINE, :HV-OPERATION, :HV-STATUS,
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
           ADD 1 TO WS-ROWS
           EVALUATE HV-STATUS
               WHEN 'A'
                   PERFORM ADD-ACCEPTED
               WHEN 'R'
                   IF HV-AMOUNT-IND = ZERO OR HV-AMOUNT-IND = -1
                       ADD 1 TO WS-REJECTED
                   ELSE
                       PERFORM REPORT-BAD-ROW
                   END-IF
               WHEN OTHER
                   PERFORM REPORT-BAD-ROW
           END-EVALUATE.
       ADD-ACCEPTED.
           IF HV-AMOUNT-IND NOT = ZERO
               PERFORM REPORT-BAD-ROW
               EXIT PARAGRAPH
           END-IF
           IF HV-AMOUNT <= ZERO
               PERFORM REPORT-BAD-ROW
               EXIT PARAGRAPH
           END-IF
           EVALUATE HV-OPERATION
               WHEN 'D'
                   ADD HV-AMOUNT TO WS-DEPOSITS
               WHEN 'W'
                   ADD HV-AMOUNT TO WS-WITHDRAWALS
               WHEN 'T'
                   ADD HV-AMOUNT TO WS-TRANSFERS
               WHEN OTHER
                   PERFORM REPORT-BAD-ROW
                   EXIT PARAGRAPH
           END-EVALUATE
           ADD 1 TO WS-ACCEPTED.
       REPORT-BAD-ROW.
           MOVE HV-SOURCE-LINE TO OUT-LINE
           DISPLAY 'DATA-ERROR|' OUT-LINE '|' HV-STATUS
               '|' HV-OPERATION
           MOVE 'Y' TO WS-FAILED.
       WRITE-SUMMARY.
           COMPUTE WS-NET = WS-DEPOSITS - WS-WITHDRAWALS
           MOVE WS-DEPOSITS TO OUT-DEPOSITS
           MOVE WS-WITHDRAWALS TO OUT-WITHDRAWALS
           MOVE WS-TRANSFERS TO OUT-TRANSFERS
           MOVE WS-NET TO OUT-NET
           DISPLAY 'READ|ACCEPTED|REJECTED|DEPOSITS|WITHDRAWALS|'
               'TRANSFERS|NET'
           DISPLAY WS-ROWS '|' WS-ACCEPTED '|' WS-REJECTED
               '|' FUNCTION TRIM(OUT-DEPOSITS)
               '|' FUNCTION TRIM(OUT-WITHDRAWALS)
               '|' FUNCTION TRIM(OUT-TRANSFERS)
               '|' FUNCTION TRIM(OUT-NET).
       CLOSE-CURSOR.
           MOVE 'CLOSE' TO WS-PHASE
           EXEC SQL CLOSE CONTROL_ROWS END-EXEC
           IF SQLCODE NOT = ZERO OR SQLWARN0 NOT = SPACE
               PERFORM REPORT-SQL-ERROR
           END-IF.
       REPORT-SQL-ERROR.
           MOVE SQLCODE TO OUT-SQLCODE
           DISPLAY 'SQL-ERROR|' FUNCTION TRIM(WS-PHASE)
               '|' OUT-SQLCODE '|' SQLSTATE '|' SQLWARN0
           MOVE 'Y' TO WS-FAILED.
       END PROGRAM DB09L03.
