      *> ============================================================
      *> Module : 05 - Picture Clause & Data Types
      *> Program: M05P01_PICTYPES
      *> Topics : All 5 data types - numeric, alphabetic,
      *>          alphanumeric, numeric edited, alpha edited
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M05P01-PICTYPES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-NUM-UNSIGNED   PIC 9(5)     VALUE 12345.
       01  WS-NUM-SIGNED     PIC S9(5)    VALUE -12345.
       01  WS-NUM-DECIMAL    PIC 9(5)V99  VALUE 12345.67.
       01  WS-NUM-MONEY      PIC S9(7)V99 VALUE -9999.99.

       01  WS-ALPHA-NAME     PIC A(15)    VALUE "Grace".

       01  WS-FULL-NAME      PIC X(25)
                                  VALUE "Mary-Jane O'Brien Jr.".
       01  WS-EMP-ID         PIC X(10)
                                  VALUE "EMP-12345".

       01  WS-EDITED-1       PIC ZZZ9.99.
       01  WS-EDITED-2       PIC $$$,$$9.99.
       01  WS-EDITED-3       PIC +9(5).99.
       01  WS-EDITED-4       PIC 9(4)/99/99.

       01  WS-PHONE          PIC XXXBXXXBXXXX.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M05P01 - 5 Data Types Demo ==="

           DISPLAY "--- NUMERIC ---"
           DISPLAY "Unsigned 9(5)    : " WS-NUM-UNSIGNED
           DISPLAY "Signed S9(5)     : " WS-NUM-SIGNED
           DISPLAY "Decimal 9(5)V99  : " WS-NUM-DECIMAL
           DISPLAY "Money S9(7)V99   : " WS-NUM-MONEY

           DISPLAY "--- ALPHABETIC ---"
           DISPLAY "PIC A(15)        : [" WS-ALPHA-NAME "]"

           DISPLAY "--- ALPHANUMERIC ---"
           DISPLAY "Full name        : [" WS-FULL-NAME "]"
           DISPLAY "Emp ID           : [" WS-EMP-ID "]"

           MOVE 12.50     TO WS-EDITED-1
           MOVE 12345.67  TO WS-EDITED-2
           MOVE -123.45   TO WS-EDITED-3
           MOVE 20261231  TO WS-EDITED-4

           DISPLAY "--- NUMERIC EDITED ---"
           DISPLAY "ZZZ9.99 (12.50)  : [" WS-EDITED-1 "]"
           DISPLAY "$$$,$$9.99       : [" WS-EDITED-2 "]"
           DISPLAY "+9(5).99 (-123.45): [" WS-EDITED-3 "]"
           DISPLAY "9(4)/99/99 date  : [" WS-EDITED-4 "]"

           MOVE "5551234567" TO WS-PHONE
           DISPLAY "--- ALPHA EDITED ---"
           DISPLAY "XXXBXXXBXXXX     : [" WS-PHONE "]"

           GOBACK.
       END PROGRAM M05P01-PICTYPES.
