      ******************************************************************
      *  ACCOUNT.CPY - PARTICIPANT ACCOUNT BALANCE BY SOURCE/FUND       *
      *  KSDS key = ACT-SSN + ACT-SOURCE + ACT-FUND-ID                  *
      ******************************************************************
       01  ACCOUNT-RECORD.
           05  ACT-KEY.
               10  ACT-SSN          PIC X(09).
               10  ACT-SOURCE       PIC X(02).
      *          'EE' employee pre-tax, 'RO' Roth, 'MA' match,
      *          'NE' non-elective, 'AT' after-tax, 'RC' rollover-cash,
      *          'RR' rollover-Roth
               10  ACT-FUND-ID      PIC X(05).
           05  ACT-UNITS            PIC S9(11)V9(06) COMP-3.
           05  ACT-COST-BASIS       PIC S9(11)V99    COMP-3.
      *      For Roth: contribution basis (recovered tax-free).
      *      For after-tax: §72 basis, recovered pro-rata.
           05  ACT-VESTED-PCT       PIC S9(03)V9(04) COMP-3.
           05  ACT-LAST-VAL-DT      PIC 9(08).
           05  ACT-LAST-VAL-AMT     PIC S9(11)V99    COMP-3.
           05  ACT-FILLER           PIC X(20).

      *  In-memory aggregate used by NAV-PRICE and STATEMENT
       01  ACCT-TOTALS.
           05  AT-TOTAL-MKT-VAL     PIC S9(13)V99 COMP-3 VALUE ZERO.
           05  AT-TOTAL-VESTED      PIC S9(13)V99 COMP-3 VALUE ZERO.
           05  AT-TOTAL-COST        PIC S9(13)V99 COMP-3 VALUE ZERO.
