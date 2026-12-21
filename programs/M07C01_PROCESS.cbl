      *> ============================================================
      *> Module : 07 - Statements & Data Movement (CUMULATIVE)
      *> Program: M07C01_PROCESS
      *> Purpose: Customer record processor with full data flow
      *> Cumul. : Combines M1 + M2 + M3 + M4 + M5 + M6 + M7:
      *>   M1: Identification, group items
      *>   M2: Figurative constants, ALL
      *>   M3: All 4 divisions, sections
      *>   M4: Levels 01/05/77/88
      *>   M5: PIC types, numeric edited, JUSTIFIED
      *>   M6: USAGE - DISPLAY/COMP/COMP-3
      *>   M7: ACCEPT (date), MOVE CORR, ref mod, INITIALIZE
      *> Compile : cobc -x M07C01_PROCESS.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M07C01-PROCESS.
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
           VALUE "       CUSTOMER RECORD PROCESSOR - M07 CUMULATIVE".

      *> ---- System date via ACCEPT (M7) ----
       01  WS-RUN-DATE       PIC 9(8).
       01  WS-RUN-TIME       PIC 9(8).
       01  WS-DATE-DISP      PIC 9(4)/99/99.
       01  WS-TIME-DISP      PIC 99B99B99.

      *> ---- Date components extracted via ref mod (M7) ----
       01  WS-DATE-PARTS.
           05  WS-RUN-YEAR     PIC 9(4).
           05  WS-RUN-MONTH    PIC 9(2).
           05  WS-RUN-DAY      PIC 9(2).

      *> ---- Time components ----
       01  WS-TIME-PARTS.
           05  WS-RUN-HH       PIC 9(2).
           05  WS-RUN-MM       PIC 9(2).
           05  WS-RUN-SS       PIC 9(2).

      *> ---- Input records (DISPLAY format - M6) ----
       01  WS-INPUT-1.
           05  CUST-ID         PIC 9(5)     VALUE 10001.
           05  CUST-NAME       PIC X(20)    VALUE "Grace Hopper".
           05  CUST-PHONE      PIC X(12)    VALUE "555-100-0001".
           05  CUST-BAL-RAW    PIC S9(7)V99 VALUE 2500.75.
           05  CUST-EMAIL      PIC X(25)    VALUE "grace@navy.mil".
           05  CUST-RAW-DATE   PIC X(8)     VALUE "19061209".
           05  CUST-INTERNAL   PIC X(10)    VALUE "STAFF-USE".

       01  WS-INPUT-2.
           05  CUST-ID         PIC 9(5)     VALUE 10002.
           05  CUST-NAME       PIC X(20)    VALUE "Alan Turing".
           05  CUST-PHONE      PIC X(12)    VALUE "555-100-0002".
           05  CUST-BAL-RAW    PIC S9(7)V99 VALUE 8500.00.
           05  CUST-EMAIL      PIC X(25)    VALUE "alan@enigma.gov".
           05  CUST-RAW-DATE   PIC X(8)     VALUE "19120623".
           05  CUST-INTERNAL   PIC X(10)    VALUE "MGMT-USE".

       01  WS-INPUT-3.
           05  CUST-ID         PIC 9(5)     VALUE 10003.
           05  CUST-NAME       PIC X(20)    VALUE "Ada Lovelace".
           05  CUST-PHONE      PIC X(12)    VALUE "555-100-0003".
           05  CUST-BAL-RAW    PIC S9(7)V99 VALUE 425.00.
           05  CUST-EMAIL      PIC X(25)    VALUE "ada@analytical.uk".
           05  CUST-RAW-DATE   PIC X(8)     VALUE "18151210".
           05  CUST-INTERNAL   PIC X(10)    VALUE "MGMT-USE".

      *> ---- Working buffer for current record ----
       01  WS-CURRENT-INPUT.
           05  CUST-ID         PIC 9(5).
           05  CUST-NAME       PIC X(20).
           05  CUST-PHONE      PIC X(12).
           05  CUST-BAL-RAW    PIC S9(7)V99.
           05  CUST-EMAIL      PIC X(25).
           05  CUST-RAW-DATE   PIC X(8).
           05  CUST-INTERNAL   PIC X(10).

      *> ---- Output buffer (different layout - CORR target) ----
       01  WS-OUTPUT-REC.
           05  CUST-ID         PIC 9(5)        VALUE ZERO.
           05  CUST-NAME       PIC X(20)       VALUE SPACES.
           05  CUST-PHONE      PIC X(12)       VALUE SPACES.
           05  CUST-BAL-RAW    PIC S9(9)V99 COMP-3 VALUE ZERO.
           05  CUST-EMAIL      PIC X(25)       VALUE SPACES.
           05  CUST-TIER       PIC X(8)        VALUE SPACES.
           05  CUST-AREA-CODE  PIC X(3)        VALUE SPACES.

      *> ---- COMP-3 calculation fields (M6) ----
       77  WS-RUNNING-TOTAL    PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-AVG-BALANCE      PIC S9(9)V99  COMP-3 VALUE ZERO.

      *> ---- COMP counter (M6) ----
       77  WS-REC-COUNT        PIC S9(5) COMP VALUE ZERO.

      *> ---- 88-level tier classifier (M4) ----
       01  WS-BAL-CHECK        PIC S9(7)V99.
           88  TIER-PREMIUM      VALUE 5000.00 THRU 9999999.99.
           88  TIER-STANDARD     VALUE 1000.00 THRU 4999.99.
           88  TIER-BASIC        VALUE 0.00    THRU  999.99.

      *> ---- Display fields (M5) ----
       01  WS-DISP-BAL         PIC $$,$$$,$$9.99.
       01  WS-DISP-TOTAL       PIC $$,$$$,$$9.99.
       01  WS-DISP-AVG         PIC $$,$$$,$$9.99.
       01  WS-DISP-COUNT       PIC ZZ9.
       01  WS-FORMATTED-DOB    PIC 99/99/9999.

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-INITIALIZE-RUN
           PERFORM 2000-PRINT-HEADER
           PERFORM 3000-PROCESS-RECORDS
           PERFORM 4000-PRINT-SUMMARY
           PERFORM 5000-PRINT-FOOTER
           GOBACK.

       INIT-LOGIC SECTION.
       1000-INITIALIZE-RUN.
      *>     ACCEPT system date and time (M7)
           ACCEPT WS-RUN-DATE FROM DATE YYYYMMDD
           ACCEPT WS-RUN-TIME FROM TIME

      *>     Parse via reference modification (M7)
           MOVE WS-RUN-DATE(1:4) TO WS-RUN-YEAR
           MOVE WS-RUN-DATE(5:2) TO WS-RUN-MONTH
           MOVE WS-RUN-DATE(7:2) TO WS-RUN-DAY

           MOVE WS-RUN-TIME(1:2) TO WS-RUN-HH
           MOVE WS-RUN-TIME(3:2) TO WS-RUN-MM
           MOVE WS-RUN-TIME(5:2) TO WS-RUN-SS

      *>     Format for display
           MOVE WS-RUN-DATE TO WS-DATE-DISP
           MOVE WS-RUN-TIME(1:6) TO WS-TIME-DISP.

       HEADER-LOGIC SECTION.
       2000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY "       Run Date: " WS-DATE-DISP
                   "    Time: " WS-TIME-DISP
           DISPLAY WS-EQ-LINE
           DISPLAY " "
           DISPLAY "  ID    Name                Phone        "
                   " Balance       Tier     Area"
           DISPLAY WS-DASH-LINE.

       PROCESS-LOGIC SECTION.
       3000-PROCESS-RECORDS.
      *>     Process each customer
           MOVE WS-INPUT-1 TO WS-CURRENT-INPUT
           PERFORM 3100-PROCESS-ONE-RECORD

           MOVE WS-INPUT-2 TO WS-CURRENT-INPUT
           PERFORM 3100-PROCESS-ONE-RECORD

           MOVE WS-INPUT-3 TO WS-CURRENT-INPUT
           PERFORM 3100-PROCESS-ONE-RECORD.

       3100-PROCESS-ONE-RECORD.
      *>     1. Reset output via INITIALIZE (M7)
           INITIALIZE WS-OUTPUT-REC

      *>     2. MOVE CORRESPONDING - the magic (M7)
      *>        Copies all matching fields in one statement
           MOVE CORRESPONDING WS-CURRENT-INPUT TO WS-OUTPUT-REC

      *>     3. Extract area code via reference mod (M7)
           MOVE CUST-PHONE OF WS-OUTPUT-REC(1:3)
                TO CUST-AREA-CODE OF WS-OUTPUT-REC

      *>     4. Determine tier with 88-level (M4)
           MOVE CUST-BAL-RAW OF WS-CURRENT-INPUT TO WS-BAL-CHECK
           IF TIER-PREMIUM
               MOVE "PREMIUM" TO CUST-TIER OF WS-OUTPUT-REC
           ELSE
               IF TIER-STANDARD
                   MOVE "STANDARD" TO CUST-TIER OF WS-OUTPUT-REC
               ELSE
                   MOVE "BASIC" TO CUST-TIER OF WS-OUTPUT-REC
               END-IF
           END-IF

      *>     5. Accumulate via COMP-3 arithmetic (M6)
           ADD CUST-BAL-RAW OF WS-OUTPUT-REC TO WS-RUNNING-TOTAL
           ADD 1 TO WS-REC-COUNT

      *>     6. Format and display
           MOVE CUST-BAL-RAW OF WS-OUTPUT-REC TO WS-DISP-BAL
           DISPLAY "  " CUST-ID    OF WS-OUTPUT-REC
                   " " CUST-NAME   OF WS-OUTPUT-REC
                   " " CUST-PHONE  OF WS-OUTPUT-REC
                   " " WS-DISP-BAL
                   "  " CUST-TIER     OF WS-OUTPUT-REC
                   " " CUST-AREA-CODE OF WS-OUTPUT-REC.

       SUMMARY-LOGIC SECTION.
       4000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE

      *>     Calculate average (COMP-3)
           IF WS-REC-COUNT > 0
               COMPUTE WS-AVG-BALANCE = WS-RUNNING-TOTAL
                                      / WS-REC-COUNT
           END-IF

           MOVE WS-RUNNING-TOTAL TO WS-DISP-TOTAL
           MOVE WS-AVG-BALANCE   TO WS-DISP-AVG
           MOVE WS-REC-COUNT     TO WS-DISP-COUNT

           DISPLAY " "
           DISPLAY "  Records processed:  " WS-DISP-COUNT
           DISPLAY "  Total balance:      " WS-DISP-TOTAL
           DISPLAY "  Average balance:    " WS-DISP-AVG.

       FOOTER-LOGIC SECTION.
       5000-PRINT-FOOTER.
           DISPLAY WS-EQ-LINE
           DISPLAY "  Notes from this run:"
           DISPLAY "    - ACCEPT FROM DATE YYYYMMDD used (Y2K-safe)"
           DISPLAY "    - MOVE CORRESPONDING used to copy 5 fields"
           DISPLAY "    - Reference mod (1:3) extracted area code"
           DISPLAY "    - INITIALIZE reset output between records"
           DISPLAY "    - CUST-INTERNAL not copied (no output match)"
           DISPLAY WS-EQ-LINE
           DISPLAY "  M07 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M07C01-PROCESS.
