      *> ============================================================
      *> Module : 10 - Arrays & Tables
      *> Program: M10P02_SEARCH
      *> Topics : SEARCH (linear) and SEARCH ALL (binary), INDEXED BY,
      *>          ASCENDING KEY, AT END, WHEN
      *> Compile : cobc -x M10P02_SEARCH.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M10P02-SEARCH.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Sorted employee table for SEARCH ALL ----
       01  WS-EMP-VALUES.
           05  FILLER PIC X(30) VALUE
               "10001Grace Hopper        ".
           05  FILLER PIC X(30) VALUE
               "10002Alan Turing         ".
           05  FILLER PIC X(30) VALUE
               "10003Ada Lovelace        ".
           05  FILLER PIC X(30) VALUE
               "10005Linus Torvalds      ".
           05  FILLER PIC X(30) VALUE
               "10008Donald Knuth        ".
           05  FILLER PIC X(30) VALUE
               "10013Edsger Dijkstra     ".
           05  FILLER PIC X(30) VALUE
               "10021John von Neumann    ".
           05  FILLER PIC X(30) VALUE
               "10034Margaret Hamilton   ".

       01  WS-EMP-TABLE REDEFINES WS-EMP-VALUES.
           05  WS-EMP OCCURS 8 TIMES
                  ASCENDING KEY IS WS-EMP-ID
                  INDEXED BY EMP-IDX.
               10  WS-EMP-ID    PIC 9(5).
               10  WS-EMP-NAME  PIC X(25).

      *> ---- Search target ----
       77  WS-SEARCH-ID      PIC 9(5).
       77  WS-COMPARES       PIC 9(3) VALUE ZERO.

      *> ---- For comparison demo ----
       77  WS-IDX-VAL        PIC 9(3).

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M10P02 - SEARCH & SEARCH ALL Demo ==="
           DISPLAY " "

      *> ===== Show the table =====
           DISPLAY "--- The sorted table (8 employees) ---"
           PERFORM 1000-SHOW-TABLE
           DISPLAY " "

      *> ===== 1. SEARCH ALL on existing key =====
           DISPLAY "--- 1. SEARCH ALL for ID=10013 ---"
           MOVE 10013 TO WS-SEARCH-ID
           PERFORM 2000-BINARY-SEARCH
           DISPLAY " "

      *> ===== 2. SEARCH ALL on first entry =====
           DISPLAY "--- 2. SEARCH ALL for ID=10001 (first entry) ---"
           MOVE 10001 TO WS-SEARCH-ID
           PERFORM 2000-BINARY-SEARCH
           DISPLAY " "

      *> ===== 3. SEARCH ALL on last entry =====
           DISPLAY "--- 3. SEARCH ALL for ID=10034 (last entry) ---"
           MOVE 10034 TO WS-SEARCH-ID
           PERFORM 2000-BINARY-SEARCH
           DISPLAY " "

      *> ===== 4. SEARCH ALL for missing ID =====
           DISPLAY "--- 4. SEARCH ALL for ID=99999 (not present) ---"
           MOVE 99999 TO WS-SEARCH-ID
           PERFORM 2000-BINARY-SEARCH
           DISPLAY " "

      *> ===== 5. SEARCH (linear) for existing =====
           DISPLAY "--- 5. SEARCH (linear) for ID=10021 ---"
           MOVE 10021 TO WS-SEARCH-ID
           PERFORM 3000-LINEAR-SEARCH
           DISPLAY " "

      *> ===== 6. SEARCH (linear) for missing =====
           DISPLAY "--- 6. SEARCH (linear) for ID=77777 ---"
           MOVE 77777 TO WS-SEARCH-ID
           PERFORM 3000-LINEAR-SEARCH
           DISPLAY " "

      *> ===== 7. INDEX manipulation demo =====
           DISPLAY "--- 7. INDEX manipulation with SET ---"
           SET EMP-IDX TO 1
           SET WS-IDX-VAL TO EMP-IDX
           DISPLAY "After SET EMP-IDX TO 1:    idx-val=" WS-IDX-VAL
                   " name=" WS-EMP-NAME(EMP-IDX)

           SET EMP-IDX UP BY 3
           SET WS-IDX-VAL TO EMP-IDX
           DISPLAY "After SET EMP-IDX UP BY 3: idx-val=" WS-IDX-VAL
                   " name=" WS-EMP-NAME(EMP-IDX)

           SET EMP-IDX DOWN BY 2
           SET WS-IDX-VAL TO EMP-IDX
           DISPLAY "After SET EMP-IDX DOWN BY 2: idx-val=" WS-IDX-VAL
                   " name=" WS-EMP-NAME(EMP-IDX)

           GOBACK.

      *> ============================================================
      *> Helper: display the entire table
      *> ============================================================
       1000-SHOW-TABLE.
           PERFORM VARYING EMP-IDX FROM 1 BY 1 UNTIL EMP-IDX > 8
               DISPLAY "  pos=" WS-EMP-ID(EMP-IDX) "  "
                              WS-EMP-NAME(EMP-IDX)
           END-PERFORM.

      *> ============================================================
      *> Binary search via SEARCH ALL
      *> ============================================================
       2000-BINARY-SEARCH.
           SEARCH ALL WS-EMP
               AT END
                   DISPLAY "  NOT FOUND: " WS-SEARCH-ID
               WHEN WS-EMP-ID(EMP-IDX) = WS-SEARCH-ID
                   DISPLAY "  FOUND at position "
                           EMP-IDX ": "
                           WS-EMP-NAME(EMP-IDX)
           END-SEARCH.

      *> ============================================================
      *> Linear search via SEARCH (must SET index first)
      *> ============================================================
       3000-LINEAR-SEARCH.
           SET EMP-IDX TO 1
           SEARCH WS-EMP
               AT END
                   DISPLAY "  NOT FOUND: " WS-SEARCH-ID
               WHEN WS-EMP-ID(EMP-IDX) = WS-SEARCH-ID
                   DISPLAY "  FOUND at position "
                           EMP-IDX ": "
                           WS-EMP-NAME(EMP-IDX)
           END-SEARCH.

       END PROGRAM M10P02-SEARCH.
