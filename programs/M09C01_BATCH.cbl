      *> ============================================================
      *> Module : 09 - Loops & PERFORM Family (CUMULATIVE)
      *> Program: M09C01_BATCH
      *> Purpose: Batch transaction processor with classic mainframe
      *>          prime-read-then-loop pattern.
      *> Cumul. : Combines M1-M9
      *>   M1-M3: Identification, divisions, sections
      *>   M4: 88-level conditions
      *>   M5: Numeric edited
      *>   M6: COMP-3 money, COMP counters
      *>   M7: ACCEPT, MOVE CORR, INITIALIZE, ref mod
      *>   M8: COMPUTE, EVALUATE TRUE
      *>   M9: PERFORM UNTIL, prime read, VARYING, inline,
      *>        GOBACK in main, EXIT in helper
      *> Compile : cobc -x M09C01_BATCH.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M09C01-BATCH.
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
           VALUE "       BATCH TRANSACTION PROCESSOR - M09 CUMULATIVE".

      *> ---- System date (M7) ----
       01  WS-RUN-DATE       PIC 9(8).
       01  WS-DATE-DISP      PIC 9(4)/99/99.

      *> ---- Simulated transaction stream ----
      *> In a real program these would come from READ on a file.
      *> Module 12 covers actual file I/O.
       01  WS-TXN-COUNT-MAX  PIC 9(2) VALUE 8.
       01  WS-TXN-INDEX      PIC 9(2) VALUE ZERO.

       01  WS-TXN-DATA.
           05  T01.
               10  T01-ID    PIC X(8) VALUE "TXN00001".
               10  T01-TYPE  PIC X    VALUE "D".
               10  T01-AMT   PIC S9(7)V99 VALUE 1500.00.
           05  T02.
               10  T02-ID    PIC X(8) VALUE "TXN00002".
               10  T02-TYPE  PIC X    VALUE "C".
               10  T02-AMT   PIC S9(7)V99 VALUE 250.00.
           05  T03.
               10  T03-ID    PIC X(8) VALUE "TXN00003".
               10  T03-TYPE  PIC X    VALUE "D".
               10  T03-AMT   PIC S9(7)V99 VALUE 50.00.
           05  T04.
               10  T04-ID    PIC X(8) VALUE "TXN00004".
               10  T04-TYPE  PIC X    VALUE "F".
               10  T04-AMT   PIC S9(7)V99 VALUE 25.00.
           05  T05.
               10  T05-ID    PIC X(8) VALUE "TXN00005".
               10  T05-TYPE  PIC X    VALUE "C".
               10  T05-AMT   PIC S9(7)V99 VALUE 4500.00.
           05  T06.
               10  T06-ID    PIC X(8) VALUE "TXN00006".
               10  T06-TYPE  PIC X    VALUE "D".
               10  T06-AMT   PIC S9(7)V99 VALUE 800.00.
           05  T07.
               10  T07-ID    PIC X(8) VALUE "TXN00007".
               10  T07-TYPE  PIC X    VALUE "F".
               10  T07-AMT   PIC S9(7)V99 VALUE 35.00.
           05  T08.
               10  T08-ID    PIC X(8) VALUE "TXN00008".
               10  T08-TYPE  PIC X    VALUE "C".
               10  T08-AMT   PIC S9(7)V99 VALUE 1200.00.

      *> ---- Transaction array (allows indexed access) ----
       01  WS-TXN-ARRAY REDEFINES WS-TXN-DATA.
           05  WS-TXN OCCURS 8 TIMES.
               10  T-ID      PIC X(8).
               10  T-TYPE    PIC X.
               10  T-AMT     PIC S9(7)V99.

      *> ---- Current transaction buffer ----
       01  WS-CURRENT.
           05  WS-C-ID       PIC X(8).
           05  WS-C-TYPE     PIC X.
           05  WS-C-AMT      PIC S9(7)V99.

      *> ---- EOF flag (M9 prime-read pattern) ----
       01  WS-EOF-FLAG       PIC X    VALUE "N".
           88  END-OF-DATA     VALUE "Y".
           88  MORE-DATA       VALUE "N".

      *> ---- 88-level transaction type (M4) ----
       01  WS-TXN-TYPE-CHECK PIC X.
           88  IS-DEBIT        VALUE "D".
           88  IS-CREDIT       VALUE "C".
           88  IS-FEE          VALUE "F".

      *> ---- COMP-3 totals (M6) ----
       77  WS-DEBIT-TOTAL    PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-CREDIT-TOTAL   PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-FEE-TOTAL      PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-NET-POSITION   PIC S9(11)V99 COMP-3 VALUE ZERO.

      *> ---- COMP counters (M6) ----
       77  WS-DEBIT-COUNT    PIC S9(5) COMP VALUE ZERO.
       77  WS-CREDIT-COUNT   PIC S9(5) COMP VALUE ZERO.
       77  WS-FEE-COUNT      PIC S9(5) COMP VALUE ZERO.
       77  WS-TOTAL-COUNT    PIC S9(5) COMP VALUE ZERO.
       77  WS-LARGE-COUNT    PIC S9(5) COMP VALUE ZERO.

      *> ---- Display fields (M5) ----
       01  WS-DISP-AMT       PIC $$,$$$,$$9.99.
       01  WS-DISP-NET       PIC $$,$$$,$$9.99-.
       01  WS-DISP-COUNT     PIC ZZZ9.
       01  WS-DISP-CATEGORY  PIC X(8).

       PROCEDURE DIVISION.

      *> ============================================================
      *> Main control with sections (M3)
      *> ============================================================

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PRINT-HEADER
           PERFORM 3000-PROCESS-TRANSACTIONS
           PERFORM 4000-PRINT-SUMMARY
           GOBACK.

       INIT-LOGIC SECTION.
       1000-INITIALIZE.
           ACCEPT WS-RUN-DATE FROM DATE YYYYMMDD
           MOVE WS-RUN-DATE TO WS-DATE-DISP
           MOVE ZERO TO WS-TXN-INDEX.

       HEADER-LOGIC SECTION.
       2000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY "       Run Date: " WS-DATE-DISP
           DISPLAY WS-EQ-LINE
           DISPLAY " "
           DISPLAY "  TXN ID    Type        Amount     Category"
           DISPLAY WS-DASH-LINE.

      *> ============================================================
      *> Classic prime-read-then-loop pattern (M9)
      *> ============================================================

       PROCESS-LOGIC SECTION.
       3000-PROCESS-TRANSACTIONS.

      *>     1. PRIME READ (read first record before loop)
           PERFORM 3100-READ-NEXT-TXN

      *>     2. PERFORM UNTIL EOF (process current, read next)
           PERFORM 3200-PROCESS-ONE-TXN
                   UNTIL END-OF-DATA.

       3100-READ-NEXT-TXN.
      *>     Simulate file read: increment index, read from array
           ADD 1 TO WS-TXN-INDEX
           IF WS-TXN-INDEX > WS-TXN-COUNT-MAX
               SET END-OF-DATA TO TRUE
           ELSE
      *>         "Read" the record into current buffer
               MOVE T-ID   (WS-TXN-INDEX) TO WS-C-ID
               MOVE T-TYPE (WS-TXN-INDEX) TO WS-C-TYPE
               MOVE T-AMT  (WS-TXN-INDEX) TO WS-C-AMT
           END-IF.

       3200-PROCESS-ONE-TXN.
      *>     Classify and accumulate using EVALUATE TRUE (M8)
           ADD 1 TO WS-TOTAL-COUNT
           MOVE WS-C-TYPE TO WS-TXN-TYPE-CHECK

           EVALUATE TRUE
               WHEN IS-DEBIT
                   ADD WS-C-AMT TO WS-DEBIT-TOTAL
                   ADD 1 TO WS-DEBIT-COUNT
                   MOVE "DEBIT"  TO WS-DISP-CATEGORY
               WHEN IS-CREDIT
                   ADD WS-C-AMT TO WS-CREDIT-TOTAL
                   ADD 1 TO WS-CREDIT-COUNT
                   MOVE "CREDIT" TO WS-DISP-CATEGORY
               WHEN IS-FEE
                   ADD WS-C-AMT TO WS-FEE-TOTAL
                   ADD 1 TO WS-FEE-COUNT
                   MOVE "FEE"    TO WS-DISP-CATEGORY
               WHEN OTHER
                   MOVE "UNKNOWN" TO WS-DISP-CATEGORY
           END-EVALUATE

      *>     Track large transactions (over $1000)
           IF WS-C-AMT > 1000.00
               ADD 1 TO WS-LARGE-COUNT
           END-IF

      *>     Display this transaction
           MOVE WS-C-AMT TO WS-DISP-AMT
           DISPLAY "  " WS-C-ID
                   "  " WS-C-TYPE
                   "  " WS-DISP-AMT
                   "   " WS-DISP-CATEGORY

      *>     Read next (loop continues until END-OF-DATA)
           PERFORM 3100-READ-NEXT-TXN.

      *> ============================================================
      *> Summary report
      *> ============================================================

       SUMMARY-LOGIC SECTION.
       4000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE
           DISPLAY " "

      *>     Calculate net (credits - debits - fees)
           COMPUTE WS-NET-POSITION =
                   WS-CREDIT-TOTAL - WS-DEBIT-TOTAL
                                   - WS-FEE-TOTAL

           DISPLAY "  TRANSACTION SUMMARY"
           DISPLAY WS-DASH-LINE

           MOVE WS-DEBIT-TOTAL  TO WS-DISP-AMT
           MOVE WS-DEBIT-COUNT  TO WS-DISP-COUNT
           DISPLAY "  Debits  : " WS-DISP-COUNT " transactions, "
                   WS-DISP-AMT

           MOVE WS-CREDIT-TOTAL TO WS-DISP-AMT
           MOVE WS-CREDIT-COUNT TO WS-DISP-COUNT
           DISPLAY "  Credits : " WS-DISP-COUNT " transactions, "
                   WS-DISP-AMT

           MOVE WS-FEE-TOTAL    TO WS-DISP-AMT
           MOVE WS-FEE-COUNT    TO WS-DISP-COUNT
           DISPLAY "  Fees    : " WS-DISP-COUNT " transactions, "
                   WS-DISP-AMT

           DISPLAY WS-DASH-LINE
           MOVE WS-NET-POSITION TO WS-DISP-NET
           DISPLAY "  NET POSITION: " WS-DISP-NET
                   "  (credits - debits - fees)"
           DISPLAY " "

           MOVE WS-TOTAL-COUNT TO WS-DISP-COUNT
           DISPLAY "  Total transactions:    " WS-DISP-COUNT
           MOVE WS-LARGE-COUNT TO WS-DISP-COUNT
           DISPLAY "  Large transactions(>1000): " WS-DISP-COUNT

           DISPLAY WS-EQ-LINE
           DISPLAY "  M09 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M09C01-BATCH.
