       IDENTIFICATION DIVISION.
       PROGRAM-ID. DB07L03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01 HV-INPUT-COUNT PIC S9(9) COMP-5.
       01 HV-SEEN-COUNT PIC S9(9) COMP-5.
       01 HV-ACCEPT-COUNT PIC S9(9) COMP-5.
       01 HV-REJECT-COUNT PIC S9(9) COMP-5.
       01 OUT-INPUT PIC Z(9)9.
       01 OUT-SEEN PIC Z(9)9.
       01 OUT-ACCEPT PIC Z(9)9.
       01 OUT-REJECT PIC Z(9)9.
       PROCEDURE DIVISION.
       MAIN.
           EXEC SQL
               SELECT COUNT(*), COUNT(O.SOURCE_LINE),
                      COUNT(CASE WHEN O.STATUS = 'A' THEN 1 END),
                      COUNT(CASE WHEN O.STATUS = 'R' THEN 1 END)
                   INTO :HV-INPUT-COUNT, :HV-SEEN-COUNT,
                        :HV-ACCEPT-COUNT, :HV-REJECT-COUNT
               FROM BANK_TXN T
               LEFT JOIN BANK_OUTCOME O
                   ON O.SOURCE_LINE = T.SOURCE_LINE
           END-EXEC
           MOVE 0 TO RETURN-CODE
           IF SQLCODE NOT = 0
               DISPLAY 'CONTROL SQLCODE|' SQLCODE
               MOVE 8 TO RETURN-CODE
               GOBACK
           END-IF
           MOVE HV-INPUT-COUNT TO OUT-INPUT
           MOVE HV-SEEN-COUNT TO OUT-SEEN
           MOVE HV-ACCEPT-COUNT TO OUT-ACCEPT
           MOVE HV-REJECT-COUNT TO OUT-REJECT
           DISPLAY 'CONTROL|' FUNCTION TRIM(OUT-INPUT) '|'
               FUNCTION TRIM(OUT-SEEN) '|'
               FUNCTION TRIM(OUT-ACCEPT) '|'
               FUNCTION TRIM(OUT-REJECT)
           EVALUATE TRUE
               WHEN HV-INPUT-COUNT = 0
                   DISPLAY 'NO INPUT'
                   MOVE 4 TO RETURN-CODE
               WHEN HV-SEEN-COUNT NOT = HV-INPUT-COUNT
               WHEN HV-ACCEPT-COUNT + HV-REJECT-COUNT
                    NOT = HV-INPUT-COUNT
                   DISPLAY 'CHECK OUTCOMES'
                   MOVE 8 TO RETURN-CODE
               WHEN HV-REJECT-COUNT > 0
                   DISPLAY 'HOLD'
                   MOVE 4 TO RETURN-CODE
               WHEN OTHER
                   DISPLAY 'CANDIDATE'
           END-EVALUATE
           GOBACK.
       END PROGRAM DB07L03.
