      *> ============================================================
      *> Module : 08 - Arithmetic & Conditionals
      *> Program: M08P02_LOGIC
      *> Topics : IF/ELSE, relational ops, class tests, compound
      *>          conditions, EVALUATE, EVALUATE TRUE, ALSO
      *> Compile : cobc -x M08P02_LOGIC.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M08P02-LOGIC.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Data for IF demos ----
       01  WS-AGE            PIC 9(3)  VALUE 35.
       01  WS-COUNTRY        PIC X(2)  VALUE "US".
       01  WS-AMOUNT         PIC S9(7)V99 VALUE 1500.00.

      *> ---- Class test fields ----
       01  WS-INPUT-1        PIC X(8)  VALUE "12345678".
       01  WS-INPUT-2        PIC X(8)  VALUE "ABC12345".
       01  WS-INPUT-3        PIC X(8)  VALUE "ABCDEFGH".

      *> ---- Sign test fields ----
       01  WS-SIGNED-VAL     PIC S9(5) VALUE -100.

      *> ---- 88-level conditions ----
       01  WS-DAY-CODE       PIC 9(1)  VALUE 3.
           88  WEEKEND          VALUE 6, 7.
           88  WEEKDAY          VALUE 1 THRU 5.

      *> ---- EVALUATE demo fields ----
       01  WS-TIER           PIC X     VALUE "P".
       01  WS-CUST-AGE       PIC 9(3)  VALUE 30.
       01  WS-RESULT         PIC X(20).

      *> ---- EVALUATE TRUE fields ----
       01  WS-BALANCE        PIC S9(11)V99 VALUE 50000.00.
       01  WS-YEARS-CUSTOMER PIC 9(3)      VALUE 7.
       01  WS-CATEGORY       PIC X(15).

      *> ---- Display fields ----
       01  WS-DISP-MONEY     PIC $$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M08P02 - Conditional Logic Demo ==="
           DISPLAY " "

      *> ===== 1. SIMPLE IF / ELSE =====
           DISPLAY "--- 1. Simple IF / ELSE ---"
           IF WS-AGE >= 18 AND WS-AGE <= 65
               DISPLAY "Age " WS-AGE " is working age (18-65)"
           ELSE
               DISPLAY "Age " WS-AGE " is outside working age"
           END-IF

      *> ---- Compound condition with implicit subject ----
           IF WS-COUNTRY = "US" OR "CA" OR "MX"
               DISPLAY "Country " WS-COUNTRY " is in NAFTA region"
           ELSE
               DISPLAY "Country " WS-COUNTRY " is outside NAFTA"
           END-IF
           DISPLAY " "

      *> ===== 2. CLASS TESTS (IS NUMERIC) =====
           DISPLAY "--- 2. Class tests ---"
           IF WS-INPUT-1 IS NUMERIC
               DISPLAY "[" WS-INPUT-1 "] IS NUMERIC"
           ELSE
               DISPLAY "[" WS-INPUT-1 "] is NOT numeric"
           END-IF

           IF WS-INPUT-2 IS NUMERIC
               DISPLAY "[" WS-INPUT-2 "] IS NUMERIC"
           ELSE
               DISPLAY "[" WS-INPUT-2 "] is NOT numeric"
           END-IF

           IF WS-INPUT-3 IS ALPHABETIC
               DISPLAY "[" WS-INPUT-3 "] IS ALPHABETIC"
           END-IF
           DISPLAY " "

      *> ===== 3. SIGN TESTS =====
           DISPLAY "--- 3. Sign tests ---"
           IF WS-SIGNED-VAL IS NEGATIVE
               DISPLAY "Value " WS-SIGNED-VAL " IS NEGATIVE"
           END-IF
           IF WS-SIGNED-VAL IS POSITIVE
               DISPLAY "Value IS POSITIVE"
           END-IF
           IF WS-SIGNED-VAL IS ZERO
               DISPLAY "Value IS ZERO"
           END-IF
           DISPLAY " "

      *> ===== 4. 88-LEVEL CONDITIONS =====
           DISPLAY "--- 4. 88-level conditions ---"
           DISPLAY "Day code: " WS-DAY-CODE
           IF WEEKDAY
               DISPLAY "  -> WEEKDAY"
           END-IF
           IF WEEKEND
               DISPLAY "  -> WEEKEND"
           END-IF

           MOVE 6 TO WS-DAY-CODE
           DISPLAY "Day code: " WS-DAY-CODE
           IF WEEKEND
               DISPLAY "  -> WEEKEND"
           END-IF
           DISPLAY " "

      *> ===== 5. EVALUATE on a single value =====
           DISPLAY "--- 5. EVALUATE single value ---"
           EVALUATE WS-TIER
               WHEN "P"
                   MOVE "Premium customer"  TO WS-RESULT
               WHEN "S"
                   MOVE "Standard customer" TO WS-RESULT
               WHEN "B"
                   MOVE "Basic customer"    TO WS-RESULT
               WHEN OTHER
                   MOVE "Unknown tier"      TO WS-RESULT
           END-EVALUATE
           DISPLAY "Tier '" WS-TIER "' -> " WS-RESULT
           DISPLAY " "

      *> ===== 6. EVALUATE with THRU (ranges) =====
           DISPLAY "--- 6. EVALUATE with ranges ---"
           DISPLAY "Testing ages 5, 16, 35, 70:"

           MOVE 5 TO WS-CUST-AGE
           PERFORM 1000-CLASSIFY-AGE

           MOVE 16 TO WS-CUST-AGE
           PERFORM 1000-CLASSIFY-AGE

           MOVE 35 TO WS-CUST-AGE
           PERFORM 1000-CLASSIFY-AGE

           MOVE 70 TO WS-CUST-AGE
           PERFORM 1000-CLASSIFY-AGE
           DISPLAY " "

      *> ===== 7. EVALUATE TRUE - the killer pattern =====
           DISPLAY "--- 7. EVALUATE TRUE (boolean dispatch) ---"
           DISPLAY "Testing balance scenarios:"

      *>     Test 1: VIP customer
           MOVE 150000.00 TO WS-BALANCE
           MOVE 10        TO WS-YEARS-CUSTOMER
           PERFORM 2000-CATEGORIZE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "  Bal=" WS-DISP-MONEY " yrs="
                   WS-YEARS-CUSTOMER " -> " WS-CATEGORY

      *>     Test 2: Premium (high balance + tenure)
           MOVE 50000.00 TO WS-BALANCE
           MOVE 7        TO WS-YEARS-CUSTOMER
           PERFORM 2000-CATEGORIZE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "  Bal=" WS-DISP-MONEY " yrs="
                   WS-YEARS-CUSTOMER " -> " WS-CATEGORY

      *>     Test 3: Standard
           MOVE 5000.00 TO WS-BALANCE
           MOVE 2       TO WS-YEARS-CUSTOMER
           PERFORM 2000-CATEGORIZE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "  Bal=" WS-DISP-MONEY " yrs="
                   WS-YEARS-CUSTOMER " -> " WS-CATEGORY

      *>     Test 4: Basic
           MOVE 500.00 TO WS-BALANCE
           MOVE 1      TO WS-YEARS-CUSTOMER
           PERFORM 2000-CATEGORIZE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "  Bal=" WS-DISP-MONEY " yrs="
                   WS-YEARS-CUSTOMER " -> " WS-CATEGORY

      *>     Test 5: Inactive
           MOVE 0     TO WS-BALANCE
           MOVE 0     TO WS-YEARS-CUSTOMER
           PERFORM 2000-CATEGORIZE
           MOVE WS-BALANCE TO WS-DISP-MONEY
           DISPLAY "  Bal=" WS-DISP-MONEY " yrs="
                   WS-YEARS-CUSTOMER " -> " WS-CATEGORY
           DISPLAY " "

      *> ===== 8. EVALUATE with ALSO (multi-subject) =====
           DISPLAY "--- 8. EVALUATE with ALSO ---"
           DISPLAY "Testing tier+age combinations:"

           MOVE "P" TO WS-TIER
           MOVE 15  TO WS-CUST-AGE
           PERFORM 3000-MULTI-EVALUATE
           DISPLAY "  Tier=" WS-TIER " Age=" WS-CUST-AGE
                   " -> " WS-RESULT

           MOVE "P" TO WS-TIER
           MOVE 35  TO WS-CUST-AGE
           PERFORM 3000-MULTI-EVALUATE
           DISPLAY "  Tier=" WS-TIER " Age=" WS-CUST-AGE
                   " -> " WS-RESULT

           MOVE "P" TO WS-TIER
           MOVE 70  TO WS-CUST-AGE
           PERFORM 3000-MULTI-EVALUATE
           DISPLAY "  Tier=" WS-TIER " Age=" WS-CUST-AGE
                   " -> " WS-RESULT

           MOVE "S" TO WS-TIER
           MOVE 50  TO WS-CUST-AGE
           PERFORM 3000-MULTI-EVALUATE
           DISPLAY "  Tier=" WS-TIER " Age=" WS-CUST-AGE
                   " -> " WS-RESULT

           MOVE "B" TO WS-TIER
           MOVE 25  TO WS-CUST-AGE
           PERFORM 3000-MULTI-EVALUATE
           DISPLAY "  Tier=" WS-TIER " Age=" WS-CUST-AGE
                   " -> " WS-RESULT

           GOBACK.

      *> ============================================================
      *> Helper paragraphs
      *> ============================================================
       1000-CLASSIFY-AGE.
           EVALUATE WS-CUST-AGE
               WHEN 0  THRU 12      MOVE "Child"  TO WS-RESULT
               WHEN 13 THRU 17      MOVE "Teen"   TO WS-RESULT
               WHEN 18 THRU 64      MOVE "Adult"  TO WS-RESULT
               WHEN 65 THRU 120     MOVE "Senior" TO WS-RESULT
               WHEN OTHER           MOVE "Invalid" TO WS-RESULT
           END-EVALUATE
           DISPLAY "  Age " WS-CUST-AGE " -> " WS-RESULT.

       2000-CATEGORIZE.
           EVALUATE TRUE
               WHEN WS-BALANCE > 100000
                   MOVE "VIP"      TO WS-CATEGORY
               WHEN WS-BALANCE > 10000 AND WS-YEARS-CUSTOMER > 5
                   MOVE "PREMIUM"  TO WS-CATEGORY
               WHEN WS-BALANCE > 1000
                   MOVE "STANDARD" TO WS-CATEGORY
               WHEN WS-BALANCE > 0
                   MOVE "BASIC"    TO WS-CATEGORY
               WHEN OTHER
                   MOVE "INACTIVE" TO WS-CATEGORY
           END-EVALUATE.

       3000-MULTI-EVALUATE.
           EVALUATE WS-TIER ALSO WS-CUST-AGE
               WHEN "P" ALSO 0  THRU 17
                   MOVE "Premium-Junior"  TO WS-RESULT
               WHEN "P" ALSO 18 THRU 64
                   MOVE "Premium-Adult"   TO WS-RESULT
               WHEN "P" ALSO 65 THRU 120
                   MOVE "Premium-Senior"  TO WS-RESULT
               WHEN "S" ALSO ANY
                   MOVE "Standard-AnyAge" TO WS-RESULT
               WHEN OTHER
                   MOVE "Other"           TO WS-RESULT
           END-EVALUATE.

       END PROGRAM M08P02-LOGIC.
