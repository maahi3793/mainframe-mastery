      *> ============================================================
      *> Module : 13 - Sorting and Merging (CUMULATIVE M1-M13)
      *> Program: M13C01_SALES
      *> Purpose: Validate, RELEASE, SORT, RETURN and control-break.
      *> Compile: cobc -x -Wall -debug M13C01_SALES.cbl
      *> Input  : sales-unsorted.txt in the current directory
      *> Layout : customer 5 + date 8 + sequence 3 + cents 9 = 25
      *> Output : sales-report.txt and sales-rejects.txt in cwd
      *> Returns: 0 = valid, 1 = rejected data, 2 = I/O/SORT/CLI
      *> Input OPEN must succeed before either output is replaced.
      *> Demo outputs are replaced; use ordinary practice files.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M13C01-SALES.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SALES-INPUT ASSIGN TO "sales-unsorted.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-IN-STATUS.
           SELECT SALES-REPORT ASSIGN TO "sales-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REPORT-STATUS.
           SELECT SALES-REJECTS ASSIGN TO "sales-rejects.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-REJECT-STATUS.
           SELECT SALES-SORT ASSIGN TO SORT-WORK.

       DATA DIVISION.
       FILE SECTION.
       FD  SALES-INPUT
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-INPUT-LENGTH.
       01  SALES-INPUT-RECORD PIC X(256).
       FD  SALES-REPORT.
       01  SALES-REPORT-RECORD PIC X(132).
       FD  SALES-REJECTS.
       01  SALES-REJECT-RECORD PIC X(400).

      *> SD is controlled by SORT. Never OPEN or CLOSE SALES-SORT.
      *> Display digit keys sort in customer/date/sequence order.
       SD  SALES-SORT.
       01  SORT-RECORD.
           05  SORT-CUSTOMER PIC 9(5).
           05  SORT-DATE PIC 9(8).
           05  SORT-SEQUENCE PIC 9(3).
           05  SORT-AMOUNT PIC 9(7)V99.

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
       01  WS-VALID PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-READ-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-ACCEPTED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-FILTERED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-REJECTED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-RETURNED-COUNT PIC 9(7) COMP-3 VALUE ZERO.
       01  WS-LINE-NUMBER PIC 9(7).
       01  WS-REASON PIC X(60).

      *> Numeric views are used only after length/class checks (M11).
       01  WS-INPUT-BUFFER PIC X(256).
       01  WS-SALE REDEFINES WS-INPUT-BUFFER.
           05  SALE-CUSTOMER PIC 9(5).
           05  SALE-DATE PIC 9(8).
           05  SALE-SEQUENCE PIC 9(3).
           05  SALE-AMOUNT PIC 9(7)V99.
           05  FILLER PIC X(231).

      *> Hold the current group separately from RETURN's record area.
       01  WS-HAVE-CUSTOMER PIC X VALUE "N".
       01  WS-CURRENT-CUSTOMER PIC 9(5).
       01  WS-CUSTOMER-TOTAL PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-GRAND-TOTAL PIC S9(15)V99 COMP-3 VALUE ZERO.
       01  WS-MONEY PIC $$,$$$,$$9.99.
       01  WS-TOTAL-DISPLAY PIC $$$,$$$,$$$,$$$,$$$,$$9.99.
       01  WS-COUNT-DISPLAY PIC ZZZZZZ9.
       01  WS-REPORT-LINE PIC X(132).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M13C01_SALES (no arguments)"
               MOVE 2 TO RETURN-CODE
               GOBACK
           END-IF

      *> Business rejection state is WS-RC, not SORT-RETURN.
           MOVE ZERO TO SORT-RETURN
           SORT SALES-SORT
               ON ASCENDING KEY SORT-CUSTOMER SORT-DATE
                   SORT-SEQUENCE
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS 1000-INPUT-PROCEDURE
               OUTPUT PROCEDURE IS 5000-OUTPUT-PROCEDURE
           IF SORT-RETURN NOT = ZERO
               DISPLAY "SORT failed: SORT-RETURN=" SORT-RETURN
               MOVE 2 TO WS-RC
           END-IF
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-INPUT-PROCEDURE.
      *> SORT calls this paragraph. Its natural end returns to SORT.
      *> Read a real file, validate/filter, then RELEASE accepted rows.
           OPEN INPUT SALES-INPUT
           IF WS-IN-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-IN-STATUS
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-IN-OPEN
               OPEN OUTPUT SALES-REJECTS
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT OPEN failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REJECT-OPEN
                   PERFORM UNTIL INPUT-EXHAUSTED OR WS-RC = 2
                       READ SALES-INPUT
                       EVALUATE WS-IN-STATUS
                           WHEN "00"
                               ADD 1 TO WS-READ-COUNT
                               MOVE SALES-INPUT-RECORD
                                   TO WS-INPUT-BUFFER
                               PERFORM 8100-VALIDATE-SALE
                               IF WS-VALID = "Y"
                                   IF SALE-AMOUNT = ZERO
                                       ADD 1 TO WS-FILTERED-COUNT
                                   ELSE
                                       MOVE WS-INPUT-BUFFER(1:25)
                                           TO SORT-RECORD
                                       RELEASE SORT-RECORD
                                       IF SORT-RETURN = ZERO
                                           ADD 1
                                             TO WS-ACCEPTED-COUNT
                                       ELSE
                                           DISPLAY "RELEASE failed"
                                           MOVE 2 TO WS-RC
                                       END-IF
                                   END-IF
                               END-IF
                           WHEN "04"
                               ADD 1 TO WS-READ-COUNT
                               MOVE SALES-INPUT-RECORD
                                   TO WS-INPUT-BUFFER
                               MOVE "INVALID PHYSICAL LENGTH"
                                   TO WS-REASON
                               PERFORM 8200-REJECT-SALE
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
           PERFORM 8900-CLOSE-INPUTS.

       5000-OUTPUT-PROCEDURE.
      *> Do not replace a report after input or SORT failed.
      *> RETURN is executed here, inside the output procedure.
           IF SORT-RETURN NOT = ZERO MOVE 2 TO WS-RC END-IF
           IF WS-RC NOT = 2
               OPEN OUTPUT SALES-REPORT
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT OPEN failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               ELSE
                   MOVE "Y" TO WS-REPORT-OPEN
                   MOVE "SORTED CUSTOMER SALES REPORT"
                       TO WS-REPORT-LINE
                   PERFORM 8700-WRITE-REPORT
                   PERFORM UNTIL SORT-EXHAUSTED OR WS-RC = 2
                       RETURN SALES-SORT
                           AT END
                               SET SORT-EXHAUSTED TO TRUE
                           NOT AT END
                               IF SORT-RETURN = ZERO
                                   PERFORM 8300-PROCESS-RETURNED
                               END-IF
                       END-RETURN
                       IF SORT-RETURN NOT = ZERO
                           DISPLAY "RETURN failed: " SORT-RETURN
                           MOVE 2 TO WS-RC
                       END-IF
                   END-PERFORM
                   IF WS-RC NOT = 2
                       IF WS-HAVE-CUSTOMER = "Y"
                           PERFORM 8400-CUSTOMER-SUBTOTAL
                       ELSE
                           MOVE "NO ACCEPTED SALES"
                               TO WS-REPORT-LINE
                           PERFORM 8700-WRITE-REPORT
                       END-IF
                       IF WS-RETURNED-COUNT NOT = WS-ACCEPTED-COUNT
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

       8100-VALIDATE-SALE.
      *> Every class test precedes numeric use of the shared bytes.
           MOVE "N" TO WS-VALID
           EVALUATE TRUE
               WHEN WS-INPUT-LENGTH NOT = 25
                   MOVE "INVALID RECORD LENGTH" TO WS-REASON
               WHEN SALE-CUSTOMER IS NOT NUMERIC
                   MOVE "NONNUMERIC CUSTOMER" TO WS-REASON
               WHEN SALE-DATE IS NOT NUMERIC
                   MOVE "NONNUMERIC DATE" TO WS-REASON
               WHEN SALE-SEQUENCE IS NOT NUMERIC
                   MOVE "NONNUMERIC SEQUENCE" TO WS-REASON
               WHEN SALE-AMOUNT IS NOT NUMERIC
                   MOVE "NONNUMERIC AMOUNT" TO WS-REASON
               WHEN OTHER
                   MOVE "Y" TO WS-VALID
           END-EVALUATE
           IF WS-VALID NOT = "Y"
               PERFORM 8200-REJECT-SALE
           END-IF.

       8200-REJECT-SALE.
           IF WS-RC NOT = 2
               ADD 1 TO WS-REJECTED-COUNT
               MOVE 1 TO WS-RC
               MOVE WS-READ-COUNT TO WS-LINE-NUMBER
               MOVE SPACES TO SALES-REJECT-RECORD
               STRING "LINE " WS-LINE-NUMBER " "
                   FUNCTION TRIM(WS-REASON) " | "
                   FUNCTION TRIM(WS-INPUT-BUFFER TRAILING)
                   INTO SALES-REJECT-RECORD
               END-STRING
               WRITE SALES-REJECT-RECORD
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT WRITE failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8300-PROCESS-RETURNED.
      *> A changed key flushes the previous customer BEFORE resetting.
           ADD 1 TO WS-RETURNED-COUNT
           IF WS-HAVE-CUSTOMER = "N"
               MOVE SORT-CUSTOMER TO WS-CURRENT-CUSTOMER
               MOVE "Y" TO WS-HAVE-CUSTOMER
           ELSE
               IF SORT-CUSTOMER NOT = WS-CURRENT-CUSTOMER
                   PERFORM 8400-CUSTOMER-SUBTOTAL
                   MOVE SORT-CUSTOMER TO WS-CURRENT-CUSTOMER
                   MOVE ZERO TO WS-CUSTOMER-TOTAL
               END-IF
           END-IF
           IF WS-RC NOT = 2
               ADD SORT-AMOUNT TO WS-CUSTOMER-TOTAL WS-GRAND-TOTAL
               MOVE SORT-AMOUNT TO WS-MONEY
               MOVE SPACES TO WS-REPORT-LINE
               STRING "DETAIL " SORT-CUSTOMER " DATE " SORT-DATE
                   " SEQ " SORT-SEQUENCE " AMOUNT " WS-MONEY
                   INTO WS-REPORT-LINE
               END-STRING
               PERFORM 8700-WRITE-REPORT
           END-IF.

       8400-CUSTOMER-SUBTOTAL.
           MOVE WS-CUSTOMER-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "CUSTOMER " WS-CURRENT-CUSTOMER
               " SUBTOTAL " WS-TOTAL-DISPLAY INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT.

       8500-SUMMARY.
      *> This includes the final customer, empty and all-filtered cases.
           MOVE WS-GRAND-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "GRAND TOTAL: " WS-TOTAL-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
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
           MOVE WS-FILTERED-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "FILTERED RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           MOVE WS-REJECTED-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-REPORT-LINE
           STRING "REJECTED RECORDS: " WS-COUNT-DISPLAY
               INTO WS-REPORT-LINE
           END-STRING
           PERFORM 8700-WRITE-REPORT
           IF WS-RC = ZERO
               MOVE "VALIDATED OK" TO WS-REPORT-LINE
               DISPLAY "VALIDATED OK"
           ELSE
               MOVE "VALIDATION FAILED - SEE sales-rejects.txt"
                   TO WS-REPORT-LINE
               DISPLAY "VALIDATION FAILED"
           END-IF
           PERFORM 8700-WRITE-REPORT
           DISPLAY "READ=" WS-READ-COUNT
               " ACCEPTED=" WS-ACCEPTED-COUNT
               " FILTERED=" WS-FILTERED-COUNT
               " REJECTED=" WS-REJECTED-COUNT.

       8700-WRITE-REPORT.
           IF WS-RC NOT = 2
               MOVE WS-REPORT-LINE TO SALES-REPORT-RECORD
               WRITE SALES-REPORT-RECORD
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8900-CLOSE-INPUTS.
           IF WS-IN-OPEN = "Y"
               CLOSE SALES-INPUT
               MOVE "N" TO WS-IN-OPEN
               IF WS-IN-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-IN-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF
           IF WS-REJECT-OPEN = "Y"
               CLOSE SALES-REJECTS
               MOVE "N" TO WS-REJECT-OPEN
               IF WS-REJECT-STATUS NOT = "00"
                   DISPLAY "REJECT CLOSE failed: " WS-REJECT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       8950-CLOSE-REPORT.
           IF WS-REPORT-OPEN = "Y"
               CLOSE SALES-REPORT
               MOVE "N" TO WS-REPORT-OPEN
               IF WS-REPORT-STATUS NOT = "00"
                   DISPLAY "REPORT CLOSE failed: " WS-REPORT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M13C01-SALES.
