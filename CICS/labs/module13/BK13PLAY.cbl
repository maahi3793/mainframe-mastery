       IDENTIFICATION DIVISION.
       PROGRAM-ID. BK13PLAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY BKACCT.
       01 CARD-IN   PIC X(80).
       01 WS-EDIT   PIC ZZZZZZ9.99.
       01 ACCEPTED  PIC 9 VALUE ZERO.
       01 REJECTED  PIC 9 VALUE ZERO.
       PROCEDURE DIVISION.
           PERFORM 4 TIMES
               MOVE SPACES TO CARD-IN
               ACCEPT CARD-IN FROM SYSIN
               MOVE CARD-IN(1:34) TO WS-ACCOUNT
               EVALUATE TRUE
                   WHEN CARD-IN(35:46) NOT = SPACES
                       PERFORM REPORT-BAD
                   WHEN BANK-ID IS NOT NUMERIC
                       PERFORM REPORT-BAD
                   WHEN BANK-AMOUNT IS NOT NUMERIC
                       PERFORM REPORT-BAD
                   WHEN OTHER
                       MOVE BANK-AMOUNT TO WS-EDIT
                       DISPLAY 'EDIT ' BANK-ID ' ' WS-EDIT
                       ADD 1 TO ACCEPTED
               END-EVALUATE
           END-PERFORM
           DISPLAY 'VALID=' ACCEPTED ' HELD=' REJECTED
           IF ACCEPTED = 3 AND REJECTED = 1
               MOVE ZERO TO RETURN-CODE
           ELSE
               MOVE 8 TO RETURN-CODE
           END-IF
           GOBACK.
       REPORT-BAD.
           ADD 1 TO REJECTED
           DISPLAY 'HOLD CARD ' BANK-ID ' BEFORE EDIT'.
