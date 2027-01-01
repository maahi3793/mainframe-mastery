       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY BKACCT.
       COPY BK14VIEW.
       01 WS-RC     PIC S9(8) COMP.
       01 WS-R2     PIC S9(8) COMP.
       01 WS-INPUT  PIC X(80).
       01 WS-LEN    PIC S9(4) COMP.
       01 WS-KEY    PIC X(5).
       01 WS-LINE   PIC X(60).
       01 WS-STEP   PIC X(8).
       PROCEDURE DIVISION.
           MOVE 'INPUT' TO WS-STEP
           MOVE LENGTH OF WS-INPUT TO WS-LEN
           EXEC CICS RECEIVE INTO(WS-INPUT)
               LENGTH(WS-LEN) MAXLENGTH(80)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE TRUE
               WHEN WS-RC NOT = DFHRESP(NORMAL)
                   PERFORM COMMAND-FAILURE
               WHEN WS-LEN NOT = 10
               WHEN WS-INPUT(1:4) NOT = EIBTRNID
               WHEN WS-INPUT(5:1) NOT = SPACE
                   MOVE 'USE BQ14 SPACE FIVE DIGITS' TO WS-LINE
               WHEN WS-INPUT(6:5) IS NOT NUMERIC
                   MOVE 'USE FIVE DIGITS' TO WS-LINE
               WHEN OTHER
                   MOVE WS-INPUT(6:5) TO WS-KEY
                   PERFORM LOOKUP-ACCOUNT
           END-EVALUATE
           MOVE LENGTH OF WS-LINE TO WS-LEN
           EXEC CICS SEND TEXT FROM(WS-LINE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               DISPLAY 'BNKQ14 SEND ' WS-RC ' ' WS-R2
               EXEC CICS ABEND ABCODE('B4TX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
       LOOKUP-ACCOUNT.
           MOVE 'READ' TO WS-STEP
           MOVE LENGTH OF WS-ACCOUNT TO WS-LEN
           EXEC CICS READ FILE('BQACCT')
               RIDFLD(WS-KEY) KEYLENGTH(5)
               INTO(WS-ACCOUNT) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   IF WS-LEN = 34 AND BANK-ID = WS-KEY
                     AND BANK-AMOUNT IS NUMERIC
                       MOVE BANK-AMOUNT TO VIEW-AMOUNT
                       STRING VIEW-TAG SPACE BANK-ID SPACE
                           BANK-NAME SPACE VIEW-AMOUNT
                           DELIMITED BY SIZE INTO WS-LINE
                       END-STRING
                   ELSE
                       MOVE 'CHECK ACCOUNT FORMAT' TO WS-LINE
                   END-IF
               WHEN DFHRESP(NOTFND)
                   MOVE 'ACCOUNT NOT FOUND' TO WS-LINE
               WHEN OTHER
                   PERFORM COMMAND-FAILURE
           END-EVALUATE.
       COMMAND-FAILURE.
           DISPLAY 'BNKQ14 ' WS-STEP ' ' WS-RC ' ' WS-R2
           MOVE 'INQUIRY UNAVAILABLE' TO WS-LINE.
