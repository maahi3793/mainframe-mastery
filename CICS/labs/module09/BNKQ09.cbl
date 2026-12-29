       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY B04SET.
       COPY BKACCT.
       COPY BQSTATE.
       COPY DFHAID.
       01  WS-RC        PIC S9(8) COMP.
       01  WS-R2        PIC S9(8) COMP.
       01  WS-LEN       PIC S9(4) COMP.
       01  WS-KEY       PIC X(5).
       01  WS-SIZE      PIC S9(4) COMP.
       01  WS-EDIT      PIC ZZZ9.99.
       01  WS-MESSAGE   PIC X(60).
       01  WS-QUIT      PIC X VALUE 'N'.
       01  WS-GOODBYE   PIC X(18) VALUE 'BANK INQUIRY ENDED'.
       01  WS-STEP      PIC X(8).
       01  WS-SNAPSHOT.
           05 WS-SAVED-STEP PIC X(8).
           05 WS-SAVED-RC   PIC -9(8).
           05 WS-SAVED-R2   PIC -9(8).
       01  WS-REFERENCE PIC X(8) VALUE 'ONL00001'.
       01  WS-REQUEST.
           05 REQ-ID     PIC X(8).
           05 REQ-FROM   PIC X(5).
           05 REQ-TO     PIC X(5).
           05 REQ-AMOUNT PIC 9(7)V99.
           05 REQ-FLAG   PIC X.
       01  WS-OK        PIC X VALUE 'Y'.
       01  WS-CANCEL    PIC X VALUE 'N'.
       LINKAGE SECTION.
       01  DFHCOMMAREA  PIC X(7).
       PROCEDURE DIVISION.
           MOVE LENGTH OF WS-STATE TO WS-LEN
           MOVE '09' TO WS-VERSION
           MOVE '-----' TO WS-LAST
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   MOVE 'ONL00001 10001 TO 20002 FOR 100.00'
                     TO WS-MESSAGE
               WHEN EIBCALEN NOT = WS-LEN
                   MOVE 'STATE RESET - ENTER ACCOUNT ID'
                     TO WS-MESSAGE
               WHEN DFHCOMMAREA(1:2) NOT = WS-VERSION
                   MOVE 'STATE RESET - ENTER ACCOUNT ID'
                     TO WS-MESSAGE
               WHEN OTHER
                   MOVE DFHCOMMAREA(3:5) TO WS-LAST
                   PERFORM READ-REQUEST
           END-EVALUATE
           IF WS-QUIT = 'Y'
               PERFORM FINISH-SESSION
           ELSE
               PERFORM SEND-PANEL
           END-IF.
       READ-REQUEST.
           MOVE LOW-VALUES TO B04MAPI
           MOVE 'RECEIVE' TO WS-STEP
           EXEC CICS RECEIVE MAP('B04MAP')
               MAPSET('B04SET') INTO(B04MAPI)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE TRUE
               WHEN WS-RC NOT = DFHRESP(NORMAL)
                 AND WS-RC NOT = DFHRESP(MAPFAIL)
                   PERFORM SAVE-ERROR
                   MOVE 'INPUT UNAVAILABLE' TO WS-GOODBYE
                   MOVE 'Y' TO WS-QUIT
               WHEN EIBAID = DFHPF3
                   MOVE 'Y' TO WS-QUIT
               WHEN EIBAID = DFHCLEAR
                   MOVE '-----' TO WS-LAST
                   MOVE 'CLEARED - ENTER ACCOUNT ID' TO WS-MESSAGE
               WHEN EIBAID NOT = DFHENTER AND
                 EIBAID NOT = DFHPF5 AND EIBAID NOT = DFHPF6
                   MOVE 'USE ENTER, PF5, PF6 OR PF3' TO WS-MESSAGE
               WHEN WS-RC = DFHRESP(MAPFAIL)
                   MOVE 'ENTER AN ACCOUNT ID' TO WS-MESSAGE
               WHEN KEYINL = ZERO
                   MOVE 'ENTER AN ACCOUNT ID' TO WS-MESSAGE
               WHEN KEYINL NOT = 5 OR KEYINI IS NOT NUMERIC
                   MOVE 'USE FIVE DIGITS' TO WS-MESSAGE
               WHEN OTHER
                   MOVE KEYINI TO WS-KEY
                   EVALUATE TRUE
                       WHEN EIBAID = DFHENTER
                           PERFORM FIND-ACCOUNT
                       WHEN WS-KEY NOT = '10001'
                           MOVE 'USE 10001 FOR ONL00001'
                             TO WS-MESSAGE
                       WHEN OTHER
                           PERFORM TRANSFER
                   END-EVALUATE
           END-EVALUATE.
       FIND-ACCOUNT.
           MOVE 'READ' TO WS-STEP
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READ FILE('BQ9ACCT')
               RIDFLD(WS-KEY) KEYLENGTH(5)
               INTO(WS-ACCOUNT) LENGTH(WS-SIZE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   IF WS-SIZE = 34 AND BANK-ID = WS-KEY
                     AND BANK-AMOUNT IS NUMERIC
                       IF BANK-AMOUNT <= 9999.99
                           MOVE WS-KEY TO WS-LAST
                           MOVE 'ACCOUNT FOUND' TO WS-MESSAGE
                       ELSE
                           MOVE 'BALANCE EXCEEDS PANEL LIMIT'
                             TO WS-MESSAGE
                       END-IF
                   ELSE
                       MOVE 'CHECK ACCOUNT FORMAT' TO WS-MESSAGE
                   END-IF
               WHEN DFHRESP(NOTFND)
                   MOVE 'ACCOUNT NOT FOUND' TO WS-MESSAGE
               WHEN OTHER
                   PERFORM SAVE-ERROR
                   MOVE 'SERVICE UNAVAILABLE - REF BQ09F'
                     TO WS-MESSAGE
           END-EVALUATE.
       TRANSFER.
           PERFORM CLAIM-REQUEST
           IF WS-OK = 'Y'
               MOVE REQ-FROM TO WS-KEY
               PERFORM CHANGE-ACCOUNT
           END-IF
           IF WS-OK = 'Y'
               IF EIBAID = DFHPF6
                   MOVE 'Y' TO WS-CANCEL
               ELSE
                   MOVE REQ-TO TO WS-KEY
                   PERFORM CHANGE-ACCOUNT
               END-IF
           END-IF
           IF WS-OK = 'Y' AND WS-CANCEL = 'N'
               PERFORM COMMIT-PAIR
           ELSE
               PERFORM BACK-OUT
           END-IF.
       CLAIM-REQUEST.
           MOVE 'GET ONCE' TO WS-STEP
           MOVE LENGTH OF WS-REQUEST TO WS-SIZE
           EXEC CICS READ FILE('BQ9ONCE') UPDATE
               RIDFLD(WS-REFERENCE) KEYLENGTH(8)
               INTO(WS-REQUEST) LENGTH(WS-SIZE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-COMMAND
               EXIT PARAGRAPH
           END-IF
           EVALUATE TRUE
               WHEN WS-SIZE NOT = 28
               WHEN REQ-ID NOT = WS-REFERENCE
               WHEN REQ-FROM NOT = '10001'
               WHEN REQ-TO NOT = '20002'
               WHEN REQ-AMOUNT IS NOT NUMERIC
                   MOVE 'CHECK REQUEST DATA' TO WS-MESSAGE
                   MOVE 'N' TO WS-OK
               WHEN REQ-AMOUNT NOT = 100.00
                   MOVE 'CHECK REQUEST AMOUNT' TO WS-MESSAGE
                   MOVE 'N' TO WS-OK
               WHEN REQ-FLAG = 'Y'
                   MOVE 'ALREADY POSTED' TO WS-MESSAGE
                   MOVE 'N' TO WS-OK
               WHEN REQ-FLAG = 'N'
                   MOVE 'Y' TO REQ-FLAG
                   MOVE 'PUT ONCE' TO WS-STEP
                   EXEC CICS REWRITE FILE('BQ9ONCE')
                       FROM(WS-REQUEST) LENGTH(WS-SIZE)
                       RESP(WS-RC) RESP2(WS-R2)
                   END-EXEC
                   IF WS-RC NOT = DFHRESP(NORMAL)
                       PERFORM REJECT-COMMAND
                   END-IF
               WHEN OTHER
                   MOVE 'CHECK REQUEST FLAG' TO WS-MESSAGE
                   MOVE 'N' TO WS-OK
           END-EVALUATE.
       CHANGE-ACCOUNT.
           MOVE 'GET ACCT' TO WS-STEP
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READ FILE('BQ9ACCT') UPDATE
               RIDFLD(WS-KEY) KEYLENGTH(5)
               INTO(WS-ACCOUNT) LENGTH(WS-SIZE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-COMMAND
               EXIT PARAGRAPH
           END-IF
           IF WS-SIZE NOT = 34 OR BANK-ID NOT = WS-KEY
             OR BANK-AMOUNT IS NOT NUMERIC
               MOVE 'CHECK ACCOUNT DATA' TO WS-MESSAGE
               MOVE 'N' TO WS-OK
               EXIT PARAGRAPH
           END-IF
           IF WS-KEY = REQ-FROM
               IF BANK-AMOUNT < REQ-AMOUNT
                   MOVE 'INSUFFICIENT FUNDS' TO WS-MESSAGE
                   MOVE 'N' TO WS-OK
                   EXIT PARAGRAPH
               END-IF
               SUBTRACT REQ-AMOUNT FROM BANK-AMOUNT
           ELSE
               ADD REQ-AMOUNT TO BANK-AMOUNT
                   ON SIZE ERROR
                       MOVE 'CREDIT LIMIT EXCEEDED' TO WS-MESSAGE
                       MOVE 'N' TO WS-OK
                       EXIT PARAGRAPH
               END-ADD
           END-IF
           MOVE 'PUT ACCT' TO WS-STEP
           EXEC CICS REWRITE FILE('BQ9ACCT')
               FROM(WS-ACCOUNT) LENGTH(WS-SIZE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM REJECT-COMMAND
           END-IF.
       REJECT-COMMAND.
           PERFORM SAVE-ERROR
           MOVE 'N' TO WS-OK
           MOVE 'CHECK ONL00001 WITH SUPPORT' TO WS-MESSAGE.
       BACK-OUT.
           MOVE 'BACKOUT' TO WS-STEP
           EXEC CICS SYNCPOINT ROLLBACK
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B9RB') NODUMP END-EXEC
           END-IF
           IF WS-CANCEL = 'Y'
               MOVE 'DRILL ROLLED BACK' TO WS-MESSAGE
           END-IF.
       COMMIT-PAIR.
           MOVE 'SYNC' TO WS-STEP
           EXEC CICS SYNCPOINT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   MOVE 'TRANSFER COMMITTED' TO WS-MESSAGE
               WHEN DFHRESP(ROLLEDBACK)
                   PERFORM SAVE-ERROR
                   MOVE 'ROLLED BACK - CHECK ONL00001' TO WS-MESSAGE
               WHEN OTHER
                   PERFORM SAVE-ERROR
                   EXEC CICS ABEND ABCODE('B9SP') NODUMP END-EXEC
           END-EVALUATE.
       SAVE-ERROR.
           MOVE WS-STEP TO WS-SAVED-STEP
           MOVE WS-RC TO WS-SAVED-RC
           MOVE WS-R2 TO WS-SAVED-R2
           DISPLAY 'BQ09 ' WS-SAVED-STEP ' RC=' WS-SAVED-RC
               ' R2=' WS-SAVED-R2.
       SEND-PANEL.
           MOVE LOW-VALUES TO B04MAPO
           MOVE WS-LAST TO LASTOKO
           MOVE WS-MESSAGE TO NARRO
           MOVE 'ENTER=READ  10001+PF6=DRILL  10001+PF5=POST  PF3=EXIT'
             TO HINTO
           IF WS-MESSAGE = 'ACCOUNT FOUND'
               MOVE BANK-ID TO BIDO
               MOVE BANK-NAME TO BNAMEO
               MOVE BANK-AMOUNT TO WS-EDIT
               MOVE WS-EDIT TO BALO
           END-IF
           MOVE 'SEND MAP' TO WS-STEP
           EXEC CICS SEND MAP('B04MAP')
               MAPSET('B04SET') FROM(B04MAPO)
               ERASE FREEKB FRSET
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B9SN') NODUMP END-EXEC
           END-IF
           MOVE 'RETURN' TO WS-STEP
           EXEC CICS RETURN TRANSID('BQ09')
               COMMAREA(WS-STATE) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           PERFORM SAVE-ERROR
           EXEC CICS ABEND ABCODE('B9RT') NODUMP END-EXEC.
       FINISH-SESSION.
           MOVE LENGTH OF WS-GOODBYE TO WS-LEN
           MOVE 'SEND END' TO WS-STEP
           EXEC CICS SEND TEXT FROM(WS-GOODBYE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B9EX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
