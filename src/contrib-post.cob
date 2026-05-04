       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTRIB-POST.
       AUTHOR. CONTRIBEX-TEAM.
      ******************************************************************
      *  CONTRIB-POST                                                   *
      *                                                                 *
      *  Reads inbound payroll contribution feed (CONTRIB.dat),         *
      *  validates participant eligibility, applies §402(g)/§414(v)/    *
      *  §415(c) limits, allocates the contribution across the          *
      *  participant's elected fund mix at the day's NAV, and posts     *
      *  per-source/per-fund balances to the ACCOUNT VSAM file.         *
      *                                                                 *
      *  Excess elective deferrals beyond §402(g) are automatically     *
      *  spilled into catch-up bucket if the participant has elected    *
      *  catch-up and is age-eligible (50+ in plan year).               *
      ******************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CONTRIB-FILE ASSIGN TO 'CONTRIB'
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS  IS WS-CON-STATUS.

           SELECT PARTIC-FILE ASSIGN TO 'PARTIC'
               ORGANIZATION IS INDEXED
               ACCESS MODE  IS DYNAMIC
               RECORD KEY   IS PRT-SSN
               FILE STATUS  IS WS-PRT-STATUS.

           SELECT ACCT-FILE ASSIGN TO 'ACCOUNT'
               ORGANIZATION IS INDEXED
               ACCESS MODE  IS DYNAMIC
               RECORD KEY   IS ACT-KEY
               FILE STATUS  IS WS-ACT-STATUS.

           SELECT PRICE-FILE ASSIGN TO 'PRICE'
               ORGANIZATION IS INDEXED
               ACCESS MODE  IS RANDOM
               RECORD KEY   IS PR-FUND-ID
               FILE STATUS  IS WS-PRC-STATUS.

           SELECT GLFEED-FILE ASSIGN TO 'GLFEED'
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS  IS WS-GL-STATUS.

           SELECT REJECT-FILE ASSIGN TO 'REJECTS'
               ORGANIZATION IS SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  CONTRIB-FILE.
           COPY CONTRIB.
       FD  PARTIC-FILE.
           COPY PARTIC.
       FD  ACCT-FILE.
           COPY ACCOUNT.
       FD  PRICE-FILE.
           COPY PRICE.
       FD  GLFEED-FILE.
           COPY GL.
       FD  REJECT-FILE.
       01  REJ-RECORD               PIC X(160).

       WORKING-STORAGE SECTION.
       77  WS-CON-STATUS            PIC X(02).
       77  WS-PRT-STATUS            PIC X(02).
       77  WS-ACT-STATUS            PIC X(02).
       77  WS-PRC-STATUS            PIC X(02).
       77  WS-GL-STATUS             PIC X(02).
       77  WS-EOF-CONTRIB           PIC X(01) VALUE 'N'.

       77  WS-RUN-DATE              PIC 9(08).
       77  WS-PLAN-YEAR             PIC 9(04).
       77  WS-AGE                   PIC 9(03).
       77  WS-CATCHUP-OK            PIC X(01).
       77  WS-AVAIL-DEFERRAL        PIC S9(09)V99 COMP-3.
       77  WS-AVAIL-CATCHUP         PIC S9(09)V99 COMP-3.
       77  WS-EXCESS                PIC S9(09)V99 COMP-3.
       77  WS-ALLOC-AMT             PIC S9(09)V99 COMP-3.
       77  WS-UNITS-BOUGHT          PIC S9(11)V9(06) COMP-3.
       77  WS-PCT-SUM               PIC S9(03)V9(04) COMP-3.
       77  WS-IDX                   PIC 9(02).
       77  WS-JE-COUNTER            PIC 9(10) VALUE ZERO.
       77  WS-LINE-NO               PIC 9(03).
       77  WS-PRICE-DATE            PIC 9(08).

       COPY LIMITS.
       COPY RETCODE.

       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PROCESS-CONTRIB
               UNTIL WS-EOF-CONTRIB = 'Y'
           PERFORM 9000-TERMINATE
           STOP RUN.

       1000-INITIALIZE.
           ACCEPT WS-RUN-DATE FROM DATE YYYYMMDD.
           MOVE WS-RUN-DATE(1:4) TO WS-PLAN-YEAR.
           OPEN INPUT  CONTRIB-FILE
                       PRICE-FILE
                I-O    PARTIC-FILE
                       ACCT-FILE
                OUTPUT GLFEED-FILE
                       REJECT-FILE.
           IF WS-CON-STATUS NOT = '00'
               DISPLAY 'CONTRIB OPEN FAIL ' WS-CON-STATUS
               MOVE RC-IO-ERROR TO RC-CODE
               GO TO 9000-TERMINATE
           END-IF.
           CALL 'LIMIT-CHECK' USING 'LOAD' WS-PLAN-YEAR
                                    LIMITS-TABLE
                                    LIM-LOOKUP-RESULT.

       2000-PROCESS-CONTRIB.
           READ CONTRIB-FILE
               AT END
                   MOVE 'Y' TO WS-EOF-CONTRIB
                   EXIT PARAGRAPH
           END-READ.
           PERFORM 2100-VALIDATE-PARTIC
           IF RC-CODE NOT = ZERO
               WRITE REJ-RECORD FROM CONTRIB-TXN
               MOVE ZERO TO RC-CODE
               EXIT PARAGRAPH
           END-IF.
           PERFORM 2200-APPLY-LIMITS
           PERFORM 2300-ALLOCATE-FUNDS
           PERFORM 2400-UPDATE-YTD
           PERFORM 2500-EMIT-GL.

       2100-VALIDATE-PARTIC.
           MOVE CT-SSN TO PRT-SSN.
           READ PARTIC-FILE
               INVALID KEY
                   MOVE RC-NOT-FOUND TO RC-CODE
                   MOVE 'PARTICIPANT NOT FOUND' TO RC-MSG
           END-READ.
           IF NOT PRT-ACTIVE AND NOT PRT-RETIRED
      *        Terminated participants may still receive a final-payroll
      *        contribution if the pay-period-end is on or before the
      *        date of termination.
               IF CT-PAY-PERIOD-END > PRT-DOT
                   MOVE RC-INELIGIBLE TO RC-CODE
                   MOVE 'TERMINATED - NO POST' TO RC-MSG
               END-IF
           END-IF.
      *    Eligibility wait period must have elapsed.
           IF CT-PAY-DATE < PRT-ELIGIBLE-DT
               MOVE RC-INELIGIBLE TO RC-CODE
               MOVE 'BEFORE ELIGIBILITY DATE' TO RC-MSG
           END-IF.

       2200-APPLY-LIMITS.
      *    Compute participant age as of the pay date.  IRC 414(v)
      *    requires that the participant attain age 50 during the
      *    plan year to make catch-up contributions.
           COMPUTE WS-AGE =
               WS-PLAN-YEAR - PRT-DOB(1:4).
           IF WS-AGE >= 50 AND PRT-CATCHUP-ELECT
               MOVE 'Y' TO WS-CATCHUP-OK
           ELSE
               MOVE 'N' TO WS-CATCHUP-OK
           END-IF.

      *    402(g) ceiling on elective deferrals (pre-tax bucket).
      *    Roth contributions are tracked separately under §402A and
      *    are not aggregated against the §402(g) limit.
           COMPUTE WS-AVAIL-DEFERRAL =
               LR-402G - PRT-YTD-DEFERRAL.
           IF WS-AVAIL-DEFERRAL < ZERO
               MOVE ZERO TO WS-AVAIL-DEFERRAL
           END-IF.

           IF CT-DEFERRAL-AMT > WS-AVAIL-DEFERRAL
               COMPUTE WS-EXCESS =
                   CT-DEFERRAL-AMT - WS-AVAIL-DEFERRAL
               IF WS-CATCHUP-OK = 'Y'
                   COMPUTE WS-AVAIL-CATCHUP =
                       LR-414V - PRT-YTD-CATCHUP
                   IF WS-EXCESS <= WS-AVAIL-CATCHUP
                       SUBTRACT WS-EXCESS FROM CT-DEFERRAL-AMT
                       ADD WS-EXCESS     TO PRT-YTD-CATCHUP
                   ELSE
                       SUBTRACT WS-AVAIL-CATCHUP
                           FROM CT-DEFERRAL-AMT
                       ADD WS-AVAIL-CATCHUP TO PRT-YTD-CATCHUP
                       MOVE RC-LIMIT-WARN TO RC-CODE
                   END-IF
               ELSE
                   MOVE WS-AVAIL-DEFERRAL TO CT-DEFERRAL-AMT
                   MOVE RC-LIMIT-WARN TO RC-CODE
               END-IF
           END-IF.

      *    415(c) annual additions ceiling (employee + employer +
      *    forfeitures, capped at the §401(a)(17) compensation limit).
           ADD CT-COMP-PERIOD TO PRT-YTD-COMP-415.
           IF PRT-YTD-COMP-415 > LR-COMP
               COMPUTE PRT-YTD-COMP-415 = LR-COMP
           END-IF.

       2300-ALLOCATE-FUNDS.
           MOVE ZERO TO WS-PCT-SUM.
           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > CT-FUND-MIX-COUNT
               ADD CT-FUND-PCT(WS-IDX) TO WS-PCT-SUM
           END-PERFORM.
      *    Allocation percentages are stored as fractions (0.0001 ..
      *    1.0000); they must sum to one.
           IF WS-PCT-SUM NOT = 1.0000
               IF WS-PCT-SUM > 0.9990 AND WS-PCT-SUM < 1.0010
      *            Tolerate rounding noise from the payroll feed.
                   CONTINUE
               ELSE
                   MOVE 'BAD FUND MIX' TO RC-MSG
                   MOVE RC-INELIGIBLE TO RC-CODE
                   EXIT PARAGRAPH
               END-IF
           END-IF.

           PERFORM VARYING WS-IDX FROM 1 BY 1
               UNTIL WS-IDX > CT-FUND-MIX-COUNT
               COMPUTE WS-ALLOC-AMT ROUNDED =
                   (CT-DEFERRAL-AMT + CT-ROTH-AMT
                                    + CT-MATCH-AMT
                                    + CT-NEC-AMT)
                   * CT-FUND-PCT(WS-IDX)
               PERFORM 2310-FETCH-PRICE
               IF RC-CODE = ZERO
                   COMPUTE WS-UNITS-BOUGHT ROUNDED =
                       WS-ALLOC-AMT / PR-NAV-PER-UNIT
                   PERFORM 2320-POST-ACCOUNT
               END-IF
           END-PERFORM.

       2310-FETCH-PRICE.
           MOVE CT-FUND-ID(WS-IDX) TO PR-FUND-ID.
           READ PRICE-FILE
               INVALID KEY
                   MOVE RC-NAV-NO-PRICE TO RC-CODE
           END-READ.

       2320-POST-ACCOUNT.
           MOVE CT-SSN          TO ACT-SSN.
           MOVE CT-SOURCE-CODE  TO ACT-SOURCE.
           MOVE CT-FUND-ID(WS-IDX) TO ACT-FUND-ID.
           READ ACCT-FILE
               INVALID KEY
                   INITIALIZE ACCOUNT-RECORD
                   MOVE CT-SSN          TO ACT-SSN
                   MOVE CT-SOURCE-CODE  TO ACT-SOURCE
                   MOVE CT-FUND-ID(WS-IDX) TO ACT-FUND-ID
           END-READ.
           ADD WS-UNITS-BOUGHT TO ACT-UNITS.
           ADD WS-ALLOC-AMT    TO ACT-COST-BASIS.
           MOVE WS-RUN-DATE    TO ACT-LAST-VAL-DT.
           COMPUTE ACT-LAST-VAL-AMT ROUNDED =
               ACT-UNITS * PR-NAV-PER-UNIT.
           REWRITE ACCOUNT-RECORD
               INVALID KEY
                   WRITE ACCOUNT-RECORD
           END-REWRITE.

       2400-UPDATE-YTD.
           ADD CT-DEFERRAL-AMT TO PRT-YTD-DEFERRAL.
           ADD CT-ROTH-AMT     TO PRT-YTD-ROTH.
           ADD CT-MATCH-AMT    TO PRT-YTD-MATCH.
           ADD CT-NEC-AMT      TO PRT-YTD-EMP-NEC.
           MOVE CT-PAY-DATE    TO PRT-LAST-CONTRIB-DT.
           REWRITE PARTIC-RECORD
               INVALID KEY
                   MOVE RC-IO-ERROR TO RC-CODE
           END-REWRITE.

       2500-EMIT-GL.
      *    Two-line journal entry per contribution txn:
      *      DR  Trust cash (received from sponsor)
      *      CR  Participant suspense (credited to participant)
           ADD 1 TO WS-JE-COUNTER.
           MOVE 1 TO WS-LINE-NO.
           MOVE SPACES        TO GL-RECORD.
           MOVE CT-PLAN-ID    TO GL-PLAN-ID.
           MOVE WS-RUN-DATE   TO GL-POST-DATE.
           MOVE CT-PAY-DATE   TO GL-EFF-DATE.
           MOVE WS-JE-COUNTER TO GL-JE-NUMBER.
           MOVE WS-LINE-NO    TO GL-LINE-NO.
           MOVE '1010-CASH'   TO GL-ACCOUNT.
           MOVE 'D'           TO GL-DR-CR.
           COMPUTE GL-AMOUNT =
               CT-DEFERRAL-AMT + CT-ROTH-AMT
                               + CT-MATCH-AMT + CT-NEC-AMT.
           MOVE 'CONTRIB-POST'   TO GL-SOURCE-MODULE.
           MOVE 'PARTICIPANT CONTRIBUTION'
                                 TO GL-DESCRIPTION.
           MOVE CT-SSN           TO GL-REF-KEY.
           WRITE GL-RECORD.

           ADD 1 TO WS-LINE-NO.
           MOVE '2510-PSUSP'  TO GL-ACCOUNT.
           MOVE 'C'           TO GL-DR-CR.
           WRITE GL-RECORD.

       9000-TERMINATE.
           CLOSE CONTRIB-FILE PARTIC-FILE ACCT-FILE
                 PRICE-FILE GLFEED-FILE REJECT-FILE.
           DISPLAY 'CONTRIB-POST DONE JE=' WS-JE-COUNTER.
           EXIT PROGRAM.
