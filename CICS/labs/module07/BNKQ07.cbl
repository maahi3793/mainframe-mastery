       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ07.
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
       LINKAGE SECTION.
       01  DFHCOMMAREA  PIC X(7).
       PROCEDURE DIVISION.
           MOVE LENGTH OF WS-STATE TO WS-LEN
           MOVE '07' TO WS-VERSION
           MOVE '-----' TO WS-LAST
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   MOVE 'BANK INQUIRY - KSDS' TO WS-MESSAGE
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
               WHEN EIBAID NOT = DFHENTER
                   MOVE 'USE ENTER OR PF3' TO WS-MESSAGE
               WHEN WS-RC = DFHRESP(MAPFAIL)
                   MOVE 'ENTER AN ACCOUNT ID' TO WS-MESSAGE
               WHEN KEYINL = ZERO
                   MOVE 'ENTER AN ACCOUNT ID' TO WS-MESSAGE
               WHEN KEYINL NOT = 5 OR KEYINI IS NOT NUMERIC
                   MOVE 'USE FIVE DIGITS' TO WS-MESSAGE
               WHEN OTHER
                   MOVE KEYINI TO WS-KEY
                   PERFORM FIND-ACCOUNT
           END-EVALUATE.
       FIND-ACCOUNT.
           MOVE 'READ' TO WS-STEP
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READ FILE('BQACCT')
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
                   MOVE 'SERVICE UNAVAILABLE - REF BQ07F'
                     TO WS-MESSAGE
           END-EVALUATE.
       SAVE-ERROR.
           MOVE WS-STEP TO WS-SAVED-STEP
           MOVE WS-RC TO WS-SAVED-RC
           MOVE WS-R2 TO WS-SAVED-R2
           DISPLAY 'BQ07 ' WS-SAVED-STEP ' RC=' WS-SAVED-RC
               ' R2=' WS-SAVED-R2.
       SEND-PANEL.
           MOVE LOW-VALUES TO B04MAPO
           MOVE WS-LAST TO LASTOKO
           MOVE WS-MESSAGE TO NARRO
           MOVE 'ENTER=LOOKUP   PF3=EXIT   CLEAR=RESET'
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
               EXEC CICS ABEND ABCODE('B7SN') NODUMP END-EXEC
           END-IF
           MOVE 'RETURN' TO WS-STEP
           EXEC CICS RETURN TRANSID('BQ07')
               COMMAREA(WS-STATE) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           PERFORM SAVE-ERROR
           EXEC CICS ABEND ABCODE('B7RT') NODUMP END-EXEC.
       FINISH-SESSION.
           MOVE LENGTH OF WS-GOODBYE TO WS-LEN
           MOVE 'SEND END' TO WS-STEP
           EXEC CICS SEND TEXT FROM(WS-GOODBYE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B7EX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
