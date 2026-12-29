       IDENTIFICATION DIVISION.
       PROGRAM-ID. BKR10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY BKACCT.
       01 WS-RC     PIC S9(8) COMP.
       01 WS-R2     PIC S9(8) COMP.
       01 WS-SIZE PIC S9(4) COMP.
       LINKAGE SECTION.
       01 DFHCOMMAREA.
       COPY BK10REQ.
       PROCEDURE DIVISION.
           IF EIBCALEN NOT = LENGTH OF DFHCOMMAREA
               EXEC CICS ABEND ABCODE('A1LN') NODUMP END-EXEC
           END-IF
           INITIALIZE Q-OUT
           EVALUATE TRUE
               WHEN Q-FORMAT NOT = '01'
                   MOVE 'VR' TO Q-STATUS
               WHEN Q-KEY IS NOT NUMERIC
                   MOVE 'IV' TO Q-STATUS
               WHEN OTHER
                   PERFORM INQUIRE-ACCOUNT
           END-EVALUATE
           EXEC CICS RETURN END-EXEC.
       INQUIRE-ACCOUNT.
           MOVE LENGTH OF WS-ACCOUNT TO WS-SIZE
           EXEC CICS READ FILE('BQACCT')
               RIDFLD(Q-KEY) KEYLENGTH(5)
               INTO(WS-ACCOUNT) LENGTH(WS-SIZE)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           EVALUATE WS-RC
               WHEN DFHRESP(NORMAL)
                   IF WS-SIZE = 34 AND BANK-ID = Q-KEY
                     AND BANK-AMOUNT IS NUMERIC
                       MOVE BANK-NAME TO Q-HOLDER
                       MOVE BANK-AMOUNT TO Q-BAL
                       MOVE 'OK' TO Q-STATUS
                   ELSE
                       MOVE 'FM' TO Q-STATUS
                   END-IF
               WHEN DFHRESP(NOTFND)
                   MOVE 'NF' TO Q-STATUS
               WHEN OTHER
                   DISPLAY 'BKR10 READ ' WS-RC ' ' WS-R2
                   MOVE 'FS' TO Q-STATUS
           END-EVALUATE.
