      *> ============================================================
      *> Module : 06 - Editing & USAGE Clause
      *> Program: M06P01_USAGES
      *> Topics : All USAGE types - DISPLAY, COMP, COMP-1, COMP-2,
      *>          COMP-3, COMP-5. Storage sizes via FUNCTION LENGTH.
      *> Compile : cobc -x M06P01_USAGES.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M06P01-USAGES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Same logical value (12345) in every USAGE ----
       01  WS-DISPLAY-VAL    PIC S9(5)    VALUE 12345.
       01  WS-COMP-VAL       PIC S9(5)    USAGE COMP    VALUE 12345.
       01  WS-COMP3-VAL      PIC S9(5)    USAGE COMP-3  VALUE 12345.
       01  WS-COMP5-VAL      PIC S9(5)    USAGE COMP-5  VALUE 12345.
       01  WS-COMP1-VAL      USAGE COMP-1 VALUE 12345.
       01  WS-COMP2-VAL      USAGE COMP-2 VALUE 12345.

      *> ---- Different sizes for COMP comparison ----
       01  WS-COMP-S4        PIC S9(4)  USAGE COMP.
       01  WS-COMP-S9        PIC S9(9)  USAGE COMP.
       01  WS-COMP-S18       PIC S9(18) USAGE COMP.

      *> ---- COMP-3 storage scaling ----
       01  WS-C3-S3          PIC S9(3)    USAGE COMP-3.
       01  WS-C3-S5          PIC S9(5)    USAGE COMP-3.
       01  WS-C3-S7V99       PIC S9(7)V99 USAGE COMP-3.
       01  WS-C3-S15V99      PIC S9(15)V99 USAGE COMP-3.

      *> ---- Arithmetic result holders ----
       01  WS-RESULT-DISP    PIC S9(9)    VALUE ZERO.
       01  WS-RESULT-COMP3   PIC S9(9)    USAGE COMP-3 VALUE ZERO.

      *> ---- Display fields for output ----
       01  WS-EDIT-NUM       PIC -ZZZ,ZZZ,ZZ9.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M06P01 - USAGE Storage Comparison ==="
           DISPLAY " "

           DISPLAY "--- Same value (12345), different USAGEs ---"
           DISPLAY "DISPLAY S9(5)    bytes: "
                   FUNCTION LENGTH(WS-DISPLAY-VAL)
                   "  shown: " WS-DISPLAY-VAL

           DISPLAY "COMP    S9(5)    bytes: "
                   FUNCTION LENGTH(WS-COMP-VAL)
                   "  shown: " WS-COMP-VAL

           DISPLAY "COMP-3  S9(5)    bytes: "
                   FUNCTION LENGTH(WS-COMP3-VAL)
                   "  shown: " WS-COMP3-VAL

           DISPLAY "COMP-5  S9(5)    bytes: "
                   FUNCTION LENGTH(WS-COMP5-VAL)
                   "  shown: " WS-COMP5-VAL

           DISPLAY "COMP-1  (float)  bytes: "
                   FUNCTION LENGTH(WS-COMP1-VAL)
                   "  shown: " WS-COMP1-VAL

           DISPLAY "COMP-2  (double) bytes: "
                   FUNCTION LENGTH(WS-COMP2-VAL)
                   "  shown: " WS-COMP2-VAL

           DISPLAY " "
           DISPLAY "--- COMP storage scales by digit count ---"
           DISPLAY "COMP S9(4)   bytes: " FUNCTION LENGTH(WS-COMP-S4)
           DISPLAY "COMP S9(9)   bytes: " FUNCTION LENGTH(WS-COMP-S9)
           DISPLAY "COMP S9(18)  bytes: "
                   FUNCTION LENGTH(WS-COMP-S18)

           DISPLAY " "
           DISPLAY "--- COMP-3 storage formula: ceil((n+1)/2) ---"
           DISPLAY "COMP-3 S9(3)     bytes: "
                   FUNCTION LENGTH(WS-C3-S3) " (formula: 2)"
           DISPLAY "COMP-3 S9(5)     bytes: "
                   FUNCTION LENGTH(WS-C3-S5) " (formula: 3)"
           DISPLAY "COMP-3 S9(7)V99  bytes: "
                   FUNCTION LENGTH(WS-C3-S7V99) " (formula: 5)"
           DISPLAY "COMP-3 S9(15)V99 bytes: "
                   FUNCTION LENGTH(WS-C3-S15V99) " (formula: 9)"

           DISPLAY " "
           DISPLAY "--- Arithmetic gives same result regardless ---"
           COMPUTE WS-RESULT-DISP  = WS-DISPLAY-VAL * 2
           COMPUTE WS-RESULT-COMP3 = WS-COMP3-VAL   * 2
           MOVE WS-RESULT-DISP  TO WS-EDIT-NUM
           DISPLAY "DISPLAY 12345 * 2 = " WS-EDIT-NUM
           MOVE WS-RESULT-COMP3 TO WS-EDIT-NUM
           DISPLAY "COMP-3  12345 * 2 = " WS-EDIT-NUM

           GOBACK.
       END PROGRAM M06P01-USAGES.
