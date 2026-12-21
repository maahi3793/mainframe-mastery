      *> Version 01 pricing request: shared caller/callee byte contract.
      *> COPY REPLACING may rename only this level-01 group.
      *> Version/length checks assume compatible, correctly sized data.
       01  M14-REQUEST.
           05  RQ-VERSION PIC 99.
           05  RQ-LENGTH BINARY-LONG.
           05  RQ-ITEM PIC 9(5).
           05  RQ-QUANTITY PIC 9(3).
           05  RQ-UNIT-PRICE PIC 9(5)V99.
           05  RQ-DISCOUNT-PCT PIC 99.
