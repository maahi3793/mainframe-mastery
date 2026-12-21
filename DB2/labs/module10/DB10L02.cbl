       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB10L02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 HV-LINE PIC S9(9) COMP-5.
       01 HV-AMOUNT PIC S9(7)V99 COMP-3.
       01 HV-IND PIC S9(4) COMP-5.
       01 FIRST-CODE PIC S9(9) COMP-5.
       01 FIRST-STATE PIC X(5).
       01 OUT-FIRST PIC +9(5).
       01 OUT-SECOND PIC +9(5).
       01 OUT-LINE PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO RETURN-CODE
           MOVE 12 TO HV-LINE OUT-LINE
           MOVE 91.25 TO HV-AMOUNT
           EXEC SQL
               SELECT AMOUNT
                 INTO :HV-AMOUNT
                 FROM BANK_TXN
                WHERE SOURCE_LINE = :HV-LINE
           END-EXEC
           MOVE SQLCODE TO FIRST-CODE
           MOVE SQLSTATE TO FIRST-STATE
           MOVE FIRST-CODE TO OUT-FIRST
           IF FIRST-CODE NOT = -305 OR FIRST-STATE NOT = '22002'
               DISPLAY 'UNEXPECTED|WITHOUT-IND|' OUT-FIRST '|'
                   FIRST-STATE
               MOVE 8 TO RETURN-CODE
               GOBACK
           END-IF
           MOVE 0 TO HV-IND
           EXEC SQL
               SELECT AMOUNT
                 INTO :HV-AMOUNT :HV-IND
                 FROM BANK_TXN
                WHERE SOURCE_LINE = :HV-LINE
           END-EXEC
           MOVE SQLCODE TO OUT-SECOND
           DISPLAY 'WITHOUT-IND|' OUT-LINE '|' OUT-FIRST '|'
               FIRST-STATE
           IF SQLCODE = 0 AND SQLSTATE = '00000'
              AND SQLWARN0 = SPACE AND HV-IND = -1
               DISPLAY 'WITH-IND|' OUT-LINE '|' OUT-SECOND '|'
                   SQLSTATE '|-1|NULL'
           ELSE
               DISPLAY 'UNEXPECTED|WITH-IND|' OUT-SECOND '|'
                   SQLSTATE '|' SQLWARN0 '|' HV-IND
               MOVE 8 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM DB10L02.
