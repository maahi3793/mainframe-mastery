      *> ============================================================
      *> Module : 01 - Introduction & History (CUMULATIVE)
      *> Program: M01C01_HISTORY
      *> Purpose: Generate a formatted COBOL history report
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M01C01-HISTORY.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-DIVIDER       PIC X(50)
           VALUE "==================================================".
       01  WS-DASH-LINE     PIC X(50)
           VALUE "--------------------------------------------------".
       01  WS-TITLE         PIC X(50)
           VALUE "    COBOL HISTORY REPORT - REFRESH 2026".

       01  WS-VER-V60.
           05  VER60-NAME      PIC X(13)  VALUE "COBOL-60     ".
           05  VER60-YEAR      PIC 9(4)   VALUE 1960.
           05  VER60-NOTE      PIC X(30)
               VALUE "First specification published".

       01  WS-VER-V74.
           05  VER74-NAME      PIC X(13)  VALUE "COBOL-74     ".
           05  VER74-YEAR      PIC 9(4)   VALUE 1974.
           05  VER74-NOTE      PIC X(30)
               VALUE "SORT/MERGE, library facility".

       01  WS-VER-V85.
           05  VER85-NAME      PIC X(13)  VALUE "COBOL-85     ".
           05  VER85-YEAR      PIC 9(4)   VALUE 1985.
           05  VER85-NOTE      PIC X(30)
               VALUE "Scope terminators, EVALUATE".

       01  WS-VER-V02.
           05  VER02-NAME      PIC X(13)  VALUE "COBOL 2002   ".
           05  VER02-YEAR      PIC 9(4)   VALUE 2002.
           05  VER02-NOTE      PIC X(30)
               VALUE "OO-COBOL, free format, XML".

       01  WS-VER-V26.
           05  VER26-NAME      PIC X(13)  VALUE "Ent.COBOL 6.4".
           05  VER26-YEAR      PIC 9(4)   VALUE 2026.
           05  VER26-NOTE      PIC X(30)
               VALUE "z16 ARCH(14), AMODE 64 default".

       01  WS-FOOTER-PAD    PIC X(8)   VALUE SPACES.
       01  WS-FOOTER-MSG    PIC X(45)
           VALUE "End of Module 1 concept demonstration.".

       PROCEDURE DIVISION.

       0000-MAIN-PROCESS.
           PERFORM 1000-PRINT-HEADER
           PERFORM 2000-PRINT-VERSIONS
           PERFORM 3000-PRINT-FOOTER
           GOBACK.

       1000-PRINT-HEADER.
           DISPLAY WS-DIVIDER
           DISPLAY WS-TITLE
           DISPLAY WS-DIVIDER
           DISPLAY " ".

       2000-PRINT-VERSIONS.
           DISPLAY " Version       Year  Key Highlight"
           DISPLAY WS-DASH-LINE
           DISPLAY " " VER60-NAME VER60-YEAR " " VER60-NOTE
           DISPLAY " " VER74-NAME VER74-YEAR " " VER74-NOTE
           DISPLAY " " VER85-NAME VER85-YEAR " " VER85-NOTE
           DISPLAY " " VER02-NAME VER02-YEAR " " VER02-NOTE
           DISPLAY " " VER26-NAME VER26-YEAR " " VER26-NOTE
           DISPLAY WS-DASH-LINE
           DISPLAY " ".

       3000-PRINT-FOOTER.
           DISPLAY WS-FOOTER-PAD WS-FOOTER-MSG
           DISPLAY WS-DIVIDER.

       END PROGRAM M01C01-HISTORY.
