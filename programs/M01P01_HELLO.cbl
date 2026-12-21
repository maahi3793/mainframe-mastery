      *> ============================================================
      *> Module : 01 - Introduction & History
      *> Program: M01P01_HELLO
      *> Topics : Introduction, basic structure, modern conventions
      *> Compile (GnuCOBOL): cobc -x M01P01_HELLO.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M01P01-HELLO.
       AUTHOR.        SENIOR-DEV.
       DATE-WRITTEN.  2026-05-05.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GREETING     PIC X(35)
           VALUE "HELLO, MAINFRAME WORLD - 2026!".
       01  WS-COBOL-FACT   PIC X(45)
           VALUE "COBOL was created in 1959 by CODASYL.".
       01  WS-LINE         PIC X(45)
           VALUE "=============================================".

       PROCEDURE DIVISION.
       0000-MAIN-PROCESS.
           DISPLAY WS-LINE
           DISPLAY WS-GREETING
           DISPLAY WS-COBOL-FACT
           DISPLAY WS-LINE
           GOBACK.

       END PROGRAM M01P01-HELLO.
