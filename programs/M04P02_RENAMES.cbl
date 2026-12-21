      *> ============================================================
      *> Module : 04 - Data Declaration & Level Numbers
      *> Program: M04P02_RENAMES
      *> Topics : 66 RENAMES, group vs elementary, JUST clause
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M04P02-RENAMES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-EMP-RECORD.
           05  WS-EMP-ID       PIC 9(5)  VALUE 12345.
           05  WS-EMP-FIRST    PIC X(10) VALUE "Linus".
           05  WS-EMP-LAST     PIC X(15) VALUE "Torvalds".
           05  WS-EMP-DEPT     PIC X(10) VALUE "KERNEL".
           05  WS-EMP-SALARY   PIC 9(7)V99 VALUE 200000.00.

       66  WS-EMP-NAME-FULL RENAMES WS-EMP-FIRST
                                       THRU WS-EMP-LAST.
       66  WS-EMP-WORK-INFO RENAMES WS-EMP-DEPT
                                       THRU WS-EMP-SALARY.

      *> Note: JUSTIFIED only takes effect on MOVE statements,
      *> not on initial VALUE assignment (compiler-specific).
       01  WS-NORMAL-LEFT   PIC X(15) VALUE "hello".
       01  WS-RIGHT-JUST    PIC X(15) JUSTIFIED RIGHT.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M04P02 - RENAMES & Attributes ==="

           DISPLAY "--- Original record ---"
           DISPLAY "WS-EMP-RECORD: " WS-EMP-RECORD

           DISPLAY "--- RENAMES views ---"
           DISPLAY "NAME-FULL : [" WS-EMP-NAME-FULL "]"
           DISPLAY "WORK-INFO : [" WS-EMP-WORK-INFO "]"

           MOVE SPACES TO WS-EMP-NAME-FULL
           DISPLAY "After MOVE SPACES TO NAME-FULL:"
           DISPLAY "  Original FIRST: [" WS-EMP-FIRST "]"
           DISPLAY "  Original LAST : [" WS-EMP-LAST  "]"

           MOVE "hello" TO WS-RIGHT-JUST
           DISPLAY "--- JUSTIFIED clause ---"
           DISPLAY "Default left:  [" WS-NORMAL-LEFT "]"
           DISPLAY "JUST RIGHT  :  [" WS-RIGHT-JUST  "]"

           GOBACK.
       END PROGRAM M04P02-RENAMES.
