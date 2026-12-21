      *> ============================================================
      *> Module : 02 - Program Structure & Coding Sheet
      *> Program: M02P01_CODING
      *> Topics : Area A vs B, comment styles, continuation,
      *>          division/section/paragraph structure
      *> ============================================================
      *  Legacy-style comment: asterisk in column 7
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M02P01-CODING.
       AUTHOR.        SENIOR-DEV.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Level 01 = Area A; Levels 02-49 = Area B ----
       01  WS-MESSAGE     PIC X(40)
                          VALUE "Coding sheet demo - mind the columns!".

       01  WS-EMPLOYEE.
           05  WS-EMP-ID     PIC 9(5)   VALUE 10001.
           05  WS-EMP-NAME   PIC X(20)  VALUE "Grace Hopper".

       PROCEDURE DIVISION.

       0000-MAIN-PROCESS.
           DISPLAY "=== M02P01 Coding Sheet Demo ==="
           DISPLAY WS-MESSAGE
           PERFORM 1000-PRINT-EMPLOYEE
           GOBACK.

       1000-PRINT-EMPLOYEE.
           DISPLAY "Employee ID:   " WS-EMP-ID
           DISPLAY "Employee Name: " WS-EMP-NAME.

       END PROGRAM M02P01-CODING.
