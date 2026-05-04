      ******************************************************************
      *  GL.CPY - GENERAL LEDGER POSTING RECORD                         *
      *  Sequential output to GLFEED, consumed by trust accounting.     *
      ******************************************************************
       01  GL-RECORD.
           05  GL-PLAN-ID           PIC X(06).
           05  GL-POST-DATE         PIC 9(08).
           05  GL-EFF-DATE          PIC 9(08).
           05  GL-JE-NUMBER         PIC 9(10).
           05  GL-LINE-NO           PIC 9(03).
           05  GL-ACCOUNT           PIC X(10).
           05  GL-DR-CR             PIC X(01).
               88  GL-DEBIT         VALUE 'D'.
               88  GL-CREDIT        VALUE 'C'.
           05  GL-AMOUNT            PIC S9(11)V99 COMP-3.
           05  GL-SOURCE-MODULE     PIC X(15).
           05  GL-DESCRIPTION       PIC X(40).
           05  GL-REF-KEY           PIC X(20).
