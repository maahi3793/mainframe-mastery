      *> ============================================================
      *> Module : 14 - Subprograms and Communication
      *> Service: M14PRICER (a separate dynamically loaded module)
      *> Compile: cobc -m -Wall -debug -I programs/copybooks
      *>          -o lib/M14PRICER.so programs/module14/M14PRICER.cbl
      *> Caller : BY CONTENT request, BY REFERENCE response, RETURNING
      *> Result : 0/status00 success; 1/status10-30 rejected request
      *> State  : no retained request data; response reset EVERY call.
      *> Length/version checks do not provide memory type safety.
      *> ============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M14PRICER.

       DATA DIVISION.
       LINKAGE SECTION.
           COPY "M14-REQUEST.cpy"
               REPLACING ==M14-REQUEST== BY ==LK-REQUEST==.
           COPY "M14-RESPONSE.cpy"
               REPLACING ==M14-RESPONSE== BY ==LK-RESPONSE==.

       PROCEDURE DIVISION USING LK-REQUEST LK-RESPONSE.
       0000-PRICE-REQUEST.
      *> BY CONTENT protects the caller's request, but the response is
      *> intentionally shared with the caller. Reset all response bytes.
           INITIALIZE LK-RESPONSE
           MOVE 1 TO RS-VERSION
           MOVE LENGTH OF LK-RESPONSE TO RS-LENGTH
           MOVE "00" TO RS-STATUS
           MOVE "OK" TO RS-MESSAGE
           PERFORM 1000-VALIDATE-REQUEST
           IF RS-STATUS = "00"
               PERFORM 2000-CALCULATE-PRICE
           END-IF
           IF RS-STATUS = "00"
               MOVE ZERO TO RETURN-CODE
           ELSE
               MOVE 1 TO RETURN-CODE
           END-IF
      *> GOBACK returns to this caller; STOP RUN would end its run unit.
           GOBACK.

       1000-VALIDATE-REQUEST.
      *> Test numeric class before numeric comparison or arithmetic.
           EVALUATE TRUE
               WHEN RQ-VERSION IS NOT NUMERIC
                   MOVE "10" TO RS-STATUS
                   MOVE "UNSUPPORTED REQUEST VERSION" TO RS-MESSAGE
               WHEN RQ-VERSION NOT = 1
                   MOVE "10" TO RS-STATUS
                   MOVE "UNSUPPORTED REQUEST VERSION" TO RS-MESSAGE
               WHEN RQ-LENGTH NOT = LENGTH OF LK-REQUEST
                   MOVE "11" TO RS-STATUS
                   MOVE "REQUEST LENGTH MISMATCH" TO RS-MESSAGE
               WHEN RQ-ITEM IS NOT NUMERIC
                   MOVE "20" TO RS-STATUS
                   MOVE "ITEM MUST BE POSITIVE DIGITS" TO RS-MESSAGE
               WHEN RQ-ITEM = ZERO
                   MOVE "20" TO RS-STATUS
                   MOVE "ITEM MUST BE POSITIVE DIGITS" TO RS-MESSAGE
               WHEN RQ-QUANTITY IS NOT NUMERIC
                   MOVE "21" TO RS-STATUS
                   MOVE "QUANTITY MUST BE POSITIVE" TO RS-MESSAGE
               WHEN RQ-QUANTITY = ZERO
                   MOVE "21" TO RS-STATUS
                   MOVE "QUANTITY MUST BE POSITIVE" TO RS-MESSAGE
               WHEN RQ-UNIT-PRICE IS NOT NUMERIC
                   MOVE "22" TO RS-STATUS
                   MOVE "UNIT PRICE MUST BE POSITIVE" TO RS-MESSAGE
               WHEN RQ-UNIT-PRICE = ZERO
                   MOVE "22" TO RS-STATUS
                   MOVE "UNIT PRICE MUST BE POSITIVE" TO RS-MESSAGE
               WHEN RQ-DISCOUNT-PCT IS NOT NUMERIC
                   MOVE "23" TO RS-STATUS
                   MOVE "DISCOUNT MUST BE FROM 00 TO 50" TO RS-MESSAGE
               WHEN RQ-DISCOUNT-PCT > 50
                   MOVE "23" TO RS-STATUS
                   MOVE "DISCOUNT MUST BE FROM 00 TO 50" TO RS-MESSAGE
           END-EVALUATE.

       2000-CALCULATE-PRICE.
      *> Decimal arithmetic uses cents. Round the discount ONCE; derive
      *> net from that rounded amount so gross = discount + net.
           COMPUTE RS-GROSS = RQ-QUANTITY * RQ-UNIT-PRICE
               ON SIZE ERROR PERFORM 9000-MATH-ERROR
           END-COMPUTE
           IF RS-STATUS = "00"
               COMPUTE RS-DISCOUNT ROUNDED =
                   RS-GROSS * RQ-DISCOUNT-PCT / 100
                   ON SIZE ERROR PERFORM 9000-MATH-ERROR
               END-COMPUTE
           END-IF
           IF RS-STATUS = "00"
               COMPUTE RS-NET = RS-GROSS - RS-DISCOUNT
                   ON SIZE ERROR PERFORM 9000-MATH-ERROR
               END-COMPUTE
           END-IF.

       9000-MATH-ERROR.
      *> Defensive: current valid input bounds fit the response fields.
           MOVE "30" TO RS-STATUS
           MOVE "PRICING ARITHMETIC SIZE ERROR" TO RS-MESSAGE
           MOVE ZERO TO RS-GROSS RS-DISCOUNT RS-NET.
       END PROGRAM M14PRICER.
