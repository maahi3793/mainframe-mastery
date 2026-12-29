       IDENTIFICATION DIVISION.
       PROGRAM-ID. BKC10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RC     PIC S9(8) COMP.
       01 WS-R2     PIC S9(8) COMP.
       01 WS-FULL PIC S9(8) COMP.
       01 WS-PACKET.
       COPY BK10REQ.
       PROCEDURE DIVISION.
           INITIALIZE WS-PACKET
           MOVE LENGTH OF Q-IN TO WS-FULL
           EXEC CICS GET CONTAINER('ASK')
               INTO(Q-IN) FLENGTH(WS-FULL)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL) OR WS-FULL NOT = 7
               DISPLAY 'BKC10 ASK ' WS-RC ' ' WS-R2 ' ' WS-FULL
               MOVE 'ER' TO Q-STATUS
           ELSE
               EXEC CICS LINK PROGRAM('BKR10')
                   COMMAREA(WS-PACKET) LENGTH(38)
                   RESP(WS-RC) RESP2(WS-R2)
               END-EXEC
               IF WS-RC NOT = DFHRESP(NORMAL)
                   DISPLAY 'BKC10 LINK ' WS-RC ' ' WS-R2
                   INITIALIZE Q-OUT
                   MOVE 'ER' TO Q-STATUS
               END-IF
           END-IF
           MOVE LENGTH OF Q-OUT TO WS-FULL
           EXEC CICS PUT CONTAINER('ANSWER')
               FROM(Q-OUT) FLENGTH(WS-FULL) BIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               DISPLAY 'BKC10 ANSWER ' WS-RC ' ' WS-R2
           END-IF
           EXEC CICS RETURN END-EXEC.
