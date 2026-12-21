       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB10L01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 HV-ACCOUNT PIC X(5).
       01 HV-BALANCE PIC S9(7)V99 COMP-3.
       01 SAVED-CODE PIC S9(9) COMP-5.
       01 SAVED-STATE PIC X(5).
       01 SAVED-WARN PIC X.
       01 OUT-CODE PIC +9(5).
       01 OUT-BALANCE PIC 9(7).99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO RETURN-CODE
           MOVE '30003' TO HV-ACCOUNT
           PERFORM READ-BALANCE
           IF RETURN-CODE = 0
               MOVE '99999' TO HV-ACCOUNT
               PERFORM READ-BALANCE
           END-IF
           GOBACK.
       READ-BALANCE.
           EXEC SQL
               SELECT OPENING_BALANCE
                 INTO :HV-BALANCE
                 FROM BANK_ACCOUNT
                WHERE ACCOUNT_ID = :HV-ACCOUNT
           END-EXEC
           MOVE SQLCODE TO SAVED-CODE
           MOVE SQLSTATE TO SAVED-STATE
           MOVE SQLWARN0 TO SAVED-WARN
           MOVE SAVED-CODE TO OUT-CODE
           EVALUATE TRUE
               WHEN SAVED-CODE = 0 AND SAVED-STATE = '00000'
                    AND SAVED-WARN = SPACE
                   MOVE HV-BALANCE TO OUT-BALANCE
                   DISPLAY 'SELECT|' HV-ACCOUNT '|' OUT-CODE '|'
                       SAVED-STATE '|' OUT-BALANCE
               WHEN SAVED-CODE = 100 AND SAVED-STATE = '02000'
                   DISPLAY 'SELECT|' HV-ACCOUNT '|' OUT-CODE '|'
                       SAVED-STATE '|NO-ROW'
               WHEN OTHER
                   DISPLAY 'UNEXPECTED|' HV-ACCOUNT '|' OUT-CODE '|'
                       SAVED-STATE '|' SAVED-WARN
                   MOVE 8 TO RETURN-CODE
           END-EVALUATE.
       END PROGRAM DB10L01.
