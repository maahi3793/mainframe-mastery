      *> ============================================================
      *> Module : 04 - Data Declaration & Level Numbers (CUMULATIVE)
      *> Program: M04C01_PAYROLL
      *> Purpose: Payroll classification report
      *> Cumul. : Combines M1 + M2 + M3 + M4
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M04C01-PAYROLL.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       77  WS-LOW-COUNT      PIC 9(3) VALUE ZERO.
       77  WS-MID-COUNT      PIC 9(3) VALUE ZERO.
       77  WS-HIGH-COUNT     PIC 9(3) VALUE ZERO.

       01  WS-EQ-LINE        PIC X(60) VALUE ALL "=".
       01  WS-DASH-LINE      PIC X(60) VALUE ALL "-".
       01  WS-TITLE          PIC X(60)
           VALUE "   PAYROLL CLASSIFICATION REPORT - M04 CUMULATIVE".

       01  WS-EMP-1.
           05  E1-ID         PIC 9(5)  VALUE 10001.
           05  E1-NAME.
               10  E1-FIRST  PIC X(10) VALUE "Grace".
               10  E1-LAST   PIC X(12) VALUE "Hopper".
           05  E1-SALARY     PIC 9(6) VALUE 125000.

       01  WS-EMP-2.
           05  E2-ID         PIC 9(5)  VALUE 10002.
           05  E2-NAME.
               10  E2-FIRST  PIC X(10) VALUE "Alan".
               10  E2-LAST   PIC X(12) VALUE "Turing".
           05  E2-SALARY     PIC 9(6) VALUE 85000.

       01  WS-EMP-3.
           05  E3-ID         PIC 9(5)  VALUE 10003.
           05  E3-NAME.
               10  E3-FIRST  PIC X(10) VALUE "Linus".
               10  E3-LAST   PIC X(12) VALUE "Torvalds".
           05  E3-SALARY     PIC 9(6) VALUE 200000.

       01  WS-EMP-4.
           05  E4-ID         PIC 9(5)  VALUE 10004.
           05  E4-NAME.
               10  E4-FIRST  PIC X(10) VALUE "Ada".
               10  E4-LAST   PIC X(12) VALUE "Lovelace".
           05  E4-SALARY     PIC 9(6) VALUE 45000.

       01  WS-CURRENT.
           05  WS-CURR-ID      PIC 9(5).
           05  WS-CURR-FIRST   PIC X(10).
           05  WS-CURR-LAST    PIC X(12).
           05  WS-CURR-SALARY  PIC 9(6).

       66  WS-CURR-FULLNAME RENAMES WS-CURR-FIRST
                                     THRU WS-CURR-LAST.

       01  WS-SALARY-BRACKET   PIC 9(6).
           88  SAL-LOW           VALUE 0            THRU  59999.
           88  SAL-MID           VALUE 60000        THRU 149999.
           88  SAL-HIGH          VALUE 150000       THRU 999999.

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-PRINT-HEADER
           PERFORM 2000-PROCESS-EMPLOYEES
           PERFORM 3000-PRINT-SUMMARY
           GOBACK.

       PRESENTATION-LOGIC SECTION.
       1000-PRINT-HEADER.
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY WS-EQ-LINE
           DISPLAY " "
           DISPLAY "  ID    Full Name           Salary    Bracket"
           DISPLAY WS-DASH-LINE.

       PROCESSING-LOGIC SECTION.
       2000-PROCESS-EMPLOYEES.
           MOVE WS-EMP-1 TO WS-CURRENT
           PERFORM 2100-CLASSIFY-EMPLOYEE

           MOVE WS-EMP-2 TO WS-CURRENT
           PERFORM 2100-CLASSIFY-EMPLOYEE

           MOVE WS-EMP-3 TO WS-CURRENT
           PERFORM 2100-CLASSIFY-EMPLOYEE

           MOVE WS-EMP-4 TO WS-CURRENT
           PERFORM 2100-CLASSIFY-EMPLOYEE.

       2100-CLASSIFY-EMPLOYEE.
           MOVE WS-CURR-SALARY TO WS-SALARY-BRACKET

           IF SAL-LOW
               DISPLAY "  " WS-CURR-ID "  "
                       WS-CURR-FULLNAME    " "
                       WS-CURR-SALARY      "   LOW"
               ADD 1 TO WS-LOW-COUNT
           END-IF

           IF SAL-MID
               DISPLAY "  " WS-CURR-ID "  "
                       WS-CURR-FULLNAME    " "
                       WS-CURR-SALARY      "   MID"
               ADD 1 TO WS-MID-COUNT
           END-IF

           IF SAL-HIGH
               DISPLAY "  " WS-CURR-ID "  "
                       WS-CURR-FULLNAME    " "
                       WS-CURR-SALARY      "   HIGH"
               ADD 1 TO WS-HIGH-COUNT
           END-IF.

       SUMMARY-LOGIC SECTION.
       3000-PRINT-SUMMARY.
           DISPLAY WS-DASH-LINE
           DISPLAY "  Bracket totals:"
           DISPLAY "    LOW  ($0      - $59,999) : " WS-LOW-COUNT
           DISPLAY "    MID  ($60K    - $149,999): " WS-MID-COUNT
           DISPLAY "    HIGH ($150K   - $999,999): " WS-HIGH-COUNT
           DISPLAY WS-EQ-LINE
           DISPLAY "  M04 cumulative demo complete."
           DISPLAY WS-EQ-LINE.

       END PROGRAM M04C01-PAYROLL.
