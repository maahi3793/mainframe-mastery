       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Q        PIC X(8) VALUE 'BT11A001'.
       01  WS-RC       PIC S9(8) COMP.
       01  WS-R2       PIC S9(8) COMP.
       01  WS-LEN      PIC S9(4) COMP.
       01  WS-MSG      PIC X(64) VALUE SPACES.
       01  WS-SEND     PIC S9(4) COMP.
       01  WS-STEP     PIC X(12).
       COPY BKACCT.
       01  WS-ITEM     PIC S9(4) COMP.
       01  WS-KEY      PIC X(5).
       PROCEDURE DIVISION.
           EVALUATE EIBTRNID
               WHEN 'BQ11'
                   PERFORM SEED-QUEUE
               WHEN 'BV11'
                   PERFORM SHOW-SECOND
               WHEN 'BU11'
                   PERFORM MARK-SECOND
               WHEN 'BE11'
                   PERFORM PROBE-END
               WHEN 'BK11'
                   PERFORM CLOSE-CASE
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
       SEED-QUEUE.
           MOVE 'PRECHECK' TO WS-STEP
           MOVE 1 TO WS-ITEM
           MOVE LENGTH OF WS-ACCOUNT TO WS-LEN
           EXEC CICS READQ TS QUEUE(WS-Q)
               ITEM(WS-ITEM) INTO(WS-ACCOUNT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(QIDERR)
                   CONTINUE
               WHEN DFHRESP(NORMAL)
                   MOVE 'QUEUE EXISTS - CHECK OWNER' TO WS-MSG
                   EXIT PARAGRAPH
               WHEN OTHER
                   PERFORM REJECT-REQUEST
                   EXIT PARAGRAPH
           END-EVALUATE
           PERFORM VARYING WS-ITEM FROM 1 BY 1 UNTIL WS-ITEM > 3
               EVALUATE WS-ITEM
                   WHEN 1 MOVE '10001' TO WS-KEY
                   WHEN 2 MOVE '20002' TO WS-KEY
                   WHEN 3 MOVE '30003' TO WS-KEY
               END-EVALUATE
               MOVE 'READ FILE' TO WS-STEP
               MOVE LENGTH OF WS-ACCOUNT TO WS-LEN
               EXEC CICS READ FILE('BQACCT')
                   RIDFLD(WS-KEY) KEYLENGTH(5)
                   INTO(WS-ACCOUNT) LENGTH(WS-LEN)
                   RESP(WS-RC) RESP2(WS-R2)
               END-EXEC
               IF WS-RC NOT = DFHRESP(NORMAL)
                   PERFORM REJECT-REQUEST
                   EXIT PARAGRAPH
               END-IF
               IF WS-LEN NOT = 34 OR BANK-ID NOT = WS-KEY
                 OR BANK-AMOUNT NOT NUMERIC
                   MOVE 'STOP - BAD OPENING ROW' TO WS-MSG
                   EXIT PARAGRAPH
               END-IF
               MOVE 'APPEND' TO WS-STEP
               EXEC CICS WRITEQ TS QUEUE(WS-Q) MAIN
                   FROM(WS-ACCOUNT) LENGTH(WS-LEN) NOSUSPEND
                   RESP(WS-RC) RESP2(WS-R2)
               END-EXEC
               IF WS-RC NOT = DFHRESP(NORMAL)
                   PERFORM REJECT-REQUEST
                   EXIT PARAGRAPH
               END-IF
           END-PERFORM
           MOVE 'THREE ITEMS STAGED' TO WS-MSG.
       SHOW-SECOND.
           MOVE 2 TO WS-ITEM
           MOVE 'READ TWO' TO WS-STEP
           PERFORM FETCH-ITEM.
       PROBE-END.
           MOVE 4 TO WS-ITEM
           MOVE 'READ FOUR' TO WS-STEP
           PERFORM FETCH-ITEM.
       FETCH-ITEM.
           MOVE LENGTH OF WS-ACCOUNT TO WS-LEN
           EXEC CICS READQ TS QUEUE(WS-Q)
               ITEM(WS-ITEM) INTO(WS-ACCOUNT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   IF WS-LEN = 34 AND WS-ITEM = 2
                     AND BANK-ID = '20002' AND BANK-AMOUNT NUMERIC
                       MOVE WS-ACCOUNT TO WS-MSG
                   ELSE
                       MOVE 'STOP - CHECK LIST' TO WS-MSG
                   END-IF
               WHEN DFHRESP(ITEMERR)
                   MOVE 'ITEM OUT OF RANGE' TO WS-MSG
               WHEN DFHRESP(QIDERR)
                   MOVE 'LIST ABSENT' TO WS-MSG
               WHEN OTHER
                   PERFORM REJECT-REQUEST
           END-EVALUATE.
       MARK-SECOND.
           PERFORM SHOW-SECOND
           IF WS-MSG(1:5) NOT = '20002'
               EXIT PARAGRAPH
           END-IF
           MOVE 'ALAN - REVIEW' TO BANK-NAME
           MOVE 'REWRITE' TO WS-STEP
           EXEC CICS WRITEQ TS QUEUE(WS-Q) MAIN
               ITEM(WS-ITEM) REWRITE NOSUSPEND
               FROM(WS-ACCOUNT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-REQUEST
               EXIT PARAGRAPH
           END-IF
           MOVE 'ITEM 2 MARKED' TO WS-MSG.
       CLOSE-CASE.
           MOVE 'DELETE LIST' TO WS-STEP
           EXEC CICS DELETEQ TS QUEUE(WS-Q)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   MOVE 'LIST REMOVED' TO WS-MSG
               WHEN DFHRESP(QIDERR)
                   MOVE 'LIST ABSENT' TO WS-MSG
               WHEN OTHER
                   PERFORM REJECT-REQUEST
           END-EVALUATE.
       REJECT-REQUEST.
           DISPLAY 'BQ11 ' WS-STEP ' RESP=' WS-RC
               ' RESP2=' WS-R2
           MOVE 'STOP - REFER BQ11 TO OWNER' TO WS-MSG.
