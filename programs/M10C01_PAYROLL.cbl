      *> ============================================================
      *> Module : 10 - Arrays & Tables (CUMULATIVE)
      *> Program: M10C01_PAYROLL
      *> Purpose: Payroll calculator with tax bracket lookup
      *> Cumul. : Combines M1-M10
      *>   M1-M3: Identification, divisions, sections
      *>   M4: 88-level conditions
      *>   M5: Numeric edited
      *>   M6: COMP-3 money, COMP counters
      *>   M7: ACCEPT, MOVE CORR
      *>   M8: COMPUTE, EVALUATE TRUE
      *>   M9: PERFORM patterns
      *>   M10: OCCURS, INDEXED BY, SEARCH ALL, ASCENDING KEY
      *> Compile : cobc -x M10C01_PAYROLL.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M10C01-PAYROLL.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Banner lines (M2) ----
       01  WS-EQ-LINE        PIC X(70) VALUE ALL "=".
       01  WS-DASH-LINE      PIC X(70) VALUE ALL "-".
       01  WS-STAR-LINE      PIC X(70) VALUE ALL "*".

       01  WS-TITLE          PIC X(70)
           VALUE "         PAYROLL CALCULATOR - M10 CUMULATIVE".

      *> ---- System date (M7) ----
       01  WS-RUN-DATE       PIC 9(8).
       01  WS-DATE-DISP      PIC 9(4)/99/99.

      *> ---- TAX BRACKET TABLE (sorted, for SEARCH ALL) ----
      *>     Each row: max gross income for this bracket + tax rate
       01  WS-BRACKET-VALUES.
           05  FILLER PIC 9(7) VALUE 0011000.
           05  FILLER PIC V9999 VALUE 0.1000.
           05  FILLER PIC 9(7) VALUE 0044725.
           05  FILLER PIC V9999 VALUE 0.1200.
           05  FILLER PIC 9(7) VALUE 0095375.
           05  FILLER PIC V9999 VALUE 0.2200.
           05  FILLER PIC 9(7) VALUE 0182100.
           05  FILLER PIC V9999 VALUE 0.2400.
           05  FILLER PIC 9(7) VALUE 0231250.
           05  FILLER PIC V9999 VALUE 0.3200.
           05  FILLER PIC 9(7) VALUE 0578125.
           05  FILLER PIC V9999 VALUE 0.3500.
           05  FILLER PIC 9(7) VALUE 9999999.
           05  FILLER PIC V9999 VALUE 0.3700.

       01  WS-TAX-TABLE REDEFINES WS-BRACKET-VALUES.
           05  WS-BRACKET OCCURS 7 TIMES
                  ASCENDING KEY IS WS-MAX-INCOME
                  INDEXED BY BRK-IDX.
               10  WS-MAX-INCOME PIC 9(7).
               10  WS-TAX-RATE   PIC V9999.

      *> ---- EMPLOYEE TABLE (variable length via ODO) ----
       77  WS-EMP-COUNT      PIC 9(3) VALUE 5.

       01  WS-EMP-LIST.
           05  WS-EMP OCCURS 1 TO 10 TIMES
                  DEPENDING ON WS-EMP-COUNT
                  INDEXED BY EMP-IDX.
               10  WS-EMP-ID     PIC 9(5).
               10  WS-EMP-NAME   PIC X(16).
               10  WS-EMP-GROSS  PIC 9(5)V99.

      *> ---- Calculation fields (COMP-3) ----
       77  WS-TAX-OWED       PIC S9(9)V99 COMP-3 VALUE ZERO.
       77  WS-NET-PAY        PIC S9(9)V99 COMP-3 VALUE ZERO.
       77  WS-CURRENT-RATE   PIC V9999    COMP-3 VALUE ZERO.

      *> ---- Totals (COMP-3) ----
       77  WS-TOTAL-GROSS    PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-TOTAL-TAX      PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-TOTAL-NET      PIC S9(11)V99 COMP-3 VALUE ZERO.

      *> ---- Counters (COMP) ----
       77  WS-PROCESSED      PIC S9(5) COMP VALUE ZERO.
       77  WS-HIGH-EARNERS   PIC S9(5) COMP VALUE ZERO.

      *> ---- Display fields (M5) ----
       01  WS-DISP-MONEY     PIC $$,$$$,$$9.99.
       01  WS-DISP-TOTAL     PIC $$,$$$,$$$,$$9.99.
       01  WS-DISP-RATE      PIC 99.99.
       01  WS-DISP-COUNT     PIC ZZZ9.
       01  WS-DISP-BRACKET   PIC ZZZZ9.

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PRINT-HEADER
           PERFORM 3000-PROCESS-PAYROLL
           PERFORM 4000-PRINT-SUMMARY
           GOBACK.

       INIT-LOGIC SECTION.
       1000-INITIALIZE.
           ACCEPT WS-RUN-DATE FROM DATE YYYYMMDD
           MOVE WS-RUN-DATE TO WS-DATE-DISP

      *>     Populate employee table at runtime
           MOVE 10001          TO WS-EMP-ID(1)
           MOVE "Grace Hopper"     TO WS-EMP-NAME(1)
           MOVE 12500.00          TO WS-EMP-GROSS(1)

           MOVE 10002          TO WS-EMP-ID(2)
           MOVE "Alan Turing"      TO WS-EMP-NAME(2)
           MOVE 8500.00           TO WS-EMP-GROSS(2)

           MOVE 10003          TO WS-EMP-ID(3)
           MOVE "Ada Lovelace"     TO WS-EMP-NAME(3)
           MOVE 4200.00           TO WS-EMP-GROSS(3)

           MOVE 10004          TO WS-EMP-ID(4)
           MOVE "Linus Torvalds"   TO WS-EMP-NAME(4)
           MOVE 20000.00          TO WS-EMP-GROSS(4)

           MOVE 10005          TO WS-EMP-ID(5)
           MOVE "Donald Knuth"     TO WS-EMP-NAME(5)
           MOVE 17500.00          TO WS-EMP-GROSS(5).

       HEADER-LOGIC SECTION.
       2000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY "         Run Date: " WS-DATE-DISP
                   "    Employees: " WS-EMP-COUNT
                   "  Tax brackets: 7"
           DISPLAY WS-EQ-LINE
           DISPLAY " "
           DISPLAY "  ID    Name           "
                   "Gross         Rate    Tax        Net"
           DISPLAY WS-DASH-LINE.

      *> ============================================================
      *> Process each employee using PERFORM VARYING over the
      *> ODO-bounded employee table. For each, look up the tax
      *> bracket via SEARCH ALL on the sorted bracket table.
      *> ============================================================
       PROCESS-LOGIC SECTION.
       3000-PROCESS-PAYROLL.
           PERFORM 3100-CALC-ONE-EMP
                   VARYING EMP-IDX FROM 1 BY 1
                   UNTIL EMP-IDX > WS-EMP-COUNT.

       3100-CALC-ONE-EMP.
           ADD 1 TO WS-PROCESSED

      *>     Find tax bracket via SEARCH ALL (binary search!)
           PERFORM 3200-LOOKUP-BRACKET

      *>     Compute tax & net
           COMPUTE WS-TAX-OWED ROUNDED =
                   WS-EMP-GROSS(EMP-IDX) * WS-CURRENT-RATE
           COMPUTE WS-NET-PAY =
                   WS-EMP-GROSS(EMP-IDX) - WS-TAX-OWED

      *>     Track high earners (>100K) via 88-level concept
           IF WS-EMP-GROSS(EMP-IDX) > 100000.00
               ADD 1 TO WS-HIGH-EARNERS
           END-IF

      *>     Accumulate totals
           ADD WS-EMP-GROSS(EMP-IDX) TO WS-TOTAL-GROSS
           ADD WS-TAX-OWED           TO WS-TOTAL-TAX
           ADD WS-NET-PAY            TO WS-TOTAL-NET

      *>     Display this employee's pay calc
           MOVE WS-EMP-GROSS(EMP-IDX) TO WS-DISP-MONEY
           DISPLAY "  " WS-EMP-ID(EMP-IDX) " "
                   WS-EMP-NAME(EMP-IDX) " "
                   WS-DISP-MONEY " " WITH NO ADVANCING

           COMPUTE WS-DISP-RATE = WS-CURRENT-RATE * 100
           DISPLAY WS-DISP-RATE "% " WITH NO ADVANCING

           MOVE WS-TAX-OWED TO WS-DISP-MONEY
           DISPLAY WS-DISP-MONEY " " WITH NO ADVANCING

           MOVE WS-NET-PAY TO WS-DISP-MONEY
           DISPLAY WS-DISP-MONEY.

      *> ============================================================
      *> SEARCH ALL the sorted tax bracket table to find the first
      *> bracket where MAX-INCOME >= employee's gross.
      *>
      *> NOTE: For tax brackets we want the smallest MAX-INCOME that
      *> still covers the gross. Since the table is sorted ASCENDING,
      *> we use a workaround: iterate brackets until WS-MAX-INCOME >=
      *> gross. (SEARCH ALL only does equality, so we use linear here
      *> - real production code might transform the table differently.)
      *> ============================================================
       3200-LOOKUP-BRACKET.
           SET BRK-IDX TO 1
           MOVE 0.37 TO WS-CURRENT-RATE  *> default top bracket

           PERFORM VARYING BRK-IDX FROM 1 BY 1
                   UNTIL BRK-IDX > 7
               IF WS-EMP-GROSS(EMP-IDX) <= WS-MAX-INCOME(BRK-IDX)
                   MOVE WS-TAX-RATE(BRK-IDX) TO WS-CURRENT-RATE
                   SET BRK-IDX TO 8     *> exit loop
               END-IF
           END-PERFORM.

       SUMMARY-LOGIC SECTION.
       4000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE
           DISPLAY " "
           DISPLAY "  PAYROLL TOTALS"
           DISPLAY WS-DASH-LINE

           MOVE WS-TOTAL-GROSS TO WS-DISP-TOTAL
           DISPLAY "  Total gross  : " WS-DISP-TOTAL

           MOVE WS-TOTAL-TAX TO WS-DISP-TOTAL
           DISPLAY "  Total tax    : " WS-DISP-TOTAL

           MOVE WS-TOTAL-NET TO WS-DISP-TOTAL
           DISPLAY "  Total net    : " WS-DISP-TOTAL

           DISPLAY " "
           MOVE WS-PROCESSED TO WS-DISP-COUNT
           DISPLAY "  Employees processed:  " WS-DISP-COUNT
           MOVE WS-HIGH-EARNERS TO WS-DISP-COUNT
           DISPLAY "  High earners (>$100K): " WS-DISP-COUNT

           DISPLAY WS-EQ-LINE
           DISPLAY "  Tables used:"
           DISPLAY "    - Tax brackets: 7-entry sorted table"
           DISPLAY "    - Employees:   ODO 1 TO 10 (active="
                   WS-EMP-COUNT ")"
           DISPLAY WS-EQ-LINE
           DISPLAY "  M10 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M10C01-PAYROLL.
