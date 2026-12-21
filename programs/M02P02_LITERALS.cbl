      *> ============================================================
      *> Module : 02 - Program Structure & Coding Sheet
      *> Program: M02P02_LITERALS
      *> Topics : Alphanumeric/numeric literals, figurative
      *>          constants, ALL keyword, hex literals
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M02P02-LITERALS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- ALPHANUMERIC LITERALS ----
       01  WS-DOUBLE-QUOTE PIC X(15) VALUE "double quotes".
       01  WS-SINGLE-QUOTE PIC X(15) VALUE 'single quotes'.
       01  WS-WITH-QUOTE   PIC X(15) VALUE "It's neat".

      *> ---- NUMERIC LITERALS ----
       01  WS-POSITIVE     PIC 9(5)    VALUE 12345.
       01  WS-SIGNED       PIC S9(5)   VALUE -9999.
       01  WS-DECIMAL      PIC 9(3)V99 VALUE 123.45.

      *> ---- HEXADECIMAL LITERAL ----
       01  WS-HEX          PIC X(2)  VALUE X"4142".

      *> ---- FIGURATIVE CONSTANTS - all of them ----
       01  WS-FIG-ZERO     PIC 9(5)  VALUE ZERO.
       01  WS-FIG-SPACE    PIC X(8)  VALUE SPACE.
       01  WS-FIG-HIGH     PIC X(3)  VALUE HIGH-VALUES.
       01  WS-FIG-LOW      PIC X(3)  VALUE LOW-VALUES.
       01  WS-FIG-QUOTE    PIC X(3)  VALUE QUOTES.
       01  WS-FIG-ALL-DASH PIC X(10) VALUE ALL "-".
       01  WS-FIG-ALL-AB   PIC X(10) VALUE ALL "AB".

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== ALPHANUMERIC LITERALS ==="
           DISPLAY "Double: " WS-DOUBLE-QUOTE
           DISPLAY "Single: " WS-SINGLE-QUOTE
           DISPLAY "Apos:   " WS-WITH-QUOTE

           DISPLAY "=== NUMERIC LITERALS ==="
           DISPLAY "Positive: " WS-POSITIVE
           DISPLAY "Signed:   " WS-SIGNED
           DISPLAY "Decimal:  " WS-DECIMAL

           DISPLAY "=== HEX LITERAL ==="
           DISPLAY "X'4142' = " WS-HEX " (should be 'AB')"

           DISPLAY "=== FIGURATIVE CONSTANTS ==="
           DISPLAY "ZERO     : " WS-FIG-ZERO
           DISPLAY "SPACE    : [" WS-FIG-SPACE "]"
           DISPLAY "QUOTES   : " WS-FIG-QUOTE
           DISPLAY "ALL '-'  : " WS-FIG-ALL-DASH
           DISPLAY "ALL 'AB' : " WS-FIG-ALL-AB

           GOBACK.
       END PROGRAM M02P02-LITERALS.
