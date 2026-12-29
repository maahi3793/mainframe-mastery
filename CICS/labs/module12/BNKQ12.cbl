       IDENTIFICATION DIVISION.
       PROGRAM-ID. BNKQ12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY B04SET.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01  WS-STATE.
           05 WS-VERSION PIC X(2) VALUE '12'.
           05 WS-LAST    PIC X(5) VALUE '-----'.
           05 WS-AFTER   PIC X(4) VALUE '0000'.
       COPY DFHAID.
       01  WS-RC        PIC S9(8) COMP.
       01  WS-R2        PIC S9(8) COMP.
       01  WS-LEN       PIC S9(4) COMP.
       01  WS-KEY       PIC X(5).
       01  HV-AFTER     PIC S9(9) COMP-5.
       01  HV-LINE      PIC S9(9) COMP-5.
       01  HV-COUNT     PIC S9(9) COMP-5.
       01  HV-ID        PIC X(8).
       01  HV-OP        PIC X.
       01  HV-FROM      PIC X(5).
       01  HV-TO        PIC X(5).
       01  HV-TO-IND    PIC S9(4) COMP-5.
       01  HV-AMT       PIC S9(7)V99 COMP-3.
       01  HV-AMT-IND   PIC S9(4) COMP-5.
       01  HV-STATUS    PIC X.
       01  WS-SIDE      PIC X(4).
       01  WS-EDIT      PIC ZZZZZZ9.99.
       01  WS-PRICE     PIC X(10).
       01  WS-MESSAGE   PIC X(60).
       01  WS-STATUS    PIC X VALUE 'I'.
       01  WS-CODE      PIC -9(9).
       01  WS-AFTER-NUM PIC 9(4).
       01  WS-SQL-STEP  PIC X(6).
       01  WS-QUIT      PIC X VALUE 'N'.
       01  WS-GOODBYE   PIC X(18) VALUE 'BANK INQUIRY ENDED'.
       01  WS-STEP      PIC X(8).
       01  WS-SNAPSHOT.
           05 WS-SAVED-STEP PIC X(8).
           05 WS-SAVED-RC   PIC -9(8).
           05 WS-SAVED-R2   PIC -9(8).
       LINKAGE SECTION.
       01  DFHCOMMAREA PIC X(11).
       PROCEDURE DIVISION.
           EXEC SQL
               DECLARE H12 CURSOR FOR
                 SELECT T.SOURCE_LINE, T.TXN_ID, T.OPERATION,
                        T.FROM_ACCOUNT, T.TO_ACCOUNT,
                        T.AMOUNT, O.STATUS
                   FROM BANK_TXN T JOIN BANK_OUTCOME O
                     ON O.SOURCE_LINE = T.SOURCE_LINE
                  WHERE T.SOURCE_LINE > :HV-AFTER
                    AND (T.FROM_ACCOUNT = :WS-KEY
                      OR T.TO_ACCOUNT = :WS-KEY)
                  ORDER BY T.SOURCE_LINE
                  FOR READ ONLY
           END-EXEC
           MOVE LENGTH OF WS-STATE TO WS-LEN
           EVALUATE TRUE
               WHEN EIBCALEN = ZERO
                   MOVE 'HISTORY - ENTER ACCOUNT ID' TO WS-MESSAGE
               WHEN EIBCALEN NOT = WS-LEN
                   MOVE 'STATE RESET - REENTER KEY' TO WS-MESSAGE
               WHEN DFHCOMMAREA(1:2) NOT = '12'
                   MOVE 'STATE RESET - REENTER KEY' TO WS-MESSAGE
               WHEN OTHER
                   MOVE DFHCOMMAREA(3:5) TO WS-LAST
                   MOVE DFHCOMMAREA(8:4) TO WS-AFTER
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
                   MOVE '0000' TO WS-AFTER
                   MOVE 'CLEARED - ENTER ID' TO WS-MESSAGE
               WHEN EIBAID = DFHPF8
                   EVALUATE TRUE
                       WHEN WS-RC = DFHRESP(NORMAL) AND KEYINL > 0
                           MOVE 'USE ENTER FOR A NEW ID'
                             TO WS-MESSAGE
                       WHEN WS-LAST NOT NUMERIC
                       WHEN WS-AFTER NOT NUMERIC
                           MOVE 'ENTER ACCOUNT ID FIRST'
                             TO WS-MESSAGE
                       WHEN OTHER
                           MOVE WS-LAST TO WS-KEY
                           PERFORM LOAD-HISTORY
                   END-EVALUATE
               WHEN EIBAID NOT = DFHENTER
                   MOVE 'USE ENTER, PF8 OR PF3' TO WS-MESSAGE
               WHEN WS-RC = DFHRESP(MAPFAIL) OR KEYINL = 0
                   MOVE 'ENTER AN ACCOUNT ID' TO WS-MESSAGE
               WHEN KEYINL NOT = 5 OR KEYINI IS NOT NUMERIC
                   MOVE 'USE FIVE DIGITS' TO WS-MESSAGE
               WHEN OTHER
                   MOVE KEYINI TO WS-KEY
                   MOVE '-----' TO WS-LAST
                   MOVE '0000' TO WS-AFTER
                   PERFORM CHECK-MASTER
           END-EVALUATE.
       CHECK-MASTER.
           MOVE 'MASTER' TO WS-SQL-STEP
           EXEC SQL
               SELECT COUNT(*) INTO :HV-COUNT
                 FROM BANK_ACCOUNT WHERE ACCOUNT_ID = :WS-KEY
           END-EXEC
           EVALUATE TRUE
               WHEN SQLCODE NOT = 0 OR SQLWARN0 NOT = SPACE
                   PERFORM SQL-FAILED
               WHEN HV-COUNT = 0
                   MOVE 'ACCOUNT NOT FOUND' TO WS-MESSAGE
               WHEN OTHER
                   MOVE WS-KEY TO WS-LAST
                   PERFORM LOAD-HISTORY
           END-EVALUATE.
       LOAD-HISTORY.
           MOVE FUNCTION NUMVAL(WS-AFTER) TO HV-AFTER
           MOVE 'OPEN' TO WS-SQL-STEP
           EXEC SQL OPEN H12 END-EXEC
           IF SQLCODE NOT = 0
               PERFORM SQL-FAILED
               EXIT PARAGRAPH
           END-IF
           IF SQLWARN0 = 'W'
               PERFORM SQL-FAILED
           ELSE
               PERFORM FETCH-ROW
           END-IF
           MOVE 'CLOSE' TO WS-SQL-STEP
           EXEC SQL CLOSE H12 END-EXEC
           IF SQLCODE NOT = 0 OR SQLWARN0 NOT = SPACE
               PERFORM SQL-FAILED
           END-IF
           EVALUATE WS-STATUS
               WHEN 'R'
                   MOVE HV-LINE TO WS-AFTER-NUM
                   MOVE WS-AFTER-NUM TO WS-AFTER
                   PERFORM FORMAT-ROW
               WHEN 'E'
                   MOVE 'END OF HISTORY - ENTER TO RESTART'
                     TO WS-MESSAGE
           END-EVALUATE.
       FETCH-ROW.
           MOVE 'FETCH' TO WS-SQL-STEP
           EXEC SQL
               FETCH H12 INTO :HV-LINE, :HV-ID, :HV-OP,
                   :HV-FROM, :HV-TO :HV-TO-IND,
                   :HV-AMT :HV-AMT-IND, :HV-STATUS
           END-EXEC
           EVALUATE TRUE
               WHEN SQLCODE = 100 AND SQLWARN0 = SPACE
                   MOVE 'E' TO WS-STATUS
               WHEN SQLCODE NOT = 0 OR SQLWARN0 NOT = SPACE
                   PERFORM SQL-FAILED
               WHEN HV-LINE <= HV-AFTER OR HV-LINE > 9999
                   MOVE 'F' TO WS-STATUS
                   MOVE 'CHECK SOURCE LINE RANGE' TO WS-MESSAGE
               WHEN OTHER
                   MOVE 'R' TO WS-STATUS
           END-EVALUATE.
       FORMAT-ROW.
           MOVE 'FROM' TO WS-SIDE
           IF HV-TO-IND = ZERO
               IF HV-TO = WS-KEY
                   IF HV-FROM = WS-KEY
                       MOVE 'BOTH' TO WS-SIDE
                   ELSE
                       MOVE 'TO' TO WS-SIDE
                   END-IF
               END-IF
           END-IF
           IF HV-AMT-IND < ZERO
               MOVE 'MISSING' TO WS-PRICE
           ELSE
               MOVE HV-AMT TO WS-EDIT
               MOVE WS-EDIT TO WS-PRICE
           END-IF
           MOVE SPACES TO WS-MESSAGE
           STRING WS-AFTER SPACE HV-ID SPACE HV-OP SPACE
                  WS-SIDE SPACE WS-PRICE SPACE HV-STATUS
                  DELIMITED BY SIZE INTO WS-MESSAGE
           END-STRING.
       SQL-FAILED.
           MOVE SQLCODE TO WS-CODE
           DISPLAY 'BQ12 ' WS-SQL-STEP ' CODE=' WS-CODE
               ' STATE=' SQLSTATE ' WARN=' SQLWARN0
           MOVE 'F' TO WS-STATUS
           MOVE 'HISTORY UNAVAILABLE - REF BQ12D' TO WS-MESSAGE.
       SAVE-ERROR.
           MOVE WS-STEP TO WS-SAVED-STEP
           MOVE WS-RC TO WS-SAVED-RC
           MOVE WS-R2 TO WS-SAVED-R2
           DISPLAY 'BQ12 ' WS-SAVED-STEP ' RC=' WS-SAVED-RC
               ' R2=' WS-SAVED-R2.
       SEND-PANEL.
           MOVE LOW-VALUES TO B04MAPO
           MOVE WS-LAST TO LASTOKO
           MOVE WS-MESSAGE TO NARRO
           MOVE 'ENTER=START PF8=NEXT PF3=EXIT LINE ID OP SIDE AMT A/R'
             TO HINTO
           IF WS-STATUS = 'R'
               MOVE WS-KEY TO BIDO
               MOVE 'HELD INPUT HISTORY' TO BNAMEO
           END-IF
           MOVE 'SEND MAP' TO WS-STEP
           EXEC CICS SEND MAP('B04MAP')
               MAPSET('B04SET') FROM(B04MAPO)
               ERASE FREEKB FRSET
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('BCSN') NODUMP END-EXEC
           END-IF
           MOVE 'RETURN' TO WS-STEP
           EXEC CICS RETURN TRANSID('BQ12')
               COMMAREA(WS-STATE) LENGTH(WS-LEN)
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           PERFORM SAVE-ERROR
           EXEC CICS ABEND ABCODE('BCRT') NODUMP END-EXEC.
       FINISH-SESSION.
           MOVE LENGTH OF WS-GOODBYE TO WS-LEN
           MOVE 'SEND END' TO WS-STEP
           EXEC CICS SEND TEXT FROM(WS-GOODBYE)
               LENGTH(WS-LEN) ERASE FREEKB WAIT
               RESP(WS-RC) RESP2(WS-R2)
           END-EXEC
           IF WS-RC NOT = DFHRESP(NORMAL)
               PERFORM SAVE-ERROR
               EXEC CICS ABEND ABCODE('BCEX') NODUMP END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
