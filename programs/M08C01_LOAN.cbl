      *> ============================================================
      *> Module : 08 - Arithmetic & Conditionals (CUMULATIVE)
      *> Program: M08C01_LOAN
      *> Purpose: Loan calculator with risk classification
      *> Cumul. : Combines M1-M8:
      *>   M1-M3: Identification, divisions, sections
      *>   M4: Levels, 88-level conditions
      *>   M5: PIC types, numeric edited
      *>   M6: COMP-3 for money, COMP for counters
      *>   M7: ACCEPT FROM DATE, MOVE CORR, ref mod
      *>   M8: COMPUTE with **, ROUNDED, ON SIZE ERROR,
      *>        IS NUMERIC, EVALUATE TRUE
      *> Compile : cobc -x M08C01_LOAN.cbl
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M08C01-LOAN.
       AUTHOR.        SENIOR-DEV.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *> ---- Banner lines (M2) ----
       01  WS-EQ-LINE        PIC X(70) VALUE ALL "=".
       01  WS-DASH-LINE      PIC X(70) VALUE ALL "-".
       01  WS-STAR-LINE      PIC X(70) VALUE ALL "*".

       01  WS-TITLE          PIC X(70)
           VALUE "         LOAN CALCULATOR - M08 CUMULATIVE".

      *> ---- System date (M7) ----
       01  WS-RUN-DATE       PIC 9(8).
       01  WS-DATE-DISP      PIC 9(4)/99/99.

      *> ---- Loan applications ----
       01  WS-LOAN-1.
           05  L1-APP-ID       PIC X(10) VALUE "APP-001".
           05  L1-NAME         PIC X(20) VALUE "Grace Hopper".
           05  L1-PRINCIPAL    PIC 9(7)V99 VALUE 250000.00.
           05  L1-RATE-PCT     PIC 9V9999  VALUE 0.0450.
           05  L1-YEARS        PIC 9(2)    VALUE 30.
           05  L1-INCOME       PIC 9(7)V99 VALUE 120000.00.
           05  L1-CREDIT-SCORE PIC 9(3)    VALUE 780.

       01  WS-LOAN-2.
           05  L2-APP-ID       PIC X(10) VALUE "APP-002".
           05  L2-NAME         PIC X(20) VALUE "Alan Turing".
           05  L2-PRINCIPAL    PIC 9(7)V99 VALUE 50000.00.
           05  L2-RATE-PCT     PIC 9V9999  VALUE 0.0625.
           05  L2-YEARS        PIC 9(2)    VALUE 5.
           05  L2-INCOME       PIC 9(7)V99 VALUE 65000.00.
           05  L2-CREDIT-SCORE PIC 9(3)    VALUE 720.

       01  WS-LOAN-3.
           05  L3-APP-ID       PIC X(10) VALUE "APP-003".
           05  L3-NAME         PIC X(20) VALUE "Linus Torvalds".
           05  L3-PRINCIPAL    PIC 9(7)V99 VALUE 750000.00.
           05  L3-RATE-PCT     PIC 9V9999  VALUE 0.0550.
           05  L3-YEARS        PIC 9(2)    VALUE 30.
           05  L3-INCOME       PIC 9(7)V99 VALUE 85000.00.
           05  L3-CREDIT-SCORE PIC 9(3)    VALUE 640.

      *> ---- Working buffer for current loan ----
       01  WS-CURRENT.
           05  L1-APP-ID       PIC X(10).
           05  L1-NAME         PIC X(20).
           05  L1-PRINCIPAL    PIC 9(7)V99.
           05  L1-RATE-PCT     PIC 9V9999.
           05  L1-YEARS        PIC 9(2).
           05  L1-INCOME       PIC 9(7)V99.
           05  L1-CREDIT-SCORE PIC 9(3).

      *> ---- COMP-3 calculation fields (M6) ----
       77  WS-MONTHLY-RATE   PIC 9V9(8)    COMP-3.
       77  WS-NUM-PAYMENTS   PIC 9(4)      COMP-3.
       77  WS-NUMERATOR      PIC 9(11)V9(6) COMP-3.
       77  WS-DENOMINATOR    PIC 9V9(8)    COMP-3.
       77  WS-MONTHLY-PMT    PIC 9(9)V99   COMP-3.
       77  WS-TOTAL-PAID     PIC 9(11)V99  COMP-3.
       77  WS-TOTAL-INT      PIC 9(11)V99  COMP-3.
       77  WS-DTI-RATIO      PIC 9V9(4)    COMP-3.

      *> ---- Counters (COMP - M6) ----
       77  WS-APPS-COUNT     PIC S9(5) COMP VALUE ZERO.
       77  WS-APPROVED       PIC S9(5) COMP VALUE ZERO.
       77  WS-DENIED         PIC S9(5) COMP VALUE ZERO.

      *> ---- Risk classification (M8) ----
       01  WS-DECISION       PIC X(8)  VALUE SPACES.
       01  WS-RISK           PIC X(10) VALUE SPACES.

      *> ---- Display fields (M5) ----
       01  WS-DISP-PRINCIPAL PIC $$,$$$,$$9.99.
       01  WS-DISP-PMT       PIC $$$,$$9.99.
       01  WS-DISP-TOTAL     PIC $$,$$$,$$9.99.
       01  WS-DISP-INT       PIC $$,$$$,$$9.99.
       01  WS-DISP-RATE      PIC 99.99.
       01  WS-DISP-DTI       PIC 99.99.
       01  WS-DISP-COUNT     PIC ZZ9.

       PROCEDURE DIVISION.

       MAIN-CONTROL SECTION.
       0000-DRIVER.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PRINT-HEADER
           PERFORM 3000-PROCESS-APPLICATIONS
           PERFORM 4000-PRINT-SUMMARY
           GOBACK.

       INIT-LOGIC SECTION.
       1000-INITIALIZE.
           ACCEPT WS-RUN-DATE FROM DATE YYYYMMDD
           MOVE WS-RUN-DATE TO WS-DATE-DISP.

       HEADER-LOGIC SECTION.
       2000-PRINT-HEADER.
           DISPLAY WS-STAR-LINE
           DISPLAY WS-EQ-LINE
           DISPLAY WS-TITLE
           DISPLAY "         Run Date: " WS-DATE-DISP
           DISPLAY WS-EQ-LINE.

       PROCESS-LOGIC SECTION.
       3000-PROCESS-APPLICATIONS.
           MOVE WS-LOAN-1 TO WS-CURRENT
           PERFORM 3100-PROCESS-ONE-LOAN

           MOVE WS-LOAN-2 TO WS-CURRENT
           PERFORM 3100-PROCESS-ONE-LOAN

           MOVE WS-LOAN-3 TO WS-CURRENT
           PERFORM 3100-PROCESS-ONE-LOAN.

       3100-PROCESS-ONE-LOAN.
           ADD 1 TO WS-APPS-COUNT
           DISPLAY " "
           DISPLAY WS-DASH-LINE
           DISPLAY "Application: " L1-APP-ID OF WS-CURRENT
                   "  Applicant: " L1-NAME OF WS-CURRENT
           DISPLAY WS-DASH-LINE

      *>     Display loan params
           MOVE L1-PRINCIPAL OF WS-CURRENT TO WS-DISP-PRINCIPAL
           DISPLAY "  Principal     : " WS-DISP-PRINCIPAL
           COMPUTE WS-DISP-RATE =
                   L1-RATE-PCT OF WS-CURRENT * 100
           DISPLAY "  Rate (annual) : " WS-DISP-RATE "%"
           DISPLAY "  Term (years)  : " L1-YEARS OF WS-CURRENT
           MOVE L1-INCOME OF WS-CURRENT TO WS-DISP-PRINCIPAL
           DISPLAY "  Income        : " WS-DISP-PRINCIPAL
           DISPLAY "  Credit score  : "
                   L1-CREDIT-SCORE OF WS-CURRENT

      *>     Calculate monthly payment using compound interest formula
      *>     M = P * (r/n) / (1 - (1+r/n)^(-n*y))
      *>     where r=annual rate, n=12 months, y=years
           PERFORM 3200-CALC-PAYMENT

      *>     Risk classification using EVALUATE TRUE
           PERFORM 3300-CLASSIFY-RISK

      *>     Show payment + decision
           PERFORM 3400-DISPLAY-RESULT.

       3200-CALC-PAYMENT.
      *>     Monthly rate = annual / 12
           COMPUTE WS-MONTHLY-RATE ROUNDED =
                   L1-RATE-PCT OF WS-CURRENT / 12

      *>     Number of payments = years * 12
           COMPUTE WS-NUM-PAYMENTS =
                   L1-YEARS OF WS-CURRENT * 12

      *>     Numerator: P * monthly_rate
           COMPUTE WS-NUMERATOR ROUNDED =
                   L1-PRINCIPAL OF WS-CURRENT * WS-MONTHLY-RATE

      *>     Denominator: 1 - (1 + monthly_rate)^(-num_payments)
           COMPUTE WS-DENOMINATOR ROUNDED =
                   1 - (1 + WS-MONTHLY-RATE)
                       ** (0 - WS-NUM-PAYMENTS)

      *>     Monthly payment = numerator / denominator
           COMPUTE WS-MONTHLY-PMT ROUNDED =
                   WS-NUMERATOR / WS-DENOMINATOR
               ON SIZE ERROR
                   DISPLAY "  ERROR: Payment calc overflow!"
                   MOVE 0 TO WS-MONTHLY-PMT
           END-COMPUTE

      *>     Total paid = monthly * num payments
           COMPUTE WS-TOTAL-PAID ROUNDED =
                   WS-MONTHLY-PMT * WS-NUM-PAYMENTS

      *>     Total interest = total paid - principal
           COMPUTE WS-TOTAL-INT ROUNDED =
                   WS-TOTAL-PAID - L1-PRINCIPAL OF WS-CURRENT

      *>     Debt-to-income ratio (monthly pmt / monthly income)
           COMPUTE WS-DTI-RATIO ROUNDED =
                   (WS-MONTHLY-PMT * 12) /
                   L1-INCOME OF WS-CURRENT.

       3300-CLASSIFY-RISK.
      *>     EVALUATE TRUE - boolean dispatch (M8 senior pattern!)
      *>     Decisions based on credit score AND DTI ratio
           EVALUATE TRUE
               WHEN L1-CREDIT-SCORE OF WS-CURRENT >= 750
                AND WS-DTI-RATIO < 0.30
                   MOVE "APPROVED" TO WS-DECISION
                   MOVE "LOW"      TO WS-RISK
                   ADD 1 TO WS-APPROVED
               WHEN L1-CREDIT-SCORE OF WS-CURRENT >= 700
                AND WS-DTI-RATIO < 0.36
                   MOVE "APPROVED" TO WS-DECISION
                   MOVE "MEDIUM"   TO WS-RISK
                   ADD 1 TO WS-APPROVED
               WHEN L1-CREDIT-SCORE OF WS-CURRENT >= 650
                AND WS-DTI-RATIO < 0.43
                   MOVE "APPROVED" TO WS-DECISION
                   MOVE "HIGH"     TO WS-RISK
                   ADD 1 TO WS-APPROVED
               WHEN OTHER
                   MOVE "DENIED"   TO WS-DECISION
                   MOVE "TOO-HIGH" TO WS-RISK
                   ADD 1 TO WS-DENIED
           END-EVALUATE.

       3400-DISPLAY-RESULT.
           MOVE WS-MONTHLY-PMT  TO WS-DISP-PMT
           MOVE WS-TOTAL-PAID   TO WS-DISP-TOTAL
           MOVE WS-TOTAL-INT    TO WS-DISP-INT
           COMPUTE WS-DISP-DTI  = WS-DTI-RATIO * 100

           DISPLAY " "
           DISPLAY "  Monthly Payment : " WS-DISP-PMT
           DISPLAY "  Total Paid      : " WS-DISP-TOTAL
           DISPLAY "  Total Interest  : " WS-DISP-INT
           DISPLAY "  DTI Ratio       : " WS-DISP-DTI "%"
           DISPLAY "  Decision        : " WS-DECISION
           DISPLAY "  Risk            : " WS-RISK.

       SUMMARY-LOGIC SECTION.
       4000-PRINT-SUMMARY.
           DISPLAY " "
           DISPLAY WS-EQ-LINE
           DISPLAY "  PORTFOLIO SUMMARY"
           DISPLAY WS-DASH-LINE
           MOVE WS-APPS-COUNT TO WS-DISP-COUNT
           DISPLAY "  Applications processed: " WS-DISP-COUNT
           MOVE WS-APPROVED   TO WS-DISP-COUNT
           DISPLAY "  Approved              : " WS-DISP-COUNT
           MOVE WS-DENIED     TO WS-DISP-COUNT
           DISPLAY "  Denied                : " WS-DISP-COUNT
           DISPLAY WS-EQ-LINE
           DISPLAY "  M08 cumulative demo complete."
           DISPLAY WS-STAR-LINE.

       END PROGRAM M08C01-LOAN.
