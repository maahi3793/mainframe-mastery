      *> ============================================================
      *> Module : 05 - Picture Clause & Data Types
      *> Program: M05P02_EDITING
      *> Topics : Every editing symbol - Z, *, $, +, -, comma,
      *>          decimal, slash, B, 0, CR, DB, BLANK WHEN ZERO
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M05P02-EDITING.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  WS-VALUE-LARGE    PIC S9(7)V99 VALUE 1234567.89.
       01  WS-VALUE-SMALL    PIC S9(7)V99 VALUE 5.00.
       01  WS-VALUE-NEG      PIC S9(7)V99 VALUE -123.45.
       01  WS-VALUE-ZERO     PIC S9(7)V99 VALUE ZERO.

       01  WS-FMT-Z          PIC ZZZZZZ9.99.
       01  WS-FMT-STAR       PIC ******9.99.
       01  WS-FMT-DOLLAR     PIC $$$$,$$9.99.
       01  WS-FMT-PLUS       PIC +9(7).99.
       01  WS-FMT-MINUS      PIC -9(7).99.
       01  WS-FMT-CR         PIC ZZZZZZ9.99CR.
       01  WS-FMT-DB         PIC ZZZZZZ9.99DB.
       01  WS-FMT-BLANK      PIC ZZZZZZ9.99 BLANK WHEN ZERO.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M05P02 - Editing Symbols Demo ==="

           DISPLAY "--- LARGE value: 1234567.89 ---"
           MOVE WS-VALUE-LARGE TO WS-FMT-Z
           DISPLAY "ZZZZZZ9.99       : [" WS-FMT-Z      "]"

           MOVE WS-VALUE-LARGE TO WS-FMT-STAR
           DISPLAY "******9.99       : [" WS-FMT-STAR   "]"

           MOVE WS-VALUE-LARGE TO WS-FMT-DOLLAR
           DISPLAY "$$$$,$$9.99      : [" WS-FMT-DOLLAR "]"

           DISPLAY "--- SMALL value: 5.00 ---"
           MOVE WS-VALUE-SMALL TO WS-FMT-Z
           DISPLAY "ZZZZZZ9.99       : [" WS-FMT-Z      "]"

           MOVE WS-VALUE-SMALL TO WS-FMT-STAR
           DISPLAY "******9.99       : [" WS-FMT-STAR   "]"

           MOVE WS-VALUE-SMALL TO WS-FMT-DOLLAR
           DISPLAY "$$$$,$$9.99      : [" WS-FMT-DOLLAR "]"

           DISPLAY "--- NEGATIVE value: -123.45 ---"
           MOVE WS-VALUE-NEG TO WS-FMT-PLUS
           DISPLAY "+9(7).99         : [" WS-FMT-PLUS   "]"

           MOVE WS-VALUE-NEG TO WS-FMT-MINUS
           DISPLAY "-9(7).99         : [" WS-FMT-MINUS  "]"

           MOVE WS-VALUE-NEG TO WS-FMT-CR
           DISPLAY "ZZZZZZ9.99CR     : [" WS-FMT-CR     "]"

           MOVE WS-VALUE-NEG TO WS-FMT-DB
           DISPLAY "ZZZZZZ9.99DB     : [" WS-FMT-DB     "]"

           DISPLAY "--- ZERO value with BLANK WHEN ZERO ---"
           MOVE WS-VALUE-ZERO TO WS-FMT-BLANK
           DISPLAY "BLANK WHEN ZERO  : [" WS-FMT-BLANK  "]"

           GOBACK.
       END PROGRAM M05P02-EDITING.
