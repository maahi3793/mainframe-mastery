       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY B04SET.
       COPY BKSEED.
       COPY BQSTATE.
       COPY DFHAID.
       01  WS-RC        PIC S9(8) COMP.
       01  WS-R2        PIC S9(8) COMP.
       01  WS-LEN       PIC S9(4) COMP.
       01  WS-KEY       PIC X(5).
       01  WS-IDX       PIC 9 COMP.
       01  WS-EDIT      PIC ZZZ9.99.
       01  WS-MESSAGE   PIC X(60).
       01  WS-QUIT      PIC X VALUE 'N'.
       01  WS-GOODBYE   PIC X(18) VALUE 'BANK INQUIRY ENDED'.
       01  WS-STEP      PIC X(8).
       01  WS-SNAPSHOT.
           05 WS-SAVED-STEP PIC X(8).
           05 WS-SAVED-RC   PIC -9(8).
           05 WS-SAVED-R2   PIC -9(8).
       01  WS-TEST-ID   PIC X(5) VALUE '10001'.
       01  WS-TEST-REC  PIC X(34).
       01  WS-TEST-LEN  PIC S9(4) COMP.
       LINKAGE SECTION.
       01  DFHCOMMAREA  PIC X(7).
       PROCEDURE DIVISION.
           MOVE LENGTH OF WS-STATE TO WS-LEN
           MOVE '06' TO WS-VERSION
           MOVE '-----' TO WS-LAST
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   MOVE 'BANK INQUIRY - DIAGNOSTICS' TO WS-MESSAGE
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
               WHEN EIBAID = DFHPF5
                   PERFORM TEST-FILE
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
           MOVE 'ACCOUNT NOT FOUND' TO WS-MESSAGE
           PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 3
               IF BANK-ID(WS-IDX) = WS-KEY
                   MOVE WS-KEY TO WS-LAST
                   MOVE 'ACCOUNT FOUND' TO WS-MESSAGE
                   EXIT PERFORM
               END-IF
           END-PERFORM.
       TEST-FILE.
           MOVE 'READ' TO WS-STEP
           MOVE LENGTH OF WS-TEST-REC TO WS-TEST-LEN
           EXEC CICS READ FILE('BQ6MISS')
               RIDFLD(WS-TEST-ID) INTO(WS-TEST-REC)
               LENGTH(WS-TEST-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(FILENOTFOUND)
                   PERFORM SAVE-ERROR
                   MOVE 'SERVICE UNAVAILABLE - REF BQ06F' TO WS-MESSAGE
               WHEN DFHRESP(NORMAL)
                   MOVE 'STOP TEST - ASK REGION OWNER' TO WS-MESSAGE
               WHEN OTHER
                   PERFORM SAVE-ERROR
                   MOVE 'CHECK FAILED - REF BQ06X' TO WS-MESSAGE
           END-EVALUATE.
       SAVE-ERROR.
           MOVE WS-STEP TO WS-SAVED-STEP
           MOVE WS-RC TO WS-SAVED-RC
           MOVE WS-R2 TO WS-SAVED-R2
           DISPLAY 'BQ06 ' WS-SAVED-STEP ' RC=' WS-SAVED-RC
               ' R2=' WS-SAVED-R2.
       SEND-PANEL.
           MOVE LOW-VALUES TO B04MAPO
           MOVE WS-LAST TO LASTOKO
           MOVE WS-MESSAGE TO NARRO
           MOVE 'ENTER=LOOKUP   PF3=EXIT   CLEAR=RESET   PF5=TEST'
             TO HINTO
           IF WS-MESSAGE = 'ACCOUNT FOUND'
               MOVE BANK-ID(WS-IDX) TO BIDO
               MOVE BANK-NAME(WS-IDX) TO BNAMEO
               MOVE BANK-AMOUNT(WS-IDX) TO WS-EDIT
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
               EXEC CICS ABEND ABCODE('B6SN') NODUMP END-EXEC
           END-IF
           MOVE 'RETURN' TO WS-STEP
           EXEC CICS RETURN TRANSID('BQ06')
               COMMAREA(WS-STATE) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           PERFORM SAVE-ERROR
           EXEC CICS ABEND ABCODE('B6RT') NODUMP END-EXEC.
       FINISH-SESSION.
           MOVE LENGTH OF WS-GOODBYE TO WS-LEN
           MOVE 'SEND END' TO WS-STEP
           EXEC CICS SEND TEXT FROM(WS-GOODBYE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('B6EX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
