       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ13.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY BKACCT.
       01 WS-CMD-RC   PIC S9(8) COMP.
       01 WS-CMD-R2   PIC S9(8) COMP.
       01 WS-LINE     PIC X(80).
       01 WS-LEN      PIC S9(4) COMP.
       01 WS-KEY      PIC X(5).
       01 WS-FILE     PIC X(8) VALUE 'BQACCT'.
       01 WS-SIZE     PIC S9(4) COMP.
       01 WS-ANSWER   PIC X(62) VALUE SPACES.
       01 WS-EDIT     PIC ZZZZZZ9.99.
       01 WS-STEP     PIC X(8).
       01 WS-SAVED.
           05 SAVE-STEP PIC X(8).
           05 SAVE-RC   PIC -9(8).
           05 SAVE-R2   PIC -9(8).
       PROCEDURE DIVISION.
           MOVE 'RECEIVE' TO WS-STEP
           MOVE 80 TO WS-LEN
           EXEC CICS RECEIVE INTO(WS-LINE)
               LENGTH(WS-LEN) MAXLENGTH(80)
               RESP(WS-CMD-RC) RESP2(WS-CMD-R2)
           END-EXEC
           EVALUATE TRUE
               WHEN WS-CMD-RC NOT = DFHRESP(NORMAL)
                   PERFORM SNAPSHOT
                   EXEC CICS ABEND ABCODE('B1IN') NODUMP END-EXEC
               WHEN WS-LEN NOT = 10
               WHEN WS-LINE(1:4) NOT = EIBTRNID
               WHEN WS-LINE(5:1) NOT = SPACE
                   MOVE 'USE TRANSID SPACE FIVE DIGITS' TO WS-ANSWER
               WHEN WS-LINE(6:5) IS NOT NUMERIC
                   MOVE 'USE FIVE DIGITS' TO WS-ANSWER
               WHEN OTHER
                   MOVE WS-LINE(6:5) TO WS-KEY
                   IF EIBTRNID = 'BF13'
                       MOVE 'BQ13MISS' TO WS-FILE
                   END-IF
                   PERFORM GET-BALANCE
           END-EVALUATE
           PERFORM SHOW-RESULT
           EXEC CICS RETURN END-EXEC.
       GET-BALANCE.
           MOVE 'READ' TO WS-STEP
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READ FILE(WS-FILE)
               RIDFLD(WS-KEY) KEYLENGTH(5)
               INTO(WS-ACCOUNT) LENGTH(WS-SIZE)
               RESP(WS-CMD-RC) RESP2(WS-CMD-R2)
           END-EXEC
           IF EIBTRNID = 'BF13'
               PERFORM SNAPSHOT
               IF WS-CMD-RC = DFHRESP(FILENOTFOUND)
                   MOVE 'SERVICE UNAVAILABLE - REF BQ13F'
                     TO WS-ANSWER
               ELSE
                   MOVE 'STOP DRILL - CHECK ROUTE' TO WS-ANSWER
               END-IF
               EXIT PARAGRAPH
           END-IF
           EVALUATE WS-CMD-RC
               WHEN DFHRESP(NORMAL)
                   EVALUATE TRUE
                       WHEN WS-SIZE NOT = 34
                       WHEN BANK-ID NOT = WS-KEY
                       WHEN BANK-AMOUNT IS NOT NUMERIC
                           MOVE 'CHECK ACCOUNT IMAGE' TO WS-ANSWER
                       WHEN OTHER
                           MOVE BANK-AMOUNT TO WS-EDIT
                           STRING BANK-ID SPACE BANK-NAME SPACE
                               WS-EDIT DELIMITED BY SIZE
                               INTO WS-ANSWER
                           END-STRING
                   END-EVALUATE
               WHEN DFHRESP(NOTFND)
                   MOVE 'ACCOUNT NOT FOUND' TO WS-ANSWER
               WHEN OTHER
                   PERFORM SNAPSHOT
                   MOVE 'SERVICE UNAVAILABLE - REF BQ13F'
                     TO WS-ANSWER
           END-EVALUATE.
       SNAPSHOT.
           MOVE WS-STEP TO SAVE-STEP
           MOVE WS-CMD-RC TO SAVE-RC
           MOVE WS-CMD-R2 TO SAVE-R2
           DISPLAY 'M13 ' EIBTRNID ' TASK=' EIBTASKN
               ' STEP=' SAVE-STEP ' FILE=' WS-FILE
               ' RC=' SAVE-RC ' R2=' SAVE-R2.
       SHOW-RESULT.
           MOVE 'SEND' TO WS-STEP
           MOVE LENGTH OF WS-ANSWER TO WS-LEN
           EXEC CICS SEND TEXT FROM(WS-ANSWER)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-CMD-RC) RESP2(WS-CMD-R2)
           END-EXEC
           IF WS-CMD-RC NOT = DFHRESP(NORMAL)
               PERFORM SNAPSHOT
               EXEC CICS ABEND ABCODE('B1SN') NODUMP END-EXEC
           END-IF.
