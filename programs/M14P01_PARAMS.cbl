      *> ============================================================
      *> Module : 14 - Subprograms and Parameter Passing
      *> Program: M14P01_PARAMS
      *> Compile: cobc -x -Wall -debug M14P01_PARAMS.cbl
      *> Input  : parameters.txt, exactly one five-digit line
      *> Output : stdout only; no command-line arguments
      *> Returns: 0 passed, 1 invalid input, 2 I/O/CALL/invariant/CLI
      *> The helpers AFTER END PROGRAM are separate, not nested.
      *> Literal CALL linkage can depend on compiler/linker options.
      *> GnuCOBOL 3.1.2 warns -Wunfinished for the BY VALUE formal.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14P01-PARAMS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PARAMETER-FILE ASSIGN TO "parameters.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  PARAMETER-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-RECORD-LENGTH.
       01  PARAMETER-RECORD PIC X(256).

       WORKING-STORAGE SECTION.
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-RECORD-LENGTH BINARY-LONG.
       01  WS-FILE-STATUS PIC XX.
       01  WS-FILE-OPEN PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-INPUT-DIGITS PIC 9(5).
       01  WS-ORIGINAL BINARY-LONG.
       01  WS-NUMBER BINARY-LONG.
       01  WS-RESULT BINARY-LONG.
       01  WS-EXPECTED BINARY-LONG.
       01  WS-CALL-STATUS BINARY-LONG.
       01  WS-BEFORE-DISPLAY PIC 9(7).
       01  WS-CALLER-DISPLAY PIC 9(7).
       01  WS-RESULT-DISPLAY PIC 9(7).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M14P01_PARAMS (no arguments)"
               MOVE 2 TO WS-RC
           ELSE
               PERFORM 1000-READ-PARAMETER
           END-IF

           IF WS-RC = ZERO
               MOVE WS-INPUT-DIGITS TO WS-ORIGINAL
               MOVE WS-ORIGINAL TO WS-BEFORE-DISPLAY
               COMPUTE WS-EXPECTED = WS-ORIGINAL + 5
               DISPLAY "INPUT VALUE=" WS-INPUT-DIGITS

      *> BY REFERENCE passes the caller's own data area.
               MOVE WS-ORIGINAL TO WS-NUMBER
               MOVE -1 TO WS-RESULT WS-CALL-STATUS
               CALL "M14ADDREF"
                   USING BY REFERENCE WS-NUMBER WS-RESULT
                   RETURNING WS-CALL-STATUS
                   ON EXCEPTION
                       DISPLAY "CALL M14ADDREF failed"
                       MOVE 2 TO WS-RC
               END-CALL
               IF WS-RC = ZERO
                   IF WS-CALL-STATUS NOT = ZERO
                       OR WS-NUMBER NOT = WS-EXPECTED
                       OR WS-RESULT NOT = WS-EXPECTED
                       PERFORM 8000-INVARIANT-FAILED
                   ELSE
                       MOVE WS-NUMBER TO WS-CALLER-DISPLAY
                       MOVE WS-RESULT TO WS-RESULT-DISPLAY
                       DISPLAY "REFERENCE BEFORE=" WS-BEFORE-DISPLAY
                           " AFTER=" WS-CALLER-DISPLAY " RESULT="
                           WS-RESULT-DISPLAY
                   END-IF
               END-IF
           END-IF

           IF WS-RC = ZERO
      *> BY CONTENT supplies a private copy. The callee still has
      *> a BY REFERENCE formal parameter referring to that COPY.
      *> Its separate result argument is deliberately BY REFERENCE.
               MOVE WS-ORIGINAL TO WS-NUMBER
               MOVE -1 TO WS-RESULT WS-CALL-STATUS
               CALL "M14ADDREF"
                   USING BY CONTENT WS-NUMBER
                         BY REFERENCE WS-RESULT
                   RETURNING WS-CALL-STATUS
                   ON EXCEPTION
                       DISPLAY "CALL M14ADDREF failed"
                       MOVE 2 TO WS-RC
               END-CALL
               IF WS-RC = ZERO
                   IF WS-CALL-STATUS NOT = ZERO
                       OR WS-NUMBER NOT = WS-ORIGINAL
                       OR WS-RESULT NOT = WS-EXPECTED
                       PERFORM 8000-INVARIANT-FAILED
                   ELSE
                       MOVE WS-NUMBER TO WS-CALLER-DISPLAY
                       MOVE WS-RESULT TO WS-RESULT-DISPLAY
                       DISPLAY "CONTENT BEFORE=" WS-BEFORE-DISPLAY
                           " AFTER=" WS-CALLER-DISPLAY " RESULT="
                           WS-RESULT-DISPLAY
                   END-IF
               END-IF
           END-IF

           IF WS-RC = ZERO
      *> BY VALUE requires a matching formal BY VALUE signature.
      *> Both actual and formal use the same native BINARY-LONG type.
               MOVE WS-ORIGINAL TO WS-NUMBER
               MOVE -1 TO WS-RESULT WS-CALL-STATUS
               CALL "M14ADDVALUE"
                   USING BY VALUE WS-NUMBER
                         BY REFERENCE WS-RESULT
                   RETURNING WS-CALL-STATUS
                   ON EXCEPTION
                       DISPLAY "CALL M14ADDVALUE failed"
                       MOVE 2 TO WS-RC
               END-CALL
               IF WS-RC = ZERO
                   IF WS-CALL-STATUS NOT = ZERO
                       OR WS-NUMBER NOT = WS-ORIGINAL
                       OR WS-RESULT NOT = WS-EXPECTED
                       PERFORM 8000-INVARIANT-FAILED
                   ELSE
                       MOVE WS-NUMBER TO WS-CALLER-DISPLAY
                       MOVE WS-RESULT TO WS-RESULT-DISPLAY
                       DISPLAY "VALUE BEFORE=" WS-BEFORE-DISPLAY
                           " AFTER=" WS-CALLER-DISPLAY " RESULT="
                           WS-RESULT-DISPLAY
                   END-IF
               END-IF
           END-IF

           IF WS-RC = ZERO DISPLAY "PARAMETER DEMO PASSED" END-IF
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-READ-PARAMETER.
           OPEN INPUT PARAMETER-FILE
           IF WS-FILE-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-FILE-STATUS
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-FILE-OPEN
               READ PARAMETER-FILE
               EVALUATE WS-FILE-STATUS
                   WHEN "00"
                       PERFORM 2000-VALIDATE-FIRST-LINE
                   WHEN "04"
                   WHEN "10"
                       DISPLAY "EXPECTED ONE FIVE-DIGIT LINE"
                       MOVE 1 TO WS-RC
                   WHEN OTHER
                       DISPLAY "INPUT READ failed: " WS-FILE-STATUS
                       MOVE 2 TO WS-RC
               END-EVALUATE
               IF WS-RC = ZERO
      *> A second physical record, even a blank one, is extra input.
                   READ PARAMETER-FILE
                   EVALUATE WS-FILE-STATUS
                       WHEN "10" CONTINUE
                       WHEN "00"
                       WHEN "04"
                           DISPLAY "EXTRA PARAMETER RECORD"
                           MOVE 1 TO WS-RC
                       WHEN OTHER
                           DISPLAY "INPUT READ failed: "
                               WS-FILE-STATUS
                           MOVE 2 TO WS-RC
                   END-EVALUATE
               END-IF
               PERFORM 9000-CLOSE-INPUT
           END-IF.

       2000-VALIDATE-FIRST-LINE.
           IF WS-RECORD-LENGTH NOT = 5
               DISPLAY "PARAMETER MUST HAVE EXACTLY FIVE DIGITS"
               MOVE 1 TO WS-RC
           ELSE
      *> Test the raw bytes before MOVE to a numeric receiving item.
      *> Conversion during MOVE can normalize invalid character data.
               IF PARAMETER-RECORD(1:5) IS NOT NUMERIC
                   DISPLAY "PARAMETER MUST CONTAIN ONLY DIGITS"
                   MOVE 1 TO WS-RC
               ELSE
                   MOVE PARAMETER-RECORD(1:5) TO WS-INPUT-DIGITS
               END-IF
           END-IF.

       8000-INVARIANT-FAILED.
           DISPLAY "PARAMETER INVARIANT FAILED"
           MOVE 2 TO WS-RC.

       9000-CLOSE-INPUT.
           IF WS-FILE-OPEN = "Y"
               CLOSE PARAMETER-FILE
               MOVE "N" TO WS-FILE-OPEN
               IF WS-FILE-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-FILE-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M14P01-PARAMS.

      *> ============================================================
      *> Separate program, NOT a program nested inside M14P01-PARAMS.
      *> A content-mode caller gives this reference formal a copy.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14ADDREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-NUMBER BINARY-LONG.
       01  LK-RESULT BINARY-LONG.
       PROCEDURE DIVISION USING BY REFERENCE LK-NUMBER LK-RESULT.
       0000-ADD-FIVE.
           ADD 5 TO LK-NUMBER
           MOVE LK-NUMBER TO LK-RESULT
           MOVE ZERO TO RETURN-CODE
           GOBACK.
       END PROGRAM M14ADDREF.

      *> ============================================================
      *> Separate BY VALUE helper; its formal is a native signed int.
      *> The result uses a distinct reference parameter in both modes.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14ADDVALUE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-NUMBER BINARY-LONG.
       01  LK-RESULT BINARY-LONG.
       PROCEDURE DIVISION USING BY VALUE LK-NUMBER
                                BY REFERENCE LK-RESULT.
       0000-ADD-FIVE.
           ADD 5 TO LK-NUMBER
           MOVE LK-NUMBER TO LK-RESULT
           MOVE ZERO TO RETURN-CODE
           GOBACK.
       END PROGRAM M14ADDVALUE.
