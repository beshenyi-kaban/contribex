      ******************************************************************
      *  PARTIC.CPY  -  PARTICIPANT MASTER RECORD                       *
      *  Indexed file (VSAM KSDS), key = PRT-SSN                        *
      *  Length: 256 bytes fixed                                        *
      ******************************************************************
       01  PARTIC-RECORD.
           05  PRT-SSN              PIC X(09).
           05  PRT-PLAN-ID          PIC X(06).
           05  PRT-NAME.
               10  PRT-LAST         PIC X(20).
               10  PRT-FIRST        PIC X(15).
               10  PRT-MI           PIC X(01).
           05  PRT-DOB              PIC 9(08).
      *      Date of birth, CCYYMMDD
           05  PRT-DOH              PIC 9(08).
      *      Date of hire, CCYYMMDD
           05  PRT-DOT              PIC 9(08).
      *      Date of termination, CCYYMMDD; zero if active
           05  PRT-STATUS           PIC X(01).
               88  PRT-ACTIVE       VALUE 'A'.
               88  PRT-TERMINATED   VALUE 'T'.
               88  PRT-RETIRED      VALUE 'R'.
               88  PRT-DECEASED     VALUE 'D'.
      *      Participant is eligible for catch-up if age 50+ at any
      *      point during the plan year (IRC 414(v)).
           05  PRT-ELIGIBLE-DT      PIC 9(08).
           05  PRT-COMP-ANNUAL      PIC S9(09)V99 COMP-3.
           05  PRT-DEFERRAL-PCT     PIC S9(03)V9(04) COMP-3.
           05  PRT-ROTH-PCT         PIC S9(03)V9(04) COMP-3.
           05  PRT-CATCHUP-FLAG     PIC X(01).
               88  PRT-CATCHUP-ELECT VALUE 'Y'.
           05  PRT-VEST-SCHEDULE    PIC X(02).
      *      '00' immediate, 'C3' 3-yr cliff, 'G6' 6-yr graded
           05  PRT-LAST-CONTRIB-DT  PIC 9(08).
           05  PRT-YTD-DEFERRAL     PIC S9(09)V99 COMP-3.
           05  PRT-YTD-ROTH         PIC S9(09)V99 COMP-3.
           05  PRT-YTD-CATCHUP      PIC S9(09)V99 COMP-3.
           05  PRT-YTD-MATCH        PIC S9(09)V99 COMP-3.
           05  PRT-YTD-EMP-NEC      PIC S9(09)V99 COMP-3.
           05  PRT-YTD-COMP-415     PIC S9(09)V99 COMP-3.
           05  PRT-RBD              PIC 9(08).
      *      Required Beginning Date for RMD (April 1 following year
      *      participant attains age 73 - SECURE 2.0).
           05  PRT-FILLER           PIC X(40).
