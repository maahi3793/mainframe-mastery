       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKD11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Q        PIC X(4) VALUE 'BD11'.
       01  WS-RC       PIC S9(8) COMP.
       01  WS-R2       PIC S9(8) COMP.
       01  WS-LEN      PIC S9(4) COMP.
       01  WS-MSG      PIC X(64) VALUE SPACES.
       01  WS-SEND     PIC S9(4) COMP.
       01  WS-STEP     PIC X(12).
       01  WS-EVENT    PIC X(16).
       PROCEDURE DIVISION.
           EVALUATE EIBTRNID
               WHEN 'BW11'
                   PERFORM LOAD-PAIR
               WHEN 'BR11'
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
       LOAD-PAIR.
           MOVE 'WRITE 01' TO WS-STEP
           MOVE '0110001000100000' TO WS-EVENT
           MOVE LENGTH OF WS-EVENT TO WS-LEN
           EXEC CICS WRITEQ TD QUEUE(WS-Q)
               FROM(WS-EVENT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-REQUEST
               EXIT PARAGRAPH
           END-IF
           MOVE 'WRITE 02' TO WS-STEP
           MOVE '0220002000050000' TO WS-EVENT
           MOVE LENGTH OF WS-EVENT TO WS-LEN
           EXEC CICS WRITEQ TD QUEUE(WS-Q)
               FROM(WS-EVENT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-REQUEST
               EXIT PARAGRAPH
           END-IF
           MOVE 'TWO TICKETS WRITTEN' TO WS-MSG.
       TAKE-ONE.
           MOVE LENGTH OF WS-EVENT TO WS-LEN
           MOVE SPACES TO WS-EVENT
           MOVE 'READ TD' TO WS-STEP
           EXEC CICS READQ TD QUEUE(WS-Q)
               INTO(WS-EVENT) LENGTH(WS-LEN) NOSUSPEND
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   IF WS-LEN = 16 AND WS-EVENT IS NUMERIC
                       MOVE WS-EVENT TO WS-MSG
                   ELSE
                       MOVE 'HOLD - CHECK CONSUMED ROW' TO WS-MSG
                   END-IF
               WHEN DFHRESP(QZERO)
                   MOVE 'NO TICKET' TO WS-MSG
               WHEN DFHRESP(QBUSY)
                   MOVE 'QUEUE BUSY - CHECK OWNER' TO WS-MSG
               WHEN OTHER
                   PERFORM REJECT-REQUEST
           END-EVALUATE.
       REJECT-REQUEST.
           DISPLAY 'BD11 ' WS-STEP ' RESP=' WS-RC
               ' RESP2=' WS-R2
           MOVE 'STOP - REFER BD11 TO OWNER' TO WS-MSG.
