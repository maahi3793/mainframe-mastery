      *> ============================================================
      *> Module : 03 - The Four Divisions
      *> Program: M03P02_SECTIONS
      *> Topics : Sections inside divisions, level numbers,
      *>          88-condition names, paragraphs, sections in
      *>          Procedure Division
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M03P02-SECTIONS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       77  WS-COUNTER    PIC 9(3) VALUE ZERO.

       01  WS-CUSTOMER.
           05  WS-CUST-ID     PIC 9(5)  VALUE 10001.
           05  WS-CUST-NAME   PIC X(20) VALUE "Ada Lovelace".
           05  WS-CUST-TIER   PIC X     VALUE "P".

       01  WS-DAY-CODE   PIC 9 VALUE 1.
           88  WEEKEND     VALUE 6, 7.
           88  WEEKDAY     VALUE 1 THRU 5.

       PROCEDURE DIVISION.

       MAIN-LOGIC SECTION.
       0000-MAIN.
           DISPLAY "=== M03P02 - Sections & Levels ==="
           PERFORM 1000-PRINT-CUSTOMER
           PERFORM 2000-CHECK-DAY
           GOBACK.

       UTILITY-PARAGRAPHS SECTION.
       1000-PRINT-CUSTOMER.
           DISPLAY "Customer ID  : " WS-CUST-ID
           DISPLAY "Customer Name: " WS-CUST-NAME
           DISPLAY "Tier         : " WS-CUST-TIER.

       2000-CHECK-DAY.
           IF WEEKDAY
               DISPLAY "Day code " WS-DAY-CODE " is a weekday"
           END-IF
           IF WEEKEND
               DISPLAY "Day code " WS-DAY-CODE " is a weekend"
           END-IF.

       END PROGRAM M03P02-SECTIONS.
