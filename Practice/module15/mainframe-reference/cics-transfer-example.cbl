      *> CICS REFERENCE SKELETON; NOT BUILT OR RUN IN THIS PROJECT.
      *> Requires translator, CICS resources, and an IMPLEMENTED
      *> BANKPOST program. This is not the local M15POST interface.
      *> Example wrapper contract: exactly 100 bytes; BANKPOST sets
      *> bytes 1-2 to "00" only after both recoverable updates succeed.
      *> The wrapper owns the unit of work; BANKPOST must not commit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M15CXFER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REQUEST PIC X(100).
       01  WS-LINK-RESP PIC S9(8) COMP.
       01  WS-LINK-RESP2 PIC S9(8) COMP.
       01  WS-SYNC-RESP PIC S9(8) COMP.
       01  WS-SYNC-RESP2 PIC S9(8) COMP.
       LINKAGE SECTION.
       01  DFHCOMMAREA PIC X(100).
       PROCEDURE DIVISION.
           IF EIBCALEN NOT = LENGTH OF DFHCOMMAREA
               EXEC CICS ABEND ABCODE('BADI') END-EXEC
           END-IF
           MOVE DFHCOMMAREA TO WS-REQUEST
           EXEC CICS LINK PROGRAM('BANKPOST')
               COMMAREA(WS-REQUEST)
               LENGTH(100)
               RESP(WS-LINK-RESP) RESP2(WS-LINK-RESP2)
           END-EXEC
           IF WS-LINK-RESP = DFHRESP(NORMAL)
               AND WS-REQUEST(1:2) = "00"
               EXEC CICS SYNCPOINT
                   RESP(WS-SYNC-RESP) RESP2(WS-SYNC-RESP2)
               END-EXEC
           ELSE
               EXEC CICS SYNCPOINT ROLLBACK
                   RESP(WS-SYNC-RESP) RESP2(WS-SYNC-RESP2)
               END-EXEC
           END-IF
           IF WS-SYNC-RESP NOT = DFHRESP(NORMAL)
      *> Retain RESP/RESP2 in site diagnostics before terminating.
               EXEC CICS ABEND ABCODE('SYNC') END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.
       END PROGRAM M15CXFER.
      *> SYNCPOINT backs out only resources configured recoverable.
      *> Define locking, duplicate detection, authority and retries.
