      *> ============================================================
      *> Module : 06 - Editing & USAGE Clause
      *> Program: M06P02_PACKED
      *> Topics : COMP-3 deep dive - storage savings, arithmetic,
      *>          MOVE between USAGE types, banking calculations
      *> Compile : cobc -x M06P02_PACKED.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M06P02-PACKED.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- DISPLAY versions (file-record style) ----
       01  WS-ACCT-DISPLAY.
           05  WS-ACCT-ID-D       PIC 9(9).
           05  WS-ACCT-BAL-D      PIC S9(9)V99.
           05  WS-ACCT-RATE-D     PIC S9(3)V9(5).

      *> ---- COMP-3 versions (working-storage style) ----
       01  WS-ACCT-PACKED.
           05  WS-ACCT-ID-P       PIC 9(9)     COMP-3.
           05  WS-ACCT-BAL-P      PIC S9(9)V99 COMP-3.
           05  WS-ACCT-RATE-P     PIC S9(3)V9(5) COMP-3.

      *> ---- COMP counter ----
       01  WS-RECORD-COUNT     PIC S9(9) COMP VALUE ZERO.

      *> ---- Calculation results in COMP-3 ----
       01  WS-INTEREST         PIC S9(9)V99 COMP-3 VALUE ZERO.
       01  WS-NEW-BALANCE      PIC S9(9)V99 COMP-3 VALUE ZERO.
       01  WS-FEE              PIC S9(7)V99 COMP-3 VALUE 25.00.

      *> ---- Display fields for output ----
       01  WS-EDIT-MONEY       PIC $$$,$$$,$$9.99.
       01  WS-EDIT-RATE        PIC 9.99999.
       01  WS-EDIT-COUNT       PIC ZZ9.

      *> ---- Bank accounts (input data) ----
       01  WS-BANK-DATA.
           05  FILLER PIC X(40)
               VALUE "100000001|0001500.00|0.04500".
           05  FILLER PIC X(40)
               VALUE "100000002|0050000.00|0.05000".
           05  FILLER PIC X(40)
               VALUE "100000003|0125000.00|0.05500".

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M06P02 - COMP-3 Packed Decimal ==="
           DISPLAY " "

      *> ---- 1. Storage size comparison ----
           DISPLAY "--- Storage Size Comparison ---"
           DISPLAY "WS-ACCT-DISPLAY total bytes: "
                   FUNCTION LENGTH(WS-ACCT-DISPLAY)
           DISPLAY "WS-ACCT-PACKED  total bytes: "
                   FUNCTION LENGTH(WS-ACCT-PACKED)
           DISPLAY " "
           DISPLAY "  Field-by-field:"
           DISPLAY "    ID    9(9):     DISPLAY="
                   FUNCTION LENGTH(WS-ACCT-ID-D)
                   "  COMP-3="
                   FUNCTION LENGTH(WS-ACCT-ID-P)
           DISPLAY "    BAL   S9(9)V99: DISPLAY="
                   FUNCTION LENGTH(WS-ACCT-BAL-D)
                   "  COMP-3="
                   FUNCTION LENGTH(WS-ACCT-BAL-P)
           DISPLAY "    RATE  S9(3)V9(5):DISPLAY="
                   FUNCTION LENGTH(WS-ACCT-RATE-D)
                   "  COMP-3="
                   FUNCTION LENGTH(WS-ACCT-RATE-P)

           DISPLAY " "
           DISPLAY "--- Account 1: simulating file-to-WS flow ---"

      *> ---- 2. The standard pattern: MOVE DISPLAY -> COMP-3 ----
           MOVE 100000001  TO WS-ACCT-ID-D
           MOVE 1500.00    TO WS-ACCT-BAL-D
           MOVE 0.04500    TO WS-ACCT-RATE-D

      *> Implicit USAGE conversion via MOVE
           MOVE WS-ACCT-ID-D    TO WS-ACCT-ID-P
           MOVE WS-ACCT-BAL-D   TO WS-ACCT-BAL-P
           MOVE WS-ACCT-RATE-D  TO WS-ACCT-RATE-P

           ADD 1 TO WS-RECORD-COUNT

           DISPLAY "Account ID    : " WS-ACCT-ID-P
           MOVE WS-ACCT-BAL-P  TO WS-EDIT-MONEY
           DISPLAY "Balance       : " WS-EDIT-MONEY
           MOVE WS-ACCT-RATE-P TO WS-EDIT-RATE
           DISPLAY "Interest rate : " WS-EDIT-RATE

      *> ---- 3. COMP-3 arithmetic (exact decimal) ----
           COMPUTE WS-INTEREST = WS-ACCT-BAL-P * WS-ACCT-RATE-P
           COMPUTE WS-NEW-BALANCE =
                   WS-ACCT-BAL-P + WS-INTEREST - WS-FEE

           MOVE WS-INTEREST    TO WS-EDIT-MONEY
           DISPLAY "Interest      : " WS-EDIT-MONEY
           MOVE WS-FEE         TO WS-EDIT-MONEY
           DISPLAY "Less fee      : " WS-EDIT-MONEY
           MOVE WS-NEW-BALANCE TO WS-EDIT-MONEY
           DISPLAY "New balance   : " WS-EDIT-MONEY

           DISPLAY " "
           DISPLAY "--- Account 2 (larger balance) ---"
           MOVE 100000002  TO WS-ACCT-ID-P
           MOVE 50000.00   TO WS-ACCT-BAL-P
           MOVE 0.05000    TO WS-ACCT-RATE-P
           ADD 1 TO WS-RECORD-COUNT

           COMPUTE WS-INTEREST = WS-ACCT-BAL-P * WS-ACCT-RATE-P
           COMPUTE WS-NEW-BALANCE =
                   WS-ACCT-BAL-P + WS-INTEREST - WS-FEE

           DISPLAY "Account ID    : " WS-ACCT-ID-P
           MOVE WS-ACCT-BAL-P  TO WS-EDIT-MONEY
           DISPLAY "Balance       : " WS-EDIT-MONEY
           MOVE WS-INTEREST    TO WS-EDIT-MONEY
           DISPLAY "Interest      : " WS-EDIT-MONEY
           MOVE WS-NEW-BALANCE TO WS-EDIT-MONEY
           DISPLAY "New balance   : " WS-EDIT-MONEY

           DISPLAY " "
           DISPLAY "--- Account 3 (premium tier) ---"
           MOVE 100000003  TO WS-ACCT-ID-P
           MOVE 125000.00  TO WS-ACCT-BAL-P
           MOVE 0.05500    TO WS-ACCT-RATE-P
           ADD 1 TO WS-RECORD-COUNT

           COMPUTE WS-INTEREST = WS-ACCT-BAL-P * WS-ACCT-RATE-P
           COMPUTE WS-NEW-BALANCE =
                   WS-ACCT-BAL-P + WS-INTEREST - WS-FEE

           DISPLAY "Account ID    : " WS-ACCT-ID-P
           MOVE WS-ACCT-BAL-P  TO WS-EDIT-MONEY
           DISPLAY "Balance       : " WS-EDIT-MONEY
           MOVE WS-INTEREST    TO WS-EDIT-MONEY
           DISPLAY "Interest      : " WS-EDIT-MONEY
           MOVE WS-NEW-BALANCE TO WS-EDIT-MONEY
           DISPLAY "New balance   : " WS-EDIT-MONEY

           DISPLAY " "
           DISPLAY "--- Summary ---"
           MOVE WS-RECORD-COUNT TO WS-EDIT-COUNT
           DISPLAY "Records processed (COMP counter): "
                   WS-EDIT-COUNT

           GOBACK.
       END PROGRAM M06P02-PACKED.
