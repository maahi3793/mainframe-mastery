       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ05.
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
       LINKAGE SECTION.
       01  DFHCOMMAREA  PIC X(7).
       PROCEDURE DIVISION.
           MOVE LENGTH OF WS-STATE TO WS-LEN
           MOVE '05' TO WS-VERSION
           MOVE '-----' TO WS-LAST
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   MOVE 'BANK INQUIRY - READY' TO WS-MESSAGE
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
           EXEC CICS RECEIVE MAP('B04MAP')
               MAPSET('B04SET') INTO(B04MAPI)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE TRUE
               WHEN WS-RC NOT = DFHRESP(NORMAL)
                 AND WS-RC NOT = DFHRESP(MAPFAIL)
                   EXEC CICS ABEND ABCODE('B5IN') NODUMP END-EXEC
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
           MOVE 'ACCOUNT NOT FOUND' TO WS-MESSAGE
           PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 3
               IF BANK-ID(WS-IDX) = WS-KEY
                   MOVE WS-KEY TO WS-LAST
                   MOVE 'ACCOUNT FOUND' TO WS-MESSAGE
                   EXIT PERFORM
               END-IF
           END-PERFORM.
       SEND-PANEL.
           MOVE LOW-VALUES TO B04MAPO
           MOVE WS-LAST TO LASTOKO
           MOVE WS-MESSAGE TO NARRO
           MOVE 'ENTER=LOOKUP   PF3=EXIT   CLEAR=RESET'
             TO HINTO
           IF WS-MESSAGE = 'ACCOUNT FOUND'
               MOVE BANK-ID(WS-IDX) TO BIDO
               MOVE BANK-NAME(WS-IDX) TO BNAMEO
               MOVE BANK-AMOUNT(WS-IDX) TO WS-EDIT
               MOVE WS-EDIT TO BALO
           END-IF
           EXEC CICS SEND MAP('B04MAP')
               MAPSET('B04SET') FROM(B04MAPO)
               ERASE FREEKB FRSET
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               EXEC CICS ABEND ABCODE('B5SN') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN TRANSID('BQ05')
               COMMAREA(WS-STATE) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EXEC CICS ABEND ABCODE('B5RT') NODUMP END-EXEC.
       FINISH-SESSION.
           MOVE LENGTH OF WS-GOODBYE TO WS-LEN
           EXEC CICS SEND TEXT FROM(WS-GOODBYE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               EXEC CICS ABEND ABCODE('B5EX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
