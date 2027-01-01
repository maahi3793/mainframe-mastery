       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY BKACCT.
       01 WS-RC         PIC S9(8) COMP.
       01 WS-R2         PIC S9(8) COMP.
       01 WS-SIZE       PIC S9(4) COMP.
       01 WS-SEQUENCE   PIC 9 VALUE 1.
       01 WS-CONTROL.
          05 FILLER PIC X(14) VALUE '10001000100000'.
          05 FILLER PIC X(14) VALUE '20002000050000'.
          05 FILLER PIC X(14) VALUE '30003000000000'.
       01 WS-CHECKS REDEFINES WS-CONTROL.
          05 WS-PAIR OCCURS 3 TIMES.
             10 WS-ID   PIC X(5).
             10 WS-OPEN PIC 9(7)V99.
       01 WS-RC-TEXT    PIC 9(8).
       01 WS-R2-TEXT    PIC 9(8).
       01 WS-PANEL.
          05 FILLER    PIC X(10) VALUE 'BQ15 TASK '.
          05 WS-TASK   PIC 9(7).
          05 FILLER    PIC X VALUE SPACE.
          05 WS-RESULT PIC X(24) VALUE 'CONTROL PASSED'.
       PROCEDURE DIVISION.
           MOVE EIBTASKN TO WS-TASK
           PERFORM UNTIL WS-SEQUENCE > 3
               PERFORM CHECK-ONE
               IF WS-RESULT NOT = 'CONTROL PASSED'
                   EXIT PERFORM
               END-IF
               ADD 1 TO WS-SEQUENCE
           END-PERFORM
           MOVE LENGTH OF WS-PANEL TO WS-SIZE
           EXEC CICS SEND TEXT FROM(WS-PANEL)
               LENGTH(WS-SIZE) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM EDIT-RESPONSE
               DISPLAY 'BNKQ15 TASK=' WS-TASK ' SEND RC='
                   WS-RC-TEXT ' R2=' WS-R2-TEXT
               EXEC CICS ABEND ABCODE('Q5SN') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
       CHECK-ONE.
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READ FILE('BQACCT')
               RIDFLD(WS-ID(WS-SEQUENCE)) KEYLENGTH(5)
               INTO(WS-ACCOUNT) LENGTH(WS-SIZE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   EVALUATE TRUE
                       WHEN WS-SIZE NOT = 34
                       WHEN BANK-ID NOT = WS-ID(WS-SEQUENCE)
                       WHEN BANK-AMOUNT IS NOT NUMERIC
                           MOVE 'FORMAT' TO WS-RESULT
                       WHEN BANK-AMOUNT NOT = WS-OPEN(WS-SEQUENCE)
                           MOVE 'AMOUNT' TO WS-RESULT
                   END-EVALUATE
               WHEN DFHRESP(NOTAUTH)
                   MOVE 'DENIED' TO WS-RESULT
               WHEN DFHRESP(NOTFND)
                   MOVE 'ABSENT' TO WS-RESULT
               WHEN OTHER
                   MOVE 'SERVICE' TO WS-RESULT
           END-EVALUATE
           IF WS-RESULT NOT = 'CONTROL PASSED'
               PERFORM EDIT-RESPONSE
               DISPLAY 'BNKQ15 TASK=' WS-TASK ' READ N=' WS-SEQUENCE
                   ' RC=' WS-RC-TEXT ' R2=' WS-R2-TEXT
                   ' CLASS=' WS-RESULT
               MOVE 'CONTROL UNAVAILABLE' TO WS-RESULT
           END-IF.
       EDIT-RESPONSE.
           MOVE WS-RC TO WS-RC-TEXT
           MOVE WS-R2 TO WS-R2-TEXT.
