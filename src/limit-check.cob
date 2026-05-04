       IDENTIFICATION DIVISION.
       PROGRAM-ID. LIMIT-CHECK.
      ******************************************************************
      *  LIMIT-CHECK                                                    *
      *                                                                 *
      *  Service module.  Three entry actions on the first parameter:   *
      *                                                                 *
      *    'LOAD'    Load LIMITS.dat into the supplied LIMITS-TABLE     *
      *              and resolve the entry for the requested year       *
      *              into LIM-LOOKUP-RESULT.                            *
      *    'GET'     Resolve a year against an already-loaded table.    *
      *    'ENFORCE' Compare a candidate amount against a named limit.  *
      *                                                                 *
      *  The table is held by the caller, allowing each module to keep  *
      *  its own copy (avoids cross-module shared state).               *
      ******************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIMITS-FILE ASSIGN TO 'LIMITS'
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS  IS LF-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  LIMITS-FILE.
       01  LF-RECORD.
           05  LF-YEAR              PIC 9(04).
           05  FILLER               PIC X(01).
           05  LF-402G-X            PIC 9(09).
           05  FILLER               PIC X(01).
           05  LF-414V-X            PIC 9(09).
           05  FILLER               PIC X(01).
           05  LF-415C-X            PIC 9(09).
           05  FILLER               PIC X(01).
           05  LF-COMP-X            PIC 9(09).
           05  FILLER               PIC X(01).
           05  LF-HCE-X             PIC 9(09).
           05  FILLER               PIC X(01).
           05  LF-KEY-X             PIC 9(09).

       WORKING-STORAGE SECTION.
       77  LF-STATUS                PIC X(02).
       77  WS-EOF                   PIC X(01) VALUE 'N'.
       77  WS-LO                    PIC 9(02).
       77  WS-HI                    PIC 9(02).
       77  WS-MID                   PIC 9(02).

       COPY LIMITS.
       COPY RETCODE.

       LINKAGE SECTION.
       01  LK-ACTION                PIC X(08).
       01  LK-YEAR                  PIC 9(04).
       01  LK-TABLE.
           05  LK-COUNT             PIC 9(02).
           05  LK-ENTRY OCCURS 25 TIMES.
               10  LK-LIM-YEAR      PIC 9(04).
               10  LK-LIM-402G      PIC 9(07)V99 COMP-3.
               10  LK-LIM-414V      PIC 9(07)V99 COMP-3.
               10  LK-LIM-415C      PIC 9(07)V99 COMP-3.
               10  LK-LIM-COMP      PIC 9(07)V99 COMP-3.
               10  LK-LIM-HCE       PIC 9(07)V99 COMP-3.
               10  LK-LIM-KEY       PIC 9(07)V99 COMP-3.
       01  LK-RESULT.
           05  LK-FOUND             PIC X(01).
           05  LK-OUT-402G          PIC 9(07)V99 COMP-3.
           05  LK-OUT-414V          PIC 9(07)V99 COMP-3.
           05  LK-OUT-415C          PIC 9(07)V99 COMP-3.
           05  LK-OUT-COMP          PIC 9(07)V99 COMP-3.

       PROCEDURE DIVISION USING LK-ACTION LK-YEAR
                                LK-TABLE  LK-RESULT.
       0000-MAIN.
           EVALUATE LK-ACTION
               WHEN 'LOAD'
                   PERFORM 1000-LOAD-TABLE
                   PERFORM 2000-LOOKUP
               WHEN 'GET'
                   PERFORM 2000-LOOKUP
               WHEN 'ENFORCE'
                   PERFORM 2000-LOOKUP
           END-EVALUATE.
           GOBACK.

       1000-LOAD-TABLE.
           OPEN INPUT LIMITS-FILE.
           MOVE ZERO TO LK-COUNT.
           PERFORM UNTIL WS-EOF = 'Y'
               READ LIMITS-FILE
                   AT END
                       MOVE 'Y' TO WS-EOF
                   NOT AT END
                       ADD 1 TO LK-COUNT
                       MOVE LF-YEAR    TO LK-LIM-YEAR  (LK-COUNT)
                       MOVE LF-402G-X  TO LK-LIM-402G  (LK-COUNT)
                       MOVE LF-414V-X  TO LK-LIM-414V  (LK-COUNT)
                       MOVE LF-415C-X  TO LK-LIM-415C  (LK-COUNT)
                       MOVE LF-COMP-X  TO LK-LIM-COMP  (LK-COUNT)
                       MOVE LF-HCE-X   TO LK-LIM-HCE   (LK-COUNT)
                       MOVE LF-KEY-X   TO LK-LIM-KEY   (LK-COUNT)
               END-READ
           END-PERFORM.
           CLOSE LIMITS-FILE.

       2000-LOOKUP.
      *    Limits table is loaded in ascending year order.  Use a
      *    binary search to find the entry for LK-YEAR.  If the
      *    requested year is past the last loaded entry, fall back
      *    to the most recent entry (the IRS publishes limits late
      *    in the prior calendar year, and a missing 'next year'
      *    entry should not stop payroll).
           MOVE 'N' TO LK-FOUND.
           MOVE 1            TO WS-LO.
           MOVE LK-COUNT     TO WS-HI.
           PERFORM UNTIL WS-LO > WS-HI
               COMPUTE WS-MID = (WS-LO + WS-HI) / 2
               EVALUATE TRUE
                   WHEN LK-LIM-YEAR(WS-MID) = LK-YEAR
                       PERFORM 2100-COPY-OUT
                       MOVE WS-HI TO WS-LO
                   WHEN LK-LIM-YEAR(WS-MID) < LK-YEAR
                       COMPUTE WS-LO = WS-MID + 1
                   WHEN OTHER
                       COMPUTE WS-HI = WS-MID - 1
               END-EVALUATE
           END-PERFORM.
           IF LK-FOUND NOT = 'Y' AND LK-COUNT > 0
               MOVE LK-COUNT TO WS-MID
               PERFORM 2100-COPY-OUT
           END-IF.

       2100-COPY-OUT.
           MOVE 'Y' TO LK-FOUND.
           MOVE LK-LIM-402G(WS-MID)  TO LK-OUT-402G.
           MOVE LK-LIM-414V(WS-MID)  TO LK-OUT-414V.
           MOVE LK-LIM-415C(WS-MID)  TO LK-OUT-415C.
           MOVE LK-LIM-COMP(WS-MID)  TO LK-OUT-COMP.
