      *> ============================================================
      *> Module : 10 - Arrays & Tables
      *> Program: M10P01_TABLES
      *> Topics : OCCURS, single-dim & multi-dim tables, REDEFINES
      *>          initialization pattern, subscripts
      *> Compile : cobc -x M10P01_TABLES.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M10P01-TABLES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Single-dim table init via REDEFINES ----
       01  WS-MONTH-VALUES.
           05  FILLER PIC X(9) VALUE "January".
           05  FILLER PIC X(9) VALUE "February".
           05  FILLER PIC X(9) VALUE "March".
           05  FILLER PIC X(9) VALUE "April".
           05  FILLER PIC X(9) VALUE "May".
           05  FILLER PIC X(9) VALUE "June".
           05  FILLER PIC X(9) VALUE "July".
           05  FILLER PIC X(9) VALUE "August".
           05  FILLER PIC X(9) VALUE "September".
           05  FILLER PIC X(9) VALUE "October".
           05  FILLER PIC X(9) VALUE "November".
           05  FILLER PIC X(9) VALUE "December".

       01  WS-MONTHS REDEFINES WS-MONTH-VALUES.
           05  WS-MONTH PIC X(9) OCCURS 12 TIMES.

      *> ---- Group-item table ----
       01  WS-EMPLOYEES.
           05  WS-EMP OCCURS 5 TIMES.
               10  WS-EMP-ID    PIC 9(5).
               10  WS-EMP-NAME  PIC X(20).
               10  WS-EMP-SAL   PIC S9(7)V99 COMP-3.

      *> ---- 2D table for multiplication ----
       01  WS-MULT-TABLE.
           05  WS-MROW OCCURS 5 TIMES.
               10  WS-MCELL PIC 9(3) OCCURS 5 TIMES.

      *> ---- 3D cube (region x store x product) ----
       01  WS-SALES-CUBE.
           05  WS-REGION OCCURS 2 TIMES.
               10  WS-STORE OCCURS 2 TIMES.
                   15  WS-PRODUCT-AMT PIC 9(5)
                                     OCCURS 3 TIMES.

      *> ---- Loop counters ----
       77  WS-I              PIC 9(2) VALUE ZERO.
       77  WS-J              PIC 9(2) VALUE ZERO.
       77  WS-K              PIC 9(2) VALUE ZERO.
       77  WS-VAL            PIC 9(5) VALUE ZERO.

      *> ---- Display fields ----
       01  WS-DISP-CELL      PIC ZZ9.
       01  WS-DISP-AMT       PIC $$,$$$,$$9.99.
       01  WS-DISP-VAL       PIC ZZZZ9.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M10P01 - OCCURS Tables Demo ==="
           DISPLAY " "

      *> ===== 1. Single-dim table access =====
           DISPLAY "--- 1. Months table (12 entries) ---"
           DISPLAY "WS-MONTH(1):  [" WS-MONTH(1) "]"
           DISPLAY "WS-MONTH(7):  [" WS-MONTH(7) "]"
           DISPLAY "WS-MONTH(12): [" WS-MONTH(12) "]"

           DISPLAY " "
           DISPLAY "--- All months via PERFORM VARYING ---"
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
               DISPLAY "  Month " WS-I ": " WS-MONTH(WS-I)
           END-PERFORM
           DISPLAY " "

      *> ===== 2. Populate group-item table =====
           DISPLAY "--- 2. Employee table (group items) ---"
           MOVE 10001 TO WS-EMP-ID(1)
           MOVE "Grace Hopper"     TO WS-EMP-NAME(1)
           MOVE 125000.00          TO WS-EMP-SAL(1)

           MOVE 10002 TO WS-EMP-ID(2)
           MOVE "Alan Turing"      TO WS-EMP-NAME(2)
           MOVE 95000.00           TO WS-EMP-SAL(2)

           MOVE 10003 TO WS-EMP-ID(3)
           MOVE "Ada Lovelace"     TO WS-EMP-NAME(3)
           MOVE 85000.00           TO WS-EMP-SAL(3)

           MOVE 10004 TO WS-EMP-ID(4)
           MOVE "Linus Torvalds"   TO WS-EMP-NAME(4)
           MOVE 200000.00          TO WS-EMP-SAL(4)

           MOVE 10005 TO WS-EMP-ID(5)
           MOVE "Donald Knuth"     TO WS-EMP-NAME(5)
           MOVE 175000.00          TO WS-EMP-SAL(5)

           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
               MOVE WS-EMP-SAL(WS-I) TO WS-DISP-AMT
               DISPLAY "  Emp " WS-I ": "
                       WS-EMP-ID(WS-I) " "
                       WS-EMP-NAME(WS-I) " "
                       WS-DISP-AMT
           END-PERFORM
           DISPLAY " "

      *> ===== 3. 2D multiplication table populate + display =====
           DISPLAY "--- 3. 5x5 multiplication table ---"

      *>     Populate via VARYING ... AFTER (1 stmt nested loop)
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
                   AFTER   WS-J FROM 1 BY 1 UNTIL WS-J > 5
               COMPUTE WS-MCELL(WS-I, WS-J) = WS-I * WS-J
           END-PERFORM

      *>     Display
           DISPLAY "         c=1  c=2  c=3  c=4  c=5"
           DISPLAY "       --------------------------"
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
               DISPLAY "  r=" WS-I "  " WITH NO ADVANCING
               PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 5
                   MOVE WS-MCELL(WS-I, WS-J) TO WS-DISP-CELL
                   DISPLAY WS-DISP-CELL "  " WITH NO ADVANCING
               END-PERFORM
               DISPLAY " "
           END-PERFORM
           DISPLAY " "

      *> ===== 4. 3D cube populate + traverse =====
           DISPLAY "--- 4. 3D sales cube (2 regions x 2 stores"
                   " x 3 products) ---"

      *>     Populate with synthetic values
           MOVE 1000 TO WS-VAL
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
                   AFTER   WS-J FROM 1 BY 1 UNTIL WS-J > 2
                   AFTER   WS-K FROM 1 BY 1 UNTIL WS-K > 3
               MOVE WS-VAL TO WS-PRODUCT-AMT(WS-I, WS-J, WS-K)
               ADD 100 TO WS-VAL
           END-PERFORM

      *>     Display
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
               DISPLAY "  Region " WS-I ":"
               PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 2
                   DISPLAY "    Store " WS-J ": "
                                       WITH NO ADVANCING
                   PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
                       MOVE WS-PRODUCT-AMT(WS-I, WS-J, WS-K)
                            TO WS-DISP-VAL
                       DISPLAY "[P" WS-K "=" WS-DISP-VAL "]  "
                                       WITH NO ADVANCING
                   END-PERFORM
                   DISPLAY " "
               END-PERFORM
           END-PERFORM
           DISPLAY " "

      *> ===== 5. Subscript with computation =====
           DISPLAY "--- 5. Subscript arithmetic ---"
           MOVE 3 TO WS-I
           DISPLAY "Month at WS-I=" WS-I "      : " WS-MONTH(WS-I)
           DISPLAY "Month at WS-I+1: " WS-MONTH(WS-I + 1)

           GOBACK.

       END PROGRAM M10P01-TABLES.
