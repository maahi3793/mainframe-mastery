       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB07L02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 HV-SOURCE-LINE PIC S9(9) COMP-5.
       01 HV-AMOUNT PIC S9(7)V99 COMP-3.
       01 HV-AMOUNT-IND PIC S9(4) COMP-5.
       01 OUT-LINE PIC 99.
       01 OUT-AMOUNT PIC 9(7).99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 7 TO HV-SOURCE-LINE
           PERFORM READ-AMOUNT
           IF RETURN-CODE = 0
               MOVE 12 TO HV-SOURCE-LINE
               PERFORM READ-AMOUNT
           END-IF
           GOBACK.
       READ-AMOUNT.
           MOVE -1.00 TO HV-AMOUNT
           MOVE 0 TO HV-AMOUNT-IND
           EXEC SQL
               SELECT AMOUNT
                   INTO :HV-AMOUNT :HV-AMOUNT-IND
               FROM BANK_TXN
               WHERE SOURCE_LINE = :HV-SOURCE-LINE
           END-EXEC
           MOVE 0 TO RETURN-CODE
           MOVE HV-SOURCE-LINE TO OUT-LINE
           EVALUATE TRUE
               WHEN SQLCODE NOT = 0
                   DISPLAY 'AMOUNT SQLCODE|' OUT-LINE '|' SQLCODE
                   MOVE 8 TO RETURN-CODE
               WHEN HV-AMOUNT-IND = -1
                   DISPLAY 'AMOUNT|' OUT-LINE '|NULL'
               WHEN HV-AMOUNT-IND = 0
                   MOVE HV-AMOUNT TO OUT-AMOUNT
                   DISPLAY 'AMOUNT|' OUT-LINE '|' OUT-AMOUNT
               WHEN OTHER
                   DISPLAY 'AMOUNT INDICATOR|' OUT-LINE '|'
                       HV-AMOUNT-IND
                   MOVE 8 TO RETURN-CODE
           END-EVALUATE.
       END PROGRAM DB07L02.
