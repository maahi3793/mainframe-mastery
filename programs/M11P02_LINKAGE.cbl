      *> ============================================================
      *> Module : 11 - Memory Management
      *> Program: M11P02_LINKAGE
      *> Topics : LINKAGE SECTION, PROCEDURE DIVISION USING,
      *>          BY REFERENCE (default), nested subprogram demo
      *> Compile : cobc -x M11P02_LINKAGE.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M11P02-LINKAGE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PRINCIPAL      PIC 9(7)V99 VALUE 10000.00.
       01  WS-RATE           PIC V9999    VALUE 0.05.
       01  WS-YEARS          PIC 9(2)     VALUE 5.
       01  WS-RESULT         PIC 9(9)V99  VALUE ZERO.
       01  WS-DISP-MONEY     PIC $$,$$$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M11P02 - LINKAGE SECTION Demo ==="
           DISPLAY " "

           DISPLAY "--- Before CALL ---"
           MOVE WS-PRINCIPAL TO WS-DISP-MONEY
           DISPLAY "  Principal: " WS-DISP-MONEY
           DISPLAY "  Rate     : " WS-RATE
           DISPLAY "  Years    : " WS-YEARS
           MOVE WS-RESULT TO WS-DISP-MONEY
           DISPLAY "  Result   : " WS-DISP-MONEY
                   "  (initial)"
           DISPLAY " "

      *> ---- CALL the subprogram, passing data BY REFERENCE ----
           CALL "COMPOUND-INTEREST"
                USING BY REFERENCE WS-PRINCIPAL
                                   WS-RATE
                                   WS-YEARS
                                   WS-RESULT

           DISPLAY "--- After CALL (subprogram modified WS-RESULT) ---"
           MOVE WS-PRINCIPAL TO WS-DISP-MONEY
           DISPLAY "  Principal: " WS-DISP-MONEY
                   "  (unchanged)"
           MOVE WS-RESULT TO WS-DISP-MONEY
           DISPLAY "  Result   : " WS-DISP-MONEY
                   "  (returned!)"
           DISPLAY " "

      *> ---- Call again with different inputs ----
           MOVE 50000.00 TO WS-PRINCIPAL
           MOVE 0.07     TO WS-RATE
           MOVE 10       TO WS-YEARS

           CALL "COMPOUND-INTEREST"
                USING BY REFERENCE WS-PRINCIPAL
                                   WS-RATE
                                   WS-YEARS
                                   WS-RESULT

           DISPLAY "--- Second call ---"
           MOVE WS-PRINCIPAL TO WS-DISP-MONEY
           DISPLAY "  Principal: " WS-DISP-MONEY
           DISPLAY "  Rate     : " WS-RATE
           DISPLAY "  Years    : " WS-YEARS
           MOVE WS-RESULT TO WS-DISP-MONEY
           DISPLAY "  Result   : " WS-DISP-MONEY

           GOBACK.

       END PROGRAM M11P02-LINKAGE.

      *> ============================================================
      *> Nested subprogram with LINKAGE SECTION
      *> Compounds the principal: A = P * (1 + r)^t
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    COMPOUND-INTEREST.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CALL-COUNT     PIC 9(3) VALUE ZERO.

      *> ---- LINKAGE: maps to caller's data ----
       LINKAGE SECTION.
       01  LK-PRINCIPAL      PIC 9(7)V99.
       01  LK-RATE           PIC V9999.
       01  LK-YEARS          PIC 9(2).
       01  LK-RESULT         PIC 9(9)V99.

      *> ---- USING wires PROCEDURE params to LINKAGE items ----
       PROCEDURE DIVISION USING LK-PRINCIPAL
                                LK-RATE
                                LK-YEARS
                                LK-RESULT.

       0000-CALC.
           ADD 1 TO WS-CALL-COUNT
           DISPLAY "  [SUBPROG] CALL #" WS-CALL-COUNT
                   ": computing P*(1+r)^t with"
           DISPLAY "  [SUBPROG]   P=" LK-PRINCIPAL
                   "  r=" LK-RATE
                   "  t=" LK-YEARS

      *>     Compound interest formula
           COMPUTE LK-RESULT ROUNDED =
                   LK-PRINCIPAL * (1 + LK-RATE) ** LK-YEARS

           DISPLAY "  [SUBPROG]   Returning result via LK-RESULT"
           DISPLAY "  [SUBPROG]   (modifying caller's WS-RESULT)"

           GOBACK.

       END PROGRAM COMPOUND-INTEREST.
