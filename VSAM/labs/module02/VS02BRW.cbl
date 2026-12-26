       IDENTIFICATION DIVISION.
       PROGRAM-ID. VS02BRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCT-KSDS ASSIGN TO BANKKSDS
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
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
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO RETURN-CODE
           OPEN INPUT ACCT-KSDS
           IF WS-STATUS NOT = '00'
               DISPLAY 'ERROR|OPEN|' WS-STATUS
               MOVE 8 TO RETURN-CODE
               GOBACK
           END-IF
           PERFORM RUN-BROWSE
           CLOSE ACCT-KSDS
           IF WS-STATUS NOT = '00'
               DISPLAY 'ERROR|CLOSE|' WS-STATUS
               MOVE 8 TO RETURN-CODE
           END-IF
           GOBACK.
       RUN-BROWSE.
           MOVE '20002' TO ACCT-KEY
           START ACCT-KSDS KEY IS NOT LESS THAN ACCT-KEY
           IF WS-STATUS NOT = '00'
               DISPLAY 'ERROR|START|20002|' WS-STATUS
               MOVE 8 TO RETURN-CODE
               EXIT PARAGRAPH
           END-IF
           DISPLAY 'START|20002|' WS-STATUS
           PERFORM READ-NEXT-ACCOUNT UNTIL WS-STATUS NOT = '00'
           IF WS-STATUS NOT = '10'
               DISPLAY 'ERROR|NEXT|' WS-STATUS
               MOVE 8 TO RETURN-CODE
               EXIT PARAGRAPH
           END-IF
           DISPLAY 'NEXT|EOF|' WS-STATUS
           MOVE '99999' TO ACCT-KEY
           START ACCT-KSDS KEY IS NOT LESS THAN ACCT-KEY
           IF WS-STATUS NOT = '23'
               DISPLAY 'ERROR|START|99999|' WS-STATUS
               MOVE 8 TO RETURN-CODE
           ELSE
               DISPLAY 'START|99999|' WS-STATUS
           END-IF.
       READ-NEXT-ACCOUNT.
           READ ACCT-KSDS NEXT RECORD
           IF WS-STATUS = '00'
               DISPLAY 'NEXT|' ACCT-KEY '|' WS-STATUS '|'
                   FUNCTION TRIM(ACCT-NAME TRAILING) '|' ACCT-CENTS
           END-IF.
