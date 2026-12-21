      *> Internal posting contract shared by main and bundled helper.
      *> A success returns BOTH candidates; the caller applies both.
       01  POST-REQUEST.
           05  PR-TYPE PIC X.
           05  PR-AMOUNT PIC 9(7)V99 COMP-3.
           05  PR-FROM-BALANCE PIC 9(7)V99 COMP-3.
           05  PR-TO-BALANCE PIC 9(7)V99 COMP-3.
       01  POST-RESPONSE.
           05  PS-STATUS PIC XX.
           05  PS-MESSAGE PIC X(40).
           05  PS-FROM-AFTER PIC 9(7)V99 COMP-3.
           05  PS-TO-AFTER PIC 9(7)V99 COMP-3.
