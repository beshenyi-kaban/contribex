       IDENTIFICATION DIVISION.
       PROGRAM-ID. FORFEIT.
      ******************************************************************
      *  FORFEIT                                                        *
      *                                                                 *
      *  Reallocates forfeitures arising from terminated, non-fully-    *
      *  vested participants.  Plan document specifies allocation       *
      *  in proportion to eligible compensation of remaining active     *
      *  participants for the plan year.                                *
      *                                                                 *
      *  Run quarterly (Mar/Jun/Sep/Dec); residual under $1.00 carries  *
      *  forward to the next quarter.                                   *
      ******************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PARTIC-FILE ASSIGN TO 'PARTIC'
               ORGANIZATION IS INDEXED
               ACCESS MODE  IS SEQUENTIAL
               RECORD KEY   IS PRT-SSN.
           SELECT ACCT-FILE ASSIGN TO 'ACCOUNT'
               ORGANIZATION IS INDEXED
               ACCESS MODE  IS DYNAMIC
               RECORD KEY   IS ACT-KEY.
           SELECT FORF-FILE ASSIGN TO 'FORFPOOL'
               ORGANIZATION IS SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  PARTIC-FILE.
           COPY PARTIC.
       FD  ACCT-FILE.
           COPY ACCOUNT.
       FD  FORF-FILE.
       01  FORF-RECORD.
           05  FF-PLAN-ID           PIC X(06).
           05  FF-AS-OF             PIC 9(08).
           05  FF-POOL-AMT          PIC S9(11)V99 COMP-3.

       WORKING-STORAGE SECTION.
       77  WS-EOF-PARTIC            PIC X(01) VALUE 'N'.
       77  WS-TOTAL-COMP            PIC S9(13)V99 COMP-3 VALUE ZERO.
       77  WS-POOL                  PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-SHARE                 PIC S9(11)V99 COMP-3.
       77  WS-DISTRIB               PIC S9(11)V99 COMP-3 VALUE ZERO.
       77  WS-RESIDUAL              PIC S9(11)V99 COMP-3.
       77  WS-AS-OF                 PIC 9(08).

       PROCEDURE DIVISION.
       0000-MAIN.
           ACCEPT WS-AS-OF FROM DATE YYYYMMDD.
           OPEN INPUT FORF-FILE I-O PARTIC-FILE ACCT-FILE.
           READ FORF-FILE
               AT END
                   DISPLAY 'NO FORFEITURE POOL'
                   GO TO 9000-DONE
           END-READ.
           MOVE FF-POOL-AMT TO WS-POOL.

      *    Pass 1: total eligible compensation across active set.
           PERFORM 1000-READ-PARTIC
               UNTIL WS-EOF-PARTIC = 'Y'.

           IF WS-TOTAL-COMP <= ZERO
               DISPLAY 'NO ELIGIBLE COMP - SKIP'
               GO TO 9000-DONE
           END-IF.

      *    Pass 2: allocate pro-rata.
           MOVE 'N' TO WS-EOF-PARTIC.
           MOVE 0   TO WS-DISTRIB.
           CLOSE PARTIC-FILE.
           OPEN INPUT PARTIC-FILE.
           PERFORM 2000-ALLOCATE
               UNTIL WS-EOF-PARTIC = 'Y'.

      *    Residual rounding: anything not allocated rolls forward.
           COMPUTE WS-RESIDUAL = WS-POOL - WS-DISTRIB.
           MOVE WS-RESIDUAL TO FF-POOL-AMT.

       9000-DONE.
           CLOSE PARTIC-FILE ACCT-FILE FORF-FILE.
           STOP RUN.

       1000-READ-PARTIC.
           READ PARTIC-FILE NEXT
               AT END
                   MOVE 'Y' TO WS-EOF-PARTIC
                   EXIT PARAGRAPH
           END-READ.
           IF PRT-ACTIVE
               ADD PRT-COMP-ANNUAL TO WS-TOTAL-COMP
           END-IF.

       2000-ALLOCATE.
           READ PARTIC-FILE NEXT
               AT END
                   MOVE 'Y' TO WS-EOF-PARTIC
                   EXIT PARAGRAPH
           END-READ.
           IF NOT PRT-ACTIVE
               EXIT PARAGRAPH
           END-IF.
           COMPUTE WS-SHARE ROUNDED =
               WS-POOL * PRT-COMP-ANNUAL / WS-TOTAL-COMP.
           ADD WS-SHARE TO WS-DISTRIB.
           PERFORM 2100-CREDIT-MATCH-ACCT.

       2100-CREDIT-MATCH-ACCT.
      *    Credit forfeiture into the participant's match source,
      *    default-fund FF000 (forfeiture suspense fund).
           MOVE PRT-SSN  TO ACT-SSN.
           MOVE 'MA'     TO ACT-SOURCE.
           MOVE 'FF000'  TO ACT-FUND-ID.
           READ ACCT-FILE
               INVALID KEY
                   INITIALIZE ACCOUNT-RECORD
                   MOVE PRT-SSN TO ACT-SSN
                   MOVE 'MA'    TO ACT-SOURCE
                   MOVE 'FF000' TO ACT-FUND-ID
           END-READ.
           ADD WS-SHARE TO ACT-COST-BASIS.
           ADD WS-SHARE TO ACT-LAST-VAL-AMT.
           REWRITE ACCOUNT-RECORD
               INVALID KEY
                   WRITE ACCOUNT-RECORD
           END-REWRITE.
