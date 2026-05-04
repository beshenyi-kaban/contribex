       IDENTIFICATION DIVISION.
       PROGRAM-ID. VESTING-CALC.
      ******************************************************************
      *  VESTING-CALC                                                   *
      *                                                                 *
      *  Computes the vested percentage of a participant's              *
      *  employer-source balances (match, NEC, profit-share).           *
      *                                                                 *
      *  Recognised schedule codes:                                     *
      *    '00' - immediate (100% from day one)                         *
      *    'C3' - 3-year cliff   (0/0/100)                              *
      *    'G6' - 6-year graded  (0/20/40/60/80/100)                    *
      *    'G2' - 2-to-6 graded  (0/20/40/60/80/100)                    *
      *                                                                 *
      *  Years of service measured in completed plan years from         *
      *  date of hire.  Pre-break-in-service rules ignored here -       *
      *  see RULES.md for break-in-service handling.                    *
      ******************************************************************
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-YOS                   PIC 9(02).

       COPY RETCODE.

       LINKAGE SECTION.
       01  LK-SCHEDULE              PIC X(02).
       01  LK-DOH                   PIC 9(08).
       01  LK-AS-OF                 PIC 9(08).
       01  LK-VESTED-PCT            PIC S9(03)V9(04) COMP-3.

       PROCEDURE DIVISION USING LK-SCHEDULE LK-DOH LK-AS-OF
                                LK-VESTED-PCT.
       0000-MAIN.
           COMPUTE WS-YOS =
               (LK-AS-OF - LK-DOH) / 10000.
           EVALUATE LK-SCHEDULE
               WHEN '00'
                   MOVE 1.0000 TO LK-VESTED-PCT
               WHEN 'C3'
                   IF WS-YOS >= 3
                       MOVE 1.0000 TO LK-VESTED-PCT
                   ELSE
                       MOVE 0.0000 TO LK-VESTED-PCT
                   END-IF
               WHEN 'G6'
                   EVALUATE WS-YOS
                       WHEN 0       MOVE 0.0000 TO LK-VESTED-PCT
                       WHEN 1       MOVE 0.2000 TO LK-VESTED-PCT
                       WHEN 2       MOVE 0.4000 TO LK-VESTED-PCT
                       WHEN 3       MOVE 0.6000 TO LK-VESTED-PCT
                       WHEN 4       MOVE 0.8000 TO LK-VESTED-PCT
                       WHEN OTHER   MOVE 1.0000 TO LK-VESTED-PCT
                   END-EVALUATE
               WHEN 'G2'
                   EVALUATE WS-YOS
                       WHEN 0 THRU 1   MOVE 0.0000 TO LK-VESTED-PCT
                       WHEN 2          MOVE 0.2000 TO LK-VESTED-PCT
                       WHEN 3          MOVE 0.4000 TO LK-VESTED-PCT
                       WHEN 4          MOVE 0.6000 TO LK-VESTED-PCT
                       WHEN 5          MOVE 0.8000 TO LK-VESTED-PCT
                       WHEN OTHER      MOVE 1.0000 TO LK-VESTED-PCT
                   END-EVALUATE
               WHEN OTHER
                   MOVE RC-VEST-BAD-SCHEDULE TO RC-CODE
                   MOVE 0.0000 TO LK-VESTED-PCT
           END-EVALUATE.
           GOBACK.
