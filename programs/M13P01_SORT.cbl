      *> ============================================================
      *> Module : 13 - Sorting and Merging
      *> Program: M13P01_SORT
      *> Compile: cobc -x -Wall -debug M13P01_SORT.cbl
      *> Input  : employees-unsorted.txt in the current directory
      *> Output : employees-sorted.txt (replaced after validation)
      *> Layout : dept 3 + ID 5 + name 20 + salary 9 = 37 bytes
      *> Sort   : dept ASCENDING, salary DESCENDING, ID ASCENDING
      *> Ties   : WITH DUPLICATES IN ORDER preserves input tie order.
      *> Returns: 0 success, 1 invalid data, 2 I/O/CLI/sort failure
      *> Empty input is valid and produces an empty output file.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M13P01-SORT.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> The preflight FD can see malformed physical line lengths.
      *> The USING FD has exactly the same size as the SD record.
           SELECT CHECK-FILE ASSIGN TO "employees-unsorted.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-CHECK-STATUS.
           SELECT EMPLOYEE-FILE ASSIGN TO "employees-unsorted.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-INPUT-STATUS.
           SELECT OUTPUT-FILE ASSIGN TO "employees-sorted.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-OUTPUT-STATUS.
           SELECT SORT-FILE ASSIGN TO "employee-sort-work"
               FILE STATUS IS WS-SORT-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  CHECK-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-CHECK-LENGTH.
       01  CHECK-RECORD PIC X(256).
       FD  EMPLOYEE-FILE.
       01  EMPLOYEE-RECORD PIC X(37).
       FD  OUTPUT-FILE.
       01  OUTPUT-RECORD PIC X(37).

      *> SD declares the sort work record. Never OPEN or CLOSE it.
       SD  SORT-FILE.
       01  SORT-RECORD.
           05  SORT-DEPARTMENT PIC X(3).
           05  SORT-EMPLOYEE-ID PIC 9(5).
           05  SORT-EMPLOYEE-NAME PIC X(20).
           05  SORT-SALARY PIC 9(7)V99.

       WORKING-STORAGE SECTION.
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-CHECK-LENGTH BINARY-LONG.
       01  WS-CHECK-STATUS PIC XX VALUE "00".
       01  WS-INPUT-STATUS PIC XX VALUE "00".
       01  WS-OUTPUT-STATUS PIC XX VALUE "00".
       01  WS-SORT-STATUS PIC XX VALUE "00".
       01  WS-CHECK-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-LINE-NO PIC 9(7) VALUE ZERO.
       01  WS-DEPT-IDX BINARY-LONG.
       01  WS-DEPT-VALID PIC X.
       01  WS-REASON PIC X(50).
       01  WS-EMPLOYEE.
           05  IN-DEPARTMENT PIC X(3).
           05  IN-EMPLOYEE-ID PIC 9(5).
           05  IN-EMPLOYEE-NAME PIC X(20).
           05  IN-SALARY PIC 9(7)V99.

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M13P01_SORT (no arguments)"
               MOVE 2 TO WS-RC
           ELSE
               PERFORM 1000-PREFLIGHT
               IF WS-RC = ZERO
                   PERFORM 3500-CHECK-OUTPUT
               END-IF
               IF WS-RC = ZERO
                   PERFORM 4000-SORT-EMPLOYEES
               END-IF
           END-IF
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-PREFLIGHT.
           OPEN INPUT CHECK-FILE
           IF WS-CHECK-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-CHECK-STATUS
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-CHECK-OPEN
               PERFORM 2000-READ-AND-CHECK UNTIL WS-EOF = "Y"
               PERFORM 9000-CLOSE-CHECK
           END-IF.

       2000-READ-AND-CHECK.
           READ CHECK-FILE
           EVALUATE WS-CHECK-STATUS
               WHEN "00"
                   ADD 1 TO WS-LINE-NO
                   PERFORM 3000-VALIDATE-EMPLOYEE
               WHEN "04"
                   ADD 1 TO WS-LINE-NO
                   MOVE "INVALID PHYSICAL LENGTH" TO WS-REASON
                   PERFORM 3100-INVALID-EMPLOYEE
               WHEN "10"
                   MOVE "Y" TO WS-EOF
               WHEN OTHER
                   DISPLAY "INPUT READ failed: " WS-CHECK-STATUS
                   MOVE 2 TO WS-RC
                   MOVE "Y" TO WS-EOF
           END-EVALUATE.

       3000-VALIDATE-EMPLOYEE.
           IF WS-CHECK-LENGTH NOT = 37
               MOVE "EXPECTED 37 CHARACTERS" TO WS-REASON
               PERFORM 3100-INVALID-EMPLOYEE
           ELSE
               MOVE CHECK-RECORD(1:37) TO WS-EMPLOYEE
               MOVE "Y" TO WS-DEPT-VALID
      *> ALPHABETIC-UPPER alone permits spaces; require three A-Zs.
               PERFORM VARYING WS-DEPT-IDX FROM 1 BY 1
                   UNTIL WS-DEPT-IDX > 3
                   IF IN-DEPARTMENT(WS-DEPT-IDX:1) < "A" OR > "Z"
                       MOVE "N" TO WS-DEPT-VALID
                   END-IF
               END-PERFORM
               EVALUATE TRUE
                   WHEN WS-DEPT-VALID NOT = "Y"
                       MOVE "DEPARTMENT MUST BE THREE A-Z LETTERS"
                           TO WS-REASON
                       PERFORM 3100-INVALID-EMPLOYEE
                   WHEN IN-EMPLOYEE-ID IS NOT NUMERIC
                       MOVE "NONNUMERIC EMPLOYEE ID" TO WS-REASON
                       PERFORM 3100-INVALID-EMPLOYEE
                   WHEN IN-EMPLOYEE-NAME = SPACES
                       MOVE "BLANK EMPLOYEE NAME" TO WS-REASON
                       PERFORM 3100-INVALID-EMPLOYEE
                   WHEN IN-SALARY IS NOT NUMERIC
                       MOVE "NONNUMERIC SALARY" TO WS-REASON
                       PERFORM 3100-INVALID-EMPLOYEE
               END-EVALUATE
           END-IF.

       3100-INVALID-EMPLOYEE.
           DISPLAY "INVALID EMPLOYEE line " WS-LINE-NO ": "
               FUNCTION TRIM(WS-REASON)
           MOVE 1 TO WS-RC
           MOVE "Y" TO WS-EOF.

       3500-CHECK-OUTPUT.
      *> Some runtimes do not expose every GIVING OPEN failure in
      *> SORT-RETURN. Check the destination only AFTER valid input.
      *> This OPEN replaces the output; CLOSE it before SORT GIVING.
           OPEN OUTPUT OUTPUT-FILE
           IF WS-OUTPUT-STATUS NOT = "00"
               DISPLAY "OUTPUT OPEN failed: " WS-OUTPUT-STATUS
               MOVE 2 TO WS-RC
           ELSE
               CLOSE OUTPUT-FILE
               IF WS-OUTPUT-STATUS NOT = "00"
                   DISPLAY "OUTPUT CLOSE failed: " WS-OUTPUT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.

       4000-SORT-EMPLOYEES.
      *> Both preflight FDs are closed. SORT manages USING/GIVING.
      *> Do not explicitly OPEN any of these files during SORT.
           MOVE ZERO TO SORT-RETURN
           SORT SORT-FILE
               ON ASCENDING KEY SORT-DEPARTMENT
               ON DESCENDING KEY SORT-SALARY
               ON ASCENDING KEY SORT-EMPLOYEE-ID
               WITH DUPLICATES IN ORDER
               USING EMPLOYEE-FILE
               GIVING OUTPUT-FILE
      *> SORT-RETURN is an operation result, not a two-byte status.
           IF SORT-RETURN NOT = ZERO
               OR WS-SORT-STATUS NOT = "00"
               OR WS-INPUT-STATUS NOT = "00"
               OR WS-OUTPUT-STATUS NOT = "00"
               DISPLAY "SORT FAILED: SORT-RETURN=" SORT-RETURN
               DISPLAY "  SD=" WS-SORT-STATUS
                   " INPUT=" WS-INPUT-STATUS
                   " OUTPUT=" WS-OUTPUT-STATUS
               MOVE 2 TO WS-RC
           ELSE
               DISPLAY "SORT COMPLETE: records=" WS-LINE-NO
               DISPLAY "KEYS: DEPT ASC, SALARY DESC, ID ASC"
               DISPLAY "OUTPUT: employees-sorted.txt"
           END-IF.

       9000-CLOSE-CHECK.
           IF WS-CHECK-OPEN = "Y"
               CLOSE CHECK-FILE
               MOVE "N" TO WS-CHECK-OPEN
               IF WS-CHECK-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-CHECK-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M13P01-SORT.
