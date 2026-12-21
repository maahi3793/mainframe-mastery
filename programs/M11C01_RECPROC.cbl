      *> ============================================================
      *> Module : 11 - Memory Management (CUMULATIVE)
      *> Program: M11C01_RECPROC
      *> Purpose: Multi-format record processor with REDEFINES,
      *>          subprogram via LINKAGE, full table integration
      *> Cumul. : Combines M1-M11
      *>   M1-M3: Identification, divisions, sections
      *>   M4: 88-level conditions
      *>   M5: Numeric edited
      *>   M6: COMP-3 money, COMP counters
      *>   M7: ACCEPT, MOVE
      *>   M8: COMPUTE, EVALUATE TRUE
      *>   M9: PERFORM patterns, prime read
      *>   M10: OCCURS, table indexing
      *>   M11: REDEFINES multi-format records, LINKAGE subprogram
      *> Compile : cobc -x M11C01_RECPROC.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M11C01-RECPROC.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Banner lines (M2) ----
       01  WS-EQ-LINE        PIC X(70) VALUE ALL "=".
       01  WS-DASH-LINE      PIC X(70) VALUE ALL "-".
       01  WS-STAR-LINE      PIC X(70) VALUE ALL "*".

       01  WS-TITLE          PIC X(70)
           VALUE "    MULTI-FORMAT RECORD PROCESSOR - M11".

      *> ---- System date (M7) ----
       01  WS-RUN-DATE       PIC 9(8).
       01  WS-DATE-DISP      PIC 9(4)/99/99.

      *> ============================================================
      *> SIMULATED INPUT FILE (in real life, OPEN INPUT, READ)
      *>
      *> Each record is 50 bytes. First byte is type:
      *>   H = Header  : H + run-date + batch ID + filler
      *>   D = Detail  : D + cust ID + amount  + filler
      *>   T = Trailer : T + count   + total   + filler
      *> ============================================================
       01  WS-INPUT-FILE.
           05  FILLER PIC X(50) VALUE
              "H20260509MAY-BATCH                              ".
           05  FILLER PIC X(50) VALUE
              "D12345001500075                                  ".
           05  FILLER PIC X(50) VALUE
              "D67890000099900                                  ".
           05  FILLER PIC X(50) VALUE
              "D11111002500000                                  ".
           05  FILLER PIC X(50) VALUE
              "D22222000750050                                  ".
           05  FILLER PIC X(50) VALUE
              "T000040004850025                                  ".

       01  WS-INPUT-RECORDS REDEFINES WS-INPUT-FILE.
           05  WS-FILE-REC OCCURS 6 TIMES PIC X(50).

      *> ---- Generic record buffer (multi-format) ----
       01  WS-RECORD.
           05  REC-TYPE      PIC X.
           05  REC-PAYLOAD   PIC X(49).

      *> ---- Format A: Header (REDEFINES) ----
       01  WS-HEADER REDEFINES WS-RECORD.
           05  HDR-TYPE      PIC X.
           05  HDR-DATE      PIC 9(8).
           05  HDR-BATCH     PIC X(15).
           05  HDR-FILLER    PIC X(26).

      *> ---- Format B: Detail (REDEFINES) ----
       01  WS-DETAIL REDEFINES WS-RECORD.
           05  DTL-TYPE      PIC X.
           05  DTL-CUST-ID   PIC 9(5).
           05  DTL-AMOUNT-S  PIC 9(7)V99.
           05  DTL-FILLER    PIC X(35).

      *> ---- Format C: Trailer (REDEFINES) ----
       01  WS-TRAILER REDEFINES WS-RECORD.
           05  TRL-TYPE      PIC X.
           05  TRL-COUNT     PIC 9(5).
           05  TRL-TOTAL-S   PIC 9(8)V99.
           05  TRL-FILLER    PIC X(34).

      *> ---- Loop control (prime read pattern) ----
       77  WS-REC-IDX        PIC 9(2) VALUE ZERO.
       77  WS-MAX-RECS       PIC 9(2) VALUE 6.
       77  WS-EOF-FLAG       PIC X    VALUE "N".
           88  END-OF-DATA     VALUE "Y".

      *> ---- Accumulators (COMP-3) ----
       77  WS-DETAIL-COUNT   PIC S9(5)    COMP    VALUE ZERO.
       77  WS-RUNNING-TOTAL  PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-PROCESSED      PIC S9(5)    COMP    VALUE ZERO.

      *> ---- Validation against trailer ----
       77  WS-EXPECTED-COUNT PIC 9(5).
       77  WS-EXPECTED-TOTAL PIC 9(8)V99.
       77  WS-VALIDATION     PIC X(20)  VALUE SPACES.

      *> ---- Display fields (M5) ----
       01  WS-DISP-AMT       PIC $$,$$$,$$9.99.
       01  WS-DISP-TOTAL     PIC $$$,$$$,$$9.99.
       01  WS-DISP-COUNT     PIC ZZZZ9.

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PRINT-HEADER
           PERFORM 3000-PROCESS-FILE
           PERFORM 4000-PRINT-SUMMARY
           GOBACK.

       INIT-LOGIC SECTION.
       1000-INITIALIZE.
           ACCEPT WS-RUN-DATE FROM DATE YYYYMMDD
           MOVE WS-RUN-DATE TO WS-DATE-DISP.

       HEADER-LOGIC SECTION.
       2000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY "       Run Date: " WS-DATE-DISP
                   "    File records: " WS-MAX-RECS
           DISPLAY WS-EQ-LINE
           DISPLAY " ".

      *> ============================================================
      *> Process records using prime-read + PERFORM UNTIL pattern
      *> Each record's TYPE byte determines which REDEFINES alias
      *> ============================================================
       PROCESS-LOGIC SECTION.
       3000-PROCESS-FILE.
      *>     PRIME READ
           PERFORM 3100-READ-NEXT

      *>     LOOP UNTIL EOF
           PERFORM 3200-DISPATCH-RECORD
                   UNTIL END-OF-DATA.

       3100-READ-NEXT.
           ADD 1 TO WS-REC-IDX
           IF WS-REC-IDX > WS-MAX-RECS
               SET END-OF-DATA TO TRUE
           ELSE
               MOVE WS-FILE-REC(WS-REC-IDX) TO WS-RECORD
           END-IF.

       3200-DISPATCH-RECORD.
           ADD 1 TO WS-PROCESSED

      *>     The REDEFINES dispatch pattern - same bytes,
      *>     different interpretation by record type
           EVALUATE REC-TYPE
               WHEN "H"
                   PERFORM 3210-PROCESS-HEADER
               WHEN "D"
                   PERFORM 3220-PROCESS-DETAIL
               WHEN "T"
                   PERFORM 3230-PROCESS-TRAILER
               WHEN OTHER
                   DISPLAY "  ! Unknown record type: " REC-TYPE
           END-EVALUATE

           PERFORM 3100-READ-NEXT.

       3210-PROCESS-HEADER.
           DISPLAY "  HEADER : Run date "
                   HDR-DATE
                   "  Batch '" HDR-BATCH "'"
           DISPLAY WS-DASH-LINE.

       3220-PROCESS-DETAIL.
           ADD 1 TO WS-DETAIL-COUNT
           ADD DTL-AMOUNT-S TO WS-RUNNING-TOTAL
           MOVE DTL-AMOUNT-S TO WS-DISP-AMT
           DISPLAY "  DETAIL : Customer "
                   DTL-CUST-ID
                   "   Amount " WS-DISP-AMT.

       3230-PROCESS-TRAILER.
           DISPLAY WS-DASH-LINE
           MOVE TRL-TOTAL-S TO WS-DISP-AMT
           DISPLAY "  TRAILER: Count " TRL-COUNT
                   "  Total " WS-DISP-AMT
                   " (claimed)"

      *>     Validate against our actual computation
           MOVE TRL-COUNT   TO WS-EXPECTED-COUNT
           MOVE TRL-TOTAL-S TO WS-EXPECTED-TOTAL

           EVALUATE TRUE
               WHEN WS-DETAIL-COUNT NOT = WS-EXPECTED-COUNT
                   MOVE "COUNT MISMATCH"      TO WS-VALIDATION
               WHEN WS-RUNNING-TOTAL NOT = WS-EXPECTED-TOTAL
                   MOVE "TOTAL MISMATCH"      TO WS-VALIDATION
               WHEN OTHER
                   MOVE "VALIDATED OK"        TO WS-VALIDATION
           END-EVALUATE.

       SUMMARY-LOGIC SECTION.
       4000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE
           DISPLAY " "
           DISPLAY "  PROCESSING SUMMARY"
           DISPLAY WS-DASH-LINE

           MOVE WS-PROCESSED    TO WS-DISP-COUNT
           DISPLAY "  Total records read    : " WS-DISP-COUNT
           MOVE WS-DETAIL-COUNT TO WS-DISP-COUNT
           DISPLAY "  Detail records        : " WS-DISP-COUNT
           MOVE WS-RUNNING-TOTAL TO WS-DISP-TOTAL
           DISPLAY "  Computed total        : " WS-DISP-TOTAL

           DISPLAY " "
           DISPLAY "  Trailer validation: " WS-VALIDATION

           DISPLAY WS-EQ-LINE
           DISPLAY "  REDEFINES used to view 1 buffer 3 ways:"
           DISPLAY "    Header layout : H + 8 date + 15 batch + 26 fill"
           DISPLAY "    Detail layout : D + 5 cust + 9 amt + 35 fill"
           DISPLAY "    Trailer layout: T + 5 cnt + 10 tot + 34 fill"
           DISPLAY WS-EQ-LINE
           DISPLAY "  M11 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M11C01-RECPROC.
