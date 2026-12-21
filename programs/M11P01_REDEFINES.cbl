      *> ============================================================
      *> Module : 11 - Memory Management
      *> Program: M11P01_REDEFINES
      *> Topics : REDEFINES patterns - simple overlay, multi-format
      *>          records, FILLER+OCCURS lookup tables
      *> Compile : cobc -x M11P01_REDEFINES.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M11P01-REDEFINES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ===== PATTERN 1: Simple type-conversion view =====
       01  WS-DATE-FIELD     PIC 9(8) VALUE 20260509.

       01  WS-DATE-PARTS REDEFINES WS-DATE-FIELD.
           05  WS-YEAR       PIC 9(4).
           05  WS-MONTH      PIC 9(2).
           05  WS-DAY        PIC 9(2).

      *> ===== PATTERN 2: Multi-format record =====
       01  WS-RECORD.
           05  REC-TYPE      PIC X.
           05  REC-PAYLOAD   PIC X(40).

      *> Format A: Header
       01  WS-HEADER REDEFINES WS-RECORD.
           05  HDR-TYPE      PIC X.
           05  HDR-DATE      PIC 9(8).
           05  HDR-BATCH     PIC X(10).
           05  HDR-FILLER    PIC X(22).

      *> Format B: Detail
       01  WS-DETAIL REDEFINES WS-RECORD.
           05  DTL-TYPE      PIC X.
           05  DTL-CUST-ID   PIC 9(5).
           05  DTL-AMOUNT    PIC S9(7)V99.
           05  DTL-FILLER    PIC X(25).

      *> Format C: Trailer
       01  WS-TRAILER REDEFINES WS-RECORD.
           05  TRL-TYPE      PIC X.
           05  TRL-COUNT     PIC 9(5).
           05  TRL-TOTAL     PIC S9(11)V99.
           05  TRL-FILLER    PIC X(21).

      *> ===== PATTERN 3: FILLER+VALUE+OCCURS lookup table =====
       01  WS-DAY-NAMES.
           05  FILLER PIC X(9) VALUE "Sunday".
           05  FILLER PIC X(9) VALUE "Monday".
           05  FILLER PIC X(9) VALUE "Tuesday".
           05  FILLER PIC X(9) VALUE "Wednesday".
           05  FILLER PIC X(9) VALUE "Thursday".
           05  FILLER PIC X(9) VALUE "Friday".
           05  FILLER PIC X(9) VALUE "Saturday".

       01  WS-DAYS REDEFINES WS-DAY-NAMES.
           05  WS-DAY-NAME PIC X(9) OCCURS 7 TIMES.

      *> ---- Display fields ----
       01  WS-DISP-AMT       PIC $$,$$$,$$9.99.
       01  WS-DISP-TOT       PIC $$,$$$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M11P01 - REDEFINES Patterns ==="
           DISPLAY " "

      *> ===== PATTERN 1 demo =====
           DISPLAY "--- 1. Date as one number, redefined as parts ---"
           DISPLAY "WS-DATE-FIELD: " WS-DATE-FIELD
           DISPLAY "Same bytes, viewed via REDEFINES:"
           DISPLAY "  WS-YEAR  : " WS-YEAR
           DISPLAY "  WS-MONTH : " WS-MONTH
           DISPLAY "  WS-DAY   : " WS-DAY
           DISPLAY "Combined  : " WS-MONTH "/" WS-DAY "/" WS-YEAR
           DISPLAY " "

      *> ===== PATTERN 2 demo =====
           DISPLAY "--- 2. Multi-format records ---"

      *>     Simulate reading a Header
           MOVE "H20260509BATCH-001            " TO WS-RECORD
           PERFORM 1000-PROCESS-RECORD

      *>     Simulate reading a Detail
           MOVE "D12345001500075                          "
                 TO WS-RECORD
           PERFORM 1000-PROCESS-RECORD

      *>     Another detail
           MOVE "D67890000099900                          "
                 TO WS-RECORD
           PERFORM 1000-PROCESS-RECORD

      *>     Trailer
           MOVE "T0000200015997400                        "
                 TO WS-RECORD
           PERFORM 1000-PROCESS-RECORD
           DISPLAY " "

      *> ===== PATTERN 3 demo =====
           DISPLAY "--- 3. Day-name lookup table ---"
           DISPLAY "Day 1: " WS-DAY-NAME(1)
           DISPLAY "Day 4: " WS-DAY-NAME(4)
           DISPLAY "Day 7: " WS-DAY-NAME(7)

           GOBACK.

      *> ============================================================
      *> Inspect REC-TYPE and dispatch via the right alias
      *> ============================================================
       1000-PROCESS-RECORD.
           EVALUATE REC-TYPE
               WHEN "H"
                   DISPLAY "  HEADER:  date="
                           HDR-DATE
                           " batch=" HDR-BATCH
               WHEN "D"
                   MOVE DTL-AMOUNT TO WS-DISP-AMT
                   DISPLAY "  DETAIL:  cust="
                           DTL-CUST-ID
                           " amount=" WS-DISP-AMT
               WHEN "T"
                   MOVE TRL-TOTAL TO WS-DISP-TOT
                   DISPLAY "  TRAILER: count="
                           TRL-COUNT
                           " total=" WS-DISP-TOT
               WHEN OTHER
                   DISPLAY "  Unknown record type: " REC-TYPE
           END-EVALUATE.

       END PROGRAM M11P01-REDEFINES.
