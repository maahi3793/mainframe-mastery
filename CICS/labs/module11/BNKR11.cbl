       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKR11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Q        PIC X(4) VALUE 'BC11'.
       01  WS-RC       PIC S9(8) COMP.
       01  WS-R2       PIC S9(8) COMP.
       01  WS-LEN      PIC S9(4) COMP.
       01  WS-MSG      PIC X(64) VALUE SPACES.
       01  WS-SEND     PIC S9(4) COMP.
       01  WS-STEP     PIC X(12).
       01  WS-EVENT    PIC X(16).
       01  WS-CONTROL  PIC X(16) VALUE '0330003000000000'.
       01  WS-DECISION PIC X.
       PROCEDURE DIVISION.
           EVALUATE EIBTRNID
               WHEN 'BX11'
                   PERFORM POST-ONE
               WHEN 'BY11'
                   PERFORM TAKE-ONE
               WHEN 'BZ11'
                   PERFORM TAKE-ONE
               WHEN OTHER
                   MOVE 'CHECK TRANSACTION ROUTE' TO WS-MSG
           END-EVALUATE
           MOVE LENGTH OF WS-MSG TO WS-SEND
           EXEC CICS SEND TEXT FROM(WS-MSG)
               LENGTH(WS-SEND) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               EXEC CICS ABEND ABCODE('Q1SN') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
       POST-ONE.
           MOVE 'WRITE 03' TO WS-STEP
           MOVE WS-CONTROL TO WS-EVENT
           MOVE LENGTH OF WS-EVENT TO WS-LEN
           EXEC CICS WRITEQ TD QUEUE(WS-Q)
               FROM(WS-EVENT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM FAULT-BACKOUT
               EXIT PARAGRAPH
           END-IF
           MOVE 'W' TO WS-DECISION
           PERFORM CONFIRM-UNIT.
       TAKE-ONE.
           MOVE LENGTH OF WS-EVENT TO WS-LEN
           MOVE SPACES TO WS-EVENT
           MOVE 'READ TD' TO WS-STEP
           EXEC CICS READQ TD QUEUE(WS-Q)
               INTO(WS-EVENT) LENGTH(WS-LEN) NOSUSPEND
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(QZERO)
                   MOVE 'NO TICKET' TO WS-MSG
               WHEN DFHRESP(QBUSY)
                   MOVE 'QUEUE BUSY - CHECK OWNER' TO WS-MSG
               WHEN DFHRESP(NORMAL)
                   IF WS-LEN NOT = 16 OR WS-EVENT NOT = WS-CONTROL
                       MOVE 'HOLD - UNEXPECTED RECORD' TO WS-MSG
                       PERFORM UNDO-UNIT
                       EXIT PARAGRAPH
                   END-IF
                   IF EIBTRNID = 'BY11'
                       PERFORM UNDO-UNIT
                       MOVE 'ROLLBACK REQUESTED ' TO WS-MSG
                       MOVE WS-EVENT TO WS-MSG(20:16)
                   ELSE
                       MOVE 'R' TO WS-DECISION
                       PERFORM CONFIRM-UNIT
                   END-IF
               WHEN OTHER
                   PERFORM FAULT-BACKOUT
           END-EVALUATE.
       FAULT-BACKOUT.
           PERFORM REJECT-REQUEST
           PERFORM UNDO-UNIT.
       UNDO-UNIT.
           MOVE 'BACKOUT' TO WS-STEP
           EXEC CICS SYNCPOINT ROLLBACK
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-REQUEST
               EXEC CICS ABEND ABCODE('Q1RB') NODUMP END-EXEC
           END-IF.
       CONFIRM-UNIT.
           MOVE 'SYNCPOINT' TO WS-STEP
           EXEC CICS SYNCPOINT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   IF WS-DECISION = 'W'
                       MOVE 'TICKET COMMITTED' TO WS-MSG
                   ELSE
                       MOVE 'CONSUMED ' TO WS-MSG
                       MOVE WS-EVENT TO WS-MSG(10:16)
                   END-IF
               WHEN DFHRESP(ROLLEDBACK)
                   PERFORM REJECT-REQUEST
                   MOVE 'ROLLED BACK - VERIFY QUEUE' TO WS-MSG
               WHEN OTHER
                   PERFORM REJECT-REQUEST
                   EXEC CICS ABEND ABCODE('Q1SP') NODUMP END-EXEC
           END-EVALUATE.
       REJECT-REQUEST.
           DISPLAY 'BC11 ' WS-STEP ' RESP=' WS-RC
               ' RESP2=' WS-R2
           MOVE 'STOP - REFER BC11 TO OWNER' TO WS-MSG.
