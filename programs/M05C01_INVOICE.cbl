      *> ============================================================
      *> Module : 05 - Picture Clause & Data Types (CUMULATIVE)
      *> Program: M05C01_INVOICE
      *> Purpose: Print a formatted invoice for a customer
      *> Cumul. : Combines M1 + M2 + M3 + M4 + M5
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M05C01-INVOICE.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-EQ-LINE        PIC X(60) VALUE ALL "=".
       01  WS-DASH-LINE      PIC X(60) VALUE ALL "-".
       01  WS-STAR-LINE      PIC X(60) VALUE ALL "*".

       01  WS-TITLE          PIC X(60)
           VALUE "        ACME CORP - INVOICE M05 CUMULATIVE".

       01  WS-CUSTOMER.
           05  WS-CUST-ID        PIC X(10) VALUE "CUST-12345".
           05  WS-CUST-NAME.
               10  WS-CUST-FIRST PIC X(15) VALUE "Grace".
               10  WS-CUST-LAST  PIC X(20) VALUE "Hopper".
           05  WS-CUST-EMAIL     PIC X(30)
                                       VALUE "grace@navy.mil".

       01  WS-ITEM-1.
           05  I1-DESC           PIC X(25) VALUE "Compiler license".
           05  I1-QTY            PIC 9(3)  VALUE 2.
           05  I1-PRICE          PIC 9(5)V99 VALUE 499.99.

       01  WS-ITEM-2.
           05  I2-DESC           PIC X(25) VALUE "Annual support".
           05  I2-QTY            PIC 9(3)  VALUE 1.
           05  I2-PRICE          PIC 9(5)V99 VALUE 1200.00.

       01  WS-ITEM-3.
           05  I3-DESC           PIC X(25) VALUE "Discount".
           05  I3-QTY            PIC 9(3)  VALUE 1.
           05  I3-PRICE          PIC S9(5)V99 VALUE -100.00.

       77  WS-LINE-TOTAL     PIC S9(7)V99 VALUE ZERO.
       77  WS-SUBTOTAL       PIC S9(7)V99 VALUE ZERO.
       77  WS-TAX            PIC S9(7)V99 VALUE ZERO.
       77  WS-GRAND-TOTAL    PIC S9(7)V99 VALUE ZERO.

       01  WS-DISP-PRICE     PIC $$$,$$9.99.
       01  WS-DISP-LINE      PIC $$$,$$9.99.
       01  WS-DISP-SUBTOTAL  PIC $$$,$$9.99.
       01  WS-DISP-TAX       PIC $$$,$$9.99.
       01  WS-DISP-GRAND     PIC $$$,$$9.99.
       01  WS-DISP-DISCOUNT  PIC -$$,$$9.99.
       01  WS-DISP-QTY       PIC ZZ9.

       01  WS-INV-DATE-RAW   PIC 9(8)   VALUE 20260508.
       01  WS-INV-DATE-FMT   PIC 9(4)/99/99.

       01  WS-PAYMENT-STATUS PIC X VALUE "P".
           88  PAID             VALUE "P".
           88  UNPAID           VALUE "U".
           88  OVERDUE          VALUE "O".

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-PRINT-HEADER
           PERFORM 2000-PRINT-CUSTOMER
           PERFORM 3000-PRINT-LINE-ITEMS
           PERFORM 4000-PRINT-TOTALS
           PERFORM 5000-PRINT-FOOTER
           GOBACK.

       HEADER-LOGIC SECTION.
       1000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           MOVE WS-INV-DATE-RAW TO WS-INV-DATE-FMT
           DISPLAY "        Invoice Date: " WS-INV-DATE-FMT
           DISPLAY WS-EQ-LINE.

       2000-PRINT-CUSTOMER.
           DISPLAY " "
           DISPLAY "BILL TO:"
           DISPLAY "  ID    : " WS-CUST-ID
           DISPLAY "  Name  : " WS-CUST-FIRST
                   " " WS-CUST-LAST
           DISPLAY "  Email : " WS-CUST-EMAIL
           DISPLAY WS-DASH-LINE.

       LINE-ITEM-LOGIC SECTION.
       3000-PRINT-LINE-ITEMS.
           DISPLAY "LINE ITEMS:"
           DISPLAY "  Description              Qty  Price"
                   "        Total"
           DISPLAY WS-DASH-LINE

           COMPUTE WS-LINE-TOTAL = I1-QTY * I1-PRICE
           MOVE I1-QTY            TO WS-DISP-QTY
           MOVE I1-PRICE          TO WS-DISP-PRICE
           MOVE WS-LINE-TOTAL     TO WS-DISP-LINE
           DISPLAY "  " I1-DESC
                   " " WS-DISP-QTY
                   "  " WS-DISP-PRICE
                   "  " WS-DISP-LINE
           ADD WS-LINE-TOTAL TO WS-SUBTOTAL

           COMPUTE WS-LINE-TOTAL = I2-QTY * I2-PRICE
           MOVE I2-QTY            TO WS-DISP-QTY
           MOVE I2-PRICE          TO WS-DISP-PRICE
           MOVE WS-LINE-TOTAL     TO WS-DISP-LINE
           DISPLAY "  " I2-DESC
                   " " WS-DISP-QTY
                   "  " WS-DISP-PRICE
                   "  " WS-DISP-LINE
           ADD WS-LINE-TOTAL TO WS-SUBTOTAL

           COMPUTE WS-LINE-TOTAL = I3-QTY * I3-PRICE
           MOVE I3-QTY            TO WS-DISP-QTY
           MOVE WS-LINE-TOTAL     TO WS-DISP-DISCOUNT
           DISPLAY "  " I3-DESC
                   " " WS-DISP-QTY
                   " " WS-DISP-DISCOUNT
                   " " WS-DISP-DISCOUNT
           ADD WS-LINE-TOTAL TO WS-SUBTOTAL.

       TOTALS-LOGIC SECTION.
       4000-PRINT-TOTALS.
           DISPLAY WS-DASH-LINE

           COMPUTE WS-TAX = WS-SUBTOTAL * 0.085
           COMPUTE WS-GRAND-TOTAL = WS-SUBTOTAL + WS-TAX

           MOVE WS-SUBTOTAL    TO WS-DISP-SUBTOTAL
           MOVE WS-TAX         TO WS-DISP-TAX
           MOVE WS-GRAND-TOTAL TO WS-DISP-GRAND

           DISPLAY "  Subtotal      : " WS-DISP-SUBTOTAL
           DISPLAY "  Tax (8.5%)    : " WS-DISP-TAX
           DISPLAY WS-DASH-LINE
           DISPLAY "  GRAND TOTAL   : " WS-DISP-GRAND
           DISPLAY WS-DASH-LINE.

       FOOTER-LOGIC SECTION.
       5000-PRINT-FOOTER.
           IF PAID
               DISPLAY "  Status: PAID - Thank you!"
           END-IF
           IF UNPAID
               DISPLAY "  Status: UNPAID - Please remit payment"
           END-IF
           IF OVERDUE
               DISPLAY "  Status: OVERDUE - Late fees may apply"
           END-IF
           DISPLAY WS-EQ-LINE
           DISPLAY "  M05 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M05C01-INVOICE.
