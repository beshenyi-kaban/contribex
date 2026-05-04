      ******************************************************************
      *  PRICE.CPY  -  DAILY FUND NAV / UNIT PRICE                      *
      ******************************************************************
       01  PRICE-RECORD.
           05  PR-FUND-ID           PIC X(05).
           05  PR-AS-OF-DATE        PIC 9(08).
           05  PR-NAV-PER-UNIT      PIC S9(05)V9(06) COMP-3.
           05  PR-DIV-PER-UNIT      PIC S9(05)V9(06) COMP-3.
           05  PR-CG-PER-UNIT       PIC S9(05)V9(06) COMP-3.
           05  PR-EXPENSE-RATIO-BP  PIC 9(05)        COMP-3.
      *      Annualised expense ratio in basis points.
           05  PR-FILLER            PIC X(20).
