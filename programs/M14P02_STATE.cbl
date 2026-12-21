      *> ============================================================
      *> Module : 14 - Subprogram State and Dynamic Loading
      *> Program: M14P02_STATE
      *> Compile: cobc -x -Wall -debug M14P02_STATE.cbl
      *> Input  : state-commands.txt, one C or R per physical line
      *> Output : stdout only; no command-line arguments
      *> C = CALL M14COUNTER, R = CANCEL it while it is inactive
      *> Build M14COUNTER separately with -m; do not link it here.
      *> Set COB_LIBRARY_PATH to the directory containing the module.
      *> Returns: 0 complete, 1 invalid command, 2 I/O/CALL/CLI
      *> Empty input is valid. Partial transcripts remain on error.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14P02-STATE.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT COMMAND-FILE ASSIGN TO "state-commands.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  COMMAND-FILE
           RECORD IS VARYING IN SIZE FROM 1 TO 256
               DEPENDING ON WS-RECORD-LENGTH.
       01  COMMAND-RECORD PIC X(256).

       WORKING-STORAGE SECTION.
       01  WS-ARG-COUNT BINARY-LONG VALUE ZERO.
       01  WS-RECORD-LENGTH BINARY-LONG.
       01  WS-FILE-STATUS PIC XX.
       01  WS-FILE-OPEN PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
       01  WS-RC PIC 9 VALUE ZERO.
       01  WS-LINE-NO PIC 9(7) VALUE ZERO.
       01  WS-CALLS PIC 9(7) VALUE ZERO.
       01  WS-CANCELS PIC 9(7) VALUE ZERO.
      *> A data-name call target requires dynamic runtime resolution.
       01  WS-SERVICE-NAME PIC X(10) VALUE "M14COUNTER".
       01  WS-SERVICE-COUNT BINARY-LONG.
       01  WS-LOCAL-COUNT BINARY-LONG.
       01  WS-CALL-STATUS BINARY-LONG.
       01  WS-COUNT-DISPLAY PIC 9(7).
       01  WS-LOCAL-DISPLAY PIC 9(7).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-ARG-COUNT FROM ARGUMENT-NUMBER
           IF WS-ARG-COUNT NOT = ZERO
               DISPLAY "Usage: M14P02_STATE (no arguments)"
               MOVE 2 TO WS-RC
           ELSE
               PERFORM 1000-PROCESS-COMMANDS
           END-IF
           IF WS-RC NOT = 2
               DISPLAY "STATE SUMMARY: CALLS=" WS-CALLS
                   " CANCELS=" WS-CANCELS
               IF WS-RC = ZERO
                   DISPLAY "STATE DEMO COMPLETE"
               ELSE
                   DISPLAY "STATE VALIDATION FAILED"
               END-IF
           END-IF
           MOVE WS-RC TO RETURN-CODE
           GOBACK.

       1000-PROCESS-COMMANDS.
           OPEN INPUT COMMAND-FILE
           IF WS-FILE-STATUS NOT = "00"
               DISPLAY "INPUT OPEN failed: " WS-FILE-STATUS
               MOVE 2 TO WS-RC
           ELSE
               MOVE "Y" TO WS-FILE-OPEN
               PERFORM 2000-READ-COMMAND UNTIL WS-EOF = "Y"
               PERFORM 9000-CLOSE-INPUT
           END-IF.

       2000-READ-COMMAND.
           READ COMMAND-FILE
           EVALUATE WS-FILE-STATUS
               WHEN "00"
                   ADD 1 TO WS-LINE-NO
                   PERFORM 3000-DISPATCH-COMMAND
               WHEN "04"
                   ADD 1 TO WS-LINE-NO
                   PERFORM 8000-INVALID-COMMAND
               WHEN "10"
                   MOVE "Y" TO WS-EOF
               WHEN OTHER
                   DISPLAY "INPUT READ failed: " WS-FILE-STATUS
                   MOVE 2 TO WS-RC
                   MOVE "Y" TO WS-EOF
           END-EVALUATE.

       3000-DISPATCH-COMMAND.
           IF WS-RECORD-LENGTH NOT = 1
               PERFORM 8000-INVALID-COMMAND
           ELSE
               EVALUATE COMMAND-RECORD(1:1)
                   WHEN "C" PERFORM 4000-CALL-COUNTER
                   WHEN "R"
      *> Every previous CALL has returned, so the service is inactive.
      *> CANCEL before the first CALL is harmless for this demo.
                       CANCEL WS-SERVICE-NAME
                       ADD 1 TO WS-CANCELS
                       DISPLAY "CANCEL M14COUNTER"
                   WHEN OTHER PERFORM 8000-INVALID-COMMAND
               END-EVALUATE
           END-IF.

       4000-CALL-COUNTER.
           MOVE -1 TO WS-SERVICE-COUNT WS-LOCAL-COUNT WS-CALL-STATUS
           CALL WS-SERVICE-NAME
               USING BY REFERENCE WS-SERVICE-COUNT WS-LOCAL-COUNT
               RETURNING WS-CALL-STATUS
               ON EXCEPTION
                   DISPLAY "CALL M14COUNTER failed"
                   MOVE 2 TO WS-RC
           END-CALL
           IF WS-RC = ZERO
               IF WS-CALL-STATUS NOT = ZERO
                   OR WS-SERVICE-COUNT < 1
                   OR WS-SERVICE-COUNT > 9999999
                   OR WS-LOCAL-COUNT NOT = 1
                   DISPLAY "COUNTER STATUS OR INVARIANT FAILED"
                   MOVE 2 TO WS-RC
               ELSE
                   ADD 1 TO WS-CALLS
                   MOVE WS-SERVICE-COUNT TO WS-COUNT-DISPLAY
                   MOVE WS-LOCAL-COUNT TO WS-LOCAL-DISPLAY
                   DISPLAY "CALL COUNT=" WS-COUNT-DISPLAY
                       " LOCAL=" WS-LOCAL-DISPLAY
               END-IF
           END-IF
           IF WS-RC = 2 MOVE "Y" TO WS-EOF END-IF.

       8000-INVALID-COMMAND.
           DISPLAY "INVALID COMMAND line " WS-LINE-NO
               ": EXPECTED ONE C OR R"
           MOVE 1 TO WS-RC
           MOVE "Y" TO WS-EOF.

       9000-CLOSE-INPUT.
           IF WS-FILE-OPEN = "Y"
               CLOSE COMMAND-FILE
               MOVE "N" TO WS-FILE-OPEN
               IF WS-FILE-STATUS NOT = "00"
                   DISPLAY "INPUT CLOSE failed: " WS-FILE-STATUS
                   MOVE 2 TO WS-RC
               END-IF
           END-IF.
       END PROGRAM M14P02-STATE.
