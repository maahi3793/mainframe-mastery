       01  WS-SEED.
           05 FILLER PIC X(34) VALUE
              '10001Grace Hopper        000100000'.
           05 FILLER PIC X(34) VALUE
              '20002Alan Turing         000050000'.
           05 FILLER PIC X(34) VALUE
              '30003Ada Lovelace        000000000'.
       01  WS-BANK REDEFINES WS-SEED.
           05 BANK-ROW OCCURS 3 TIMES.
              10 BANK-ID      PIC X(5).
              10 BANK-NAME    PIC X(20).
              10 BANK-AMOUNT  PIC 9(7)V99.
