      *> ============================================================
      *> Module : 07 - Statements & Data Movement
      *> Program: M07P01_MOVES
      *> Topics : All MOVE variants, padding/truncation rules,
      *>          figurative constants, reference modification
      *> Compile : cobc -x M07P01_MOVES.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M07P01-MOVES.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Source fields ----
       01  WS-SRC-SHORT      PIC X(5)  VALUE "Hello".
       01  WS-SRC-LONG       PIC X(20) VALUE "VeryLongStringHere!!".
       01  WS-SRC-NUM-SMALL  PIC 9(3)  VALUE 42.
       01  WS-SRC-NUM-LARGE  PIC 9(7)  VALUE 1234567.

      *> ---- Target fields (various sizes) ----
       01  WS-TGT-X10        PIC X(10).
       01  WS-TGT-X10-RIGHT  PIC X(10) JUSTIFIED RIGHT.
       01  WS-TGT-NUM5       PIC 9(5).
       01  WS-TGT-NUM2       PIC 9(2).

      *> ---- Multi-target demo ----
       01  WS-COUNTER-A      PIC 9(3).
       01  WS-COUNTER-B      PIC 9(3).
       01  WS-COUNTER-C      PIC 9(3).

      *> ---- Group MOVE demo ----
       01  WS-OLD-RECORD.
           05  OLD-ID         PIC 9(5)  VALUE 12345.
           05  OLD-NAME       PIC X(15) VALUE "Grace Hopper".
           05  OLD-DEPT       PIC X(10) VALUE "COMPILERS".

       01  WS-NEW-RECORD.
           05  NEW-ID         PIC 9(5).
           05  NEW-NAME       PIC X(15).
           05  NEW-DEPT       PIC X(10).

      *> ---- Reference modification source ----
       01  WS-PHONE          PIC X(12) VALUE "555-123-4567".
       01  WS-DATE-RAW       PIC X(8)  VALUE "20260509".
       01  WS-EXTRACT        PIC X(4).

      *> ---- Date breakdown via reference mod ----
       01  WS-DATE-PARTS.
           05  WS-YEAR        PIC X(4).
           05  WS-MONTH       PIC X(2).
           05  WS-DAY         PIC X(2).

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M07P01 - MOVE Variants Demo ==="
           DISPLAY " "

      *> ===== 1. SIMPLE MOVES =====
           DISPLAY "--- 1. Simple MOVE ---"
           MOVE WS-SRC-SHORT TO WS-TGT-X10
           DISPLAY "Source 'Hello' -> X(10): [" WS-TGT-X10 "]"

      *> ===== 2. PADDING (source shorter than target) =====
           DISPLAY " "
           DISPLAY "--- 2. Padding (left-justified default) ---"
           MOVE "Hi" TO WS-TGT-X10
           DISPLAY "MOVE 'Hi' TO X(10):       [" WS-TGT-X10 "]"
           MOVE "Hi" TO WS-TGT-X10-RIGHT
           DISPLAY "MOVE 'Hi' TO X(10) JUST R:[" WS-TGT-X10-RIGHT "]"

      *> ===== 3. TRUNCATION (source longer than target) =====
           DISPLAY " "
           DISPLAY "--- 3. Truncation ---"
           MOVE WS-SRC-LONG TO WS-TGT-X10
           DISPLAY "X(20)->X(10) truncates RIGHT: [" WS-TGT-X10 "]"
           MOVE WS-SRC-LONG TO WS-TGT-X10-RIGHT
           DISPLAY "X(20)->X(10) JUST RIGHT trunc LEFT: ["
                   WS-TGT-X10-RIGHT "]"

      *> ===== 4. NUMERIC MOVE - high-order truncation! =====
           DISPLAY " "
           DISPLAY "--- 4. Numeric truncation (silent!) ---"
           MOVE WS-SRC-NUM-SMALL TO WS-TGT-NUM5
           DISPLAY "MOVE 42 TO 9(5)        : " WS-TGT-NUM5
           MOVE WS-SRC-NUM-LARGE TO WS-TGT-NUM2
           DISPLAY "MOVE 1234567 TO 9(2)   : " WS-TGT-NUM2
                   "  <- silent high-order truncation!"

      *> ===== 5. FIGURATIVE CONSTANTS =====
           DISPLAY " "
           DISPLAY "--- 5. Figurative constants ---"
           MOVE SPACES   TO WS-TGT-X10
           DISPLAY "MOVE SPACES TO X(10): [" WS-TGT-X10 "]"
           MOVE ALL "*"  TO WS-TGT-X10
           DISPLAY "MOVE ALL '*' TO X(10):[" WS-TGT-X10 "]"
           MOVE ALL "AB" TO WS-TGT-X10
           DISPLAY "MOVE ALL 'AB' TO X(10):[" WS-TGT-X10 "]"
           MOVE ZERO TO WS-TGT-NUM5
           DISPLAY "MOVE ZERO TO 9(5)     : " WS-TGT-NUM5

      *> ===== 6. MULTIPLE TARGETS =====
           DISPLAY " "
           DISPLAY "--- 6. Multiple targets in one MOVE ---"
           MOVE 99 TO WS-COUNTER-A WS-COUNTER-B WS-COUNTER-C
           DISPLAY "After MOVE 99 TO A B C:"
           DISPLAY "  A=" WS-COUNTER-A " B=" WS-COUNTER-B
                   " C=" WS-COUNTER-C

      *> ===== 7. GROUP MOVE =====
           DISPLAY " "
           DISPLAY "--- 7. Group MOVE (whole record) ---"
           MOVE WS-OLD-RECORD TO WS-NEW-RECORD
           DISPLAY "After MOVE OLD-REC TO NEW-REC:"
           DISPLAY "  NEW-ID  : " NEW-ID
           DISPLAY "  NEW-NAME: " NEW-NAME
           DISPLAY "  NEW-DEPT: " NEW-DEPT

      *> ===== 8. REFERENCE MODIFICATION =====
           DISPLAY " "
           DISPLAY "--- 8. Reference modification ---"
           DISPLAY "WS-PHONE full         : [" WS-PHONE "]"
           DISPLAY "WS-PHONE(1:3) area    : [" WS-PHONE(1:3) "]"
           DISPLAY "WS-PHONE(5:3) prefix  : [" WS-PHONE(5:3) "]"
           DISPLAY "WS-PHONE(9:4) line    : [" WS-PHONE(9:4) "]"
           DISPLAY "WS-PHONE(5:) tail     : [" WS-PHONE(5:) "]"

      *> ===== 9. REF MOD into target (substring assign) =====
           DISPLAY " "
           DISPLAY "--- 9. MOVE INTO a substring ---"
           MOVE "999" TO WS-PHONE(1:3)
           DISPLAY "After MOVE '999' TO WS-PHONE(1:3): ["
                   WS-PHONE "]"

      *> ===== 10. PARSE DATE WITH REF MOD =====
           DISPLAY " "
           DISPLAY "--- 10. Parsing 20260509 with ref mod ---"
           MOVE WS-DATE-RAW(1:4) TO WS-YEAR
           MOVE WS-DATE-RAW(5:2) TO WS-MONTH
           MOVE WS-DATE-RAW(7:2) TO WS-DAY
           DISPLAY "Year : " WS-YEAR
           DISPLAY "Month: " WS-MONTH
           DISPLAY "Day  : " WS-DAY
           DISPLAY "Combined: " WS-MONTH "/" WS-DAY "/" WS-YEAR

           GOBACK.
       END PROGRAM M07P01-MOVES.
