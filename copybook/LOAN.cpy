      ******************************************************************
      *  LOAN.CPY  -  PARTICIPANT LOAN MASTER                           *
      *  KSDS key = LN-LOAN-ID                                          *
      ******************************************************************
       01  LOAN-RECORD.
           05  LN-LOAN-ID           PIC X(10).
           05  LN-SSN               PIC X(09).
           05  LN-PLAN-ID           PIC X(06).
           05  LN-TYPE              PIC X(01).
               88  LN-GENERAL       VALUE 'G'.
               88  LN-PRIMARY-RES   VALUE 'P'.
           05  LN-ORIG-DATE         PIC 9(08).
           05  LN-ORIG-AMOUNT       PIC S9(09)V99 COMP-3.
           05  LN-RATE-PCT          PIC S9(03)V9(04) COMP-3.
      *      Annual interest rate; prime + 1%, fixed for life of loan.
           05  LN-TERM-MONTHS       PIC 9(03).
      *      Max 60 (general) / 360 (primary residence).
           05  LN-PAY-FREQ          PIC X(01).
               88  LN-WEEKLY        VALUE 'W'.
               88  LN-BIWEEKLY      VALUE 'B'.
               88  LN-SEMIMONTHLY   VALUE 'S'.
               88  LN-MONTHLY       VALUE 'M'.
           05  LN-PAY-AMOUNT        PIC S9(09)V99 COMP-3.
           05  LN-OUTSTANDING       PIC S9(09)V99 COMP-3.
           05  LN-ACCR-INTEREST     PIC S9(09)V99 COMP-3.
           05  LN-LAST-PAY-DT       PIC 9(08).
           05  LN-MISSED-COUNT      PIC 9(02).
           05  LN-STATUS            PIC X(01).
               88  LN-CURRENT       VALUE 'C'.
               88  LN-DELINQUENT    VALUE 'D'.
               88  LN-DEFAULTED     VALUE 'X'.
               88  LN-PAID-OFF      VALUE 'P'.
           05  LN-FILLER            PIC X(30).
