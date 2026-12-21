      *> ============================================================
      *> Module : 12 - File Handling
      *> Program: M12P01_SEQFILE
      *> Purpose: Read a real line sequential employee input file.
      *> Compile: cobc -x -Wall -debug M12P01_SEQFILE.cbl
      *> Input  : employees.txt, or one command-line path argument
      *> Layout : ID 5 + name 20 + salary 9 digits (implied cents)
      *> Output : employees-report.txt in the current directory
      *> Returns: 0 = success, 1 = invalid input, 2 = I/O error
      *> An unsuccessful input OPEN never replaces the report.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12P01-SEQFILE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EMPLOYEE-FILE ASSIGN TO DYNAMIC WS-INPUT-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-IN-STATUS.
           SELECT REPORT-FILE ASSIGN TO "employees-report.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-OUT-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  EMPLOYEE-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-INPUT-LENGTH.
       01  EMPLOYEE-RECORD PIC X(256).
       FD  REPORT-FILE.
       01  REPORT-RECORD PIC X(120).

       WORKING-STORAGE SECTION.
       01  WS-INPUT-PATH PIC X(256) VALUE "employees.txt".
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-PATH-IDX BINARY-LONG.
       01  WS-NAME-START BINARY-LONG VALUE 1.
       01  WS-BASE-NAME PIC X(256).
       01  WS-INPUT-LENGTH BINARY-LONG.
       01  WS-IN-STATUS PIC XX.
       01  WS-OUT-STATUS PIC XX.
       01  WS-IN-OPEN PIC X VALUE "N".
       01  WS-OUT-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
           88  END-OF-INPUT VALUE "Y".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-LINE-NO PIC 9(7) VALUE ZERO.
       01  WS-VALID-COUNT PIC 9(7) VALUE ZERO.
       01  WS-INVALID-COUNT PIC 9(7) VALUE ZERO.

      *> Move bytes first, then validate BEFORE numeric arithmetic.
       01  WS-EMPLOYEE.
           05  IN-EMP-ID PIC 9(5).
           05  IN-EMP-NAME PIC X(20).
           05  IN-SALARY PIC 9(7)V99.
       01  WS-TOTAL PIC S9(13)V99 COMP-3 VALUE ZERO.
       01  WS-MONEY PIC $$,$$$,$$9.99.
       01  WS-TOTAL-DISPLAY PIC $$,$$$,$$$,$$$,$$9.99.
       01  WS-COUNT-DISPLAY PIC ZZZZZZ9.
       01  WS-LINE PIC X(120).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT > 1
               DISPLAY "Usage: M12P01_SEQFILE [input-path]"
               MOVE 2 TO RETURN-CODE
               GOBACK
           END-IF
           IF WS-ARG-COUNT = 1
               ACCEPT WS-INPUT-PATH FROM ARGUMENT-VALUE
           END-IF
           PERFORM 1000-CHECK-INPUT-NAME

           OPEN INPUT EMPLOYEE-FILE
           IF WS-IN-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-IN-STATUS
                   " " FUNCTION TRIM(WS-INPUT-PATH)
               MOVE 2 TO RETURN-CODE
               GOBACK
           END-IF
           MOVE "Y" TO WS-IN-OPEN

           OPEN OUTPUT REPORT-FILE
           IF WS-OUT-STATUS = "00"
               MOVE "Y" TO WS-OUT-OPEN
               MOVE "EMPLOYEE REPORT" TO WS-LINE
               PERFORM 8000-WRITE-LINE
               PERFORM 2000-READ-AND-PROCESS
                   UNTIL END-OF-INPUT
               IF WS-RC NOT = 2
                   PERFORM 4000-SUMMARY
               END-IF
           ELSE
               DISPLAY "REPORT OPEN failed: " WS-OUT-STATUS
               MOVE 2 TO WS-RC
           END-IF

           PERFORM 9000-CLOSE-FILES
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-CHECK-INPUT-NAME.
      *> Reserve the output basename, including absolute input paths.
      *> Both slash styles are accepted; no OS-specific API is needed.
           PERFORM VARYING WS-PATH-IDX FROM 1 BY 1
               UNTIL WS-PATH-IDX > 256
               IF WS-INPUT-PATH(WS-PATH-IDX:1) = "/" OR X"5C"
                   COMPUTE WS-NAME-START = WS-PATH-IDX + 1
               END-IF
           END-PERFORM
           IF WS-NAME-START <= 256
               MOVE FUNCTION LOWER-CASE
                   (WS-INPUT-PATH(WS-NAME-START:)) TO WS-BASE-NAME
               IF WS-BASE-NAME = "employees-report.txt"
                   DISPLAY "Input uses reserved report filename"
                   MOVE 2 TO RETURN-CODE
                   GOBACK
               END-IF
           END-IF.

       2000-READ-AND-PROCESS.
           READ EMPLOYEE-FILE
           EVALUATE WS-IN-STATUS
               WHEN "00"
                   ADD 1 TO WS-LINE-NO
                   PERFORM 3000-VALIDATE-EMPLOYEE
               WHEN "04"
                   ADD 1 TO WS-LINE-NO
                   PERFORM 3100-REJECT-EMPLOYEE
               WHEN "10"
                   SET END-OF-INPUT TO TRUE
               WHEN OTHER
                   DISPLAY "INPUT READ failed: " WS-IN-STATUS
                   MOVE 2 TO WS-RC
                   SET END-OF-INPUT TO TRUE
           END-EVALUATE.

       3000-VALIDATE-EMPLOYEE.
           IF WS-INPUT-LENGTH NOT = 34
               PERFORM 3100-REJECT-EMPLOYEE
           ELSE
               MOVE EMPLOYEE-RECORD(1:34) TO WS-EMPLOYEE
               IF IN-EMP-ID IS NOT NUMERIC
                   OR IN-SALARY IS NOT NUMERIC
                   OR IN-EMP-NAME = SPACES
                   PERFORM 3100-REJECT-EMPLOYEE
               ELSE
                   ADD 1 TO WS-VALID-COUNT
                   ADD IN-SALARY TO WS-TOTAL
                   MOVE IN-SALARY TO WS-MONEY
                   MOVE SPACES TO WS-LINE
                   STRING "EMPLOYEE " IN-EMP-ID " "
                       IN-EMP-NAME " SALARY " WS-MONEY
                       INTO WS-LINE
                   END-STRING
                   PERFORM 8000-WRITE-LINE
               END-IF
           END-IF.

       3100-REJECT-EMPLOYEE.
           ADD 1 TO WS-INVALID-COUNT
           IF WS-RC = ZERO MOVE 1 TO WS-RC END-IF
           DISPLAY "INVALID EMPLOYEE at line " WS-LINE-NO
           MOVE SPACES TO WS-LINE
           STRING "INVALID EMPLOYEE at line " WS-LINE-NO
               INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE.

       4000-SUMMARY.
           IF WS-LINE-NO = ZERO
               MOVE 1 TO WS-RC
               MOVE "EMPTY INPUT" TO WS-LINE
               PERFORM 8000-WRITE-LINE
           END-IF
           MOVE WS-VALID-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-LINE
           STRING "VALID EMPLOYEES: " WS-COUNT-DISPLAY
               INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-INVALID-COUNT TO WS-COUNT-DISPLAY
           MOVE SPACES TO WS-LINE
           STRING "INVALID EMPLOYEES: " WS-COUNT-DISPLAY
               INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           MOVE WS-TOTAL TO WS-TOTAL-DISPLAY
           MOVE SPACES TO WS-LINE
           STRING "TOTAL SALARY: " WS-TOTAL-DISPLAY INTO WS-LINE
           END-STRING
           PERFORM 8000-WRITE-LINE
           DISPLAY "EMPLOYEE SUMMARY: valid=" WS-VALID-COUNT
               " invalid=" WS-INVALID-COUNT.

       8000-WRITE-LINE.
           IF WS-RC NOT = 2
               MOVE WS-LINE TO REPORT-RECORD
               WRITE REPORT-RECORD
               IF WS-OUT-STATUS NOT = "00"
                   DISPLAY "REPORT WRITE failed: " WS-OUT-STATUS
                   MOVE 2 TO WS-RC
                   SET END-OF-INPUT TO TRUE
               END-IF
           END-IF.

       9000-CLOSE-FILES.
           IF WS-IN-OPEN = "Y"
               CLOSE EMPLOYEE-FILE
               IF WS-IN-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-IN-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF
           IF WS-OUT-OPEN = "Y"
               CLOSE REPORT-FILE
               IF WS-OUT-STATUS NOT = "00"
                   DISPLAY "REPORT CLOSE failed: " WS-OUT-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M12P01-SEQFILE.
