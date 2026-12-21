      *> ============================================================
      *> Module : 02 - Program Structure (CUMULATIVE)
      *> Program: M02C01_BANNER
      *> Purpose: COBOL history report with FANCY BANNER
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M02C01-BANNER.
       AUTHOR.        SENIOR-DEV.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-STAR-LINE    PIC X(50) VALUE ALL "*".
       01  WS-EQ-LINE      PIC X(50) VALUE ALL "=".
       01  WS-DASH-LINE    PIC X(50) VALUE ALL "-".
       01  WS-BLANK-LINE   PIC X(50) VALUE SPACES.

       01  WS-TITLE-1      PIC X(50)
           VALUE "     COBOL HISTORY - SENIOR REFRESH 2026".
       01  WS-TITLE-2      PIC X(50)
           VALUE "     Modules 01 and 02 - Combined Demo".

       01  WS-VER-V60.
           05  VER60-NAME   PIC X(13) VALUE "COBOL-60     ".
           05  VER60-YEAR   PIC 9(4)  VALUE 1960.
           05  VER60-NOTE   PIC X(28)
               VALUE "First specification".

       01  WS-VER-V85.
           05  VER85-NAME   PIC X(13) VALUE "COBOL-85     ".
           05  VER85-YEAR   PIC 9(4)  VALUE 1985.
           05  VER85-NOTE   PIC X(28)
               VALUE "Scope terminators".

       01  WS-VER-V26.
           05  VER26-NAME   PIC X(13) VALUE "Ent.COBOL 6.4".
           05  VER26-YEAR   PIC 9(4)  VALUE 2026.
           05  VER26-NOTE   PIC X(28)
               VALUE "z16 ARCH(14)".

       01  WS-COBOL-HEX    PIC X(5) VALUE X"C3D6C2D6D3".
       01  WS-QUOTE-DEMO   PIC X(3) VALUE QUOTES.

       PROCEDURE DIVISION.

       0000-MAIN-PROCESS.
           PERFORM 1000-PRINT-BANNER
           PERFORM 2000-PRINT-VERSIONS
           PERFORM 3000-PRINT-LITERALS-DEMO
           PERFORM 4000-PRINT-FOOTER
           GOBACK.

       1000-PRINT-BANNER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE-1
           DISPLAY WS-TITLE-2
           DISPLAY WS-EQ-LINE
           DISPLAY WS-STAR-LINE
           DISPLAY WS-BLANK-LINE.

       2000-PRINT-VERSIONS.
           DISPLAY "  KEY COBOL VERSIONS:"
           DISPLAY WS-DASH-LINE
           DISPLAY "  " VER60-NAME " " VER60-YEAR " " VER60-NOTE
           DISPLAY "  " VER85-NAME " " VER85-YEAR " " VER85-NOTE
           DISPLAY "  " VER26-NAME " " VER26-YEAR " " VER26-NOTE
           DISPLAY WS-DASH-LINE.

       3000-PRINT-LITERALS-DEMO.
           DISPLAY WS-BLANK-LINE
           DISPLAY "  HEX X'C3D6C2D6D3' (EBCDIC) = " WS-COBOL-HEX
           DISPLAY "  QUOTES figurative constant: " WS-QUOTE-DEMO.

       4000-PRINT-FOOTER.
           DISPLAY WS-BLANK-LINE
           DISPLAY WS-STAR-LINE
           DISPLAY "   End of Module 1 + 2 cumulative demo."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M02C01-BANNER.
