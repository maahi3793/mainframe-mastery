       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ03.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-BANK-SEED.
           05 FILLER PIC X(34) VALUE
              '10001Grace Hopper        000100000'.
           05 FILLER PIC X(34) VALUE
              '20002Alan Turing         000050000'.
           05 FILLER PIC X(34) VALUE
              '30003Ada Lovelace        000000000'.
       01  WS-ACCOUNTS REDEFINES WS-BANK-SEED.
           05 WS-ACCOUNT OCCURS 3 TIMES.
              10 WS-ACCOUNT-ID    PIC X(5).
              10 WS-ACCOUNT-NAME  PIC X(20).
              10 WS-BALANCE       PIC 9(7)V99.

       01  WS-SCREEN.
           05 WS-HEADING PIC X(79) VALUE
              'BANKING TRAINING - OPENING BALANCES'.
           05 WS-PRINT-ROW OCCURS 3 TIMES.
              10 WS-PRINT-ID      PIC X(5).
              10 FILLER          PIC X VALUE SPACE.
              10 WS-PRINT-NAME    PIC X(20).
              10 WS-PRINT-BALANCE PIC ZZZ9.99.
              10 FILLER          PIC X(46) VALUE SPACES.
       01  WS-ROW                PIC S9(4) COMP-5.
       01  WS-SEND-LENGTH        PIC S9(4) COMP-5.
       01  WS-RESP               PIC S9(9) COMP-5.
       01  WS-RESP2              PIC S9(9) COMP-5.

       PROCEDURE DIVISION.
           PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 3
               MOVE WS-ACCOUNT-ID(WS-ROW) TO WS-PRINT-ID(WS-ROW)
               MOVE WS-ACCOUNT-NAME(WS-ROW)
                 TO WS-PRINT-NAME(WS-ROW)
               MOVE WS-BALANCE(WS-ROW) TO WS-PRINT-BALANCE(WS-ROW)
           END-PERFORM

           MOVE LENGTH OF WS-SCREEN TO WS-SEND-LENGTH
           EXEC CICS SEND TEXT
               FROM(WS-SCREEN)
               LENGTH(WS-SEND-LENGTH)
               ERASE DEFAULT FREEKB WAIT
               RESP(WS-RESP)
               RESP2(WS-RESP2)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
               EXEC CICS ABEND ABCODE('BQER') NODUMP END-EXEC
           END-IF

           EXEC CICS RETURN END-EXEC.
