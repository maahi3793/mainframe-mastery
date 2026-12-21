      *> ============================================================
      *> Module : 09 - Loops & PERFORM Family
      *> Program: M09P01_PERFORMS
      *> Topics : All 5 forms of PERFORM - simple, TIMES, UNTIL,
      *>          VARYING, inline. Plus PERFORM THRU.
      *> Compile : cobc -x M09P01_PERFORMS.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M09P01-PERFORMS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       77  WS-I              PIC 9(3) VALUE ZERO.
       77  WS-COUNTER        PIC 9(3) VALUE ZERO.
       77  WS-RETRY          PIC 9(2) VALUE ZERO.
       77  WS-DONE-FLAG      PIC X    VALUE "N".
           88  WS-DONE         VALUE "Y" FALSE "N".

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M09P01 - 5 Forms of PERFORM ==="
           DISPLAY " "

      *> ===== FORM 1: SIMPLE PERFORM =====
           DISPLAY "--- 1. Simple PERFORM (function call) ---"
           PERFORM 1000-INIT-PHASE
           PERFORM 2000-MAIN-PHASE
           PERFORM 3000-END-PHASE
           DISPLAY " "

      *> ===== FORM 2: PERFORM TIMES =====
           DISPLAY "--- 2. PERFORM TIMES (count loop) ---"
           PERFORM 4000-PRINT-DOT 5 TIMES
           DISPLAY " "
           DISPLAY " "

      *> ===== FORM 3: PERFORM UNTIL (TEST BEFORE) =====
           DISPLAY "--- 3a. PERFORM UNTIL (TEST BEFORE) ---"
           MOVE ZERO TO WS-COUNTER
           PERFORM 5000-INCREMENT
                   UNTIL WS-COUNTER >= 3
           DISPLAY "Final counter: " WS-COUNTER
           DISPLAY " "

      *> ===== FORM 3b: PERFORM UNTIL (TEST AFTER) =====
           DISPLAY "--- 3b. PERFORM UNTIL (TEST AFTER) ---"
           MOVE ZERO TO WS-RETRY
           PERFORM 6000-RETRY-OP
                   WITH TEST AFTER
                   UNTIL WS-RETRY >= 2
           DISPLAY "TEST AFTER: body ran "
                   WS-RETRY
                   " times (always at least 1)"
           DISPLAY " "

      *> ===== FORM 4: PERFORM VARYING =====
           DISPLAY "--- 4. PERFORM VARYING (for loop) ---"
           PERFORM 7000-SHOW-INDEX
                   VARYING WS-I
                   FROM 1 BY 1
                   UNTIL WS-I > 5
           DISPLAY " "

      *> ===== Counting down with negative step =====
           DISPLAY "--- VARYING with negative step ---"
           PERFORM 7000-SHOW-INDEX
                   VARYING WS-I
                   FROM 10 BY -2
                   UNTIL WS-I < 1
           DISPLAY " "

      *> ===== FORM 5: INLINE PERFORM =====
           DISPLAY "--- 5a. Inline PERFORM TIMES ---"
           PERFORM 3 TIMES
               DISPLAY "  inline iteration"
           END-PERFORM
           DISPLAY " "

           DISPLAY "--- 5b. Inline PERFORM UNTIL ---"
           SET WS-DONE TO FALSE
           MOVE ZERO TO WS-COUNTER
           PERFORM UNTIL WS-DONE OR WS-COUNTER >= 3
               ADD 1 TO WS-COUNTER
               DISPLAY "  inline UNTIL: counter=" WS-COUNTER
               IF WS-COUNTER = 2
                   DISPLAY "    (still going at 2)"
               END-IF
           END-PERFORM
           DISPLAY "Exited at counter=" WS-COUNTER
           DISPLAY " "

           DISPLAY "--- 5c. Inline PERFORM VARYING ---"
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               COMPUTE WS-COUNTER = WS-I * WS-I
               DISPLAY "  inline VARYING: I=" WS-I
                       " squared=" WS-COUNTER
           END-PERFORM
           DISPLAY " "

      *> ===== PERFORM THRU =====
           DISPLAY "--- PERFORM THRU range ---"
           PERFORM 8000-START THRU 8000-EXIT
           DISPLAY " "

           DISPLAY "=== End of M09P01 ==="
           GOBACK.

      *> ============================================================
      *> Helper paragraphs for the simple PERFORM demos
      *> ============================================================

       1000-INIT-PHASE.
           DISPLAY "  Init phase".

       2000-MAIN-PHASE.
           DISPLAY "  Main phase".

       3000-END-PHASE.
           DISPLAY "  End phase".

       4000-PRINT-DOT.
           DISPLAY "*" WITH NO ADVANCING.

       5000-INCREMENT.
           ADD 1 TO WS-COUNTER
           DISPLAY "  TEST BEFORE iter, counter=" WS-COUNTER.

       6000-RETRY-OP.
           ADD 1 TO WS-RETRY
           DISPLAY "  retry attempt " WS-RETRY.

       7000-SHOW-INDEX.
           DISPLAY "  WS-I = " WS-I.

       8000-START.
           DISPLAY "  THRU step 1".
       8000-MIDDLE.
           DISPLAY "  THRU step 2".
       8000-MORE.
           DISPLAY "  THRU step 3".
       8000-EXIT.
           EXIT.

       END PROGRAM M09P01-PERFORMS.
