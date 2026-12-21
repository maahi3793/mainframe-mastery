       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB07L01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 HV-ACCOUNT-ID PIC X(5).
       01 HV-ACCOUNT-NAME PIC X(20).
       01 HV-OPENING-BAL PIC S9(7)V99 COMP-3.
       01 OUT-BALANCE PIC 9(7).99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE '10001' TO HV-ACCOUNT-ID
           PERFORM READ-ACCOUNT
           IF RETURN-CODE = 0
               MOVE '99999' TO HV-ACCOUNT-ID
               PERFORM READ-ACCOUNT
           END-IF
           GOBACK.
       READ-ACCOUNT.
           EXEC SQL
               SELECT ACCOUNT_NAME, OPENING_BALANCE
                   INTO :HV-ACCOUNT-NAME, :HV-OPENING-BAL
               FROM BANK_ACCOUNT
               WHERE ACCOUNT_ID = :HV-ACCOUNT-ID
           END-EXEC
           MOVE 0 TO RETURN-CODE
           EVALUATE SQLCODE
               WHEN 0
                   MOVE HV-OPENING-BAL TO OUT-BALANCE
                   DISPLAY 'ACCOUNT|' HV-ACCOUNT-ID '|'
                       FUNCTION TRIM(HV-ACCOUNT-NAME TRAILING)
                       '|' OUT-BALANCE
               WHEN +100
                   DISPLAY 'NO ACCOUNT|' HV-ACCOUNT-ID
               WHEN OTHER
                   DISPLAY 'ACCOUNT SQLCODE|' SQLCODE
                   MOVE 8 TO RETURN-CODE
           END-EVALUATE.
       END PROGRAM DB07L01.
