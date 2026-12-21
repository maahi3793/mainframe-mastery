      *> ============================================================
      *> Module : 14 - Dynamically Loaded Counter Service
      *> Program: M14COUNTER
      *> Build  : cobc -m -Wall -debug -o lib/M14COUNTER.so source.cbl
      *> Match the platform module suffix when building elsewhere.
      *> Caller : M14P02_STATE supplies two BINARY-LONG references.
      *> State  : WORKING-STORAGE persists until this program CANCEL.
      *> LOCAL-STORAGE is initialized again for every invocation.
      *> Return : 0 success, 2 display-range exhaustion
      *> GOBACK returns to caller. STOP RUN would end the whole run.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14COUNTER.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PERSISTENT-COUNT BINARY-LONG VALUE ZERO.

       LOCAL-STORAGE SECTION.
       01  LS-ENTRY-COUNT BINARY-LONG VALUE ZERO.

       LINKAGE SECTION.
       01  LK-PERSISTENT-COUNT BINARY-LONG.
       01  LK-LOCAL-COUNT BINARY-LONG.

       PROCEDURE DIVISION USING BY REFERENCE LK-PERSISTENT-COUNT
                                             LK-LOCAL-COUNT.
       0000-COUNT-CALL.
           ADD 1 TO LS-ENTRY-COUNT
           IF WS-PERSISTENT-COUNT >= 9999999
               MOVE 2 TO RETURN-CODE
           ELSE
               ADD 1 TO WS-PERSISTENT-COUNT
               MOVE WS-PERSISTENT-COUNT TO LK-PERSISTENT-COUNT
               MOVE LS-ENTRY-COUNT TO LK-LOCAL-COUNT
               MOVE ZERO TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM M14COUNTER.
