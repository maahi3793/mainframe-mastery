      *> Version 01 response: reset by M14PRICER on EVERY invocation.
      *> All amounts are zero on validation or arithmetic failure.
       01  M14-RESPONSE.
           05  RS-VERSION PIC 99.
           05  RS-LENGTH BINARY-LONG.
           05  RS-STATUS PIC XX.
           05  RS-MESSAGE PIC X(40).
           05  RS-GROSS PIC 9(8)V99 COMP-3.
           05  RS-DISCOUNT PIC 9(8)V99 COMP-3.
           05  RS-NET PIC 9(8)V99 COMP-3.
