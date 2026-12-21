      *> ============================================================
      *> Module : 03 - The Four Divisions
      *> Program: M03P01_DIVISIONS
      *> Topics : All 4 divisions, all sections clearly labeled
      *> ============================================================

      *> ====================== DIVISION 1 of 4 =====================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M03P01-DIVISIONS.
       AUTHOR.        SENIOR-DEV.
       DATE-WRITTEN.  2026-05-05.
       SECURITY.      Educational - public.

      *> ====================== DIVISION 2 of 4 =====================
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.   IBM-Z16.
       OBJECT-COMPUTER.   IBM-Z16.

      *> ====================== DIVISION 3 of 4 =====================
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LABEL     PIC X(35)
                       VALUE "All 4 divisions are present here.".

      *> ====================== DIVISION 4 of 4 =====================
       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M03P01 - All 4 Divisions ==="
           DISPLAY WS-LABEL
           DISPLAY "DIVISION 1: IDENTIFICATION (mandatory)"
           DISPLAY "DIVISION 2: ENVIRONMENT    (optional)"
           DISPLAY "DIVISION 3: DATA           (optional)"
           DISPLAY "DIVISION 4: PROCEDURE      (mandatory)"
           GOBACK.
       END PROGRAM M03P01-DIVISIONS.
