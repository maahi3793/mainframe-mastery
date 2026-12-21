      *> ============================================================
      *> Module : 14 - Subprograms and Communication (CUMULATIVE)
      *> Program: M14C01_INVOICE
      *> Compile: cobc -x -Wall -debug -I programs/copybooks
      *>          -o M14C01_INVOICE programs/M14C01_INVOICE.cbl
      *> Module : compile programs/module14/M14PRICER.cbl with -m;
      *>          set COB_LIBRARY_PATH to its module directory.
      *> Input  : invoice-items.txt, exact 17 data bytes per line
      *> Layout : item5 + qty3 + unit price7(cents) + discount2(percent)
      *> Output : invoice-report.txt and invoice-rejects.txt in cwd
      *> Return : 0 valid incl empty, 1 rejects, 2 I/O/CALL/SORT/CLI
      *> Input OPEN failure preserves both existing output files.
      *> Later failures can leave partial demonstration outputs.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14C01-INVOICE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INVOICE-INPUT ASSIGN TO "invoice-items.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-IN-STATUS.
           SELECT INVOICE-REPORT ASSIGN TO "invoice-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REPORT-STATUS.
           SELECT INVOICE-REJECTS ASSIGN TO "invoice-rejects.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REJECT-STATUS.
           SELECT INVOICE-SORT ASSIGN TO "invoice-sort-work".

       DATA DIVISION.
       FILE SECTION.
       FD  INVOICE-INPUT
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-INPUT-LENGTH.
       01  INVOICE-INPUT-RECORD PIC X(256).
       FD  INVOICE-REPORT.
       01  INVOICE-REPORT-RECORD PIC X(132).
       FD  INVOICE-REJECTS.
       01  INVOICE-REJECT-RECORD PIC X(400).

      *> SORT keeps source identity so later service rejections can
      *> identify the original input line even after record ordering.
       SD  INVOICE-SORT.
       01  SORT-RECORD.
           05  SORT-ITEM PIC 9(5).
           05  SORT-SOURCE-LINE PIC 9(7).
           05  SORT-RAW PIC X(17).

       WORKING-STORAGE SECTION.
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-INPUT-LENGTH BINARY-LONG.
       01  WS-IN-STATUS PIC XX.
       01  WS-REPORT-STATUS PIC XX.
       01  WS-REJECT-STATUS PIC XX.
       01  WS-IN-OPEN PIC X VALUE "N".
       01  WS-REPORT-OPEN PIC X VALUE "N".
       01  WS-REJECT-OPEN PIC X VALUE "N".
       01  WS-INPUT-END PIC X VALUE "N".
           88  INPUT-EXHAUSTED VALUE "Y".
       01  WS-SORT-END PIC X VALUE "N".
           88  SORT-EXHAUSTED VALUE "Y".
       01  WS-RAW-VALID PIC X.
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-READ-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-RELEASED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-RETURNED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-ACCEPTED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-REJECTED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-SOURCE-LINE PIC 9(7).
       01  WS-SOURCE-RAW PIC X(256).
       01  WS-REASON PIC X(80).

      *> REDEFINES exposes fields only AFTER physical length validation.
       01  WS-INPUT-BUFFER PIC X(256).
       01  WS-RAW-ITEM REDEFINES WS-INPUT-BUFFER.
           05  IN-ITEM PIC 9(5).
           05  IN-QUANTITY PIC 9(3).
           05  IN-UNIT-PRICE PIC 9(5)V99.
           05  IN-DISCOUNT-PCT PIC 99.
           05  FILLER PIC X(239).

      *> Reuse the SAME data contract in caller and callee. Replacement
      *> renames whole groups; child field names remain unchanged.
           COPY "M14-REQUEST.cpy"
               REPLACING ==M14-REQUEST== BY ==WS-REQUEST==.
           COPY "M14-RESPONSE.cpy"
               REPLACING ==M14-RESPONSE== BY ==WS-RESPONSE==.
       01  WS-SERVICE-NAME PIC X(9) VALUE "M14PRICER".
       01  WS-CALL-STATUS BINARY-LONG VALUE ZERO.
       01  WS-CALL-FAILED PIC X VALUE "N".
       01  WS-GROSS-TOTAL PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-DISCOUNT-TOTAL PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-NET-TOTAL PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-GROSS-DISPLAY PIC $$$,$$$,$$9.99.
       01  WS-DISCOUNT-DISPLAY PIC $$$,$$$,$$9.99.
       01  WS-NET-DISPLAY PIC $$$,$$$,$$9.99.
       01  WS-TOTAL-DISPLAY PIC $$$,$$$,$$$,$$$,$$$,$$9.99.
       01  WS-COUNT-DISPLAY PIC ZZZZZZ9.
       01  WS-REPORT-LINE PIC X(132).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M14C01_INVOICE (no arguments)"
               MOVE 2 TO RETURN-CODE
               GOBACK
           END-IF
           MOVE ZERO TO SORT-RETURN
           SORT INVOICE-SORT
               ON ASCENDING KEY SORT-ITEM SORT-SOURCE-LINE
               INPUT PROCEDURE IS 1000-INPUT-PROCEDURE
               OUTPUT PROCEDURE IS 5000-OUTPUT-PROCEDURE
           IF SORT-RETURN NOT = ZERO
               DISPLAY "SORT failed: SORT-RETURN=" SORT-RETURN
               MOVE 2 TO WS-RC
           END-IF
           PERFORM 8970-CLOSE-REJECTS
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-INPUT-PROCEDURE.
      *> Natural paragraph end returns control to SORT, never GOBACK.
           OPEN INPUT INVOICE-INPUT
           IF WS-IN-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-IN-STATUS
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-IN-OPEN
               OPEN OUTPUT INVOICE-REJECTS
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT OPEN failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REJECT-OPEN
                   PERFORM UNTIL INPUT-EXHAUSTED OR WS-RC = 2
                       READ INVOICE-INPUT
                       EVALUATE WS-IN-STATUS
                           WHEN "00"
                               ADD 1 TO WS-READ-COUNT
                               MOVE INVOICE-INPUT-RECORD
                                   TO WS-INPUT-BUFFER
                               PERFORM 8100-VALIDATE-RAW
                               IF WS-RAW-VALID = "Y"
                                   MOVE IN-ITEM TO SORT-ITEM
                                   MOVE WS-READ-COUNT
                                       TO SORT-SOURCE-LINE
                                   MOVE WS-INPUT-BUFFER(1:17)
                                       TO SORT-RAW
                                   RELEASE SORT-RECORD
                                   IF SORT-RETURN = ZERO
                                       ADD 1 TO WS-RELEASED-COUNT
                                   ELSE
                                       DISPLAY "RELEASE failed"
                                       MOVE 2 TO WS-RC
                                   END-IF
                               END-IF
                           WHEN "04"
                               ADD 1 TO WS-READ-COUNT
                               MOVE WS-READ-COUNT TO WS-SOURCE-LINE
                               MOVE INVOICE-INPUT-RECORD
                                   TO WS-SOURCE-RAW
                               MOVE "INVALID PHYSICAL LENGTH"
                                   TO WS-REASON
                               PERFORM 8200-WRITE-REJECT
                           WHEN "10"
                               SET INPUT-EXHAUSTED TO TRUE
                           WHEN OTHER
                               DISPLAY "INPUT READ failed: "
                                   WS-IN-STATUS
                               MOVE 2 TO WS-RC
                       END-EVALUATE
                   END-PERFORM
               END-IF
           END-IF
           PERFORM 8900-CLOSE-INPUT.

       5000-OUTPUT-PROCEDURE.
      *> Rejects remains open: service-level rejections occur here.
           IF SORT-RETURN NOT = ZERO MOVE 2 TO WS-RC END-IF
           IF WS-RC NOT = 2
               OPEN OUTPUT INVOICE-REPORT
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT OPEN failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REPORT-OPEN
                   MOVE "PRICED INVOICE REPORT" TO WS-REPORT-LINE
                   PERFORM 8700-WRITE-REPORT
                   PERFORM UNTIL SORT-EXHAUSTED OR WS-RC = 2
                       RETURN INVOICE-SORT
                           AT END
                               SET SORT-EXHAUSTED TO TRUE
                           NOT AT END
                               IF SORT-RETURN = ZERO
                                   ADD 1 TO WS-RETURNED-COUNT
                                   PERFORM 8300-CALL-PRICER
                               END-IF
                       END-RETURN
                       IF SORT-RETURN NOT = ZERO
                           DISPLAY "RETURN failed: " SORT-RETURN
                           MOVE 2 TO WS-RC
                       END-IF
                   END-PERFORM
                   IF WS-RC NOT = 2
                       IF WS-RETURNED-COUNT NOT = WS-RELEASED-COUNT
                           DISPLAY "SORT record count mismatch"
                           MOVE 2 TO WS-RC
                       END-IF
                       IF WS-RC NOT = 2
                           PERFORM 8500-SUMMARY
                       END-IF
                   END-IF
               END-IF
           END-IF
           PERFORM 8950-CLOSE-REPORT.

       8100-VALIDATE-RAW.
      *> Parsing rejects differ from the callee's business validation.
      *> Qty zero, price zero, item zero and discount 51 are numeric;
      *> they deliberately reach the independent service validation.
           MOVE "N" TO WS-RAW-VALID
           EVALUATE TRUE
               WHEN WS-INPUT-LENGTH NOT = 17
                   MOVE "INVALID RECORD LENGTH" TO WS-REASON
               WHEN IN-ITEM IS NOT NUMERIC
                   MOVE "NONNUMERIC ITEM" TO WS-REASON
               WHEN IN-QUANTITY IS NOT NUMERIC
                   MOVE "NONNUMERIC QUANTITY" TO WS-REASON
               WHEN IN-UNIT-PRICE IS NOT NUMERIC
                   MOVE "NONNUMERIC UNIT PRICE" TO WS-REASON
               WHEN IN-DISCOUNT-PCT IS NOT NUMERIC
                   MOVE "NONNUMERIC DISCOUNT" TO WS-REASON
               WHEN OTHER
                   MOVE "Y" TO WS-RAW-VALID
           END-EVALUATE
           IF WS-RAW-VALID NOT = "Y"
               MOVE WS-READ-COUNT TO WS-SOURCE-LINE
               MOVE WS-INPUT-BUFFER TO WS-SOURCE-RAW
               PERFORM 8200-WRITE-REJECT
           END-IF.

       8200-WRITE-REJECT.
           IF WS-RC NOT = 2
               ADD 1 TO WS-REJECTED-COUNT
               MOVE 1 TO WS-RC
               MOVE SPACES TO INVOICE-REJECT-RECORD
               STRING "LINE " WS-SOURCE-LINE " "
                   FUNCTION TRIM(WS-REASON) " | "
                   FUNCTION TRIM(WS-SOURCE-RAW TRAILING)
                   INTO INVOICE-REJECT-RECORD
               END-STRING
               WRITE INVOICE-REJECT-RECORD
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT WRITE failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8300-CALL-PRICER.
      *> Rebuild every request and clear every response at the boundary.
           MOVE SORT-RAW TO WS-INPUT-BUFFER
           INITIALIZE WS-REQUEST WS-RESPONSE
           MOVE 1 TO RQ-VERSION
           MOVE LENGTH OF WS-REQUEST TO RQ-LENGTH
           MOVE IN-ITEM TO RQ-ITEM
           MOVE IN-QUANTITY TO RQ-QUANTITY
           MOVE IN-UNIT-PRICE TO RQ-UNIT-PRICE
           MOVE IN-DISCOUNT-PCT TO RQ-DISCOUNT-PCT
           MOVE ZERO TO WS-CALL-STATUS
           MOVE "N" TO WS-CALL-FAILED
           CALL WS-SERVICE-NAME
               USING BY CONTENT WS-REQUEST
                     BY REFERENCE WS-RESPONSE
               RETURNING WS-CALL-STATUS
               ON EXCEPTION
                   DISPLAY "CALL failed: " WS-SERVICE-NAME
                   MOVE "Y" TO WS-CALL-FAILED
                   MOVE 2 TO WS-RC
           END-CALL
           IF WS-CALL-FAILED NOT = "Y"
               PERFORM 8400-CHECK-RESPONSE
           END-IF.

       8400-CHECK-RESPONSE.
      *> A compatible response is still validated before numeric use.
           EVALUATE TRUE
               WHEN RS-VERSION IS NOT NUMERIC
                   PERFORM 8490-BAD-RESPONSE
               WHEN RS-VERSION NOT = 1
                   PERFORM 8490-BAD-RESPONSE
               WHEN RS-LENGTH NOT = LENGTH OF WS-RESPONSE
                   PERFORM 8490-BAD-RESPONSE
               WHEN WS-CALL-STATUS = ZERO AND RS-STATUS = "00"
                   IF RS-GROSS IS NUMERIC
                       AND RS-DISCOUNT IS NUMERIC
                       AND RS-NET IS NUMERIC
                       IF RS-GROSS > ZERO
                           AND RS-DISCOUNT <= RS-GROSS
                           AND RS-NET = RS-GROSS - RS-DISCOUNT
                           PERFORM 8450-ACCEPT-PRICED-ITEM
                       ELSE
                           PERFORM 8490-BAD-RESPONSE
                       END-IF
                   ELSE
                       PERFORM 8490-BAD-RESPONSE
                   END-IF
               WHEN WS-CALL-STATUS = 1
                   EVALUATE RS-STATUS
                       WHEN "10" WHEN "11" WHEN "20" WHEN "21"
                       WHEN "22" WHEN "23" WHEN "30"
                           MOVE SORT-SOURCE-LINE TO WS-SOURCE-LINE
                           MOVE SORT-RAW TO WS-SOURCE-RAW
                           MOVE SPACES TO WS-REASON
                           STRING "SERVICE STATUS " RS-STATUS " "
                               FUNCTION TRIM(RS-MESSAGE)
                               INTO WS-REASON
                           END-STRING
                           PERFORM 8200-WRITE-REJECT
                       WHEN OTHER
                           PERFORM 8490-BAD-RESPONSE
                   END-EVALUATE
               WHEN OTHER
                   PERFORM 8490-BAD-RESPONSE
           END-EVALUATE.

       8450-ACCEPT-PRICED-ITEM.
           ADD 1 TO WS-ACCEPTED-COUNT
           ADD RS-GROSS TO WS-GROSS-TOTAL
           ADD RS-DISCOUNT TO WS-DISCOUNT-TOTAL
           ADD RS-NET TO WS-NET-TOTAL
           MOVE RS-GROSS TO WS-GROSS-DISPLAY
           MOVE RS-DISCOUNT TO WS-DISCOUNT-DISPLAY
           MOVE RS-NET TO WS-NET-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "ITEM " RQ-ITEM " QTY " RQ-QUANTITY
               " GROSS " WS-GROSS-DISPLAY
               " DISCOUNT " WS-DISCOUNT-DISPLAY
               " NET " WS-NET-DISPLAY INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT.

       8490-BAD-RESPONSE.
           DISPLAY "Unexpected pricing response: CALL="
               WS-CALL-STATUS " STATUS=" RS-STATUS
           MOVE 2 TO WS-RC.

       8500-SUMMARY.
           MOVE WS-READ-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "READ RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           MOVE WS-ACCEPTED-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "ACCEPTED RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           MOVE WS-REJECTED-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "REJECTED RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           MOVE WS-GROSS-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "GROSS TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           MOVE WS-DISCOUNT-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "DISCOUNT TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           MOVE WS-NET-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "NET TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           IF WS-RC NOT = 2
               IF WS-RC = ZERO
                   MOVE "VALIDATED OK" TO WS-REPORT-LINE
                   DISPLAY "VALIDATED OK"
               ELSE
                   MOVE "VALIDATION FAILED - SEE invoice-rejects.txt"
                       TO WS-REPORT-LINE
                   DISPLAY "VALIDATION FAILED"
               END-IF
               PERFORM 8700-WRITE-REPORT
           END-IF
           DISPLAY "READ=" WS-READ-COUNT
               " ACCEPTED=" WS-ACCEPTED-COUNT
               " REJECTED=" WS-REJECTED-COUNT.

       8700-WRITE-REPORT.
           IF WS-RC NOT = 2
               MOVE WS-REPORT-LINE TO INVOICE-REPORT-RECORD
               WRITE INVOICE-REPORT-RECORD
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8900-CLOSE-INPUT.
           IF WS-IN-OPEN = "Y"
               CLOSE INVOICE-INPUT
               MOVE "N" TO WS-IN-OPEN
               IF WS-IN-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-IN-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8950-CLOSE-REPORT.
           IF WS-REPORT-OPEN = "Y"
               CLOSE INVOICE-REPORT
               MOVE "N" TO WS-REPORT-OPEN
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT CLOSE failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8970-CLOSE-REJECTS.
           IF WS-REJECT-OPEN = "Y"
               CLOSE INVOICE-REJECTS
               MOVE "N" TO WS-REJECT-OPEN
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT CLOSE failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M14C01-INVOICE.
