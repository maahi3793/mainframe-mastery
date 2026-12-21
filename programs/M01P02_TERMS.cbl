      *> ============================================================
      *> Module : 01 - Introduction & History
      *> Program: M01P02_TERMS
      *> Topics : Terminology - literals, figurative constants,
      *>          statements, sentences, group/elementary items
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M01P02-TERMS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- ELEMENTARY ITEMS (have PIC clause) ----
       01  WS-NUMERIC-LIT  PIC 9(5)   VALUE 12345.
       01  WS-ALPHA-LIT    PIC X(20)  VALUE "COBOL is awesome".

      *> ---- GROUP ITEM (no PIC; contains sub-items) ----
       01  WS-EMPLOYEE-REC.
           05  WS-EMP-ID      PIC 9(5)   VALUE 10001.
           05  WS-EMP-NAME    PIC X(20)  VALUE "Grace Hopper".
           05  WS-EMP-DEPT    PIC X(10)  VALUE "COMPILERS".

      *> ---- FIGURATIVE CONSTANTS demo ----
       01  WS-SPACES-DEMO  PIC X(10)  VALUE SPACES.
       01  WS-ZEROS-DEMO   PIC 9(5)   VALUE ZEROS.
       01  WS-HIGH-DEMO    PIC X(3)   VALUE HIGH-VALUES.
       01  WS-LOW-DEMO     PIC X(3)   VALUE LOW-VALUES.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== TERMINOLOGY DEMO ==="
           DISPLAY "Numeric literal:    " WS-NUMERIC-LIT
           DISPLAY "Alphanumeric lit:   " WS-ALPHA-LIT.

           DISPLAY "--- Group Item ---"
           DISPLAY "Whole group: " WS-EMPLOYEE-REC
           DISPLAY "Just ID:     " WS-EMP-ID
           DISPLAY "Just Name:   " WS-EMP-NAME.

           DISPLAY "--- Figurative Constants ---"
           DISPLAY "SPACES filled: [" WS-SPACES-DEMO "]"
           DISPLAY "ZEROS filled:  "  WS-ZEROS-DEMO
           DISPLAY "HIGH-VALUES: X'FF' bytes (not readable)"
           DISPLAY "LOW-VALUES : X'00' bytes (not readable)".

           GOBACK.

       END PROGRAM M01P02-TERMS.
