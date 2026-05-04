      ******************************************************************
      *  RETCODE.CPY  -  STANDARD RETURN CODES                          *
      ******************************************************************
       01  RC-COMMON.
           05  RC-CODE              PIC 9(04) VALUE ZERO.
               88  RC-OK            VALUE 0.
               88  RC-WARN          VALUE 1 THRU 99.
               88  RC-ERROR         VALUE 100 THRU 8999.
               88  RC-FATAL         VALUE 9000 THRU 9999.
           05  RC-MSG               PIC X(60) VALUE SPACES.
           05  RC-MODULE            PIC X(15) VALUE SPACES.

      *  Specific codes used across modules
       78  RC-NOT-FOUND             VALUE 110.
       78  RC-LIMIT-EXCEEDED        VALUE 220.
       78  RC-LIMIT-WARN            VALUE  20.
       78  RC-INELIGIBLE            VALUE 230.
       78  RC-LOAN-OVER-CAP         VALUE 310.
       78  RC-LOAN-DEFAULT          VALUE 320.
       78  RC-VEST-BAD-SCHEDULE     VALUE 410.
       78  RC-NAV-NO-PRICE          VALUE 510.
       78  RC-IO-ERROR              VALUE 9100.
