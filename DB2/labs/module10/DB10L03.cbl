       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB10L03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 HV-TXN-ID PIC X(8).
       01 HV-LINE PIC S9(9) COMP-5.
       01 HV-OP PIC X.
       01 HV-STATUS PIC X.
       01 HV-REASON PIC X(80).
       01 HV-REASON-IND PIC S9(4) COMP-5.
       01 PROBE-CODE PIC S9(9) COMP-5.
       01 PROBE-STATE PIC X(5).
       01 OUT-PROBE-CODE PIC +9(5).
       01 OUT-CODE PIC +9(5).
       01 OUT-LINE PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO RETURN-CODE
           MOVE '00000008' TO HV-TXN-ID
           EXEC SQL
               SELECT SOURCE_LINE
                 INTO :HV-LINE
                 FROM BANK_TXN
                WHERE TXN_ID = :HV-TXN-ID
           END-EXEC
           MOVE SQLCODE TO PROBE-CODE
           MOVE SQLSTATE TO PROBE-STATE
           MOVE PROBE-CODE TO OUT-PROBE-CODE
           IF PROBE-CODE NOT = -811 OR PROBE-STATE NOT = '21000'
               DISPLAY 'UNEXPECTED|SINGLETON|' HV-TXN-ID '|'
                   OUT-PROBE-CODE '|' PROBE-STATE
               MOVE 8 TO RETURN-CODE
               GOBACK
           END-IF
           MOVE 8 TO HV-LINE
           PERFORM READ-EVIDENCE
           IF RETURN-CODE = 0
               MOVE 9 TO HV-LINE
               PERFORM READ-EVIDENCE
           END-IF
           DISPLAY 'SINGLETON|' HV-TXN-ID '|' OUT-PROBE-CODE
               '|' PROBE-STATE
           GOBACK.
       READ-EVIDENCE.
           EXEC SQL
               SELECT T.OPERATION, O.STATUS, O.REASON
                 INTO :HV-OP, :HV-STATUS, :HV-REASON :HV-REASON-IND
                 FROM BANK_TXN AS T
                 JOIN BANK_OUTCOME AS O ON O.SOURCE_LINE = T.SOURCE_LINE
                WHERE T.TXN_ID = :HV-TXN-ID
                  AND T.SOURCE_LINE = :HV-LINE
           END-EXEC
           MOVE HV-LINE TO OUT-LINE
           IF SQLCODE = 0 AND SQLSTATE = '00000'
              AND SQLWARN0 = SPACE AND HV-REASON-IND = 0
              AND HV-STATUS = 'R'
               DISPLAY 'MATCH|' OUT-LINE '|' HV-OP '|' HV-STATUS
                   '|' FUNCTION TRIM(HV-REASON TRAILING)
           ELSE
               MOVE SQLCODE TO OUT-CODE
               DISPLAY 'UNEXPECTED|EVIDENCE|' OUT-LINE '|'
                   OUT-CODE '|' SQLSTATE '|' SQLWARN0
               MOVE 8 TO RETURN-CODE
           END-IF.
       END PROGRAM DB10L03.
