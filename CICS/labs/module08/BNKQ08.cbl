       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY B08SET.
       COPY BKACCT.
       COPY BQSTATE.
       COPY DFHAID.
       01  WS-RC        PIC S9(8) COMP.
       01  WS-R2        PIC S9(8) COMP.
       01  WS-LEN       PIC S9(4) COMP.
       01  WS-KEY       PIC X(5).
       01  WS-SIZE      PIC S9(4) COMP.
       01  WS-EDIT      PIC ZZZZZZ9.99.
       01  WS-MESSAGE   PIC X(60).
       01  WS-QUIT      PIC X VALUE 'N'.
       01  WS-GOODBYE   PIC X(18) VALUE 'BANK INQUIRY ENDED'.
       01  WS-STEP      PIC X(8).
       01  WS-SNAPSHOT.
           05 WS-SAVED-STEP PIC X(8).
           05 WS-SAVED-RC   PIC -9(8).
           05 WS-SAVED-R2   PIC -9(8).
       01  WS-BROWSE    PIC S9(8) COMP VALUE 81.
       01  WS-COUNT     PIC 9 VALUE 0.
       01  WS-STOP      PIC X VALUE 'N'.
       01  WS-FAILED    PIC X VALUE 'N'.
       01  WS-FIRST-LINE PIC X(37) VALUE SPACES.
       01  WS-NEXT-LINE PIC X(37) VALUE SPACES.
       01  WS-ROW.
           05 WS-ROW-ID   PIC X(5).
           05 FILLER      PIC X VALUE SPACE.
           05 WS-ROW-NAME PIC X(20).
           05 FILLER      PIC X VALUE SPACE.
           05 WS-ROW-BAL  PIC X(10).
       LINKAGE SECTION.
       01  DFHCOMMAREA  PIC X(7).
       PROCEDURE DIVISION.
           MOVE LENGTH OF WS-STATE TO WS-LEN
           MOVE '08' TO WS-VERSION
           MOVE '-----' TO WS-LAST
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   MOVE '00000' TO WS-KEY
                   PERFORM FETCH-PAGE
               WHEN EIBCALEN NOT = WS-LEN
                   MOVE 'STATE RESET - ENTER LOWER BOUND'
                     TO WS-MESSAGE
               WHEN DFHCOMMAREA(1:2) NOT = WS-VERSION
                   MOVE 'STATE RESET - ENTER LOWER BOUND'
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
           MOVE LOW-VALUES TO B08MAPI
           MOVE 'RECEIVE' TO WS-STEP
           EXEC CICS RECEIVE MAP('B08MAP')
               MAPSET('B08SET') INTO(B08MAPI)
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
               WHEN EIBAID = DFHCLEAR OR EIBAID = DFHPF7
                   MOVE '00000' TO WS-KEY
                   PERFORM FETCH-PAGE
               WHEN EIBAID = DFHPF8
                   IF WS-LAST IS NUMERIC
                       MOVE WS-LAST TO WS-KEY
                       PERFORM FETCH-PAGE
                   ELSE
                       MOVE 'NO MORE - PF7 FIRST' TO WS-MESSAGE
                   END-IF
               WHEN EIBAID NOT = DFHENTER
                   MOVE 'USE ENTER, PF7, PF8 OR PF3' TO WS-MESSAGE
               WHEN WS-RC = DFHRESP(MAPFAIL)
                   MOVE 'ENTER LOWER BOUND' TO WS-MESSAGE
               WHEN FROMIDL = ZERO
                   MOVE 'ENTER LOWER BOUND' TO WS-MESSAGE
               WHEN FROMIDL NOT = 5 OR FROMIDI IS NOT NUMERIC
                   MOVE 'USE FIVE DIGITS' TO WS-MESSAGE
               WHEN OTHER
                   MOVE FROMIDI TO WS-KEY
                   PERFORM FETCH-PAGE
           END-EVALUATE.
       FETCH-PAGE.
           MOVE '-----' TO WS-LAST
           MOVE 'STARTBR' TO WS-STEP
           EXEC CICS STARTBR FILE('BQACCT')
               RIDFLD(WS-KEY) KEYLENGTH(5) GTEQ
               REQID(WS-BROWSE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NOTFND)
                   MOVE 'NO ACCOUNTS IN RANGE' TO WS-MESSAGE
               WHEN DFHRESP(NORMAL)
                   PERFORM UNTIL WS-STOP = 'Y'
                       PERFORM NEXT-ACCOUNT
                   END-PERFORM
                   MOVE 'ENDBR' TO WS-STEP
                   EXEC CICS ENDBR FILE('BQACCT')
                       REQID(WS-BROWSE)
                       RESP(WS-RC) RESP2(WS-R2)
                   END-EXEC
                   IF WS-RC NOT = DFHRESP(NORMAL)
                       PERFORM FAIL-PAGE
                   END-IF
                   IF WS-FAILED = 'N'
                       EVALUATE WS-COUNT
                           WHEN 0
                               MOVE 'NO ACCOUNTS IN RANGE'
                                 TO WS-MESSAGE
                           WHEN 3
                               MOVE 'PF8 FOR MORE' TO WS-MESSAGE
                           WHEN OTHER
                               MOVE 'END OF ACCOUNTS' TO WS-MESSAGE
                       END-EVALUATE
                   END-IF
               WHEN OTHER
                   PERFORM FAIL-PAGE
           END-EVALUATE.
       NEXT-ACCOUNT.
           MOVE 'READNEXT' TO WS-STEP
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READNEXT FILE('BQACCT')
               RIDFLD(WS-KEY) INTO(WS-ACCOUNT)
               LENGTH(WS-SIZE) REQID(WS-BROWSE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(ENDFILE)
                   MOVE 'Y' TO WS-STOP
               WHEN DFHRESP(NORMAL)
                   IF WS-SIZE = 34 AND BANK-ID = WS-KEY
                     AND BANK-ID NUMERIC AND BANK-AMOUNT NUMERIC
                       PERFORM STAGE-ROW
                   ELSE
                       MOVE 'FORMAT' TO WS-STEP
                       PERFORM FAIL-PAGE
                   END-IF
               WHEN OTHER
                   PERFORM FAIL-PAGE
           END-EVALUATE.
       STAGE-ROW.
           ADD 1 TO WS-COUNT
           IF WS-COUNT = 3
               MOVE WS-KEY TO WS-LAST
               MOVE 'Y' TO WS-STOP
           ELSE
               MOVE BANK-ID TO WS-ROW-ID
               MOVE BANK-NAME TO WS-ROW-NAME
               MOVE BANK-AMOUNT TO WS-EDIT
               MOVE WS-EDIT TO WS-ROW-BAL
               IF WS-COUNT = 1
                   MOVE WS-ROW TO WS-FIRST-LINE
               ELSE
                   MOVE WS-ROW TO WS-NEXT-LINE
               END-IF
           END-IF.
       FAIL-PAGE.
           PERFORM SAVE-ERROR
           MOVE 'Y' TO WS-STOP WS-FAILED
           MOVE SPACES TO WS-FIRST-LINE WS-NEXT-LINE
           MOVE '-----' TO WS-LAST
           MOVE 'BROWSE UNAVAILABLE' TO WS-MESSAGE.
       SAVE-ERROR.
           MOVE WS-STEP TO WS-SAVED-STEP
           MOVE WS-RC TO WS-SAVED-RC
           MOVE WS-R2 TO WS-SAVED-R2
           DISPLAY 'BQ08 ' WS-SAVED-STEP ' RC=' WS-SAVED-RC
               ' R2=' WS-SAVED-R2.
       SEND-PANEL.
           MOVE LOW-VALUES TO B08MAPO
           MOVE WS-FIRST-LINE TO ROWONEO
           MOVE WS-NEXT-LINE TO ROWTWOO
           MOVE WS-MESSAGE TO NARRO
           MOVE 'ENTER=FROM  PF7=FIRST  PF8=NEXT  PF3=EXIT'
             TO HINTO
           MOVE 'SEND MAP' TO WS-STEP
           EXEC CICS SEND MAP('B08MAP')
               MAPSET('B08SET') FROM(B08MAPO)
               ERASE FREEKB FRSET
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B8SN') NODUMP END-EXEC
           END-IF
           MOVE 'RETURN' TO WS-STEP
           EXEC CICS RETURN TRANSID('BQ08')
               COMMAREA(WS-STATE) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           PERFORM SAVE-ERROR
           EXEC CICS ABEND ABCODE('B8RT') NODUMP END-EXEC.
       FINISH-SESSION.
           MOVE LENGTH OF WS-GOODBYE TO WS-LEN
           MOVE 'SEND END' TO WS-STEP
           EXEC CICS SEND TEXT FROM(WS-GOODBYE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B8EX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
