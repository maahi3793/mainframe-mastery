       IDENTIFICATION DIVISION.
       PROGRAM-ID. VS02GET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCT-KSDS ASSIGN TO BANKKSDS
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS ACCT-KEY
               FILE STATUS IS WS-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  ACCT-KSDS
           RECORD CONTAINS 34 CHARACTERS.
       01  ACCT-RECORD.
           05 ACCT-KEY             PIC X(5).
           05 ACCT-NAME            PIC X(20).
           05 ACCT-CENTS           PIC 9(9).
       WORKING-STORAGE SECTION.
       01  WS-STATUS               PIC X(2).
       01  WS-WANTED               PIC X(5).
       01  WS-EXPECTED             PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO RETURN-CODE
           OPEN INPUT ACCT-KSDS
           IF WS-STATUS NOT = '00'
               DISPLAY 'ERROR|OPEN|' WS-STATUS
               MOVE 8 TO RETURN-CODE
               GOBACK
           END-IF
           PERFORM RUN-LOOKUPS
           CLOSE ACCT-KSDS
           IF WS-STATUS NOT = '00'
               DISPLAY 'ERROR|CLOSE|' WS-STATUS
               MOVE 8 TO RETURN-CODE
           END-IF
           GOBACK.
       RUN-LOOKUPS.
           MOVE '10001' TO WS-WANTED
           MOVE '00' TO WS-EXPECTED
           PERFORM READ-ONE-ACCOUNT
           MOVE '30003' TO WS-WANTED
           PERFORM READ-ONE-ACCOUNT
           MOVE '99999' TO WS-WANTED
           MOVE '23' TO WS-EXPECTED
           PERFORM READ-ONE-ACCOUNT.
       READ-ONE-ACCOUNT.
           MOVE WS-WANTED TO ACCT-KEY
           READ ACCT-KSDS KEY IS ACCT-KEY
           IF WS-STATUS NOT = WS-EXPECTED
               DISPLAY 'ERROR|READ|' WS-WANTED '|' WS-STATUS
               MOVE 8 TO RETURN-CODE
               EXIT PARAGRAPH
           END-IF
           IF WS-STATUS = '00'
               DISPLAY 'READ|' WS-WANTED '|' WS-STATUS '|'
                   FUNCTION TRIM(ACCT-NAME TRAILING) '|' ACCT-CENTS
           ELSE
               DISPLAY 'READ|' WS-WANTED '|' WS-STATUS
           END-IF.
