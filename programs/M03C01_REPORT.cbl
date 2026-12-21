      *> ============================================================
      *> Module : 03 - The Four Divisions (CUMULATIVE)
      *> Program: M03C01_REPORT
      *> Purpose: Customer tier report - demonstrates all 4 divs,
      *>          all sections, levels 77/01/88, sections in
      *>          Procedure, figurative constants, group items.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M03C01-REPORT.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-EQ-LINE      PIC X(55) VALUE ALL "=".
       01  WS-DASH-LINE    PIC X(55) VALUE ALL "-".

       01  WS-TITLE        PIC X(55)
           VALUE "   CUSTOMER TIER REPORT - M03 CUMULATIVE".

       77  WS-PREMIUM-COUNT  PIC 9(3) VALUE ZERO.
       77  WS-STANDARD-COUNT PIC 9(3) VALUE ZERO.
       77  WS-BASIC-COUNT    PIC 9(3) VALUE ZERO.

       01  WS-CUST-1.
           05  C1-ID      PIC 9(5)  VALUE 10001.
           05  C1-NAME    PIC X(20) VALUE "Ada Lovelace".
           05  C1-TIER    PIC X     VALUE "P".

       01  WS-CUST-2.
           05  C2-ID      PIC 9(5)  VALUE 10002.
           05  C2-NAME    PIC X(20) VALUE "Alan Turing".
           05  C2-TIER    PIC X     VALUE "S".

       01  WS-CUST-3.
           05  C3-ID      PIC 9(5)  VALUE 10003.
           05  C3-NAME    PIC X(20) VALUE "Grace Hopper".
           05  C3-TIER    PIC X     VALUE "P".

       01  WS-CUST-4.
           05  C4-ID      PIC 9(5)  VALUE 10004.
           05  C4-NAME    PIC X(20) VALUE "Linus Torvalds".
           05  C4-TIER    PIC X     VALUE "B".

       01  WS-CURRENT-TIER  PIC X.
           88  IS-PREMIUM   VALUE "P".
           88  IS-STANDARD  VALUE "S".
           88  IS-BASIC     VALUE "B".

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-PRINT-HEADER
           PERFORM 2000-PROCESS-CUSTOMERS
           PERFORM 3000-PRINT-SUMMARY
           GOBACK.

       PRESENTATION-LOGIC SECTION.
       1000-PRINT-HEADER.
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY WS-EQ-LINE
           DISPLAY " "
           DISPLAY "  ID    Name                 Tier"
           DISPLAY WS-DASH-LINE.

       PROCESSING-LOGIC SECTION.
       2000-PROCESS-CUSTOMERS.
           DISPLAY "  " C1-ID "  " C1-NAME "  " C1-TIER
           MOVE C1-TIER TO WS-CURRENT-TIER
           PERFORM 2100-CLASSIFY-TIER

           DISPLAY "  " C2-ID "  " C2-NAME "  " C2-TIER
           MOVE C2-TIER TO WS-CURRENT-TIER
           PERFORM 2100-CLASSIFY-TIER

           DISPLAY "  " C3-ID "  " C3-NAME "  " C3-TIER
           MOVE C3-TIER TO WS-CURRENT-TIER
           PERFORM 2100-CLASSIFY-TIER

           DISPLAY "  " C4-ID "  " C4-NAME "  " C4-TIER
           MOVE C4-TIER TO WS-CURRENT-TIER
           PERFORM 2100-CLASSIFY-TIER.

       2100-CLASSIFY-TIER.
           IF IS-PREMIUM
               ADD 1 TO WS-PREMIUM-COUNT
           END-IF
           IF IS-STANDARD
               ADD 1 TO WS-STANDARD-COUNT
           END-IF
           IF IS-BASIC
               ADD 1 TO WS-BASIC-COUNT
           END-IF.

       SUMMARY-LOGIC SECTION.
       3000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE
           DISPLAY "  Premium customers : " WS-PREMIUM-COUNT
           DISPLAY "  Standard customers: " WS-STANDARD-COUNT
           DISPLAY "  Basic customers   : " WS-BASIC-COUNT
           DISPLAY WS-EQ-LINE
           DISPLAY "  M3 cumulative demo complete."
           DISPLAY WS-EQ-LINE.

       END PROGRAM M03C01-REPORT.
