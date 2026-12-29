       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RC     PIC S9(8) COMP.
       01 WS-R2     PIC S9(8) COMP.
       01 WS-INPUT  PIC X(80).
       01 WS-INLEN  PIC S9(4) COMP.
       01 WS-PACKET.
       COPY BK10REQ.
       01 WS-STAGE  PIC X(10).
       01 WS-FULL   PIC S9(8) COMP.
       01 WS-LINE   PIC X(60).
       01 WS-LEN    PIC S9(4) COMP.
       01 WS-EDIT   PIC ZZZZZZ9.99.
       PROCEDURE DIVISION.
           INITIALIZE WS-PACKET
           MOVE 'RECEIVE' TO WS-STAGE
           MOVE 80 TO WS-INLEN
           EXEC CICS RECEIVE INTO(WS-INPUT)
               LENGTH(WS-INLEN) MAXLENGTH(80)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE TRUE
               WHEN WS-RC NOT = DFHRESP(NORMAL)
                   PERFORM FAULT
               WHEN WS-INLEN NOT = 10
               WHEN WS-INPUT(1:4) NOT = EIBTRNID
               WHEN WS-INPUT(5:1) NOT = SPACE
                   MOVE 'SY' TO Q-STATUS
               WHEN OTHER
                   MOVE '01' TO Q-FORMAT
                   MOVE WS-INPUT(6:5) TO Q-KEY
                   IF EIBTRNID = 'BQ1C'
                       PERFORM VIA-CHANNEL
                   ELSE
                       MOVE 'LINK READ' TO WS-STAGE
                       EXEC CICS LINK PROGRAM('BKR10')
                           COMMAREA(WS-PACKET) LENGTH(38)
                           RESP(WS-RC) RESP2(WS-R2)
                       END-EXEC
                       IF WS-RC NOT = DFHRESP(NORMAL)
                           PERFORM FAULT
                       END-IF
                   END-IF
           END-EVALUATE
           IF EIBTRNID = 'BQ1X' AND Q-STATUS = 'OK'
               MOVE 'XCTL SHOW' TO WS-STAGE
               EXEC CICS XCTL PROGRAM('BKT10')
                   COMMAREA(WS-PACKET) LENGTH(38)
                   RESP(WS-RC) RESP2(WS-R2)
               END-EXEC
               PERFORM FAULT
           END-IF
           EVALUATE Q-STATUS
               WHEN 'OK'
                   IF Q-BAL IS NUMERIC
                       MOVE Q-BAL TO WS-EDIT
                       STRING EIBTRNID ' ' Q-KEY ' ' Q-HOLDER ' '
                           WS-EDIT DELIMITED BY SIZE INTO WS-LINE
                       END-STRING
                   ELSE
                       MOVE 'CHECK ACCOUNT FORMAT' TO WS-LINE
                   END-IF
               WHEN 'SY' MOVE 'USE TRANID SPACE FIVE DIGITS' TO WS-LINE
               WHEN 'IV' MOVE 'USE FIVE DIGITS' TO WS-LINE
               WHEN 'NF' MOVE 'ACCOUNT NOT FOUND' TO WS-LINE
               WHEN 'VR' MOVE 'CHECK REQUEST VERSION' TO WS-LINE
               WHEN 'FM' MOVE 'CHECK ACCOUNT FORMAT' TO WS-LINE
               WHEN OTHER MOVE 'INQUIRY UNAVAILABLE' TO WS-LINE
           END-EVALUATE
           MOVE LENGTH OF WS-LINE TO WS-LEN
           EXEC CICS SEND TEXT FROM(WS-LINE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               EXEC CICS ABEND ABCODE('A1SN') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
       FAULT.
           DISPLAY 'BNKQ10 ' WS-STAGE ' ' WS-RC ' ' WS-R2
           INITIALIZE Q-OUT
           MOVE 'ER' TO Q-STATUS.
       VIA-CHANNEL.
           MOVE 'PUT ASK' TO WS-STAGE
           MOVE LENGTH OF Q-IN TO WS-FULL
           EXEC CICS PUT CONTAINER('ASK') CHANNEL('BANK10')
               FROM(Q-IN) FLENGTH(WS-FULL) BIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM FAULT
               EXIT PARAGRAPH
           END-IF
           MOVE 'LINK GATE' TO WS-STAGE
           EXEC CICS LINK PROGRAM('BKC10') CHANNEL('BANK10')
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM FAULT
               EXIT PARAGRAPH
           END-IF
           MOVE 'GET ANSWER' TO WS-STAGE
           MOVE LENGTH OF Q-OUT TO WS-FULL
           EXEC CICS GET CONTAINER('ANSWER') CHANNEL('BANK10')
               INTO(Q-OUT) FLENGTH(WS-FULL)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL) OR WS-FULL NOT = 31
               PERFORM FAULT
           END-IF.
