      *> ============================================================
      *> Module : 07 - Statements & Data Movement
      *> Program: M07P02_CORR
      *> Topics : MOVE CORRESPONDING (CORR) - field-name matching,
      *>          FILLER skipping, mismatched field handling
      *> Compile : cobc -x M07P02_CORR.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M07P02-CORR.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ===== Input record (from a file) =====
       01  WS-INPUT-REC.
           05  CUST-ID         PIC 9(5)     VALUE 12345.
           05  CUST-NAME       PIC X(20)    VALUE "Grace Hopper".
           05  CUST-PHONE      PIC X(12)    VALUE "555-123-4567".
           05  CUST-BALANCE    PIC S9(7)V99 VALUE 1500.50.
           05  CUST-INTERNAL   PIC X(10)    VALUE "DO-NOT-USE".
           05  FILLER          PIC X(5)     VALUE "JUNK!".
           05  CUST-EMAIL      PIC X(20)    VALUE "grace@navy.mil".

      *> ===== Output record (different layout) =====
       01  WS-OUTPUT-REC.
           05  CUST-ID         PIC 9(5)     VALUE ZERO.
           05  CUST-NAME       PIC X(20)    VALUE SPACES.
           05  CUST-PHONE      PIC X(12)    VALUE SPACES.
           05  CUST-BALANCE    PIC S9(9)V99 VALUE ZERO.
           05  CUST-EMAIL      PIC X(20)    VALUE SPACES.
           05  CUST-DERIVED    PIC X(15)    VALUE "OUT-ONLY".
           05  FILLER          PIC X(8)     VALUE "OUT-PAD!".

      *> ===== Display fields =====
       01  WS-DISP-BAL         PIC $$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M07P02 - MOVE CORRESPONDING Demo ==="
           DISPLAY " "

      *> ===== Show INPUT before CORR =====
           DISPLAY "--- INPUT record (before CORR) ---"
           DISPLAY "  CUST-ID      : " CUST-ID    OF WS-INPUT-REC
           DISPLAY "  CUST-NAME    : "
                   CUST-NAME  OF WS-INPUT-REC
           DISPLAY "  CUST-PHONE   : "
                   CUST-PHONE OF WS-INPUT-REC
           MOVE CUST-BALANCE OF WS-INPUT-REC TO WS-DISP-BAL
           DISPLAY "  CUST-BALANCE : " WS-DISP-BAL
           DISPLAY "  CUST-INTERNAL: "
                   CUST-INTERNAL OF WS-INPUT-REC
           DISPLAY "  CUST-EMAIL   : "
                   CUST-EMAIL OF WS-INPUT-REC
           DISPLAY " "

      *> ===== Show OUTPUT before CORR =====
           DISPLAY "--- OUTPUT record (before CORR) ---"
           DISPLAY "  CUST-ID      : " CUST-ID OF WS-OUTPUT-REC
           DISPLAY "  CUST-NAME    : ["
                   CUST-NAME    OF WS-OUTPUT-REC "]"
           DISPLAY "  CUST-DERIVED : ["
                   CUST-DERIVED OF WS-OUTPUT-REC "]"
                   "  <- not in input"
           DISPLAY " "

      *> ===== THE MAGIC LINE =====
           DISPLAY "--- Executing: MOVE CORR INPUT TO OUTPUT ---"
           MOVE CORRESPONDING WS-INPUT-REC TO WS-OUTPUT-REC

      *> ===== Show what got moved =====
           DISPLAY " "
           DISPLAY "--- OUTPUT record (after CORR) ---"
           DISPLAY "  CUST-ID      : " CUST-ID OF WS-OUTPUT-REC
                   "      (matched)"
           DISPLAY "  CUST-NAME    : "
                   CUST-NAME OF WS-OUTPUT-REC
                   "  (matched)"
           DISPLAY "  CUST-PHONE   : "
                   CUST-PHONE OF WS-OUTPUT-REC
                   "  (matched)"
           MOVE CUST-BALANCE OF WS-OUTPUT-REC TO WS-DISP-BAL
           DISPLAY "  CUST-BALANCE : " WS-DISP-BAL
                   "    (matched)"
           DISPLAY "  CUST-EMAIL   : "
                   CUST-EMAIL OF WS-OUTPUT-REC
                   "  (matched)"
           DISPLAY "  CUST-DERIVED : ["
                   CUST-DERIVED OF WS-OUTPUT-REC
                   "]  (untouched - no input match)"
           DISPLAY " "

      *> ===== Note CUST-INTERNAL did NOT move =====
           DISPLAY "--- Note ---"
           DISPLAY "  CUST-INTERNAL existed in INPUT but not in"
           DISPLAY "  OUTPUT, so it was silently NOT copied."
           DISPLAY "  CUST-DERIVED existed in OUTPUT but not in"
           DISPLAY "  INPUT, so it kept its prior value."
           DISPLAY "  FILLER fields are always skipped by CORR."
           DISPLAY " "

      *> ===== The OLD-FASHIONED equivalent =====
           DISPLAY "--- The CORR statement above replaces: ---"
           DISPLAY "  MOVE CUST-ID      OF WS-INPUT TO ..."
           DISPLAY "  MOVE CUST-NAME    OF WS-INPUT TO ..."
           DISPLAY "  MOVE CUST-PHONE   OF WS-INPUT TO ..."
           DISPLAY "  MOVE CUST-BALANCE OF WS-INPUT TO ..."
           DISPLAY "  MOVE CUST-EMAIL   OF WS-INPUT TO ..."
           DISPLAY "  ...all five MOVEs in one CORR statement!"

           GOBACK.
       END PROGRAM M07P02-CORR.
