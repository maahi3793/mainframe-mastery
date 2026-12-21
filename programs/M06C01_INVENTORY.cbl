      *> ============================================================
      *> Module : 06 - Editing & USAGE Clause (CUMULATIVE)
      *> Program: M06C01_INVENTORY
      *> Purpose: Warehouse inventory valuation report
      *> Cumul. : Combines M1 + M2 + M3 + M4 + M5 + M6:
      *>   M1: Identification, group items
      *>   M2: Figurative constants, ALL
      *>   M3: All 4 divisions, sections in Procedure
      *>   M4: Levels 01/05/10/77/88, RENAMES
      *>   M5: PIC types, numeric edited, JUSTIFIED
      *>   M6: USAGE - DISPLAY/COMP/COMP-3 mix
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M06C01-INVENTORY.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Banner lines (M2 ALL) ----
       01  WS-EQ-LINE        PIC X(70) VALUE ALL "=".
       01  WS-DASH-LINE      PIC X(70) VALUE ALL "-".
       01  WS-STAR-LINE      PIC X(70) VALUE ALL "*".

       01  WS-TITLE          PIC X(70)
           VALUE "          ACME WAREHOUSE - INVENTORY VALUATION".

      *> ---- File-style records (DISPLAY, M5/M6) ----
       01  WS-PRODUCT-1.
           05  P1-SKU            PIC X(10) VALUE "WIDGET-001".
           05  P1-DESC           PIC X(20) VALUE "Premium Widget".
           05  P1-QTY            PIC 9(5)  VALUE 250.
           05  P1-UNIT-COST      PIC S9(5)V99 VALUE 12.50.

       01  WS-PRODUCT-2.
           05  P2-SKU            PIC X(10) VALUE "GADGET-007".
           05  P2-DESC           PIC X(20) VALUE "Smart Gadget".
           05  P2-QTY            PIC 9(5)  VALUE 80.
           05  P2-UNIT-COST      PIC S9(5)V99 VALUE 89.99.

       01  WS-PRODUCT-3.
           05  P3-SKU            PIC X(10) VALUE "DEVICE-042".
           05  P3-DESC           PIC X(20) VALUE "Heavy Device".
           05  P3-QTY            PIC 9(5)  VALUE 15.
           05  P3-UNIT-COST      PIC S9(5)V99 VALUE 1499.00.

       01  WS-PRODUCT-4.
           05  P4-SKU            PIC X(10) VALUE "TOOL-X100".
           05  P4-DESC           PIC X(20) VALUE "Precision Tool".
           05  P4-QTY            PIC 9(5)  VALUE 1200.
           05  P4-UNIT-COST      PIC S9(5)V99 VALUE 4.95.

      *> ---- Working buffer (DISPLAY - matches file) ----
       01  WS-CURRENT-DISP.
           05  WC-SKU         PIC X(10).
           05  WC-DESC        PIC X(20).
           05  WC-QTY         PIC 9(5).
           05  WC-UNIT-COST   PIC S9(5)V99.

      *> ---- Calculation fields (COMP-3 - M6 best practice) ----
       77  WS-LINE-VALUE     PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-TOTAL-VALUE    PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-AVG-VALUE      PIC S9(9)V99  COMP-3 VALUE ZERO.

      *> ---- Counters (COMP - M6 best practice) ----
       77  WS-PROD-COUNT     PIC S9(5)  COMP VALUE ZERO.
       77  WS-LOW-STOCK-CT   PIC S9(5)  COMP VALUE ZERO.
       77  WS-HIGH-VAL-CT    PIC S9(5)  COMP VALUE ZERO.

      *> ---- 88-level stock thresholds (M4) ----
       01  WS-QTY-CHECK      PIC 9(5).
           88  LOW-STOCK         VALUE 0 THRU 50.
           88  NORMAL-STOCK      VALUE 51 THRU 500.
           88  BULK-STOCK        VALUE 501 THRU 99999.

      *> ---- 88-level value tier ----
       01  WS-VAL-CHECK      PIC S9(11)V99.
           88  HIGH-VALUE-LINE   VALUE 10000.00 THRU 99999999.99.

      *> ---- Display fields (M5 numeric edited) ----
       01  WS-DISP-QTY       PIC ZZ,ZZ9.
       01  WS-DISP-COST      PIC $$,$$9.99.
       01  WS-DISP-VALUE     PIC $$,$$$,$$9.99.
       01  WS-DISP-TOTAL     PIC $$,$$$,$$9.99.
       01  WS-DISP-AVG       PIC $$,$$$,$$9.99.
       01  WS-DISP-COUNT     PIC ZZ9.

      *> ---- Stock status (M5 alphanumeric) ----
       01  WS-STATUS-MSG     PIC X(15).

      *> ---- Date display (M5 numeric edited with /) ----
       01  WS-RPT-DATE-RAW   PIC 9(8) VALUE 20260509.
       01  WS-RPT-DATE-FMT   PIC 9(4)/99/99.

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-PRINT-HEADER
           PERFORM 2000-PROCESS-INVENTORY
           PERFORM 3000-PRINT-SUMMARY
           PERFORM 4000-PRINT-FOOTER
           GOBACK.

       HEADER-LOGIC SECTION.
       1000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           MOVE WS-RPT-DATE-RAW TO WS-RPT-DATE-FMT
           DISPLAY "          Report Date: " WS-RPT-DATE-FMT
           DISPLAY WS-EQ-LINE
           DISPLAY " "
           DISPLAY "  SKU         Description           Qty  "
                   "Unit Cost      Line Value  Status"
           DISPLAY WS-DASH-LINE.

       INVENTORY-LOGIC SECTION.
       2000-PROCESS-INVENTORY.
      *>     Process each product (simulating record-at-a-time)
           MOVE WS-PRODUCT-1 TO WS-CURRENT-DISP
           PERFORM 2100-PROCESS-RECORD

           MOVE WS-PRODUCT-2 TO WS-CURRENT-DISP
           PERFORM 2100-PROCESS-RECORD

           MOVE WS-PRODUCT-3 TO WS-CURRENT-DISP
           PERFORM 2100-PROCESS-RECORD

           MOVE WS-PRODUCT-4 TO WS-CURRENT-DISP
           PERFORM 2100-PROCESS-RECORD.

       2100-PROCESS-RECORD.
      *>     The standard mainframe pattern:
      *>     DISPLAY input -> COMP-3 calc -> NUMERIC EDITED output

      *>     1. Compute line value (DISPLAY * DISPLAY into COMP-3)
           COMPUTE WS-LINE-VALUE = WC-QTY * WC-UNIT-COST

      *>     2. Accumulate total in COMP-3
           ADD WS-LINE-VALUE TO WS-TOTAL-VALUE
           ADD 1 TO WS-PROD-COUNT

      *>     3. Classify stock level
           MOVE WC-QTY TO WS-QTY-CHECK
           IF LOW-STOCK
               MOVE "LOW STOCK!"      TO WS-STATUS-MSG
               ADD 1 TO WS-LOW-STOCK-CT
           ELSE
               IF BULK-STOCK
                   MOVE "BULK"        TO WS-STATUS-MSG
               ELSE
                   MOVE "OK"          TO WS-STATUS-MSG
               END-IF
           END-IF

      *>     4. Check high-value line
           MOVE WS-LINE-VALUE TO WS-VAL-CHECK
           IF HIGH-VALUE-LINE
               ADD 1 TO WS-HIGH-VAL-CT
           END-IF

      *>     5. Format for display via NUMERIC EDITED
           MOVE WC-QTY        TO WS-DISP-QTY
           MOVE WC-UNIT-COST  TO WS-DISP-COST
           MOVE WS-LINE-VALUE TO WS-DISP-VALUE

           DISPLAY "  " WC-SKU "  " WC-DESC
                   " " WS-DISP-QTY
                   " " WS-DISP-COST
                   " " WS-DISP-VALUE
                   "  " WS-STATUS-MSG.

       SUMMARY-LOGIC SECTION.
       3000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE

      *>     Compute average value per product (COMP-3 division)
           IF WS-PROD-COUNT > 0
               COMPUTE WS-AVG-VALUE = WS-TOTAL-VALUE / WS-PROD-COUNT
           END-IF

           MOVE WS-TOTAL-VALUE TO WS-DISP-TOTAL
           MOVE WS-AVG-VALUE   TO WS-DISP-AVG
           MOVE WS-PROD-COUNT  TO WS-DISP-COUNT

           DISPLAY " "
           DISPLAY "  Total inventory value: " WS-DISP-TOTAL
           DISPLAY "  Products counted:      " WS-DISP-COUNT
           DISPLAY "  Average product value: " WS-DISP-AVG
           DISPLAY " "

           MOVE WS-LOW-STOCK-CT TO WS-DISP-COUNT
           DISPLAY "  Low-stock alerts:      " WS-DISP-COUNT
           MOVE WS-HIGH-VAL-CT  TO WS-DISP-COUNT
           DISPLAY "  High-value lines:      " WS-DISP-COUNT.

       FOOTER-LOGIC SECTION.
       4000-PRINT-FOOTER.
           DISPLAY WS-EQ-LINE
           DISPLAY "  Storage breakdown:"
           DISPLAY "    Product record (DISPLAY): "
                   FUNCTION LENGTH(WS-PRODUCT-1) " bytes"
           DISPLAY "    Line value field (COMP-3): "
                   FUNCTION LENGTH(WS-LINE-VALUE) " bytes"
           DISPLAY "    Counter (COMP):           "
                   FUNCTION LENGTH(WS-PROD-COUNT) " bytes"
           DISPLAY WS-EQ-LINE
           DISPLAY "  M06 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M06C01-INVENTORY.
