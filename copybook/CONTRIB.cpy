      ******************************************************************
      *  CONTRIB.CPY - INBOUND CONTRIBUTION TRANSACTION                 *
      *  Sequential payroll feed (one record per payroll/source).       *
      ******************************************************************
       01  CONTRIB-TXN.
           05  CT-PLAN-ID           PIC X(06).
           05  CT-SSN               PIC X(09).
           05  CT-PAY-DATE          PIC 9(08).
           05  CT-PAY-PERIOD-END    PIC 9(08).
           05  CT-COMP-PERIOD       PIC S9(09)V99 COMP-3.
           05  CT-DEFERRAL-AMT      PIC S9(09)V99 COMP-3.
           05  CT-ROTH-AMT          PIC S9(09)V99 COMP-3.
           05  CT-AFTERTAX-AMT      PIC S9(09)V99 COMP-3.
           05  CT-MATCH-AMT         PIC S9(09)V99 COMP-3.
           05  CT-NEC-AMT           PIC S9(09)V99 COMP-3.
           05  CT-LOAN-REPAY-AMT    PIC S9(09)V99 COMP-3.
           05  CT-LOAN-INTEREST     PIC S9(09)V99 COMP-3.
           05  CT-LOAN-ID           PIC X(10).
           05  CT-FUND-MIX-COUNT    PIC 9(02).
           05  CT-FUND-MIX OCCURS 12 TIMES.
               10  CT-FUND-ID       PIC X(05).
               10  CT-FUND-PCT      PIC S9(03)V9(04) COMP-3.
           05  CT-SOURCE-CODE       PIC X(02).
           05  CT-FILLER            PIC X(20).
