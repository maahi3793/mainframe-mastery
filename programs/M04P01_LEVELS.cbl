      *> ============================================================
      *> Module : 04 - Data Declaration & Level Numbers
      *> Program: M04P01_LEVELS
      *> Topics : Every level number - 01, 05, 10, 77, 88
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID.    M04P01-LEVELS.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       77  WS-LOOP-CTR     PIC 9(3)  VALUE ZERO.
       77  WS-MAX-LIMIT    PIC 9(3)  VALUE 10.

       01  WS-EMPLOYEE.
           05  WS-EMP-ID         PIC 9(5)  VALUE 10001.
           05  WS-EMP-NAME.
               10  WS-EMP-FIRST  PIC X(15) VALUE "Grace".
               10  WS-EMP-LAST   PIC X(20) VALUE "Hopper".
           05  WS-EMP-DEPT       PIC X(10) VALUE "COMPILERS".
           05  WS-EMP-SALARY     PIC 9(7)V99 VALUE 125000.00.

       01  WS-EMPLOYEE-STATUS  PIC X VALUE "A".
           88  EMP-ACTIVE        VALUE "A".
           88  EMP-TERMINATED    VALUE "T".
           88  EMP-RETIRED       VALUE "R".
           88  EMP-VALID         VALUE "A", "R".
           88  EMP-INVALID       VALUE "T".

       01  WS-RESPONSE-CODE    PIC 9(2) VALUE 0.
           88  RESP-OK           VALUE 0, 4.
           88  RESP-WARN         VALUE 8.
           88  RESP-FATAL        VALUE 12 THRU 99.

       PROCEDURE DIVISION.
       0000-MAIN.
           DISPLAY "=== M04P01 - Level Numbers Demo ==="

           DISPLAY "77 LOOP-CTR  : " WS-LOOP-CTR
           DISPLAY "77 MAX-LIMIT : " WS-MAX-LIMIT

           DISPLAY "=== Employee 01 group ==="
           DISPLAY "Whole record: " WS-EMPLOYEE
           DISPLAY "05 EMP-ID    : " WS-EMP-ID
           DISPLAY "05 EMP-NAME  : " WS-EMP-NAME
           DISPLAY "10 EMP-FIRST : " WS-EMP-FIRST
           DISPLAY "10 EMP-LAST  : " WS-EMP-LAST
           DISPLAY "05 EMP-DEPT  : " WS-EMP-DEPT
           DISPLAY "05 EMP-SALARY: " WS-EMP-SALARY

           DISPLAY "=== 88-Level Conditions ==="
           IF EMP-VALID
               DISPLAY "Employee status valid (A or R)"
           END-IF

           IF EMP-ACTIVE
               DISPLAY "Employee is ACTIVE"
           END-IF

           IF RESP-OK
               DISPLAY "Response code OK (0 or 4)"
           END-IF

           SET EMP-RETIRED TO TRUE
           DISPLAY "After SET RETIRED TO TRUE, status: "
                   WS-EMPLOYEE-STATUS

           SET RESP-FATAL TO TRUE
           DISPLAY "After SET RESP-FATAL TO TRUE, code: "
                   WS-RESPONSE-CODE
           DISPLAY "(uses first value from VALUE 12 THRU 99 = 12)"

           GOBACK.
       END PROGRAM M04P01-LEVELS.
