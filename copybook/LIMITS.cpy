      ******************************************************************
      *  LIMITS.CPY - IRS ANNUAL LIMITS LOOKUP TABLE                    *
      *  Loaded from data/LIMITS.dat at startup of any module that      *
      *  enforces 402(g)/414(v)/415(c) caps.                            *
      ******************************************************************
       01  LIMITS-TABLE.
           05  LIM-COUNT            PIC 9(02) VALUE ZERO.
           05  LIM-ENTRY OCCURS 25 TIMES INDEXED BY LIM-IX.
               10  LIM-YEAR             PIC 9(04).
               10  LIM-402G             PIC 9(07)V99 COMP-3.
      *           Elective deferral limit (pre-tax + Roth combined).
               10  LIM-414V             PIC 9(07)V99 COMP-3.
      *           Catch-up contribution limit (age 50+).
               10  LIM-415C             PIC 9(07)V99 COMP-3.
      *           Annual additions limit (employee + employer + forfeit).
               10  LIM-COMP             PIC 9(07)V99 COMP-3.
      *           §401(a)(17) compensation limit.
               10  LIM-HCE-THRESH       PIC 9(07)V99 COMP-3.
               10  LIM-KEY-EE-THRESH    PIC 9(07)V99 COMP-3.

       01  LIM-LOOKUP-RESULT.
           05  LR-FOUND             PIC X(01).
           05  LR-402G              PIC 9(07)V99 COMP-3.
           05  LR-414V              PIC 9(07)V99 COMP-3.
           05  LR-415C              PIC 9(07)V99 COMP-3.
           05  LR-COMP              PIC 9(07)V99 COMP-3.
