      *> ============================================================
      *> Module : 09 - Loops & PERFORM Family
      *> Program: M09P02_NESTED
      *> Topics : VARYING with AFTER (1 statement = nested loops),
      *>          multiplication tables, 2D grid, 3D cube traversal
      *> Compile : cobc -x M09P02_NESTED.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M09P02-NESTED.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       77  WS-ROW            PIC 9(2) VALUE ZERO.
       77  WS-COL            PIC 9(2) VALUE ZERO.
       77  WS-X              PIC 9(2) VALUE ZERO.
       77  WS-Y              PIC 9(2) VALUE ZERO.
       77  WS-Z              PIC 9(2) VALUE ZERO.
       77  WS-PRODUCT        PIC 9(4) VALUE ZERO.
       77  WS-COUNT          PIC 9(4) VALUE ZERO.

      *> ---- Display fields ----
       01  WS-DISP-PROD      PIC ZZZ9.
       01  WS-DISP-COUNT     PIC ZZZ9.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M09P02 - Nested Loops with AFTER ==="
           DISPLAY " "

      *> ===== 1. MULTIPLICATION TABLE =====
           DISPLAY "--- 1. Multiplication Table (1-5 x 1-5) ---"
           DISPLAY "        c=1   c=2   c=3   c=4   c=5"
           DISPLAY "      -----------------------------"

           PERFORM 1000-PRINT-ROW
                   VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 5
           DISPLAY " "

      *> ===== 2. SINGLE-STATEMENT NESTED LOOP =====
           DISPLAY "--- 2. VARYING ... AFTER (single statement) ---"
           MOVE ZERO TO WS-COUNT
           PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 3
                   AFTER   WS-COL FROM 1 BY 1 UNTIL WS-COL > 4
               ADD 1 TO WS-COUNT
               DISPLAY "  iter " WS-COUNT
                       ": (row=" WS-ROW ", col=" WS-COL ")"
           END-PERFORM
           DISPLAY "Total iterations: " WS-COUNT
                   "  (3 rows x 4 cols = 12)"
           DISPLAY " "

      *> ===== 3. 3D CUBE TRAVERSAL =====
           DISPLAY "--- 3. Triple-nested AFTER (3D cube) ---"
           MOVE ZERO TO WS-COUNT
           PERFORM VARYING WS-X FROM 1 BY 1 UNTIL WS-X > 2
                   AFTER   WS-Y FROM 1 BY 1 UNTIL WS-Y > 2
                   AFTER   WS-Z FROM 1 BY 1 UNTIL WS-Z > 2
               ADD 1 TO WS-COUNT
               DISPLAY "  ("
                       WS-X "," WS-Y "," WS-Z
                       ")  iter=" WS-COUNT
           END-PERFORM
           DISPLAY "Total: " WS-COUNT
                   "  (2 x 2 x 2 = 8 cube vertices)"
           DISPLAY " "

      *> ===== 4. EQUIVALENT WITH NESTED PERFORMS (verbose) =====
           DISPLAY "--- 4. Same result via nested PERFORMs ---"
           MOVE ZERO TO WS-COUNT
           PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 2
               PERFORM VARYING WS-COL FROM 1 BY 1
                       UNTIL WS-COL > 2
                   ADD 1 TO WS-COUNT
                   DISPLAY "  nested: ("
                           WS-ROW "," WS-COL ") iter=" WS-COUNT
               END-PERFORM
           END-PERFORM
           DISPLAY "Same logic, 2 statements vs 1 with AFTER"

           GOBACK.

      *> ============================================================
      *> Helper paragraph for multiplication table
      *> ============================================================
       1000-PRINT-ROW.
           DISPLAY "  r=" WS-ROW " " WITH NO ADVANCING
           PERFORM 1100-PRINT-CELL
                   VARYING WS-COL FROM 1 BY 1 UNTIL WS-COL > 5
           DISPLAY " ".

       1100-PRINT-CELL.
           COMPUTE WS-PRODUCT = WS-ROW * WS-COL
           MOVE WS-PRODUCT TO WS-DISP-PROD
           DISPLAY WS-DISP-PROD WITH NO ADVANCING
           DISPLAY "  " WITH NO ADVANCING.

       END PROGRAM M09P02-NESTED.
