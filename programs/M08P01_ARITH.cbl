      *> ============================================================
      *> Module : 08 - Arithmetic & Conditionals
      *> Program: M08P01_ARITH
      *> Topics : ADD, SUBTRACT, MULTIPLY, DIVIDE (with REMAINDER),
      *>          COMPUTE, ROUNDED, ON SIZE ERROR
      *> Compile : cobc -x M08P01_ARITH.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M08P01-ARITH.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- ADD demo fields ----
       01  WS-A              PIC 9(5)  VALUE 100.
       01  WS-B              PIC 9(5)  VALUE 250.
       01  WS-C              PIC 9(5)  VALUE 75.
       01  WS-SUM            PIC 9(7)  VALUE ZERO.

      *> ---- SUBTRACT demo fields ----
       01  WS-BALANCE        PIC S9(7)V99 VALUE 1000.00.
       01  WS-FEE            PIC S9(5)V99 VALUE 25.00.
       01  WS-NET            PIC S9(7)V99 VALUE ZERO.

      *> ---- MULTIPLY demo fields ----
       01  WS-PRICE          PIC S9(5)V99 VALUE 12.50.
       01  WS-QTY            PIC 9(3)     VALUE 8.
       01  WS-LINE-TOTAL     PIC S9(7)V99 VALUE ZERO.

      *> ---- DIVIDE demo fields ----
       01  WS-DIVIDEND       PIC 9(5)  VALUE 17.
       01  WS-DIVISOR        PIC 9(3)  VALUE 5.
       01  WS-QUOTIENT       PIC 9(5)  VALUE ZERO.
       01  WS-REMAINDER      PIC 9(3)  VALUE ZERO.
       01  WS-ZERO-DIVISOR   PIC 9(3)  VALUE ZERO.

      *> ---- ROUNDED demo ----
       01  WS-RND-TARGET     PIC 9(3)V99 VALUE ZERO.
       01  WS-RND-TARGET2    PIC 9(3)V99 VALUE ZERO.

      *> ---- SIZE ERROR demo ----
       01  WS-SMALL-TARGET   PIC 9(3)  VALUE 999.
       01  WS-BIG-A          PIC 9(4)  VALUE 5000.
       01  WS-BIG-B          PIC 9(4)  VALUE 7000.

      *> ---- ADD CORR demo (names must match!) ----
       01  WS-DAILY.
           05  TXN-SALES     PIC 9(5)V99 VALUE 1500.50.
           05  TXN-RETURNS   PIC 9(5)V99 VALUE 50.00.
           05  TXN-TAX       PIC 9(5)V99 VALUE 127.54.

       01  WS-MONTHLY.
           05  TXN-SALES     PIC 9(7)V99 VALUE 30000.00.
           05  TXN-RETURNS   PIC 9(7)V99 VALUE 1000.00.
           05  TXN-TAX       PIC 9(7)V99 VALUE 2550.00.

      *> ---- Display fields ----
       01  WS-DISP-MONEY     PIC $$,$$$,$$9.99.
       01  WS-DISP-MONEY-NEG PIC -$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M08P01 - Arithmetic Verbs Demo ==="
           DISPLAY " "

      *> ===== 1. ADD =====
           DISPLAY "--- 1. ADD ---"
           DISPLAY "Initial: A=" WS-A " B=" WS-B " C=" WS-C
           ADD WS-A TO WS-B
           DISPLAY "After ADD A TO B:    B=" WS-B
                   "  (TO form: B = B + A)"
           ADD WS-A WS-C GIVING WS-SUM
           DISPLAY "After ADD A C GIVING SUM: SUM=" WS-SUM
                   "  (GIVING form: 100+75=175)"
           DISPLAY " "

      *> ===== 2. SUBTRACT =====
           DISPLAY "--- 2. SUBTRACT ---"
           MOVE 1000.00 TO WS-BALANCE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "Balance start:  " WS-DISP-MONEY
           SUBTRACT WS-FEE FROM WS-BALANCE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "After SUBTRACT FEE FROM BAL: " WS-DISP-MONEY
                   "  (BAL = BAL - 25)"

           SUBTRACT WS-FEE FROM WS-BALANCE GIVING WS-NET
           MOVE WS-NET TO WS-DISP-MONEY
           DISPLAY "After SUBTRACT FEE FROM BAL GIVING NET:"
                   "  NET=" WS-DISP-MONEY
           DISPLAY " "

      *> ===== 3. MULTIPLY =====
           DISPLAY "--- 3. MULTIPLY ---"
           MULTIPLY WS-PRICE BY WS-QTY GIVING WS-LINE-TOTAL
           MOVE WS-PRICE TO WS-DISP-MONEY
           DISPLAY "Price: " WS-DISP-MONEY
           DISPLAY "Qty:   " WS-QTY
           MOVE WS-LINE-TOTAL TO WS-DISP-MONEY
           DISPLAY "MULTIPLY PRICE BY QTY GIVING LINE: "
                   WS-DISP-MONEY
           DISPLAY " "

      *> ===== 4. DIVIDE with REMAINDER =====
           DISPLAY "--- 4. DIVIDE (BY form with REMAINDER) ---"
           DIVIDE WS-DIVIDEND BY WS-DIVISOR
                  GIVING WS-QUOTIENT REMAINDER WS-REMAINDER
           DISPLAY "DIVIDE 17 BY 5:  Q=" WS-QUOTIENT
                   "  R=" WS-REMAINDER
                   "  (17 / 5 = 3 r 2)"

      *> ---- DIVIDE INTO form (note operand order!) ----
           MOVE 100 TO WS-DIVIDEND
           DIVIDE 4 INTO WS-DIVIDEND
           DISPLAY "After DIVIDE 4 INTO 100 (in-place): "
                   WS-DIVIDEND
                   "  (100 / 4 = 25)"
           DISPLAY " "

      *> ===== 5. COMPUTE =====
           DISPLAY "--- 5. COMPUTE ---"
           COMPUTE WS-SUM = (WS-A + WS-B) * 2 - 50
           DISPLAY "COMPUTE (A+B)*2-50: " WS-SUM
                   "  ((100+350)*2-50 = 850)"

           COMPUTE WS-LINE-TOTAL = WS-PRICE ** 2
           MOVE WS-LINE-TOTAL TO WS-DISP-MONEY
           DISPLAY "COMPUTE PRICE ** 2: " WS-DISP-MONEY
                   "  (12.50^2 = 156.25)"
           DISPLAY " "

      *> ===== 6. ROUNDED demo =====
           DISPLAY "--- 6. ROUNDED behavior ---"
           DISPLAY "Computing 10 / 3 = 3.333..."
           COMPUTE WS-RND-TARGET = 10 / 3
           DISPLAY "Default (truncated): " WS-RND-TARGET
           COMPUTE WS-RND-TARGET2 ROUNDED = 10 / 3
           DISPLAY "ROUNDED            : " WS-RND-TARGET2

           DISPLAY "Computing 20 / 3 = 6.666..."
           COMPUTE WS-RND-TARGET = 20 / 3
           DISPLAY "Default (truncated): " WS-RND-TARGET
           COMPUTE WS-RND-TARGET2 ROUNDED = 20 / 3
           DISPLAY "ROUNDED            : " WS-RND-TARGET2
                   "  (rounds 6.666 up to 6.67)"
           DISPLAY " "

      *> ===== 7. SIZE ERROR =====
           DISPLAY "--- 7. ON SIZE ERROR ---"
           DISPLAY "Adding 5000+7000 into PIC 9(3) target..."
           COMPUTE WS-SMALL-TARGET = WS-BIG-A + WS-BIG-B
               ON SIZE ERROR
                   DISPLAY "  SIZE ERROR triggered! Target NOT updated."
                   DISPLAY "  WS-SMALL-TARGET still: " WS-SMALL-TARGET
               NOT ON SIZE ERROR
                   DISPLAY "  No size error."
           END-COMPUTE

      *> ---- Without protection - silent corruption ----
           DISPLAY "Without ON SIZE ERROR (silent corruption):"
           COMPUTE WS-SMALL-TARGET = WS-BIG-A + WS-BIG-B
           DISPLAY "  WS-SMALL-TARGET now: " WS-SMALL-TARGET
                   "  (5000+7000=12000, stored as 000)"
           DISPLAY " "

      *> ===== 8. Division by zero =====
           DISPLAY "--- 8. Division by zero ---"
           COMPUTE WS-QUOTIENT = 100 / WS-ZERO-DIVISOR
               ON SIZE ERROR
                   DISPLAY "  Division by zero caught!"
                   MOVE 0 TO WS-QUOTIENT
           END-COMPUTE
           DISPLAY "  Quotient set to: " WS-QUOTIENT
           DISPLAY " "

      *> ===== 9. ADD CORRESPONDING =====
           DISPLAY "--- 9. ADD CORRESPONDING ---"
           DISPLAY "Before:"
           MOVE TXN-SALES OF WS-MONTHLY TO WS-DISP-MONEY
           DISPLAY "  TXN-SALES   : " WS-DISP-MONEY
           MOVE TXN-RETURNS OF WS-MONTHLY TO WS-DISP-MONEY
           DISPLAY "  TXN-RETURNS : " WS-DISP-MONEY
           MOVE TXN-TAX OF WS-MONTHLY TO WS-DISP-MONEY
           DISPLAY "  TXN-TAX     : " WS-DISP-MONEY

           ADD CORRESPONDING WS-DAILY TO WS-MONTHLY

           DISPLAY "After ADD CORR DAILY TO MONTHLY:"
           MOVE TXN-SALES OF WS-MONTHLY TO WS-DISP-MONEY
           DISPLAY "  TXN-SALES   : " WS-DISP-MONEY "  (+1500.50)"
           MOVE TXN-RETURNS OF WS-MONTHLY TO WS-DISP-MONEY
           DISPLAY "  TXN-RETURNS : " WS-DISP-MONEY "  (+50.00)"
           MOVE TXN-TAX OF WS-MONTHLY TO WS-DISP-MONEY
           DISPLAY "  TXN-TAX     : " WS-DISP-MONEY "  (+127.54)"

           GOBACK.
       END PROGRAM M08P01-ARITH.
