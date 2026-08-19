**FREE
Ctl-Opt Option(*SrcStmt:*NoDebugIo) DftActGrp(*No) ActGrp(*Caller) BndDir('BNDDIR1');

Dcl-F LOGINDSPF WorkStn IndDs(Info) Sfile(MSGSFL:MsgSflRrn);

// Indicator Data Structure
Dcl-Ds Info;
   Exit          Ind Pos(03);
   Refresh       Ind Pos(05);
   Process       Ind Pos(06);
   Cancel        Ind Pos(12);
   In31          Ind Pos(31); // Sender ACCTNO RI/PC
   In32          Ind Pos(32); // TrnAmount RI/PC
   In33          Ind Pos(33); // Receiver TOACCT RI/PC
   In38          Ind Pos(38); // TrnAmount PC only
   In87          Ind Pos(87); // ACCTNO Protect
   In88          Ind Pos(88); // TOACCT Visible
   In89          Ind Pos(89); // TOACCT Protect
   In90          Ind Pos(90); // TrnAmount/REF Visible
   In91          Ind Pos(91); // Insufficient funds msg
   MsgSflClr     Ind Pos(98);
   MsgSflEnd     Ind Pos(99);
End-Ds;

// Parameters
Dcl-Pi BOFTRN;
   pUserId  Char(8);
   pTrnMode Char(3); // 'DEP', 'WIT', 'FND', 'TRF'
End-Pi;

Exec Sql Set Option Commit = *Chg, DatFmt = *ISO, TimFmt = *ISO;


// Data Structures
/COPY TRY2,PRCBOF
/COPY TRY2,PRCADM

Dcl-Ds AccDet Likeds(BofAccDetail_t);
Dcl-Ds CusDet Likeds(BofCusDetail_t);
Dcl-Ds SdrAccDet Likeds(BofAccDetail_t);
Dcl-Ds SdrCusDet Likeds(BofCusDetail_t);
Dcl-Ds RcvAccDet Likeds(BofAccDetail_t);
Dcl-Ds RcvCusDet Likeds(BofCusDetail_t);

// Variables
Dcl-S ValidAcc      Ind;
Dcl-S ValidToAcc    Ind;
Dcl-S TrnAmount     Packed(15:2);
Dcl-S IsValid       Ind;
Dcl-S SavedAcctNo   Char(8);   // Preserve ACCTNO across screens
Dcl-S SavedToAcctNo Char(8);   // Preserve TTOACCT across screens
Dcl-S NewTrnId      Char(8);   // 8-char DB key stored in TRANPF
Dcl-S NewTrnIdDsp   Char(14);  // 14-char display version shown on screen
Dcl-S TrnSeq        Char(1) Inz('1');
Dcl-S TTRNREF       Char(20);  // Reference number
Dcl-S CurBal        Packed(15:2);
Dcl-S WorkEmpId     Char(8);
Dcl-S WorkUserName  Char(20);
Dcl-S TrnTS         Timestamp;
Dcl-S TrnDate       Date;
Dcl-S TrnTime       Time;

Dcl-S MsgSflRrn  Int(10);
Dcl-S MsgPending Ind Inz(*Off);
Dcl-S PgmName    Char(10) Inz('BOFTRN');
Dcl-S MsgKeyOut  Char(4);
Dcl-S ApiRmvKey  Char(4)  Inz(*Blanks);
Dcl-S ApiRmvType Char(10) Inz('*ALL      ');
Dcl-Ds ErrCode;
   BytesProv  Int(10) Inz(16);
   BytesAvail Int(10) Inz(0);
   ExceptionId Char(7);
   Reserved    Char(1);
End-Ds;

Dcl-Pr QMHSNDPM ExtPgm('QMHSNDPM');
   pm_MsgId        Char(7)   Const;
   pm_MsgFile      Char(20)  Const;
   pm_MsgData      Char(256) Const Options(*VarSize);
   pm_MsgDataLen   Int(10)   Const;
   pm_MsgType      Char(10)  Const;
   pm_CallStkEnt   Char(10)  Const;
   pm_CallStkCnt   Int(10)   Const;
   pm_MsgKey       Char(4);
   pm_ErrDs        Char(1)   Options(*VarSize);
End-Pr;

Dcl-Pr QMHRMVPM ExtPgm('QMHRMVPM');
   rm_PgmQ        Char(10) Const;
   rm_CallStkCnt  Int(10)  Const;
   rm_MsgKey      Char(4)  Const;
   rm_MsgRmvTyp   Char(10) Const;
   rm_ErrDs       Char(1)  Options(*VarSize);
End-Pr;

// Subprocedure prototypes
Dcl-Pr Init;
End-Pr;
Dcl-Pr LoadAcct;
End-Pr;
Dcl-Pr ValidateTrn;
End-Pr;
Dcl-Pr ProcessTrn;
End-Pr;
Dcl-Pr GenerateTrnId;
End-Pr;
Dcl-Pr ClearScreenPostTrn;
End-Pr;
Dcl-Pr SendMsg;
   MsgId Char(7) Const;
End-Pr;
Dcl-Pr ShowMsgSfl;
End-Pr;
Dcl-Pr ClearMsgs;
End-Pr;

// =========================================================
// Main Routine
// =========================================================
Init();

Dow Not Exit;
   GetDateTime(DDATE: DTIME);
   ShowMsgSfl();
   Write COMFTR;
   If pTrnMode = 'FND' Or pTrnMode = 'TRF';
      Exfmt FUNDTFR;
   Else;
      Exfmt CASHCOMN;
   EndIf;
   ClearMsgs();

   If Exit;
      // Write cancelled transaction if account was loaded and amount entered
      If SavedAcctNo <> *Blanks And TTRNAMT <> *Blanks;
         If TACCTNO = *Blanks;
            TACCTNO = SavedAcctNo;
         EndIf;
         Monitor;
            TrnAmount = %Dec(TTRNAMT:15:2);
         On-Error;
            TrnAmount = 0;
         EndMon;
         If TrnAmount > 0;
            If pTrnMode = 'FND' Or pTrnMode = 'TRF';
               CurBal = SdrAccDet.Balance;
            Else;
               CurBal = AccDet.Balance;
            EndIf;
            Exec Sql INSERT INTO TRANPF
                     (TRNID, ACCTNO, TRNTYP, TRNAMT, TRNDATE, TRNTIME, EMPID, TRNREF,
                     TRNSTS, AVLBAL)
                     VALUES(:NewTrnId, :TACCTNO, :pTrnMode, :TrnAmount, :TrnDate,
                     :TrnTime, :WorkEmpId, :TTRNREF, 'C', :CurBal);
            Exec Sql COMMIT;
            WriteAudit(%Subst(pUserId:1:8): pTrnMode: TACCTNO:
                       %Char(TrnAmount): %Char(CurBal): 'C');
         EndIf;
      EndIf;
      Leave;
   EndIf;

   If Refresh;
      Init();
      Iter;
   EndIf;

   // Pressed Enter - sequential validation
   If pTrnMode = 'FND' Or pTrnMode = 'TRF';
      // Step 1: Validate sender & receiver accounts
      If Not ValidAcc Or Not ValidToAcc;
         LoadAcct();
      EndIf;
      // Step 2: If both accounts valid, check amount
      If ValidAcc And ValidToAcc;
         If TTRNAMT = *Blanks;
            SendMsg('ADM0005');
            In32 = *On;
            In38 = *On;
         Else;
            If TACCTNO = *Blanks And SavedAcctNo <> *Blanks;
               TACCTNO = SavedAcctNo;
            EndIf;
            If TTOACCT = *Blanks And SavedToAcctNo <> *Blanks;
               TTOACCT = SavedToAcctNo;
            EndIf;
            ValidateTrn();
            If IsValid;
               WTRNTYP = 'Fund Transfer';
               WSDRACC = TACCTNO;
               WSDRNAM = TSFRCUSNAM;
               WRCVACC = TTOACCT;
               WRCVNAM = TRCVCUSNAM;
               WTRNAMT = TTRNAMT;

               Exfmt TRFCONF;

               If Not Cancel;
                  ProcessTrn();
                  If IsValid;
                     ClearScreenPostTrn();
                  EndIf;
               EndIf;
               Cancel = *Off;
            EndIf;
         EndIf;
      EndIf;
   Else;
      // DEP / WIT: Step 1 - Validate account
      If Not ValidAcc;
         LoadAcct();
      EndIf;
      // Step 2: If account valid, check amount
      If ValidAcc;
         If TTRNAMT = *Blanks;
            SendMsg('ADM0005');
            In32 = *On;
            In38 = *On;
         Else;
            If TACCTNO = *Blanks And SavedAcctNo <> *Blanks;
               TACCTNO = SavedAcctNo;
            EndIf;
            ValidateTrn();
            If IsValid;
               If pTrnMode = 'DEP';
                  WTRNTYP = 'DEPOSIT';
               ElseIf pTrnMode = 'WIT';
                  WTRNTYP = 'WITHDRAWAL';
               EndIf;
               WACCTNO = TACCTNO;
               WCUSNAM = TCUSNAM;
               WTRNAMT = TTRNAMT;

               Exfmt TRNCONF;

               If Not Cancel;
                  ProcessTrn();
                  If IsValid;
                     ClearScreenPostTrn();
                  EndIf;
               EndIf;
               Cancel = *Off;
            EndIf;
         EndIf;
      EndIf;
   EndIf;
EndDo;

*InLR = *On;
Return;

// =========================================================
// Init - Setup screen defaults
// =========================================================
Dcl-Proc Init;
   DCOMFTR = 'F3=Exit   F5=Refresh';
   If pTrnMode = 'FND' Or pTrnMode = 'TRF';
      Clear FUNDTFR;
   Else;
      Clear CASHCOMN;
   EndIf;

   GetDateTime(DDATE: DTIME);
   DUSERID = pUserId;

   GetAdminHeader(pUserId: DUSERID: DEMP);
   DTITLE = '   Cashier Management';
   If DEMP <> *Blanks;
      WorkEmpId = DEMP;
   Else;
      WorkEmpId = pUserId;
      DEMP = 'CASHIER';
   EndIf;

   Select;
      When pTrnMode = 'DEP';
         DSUBTITLE = '   DEPOSIT TRANSACTION';
         In88 = *Off;
         In89 = *On;
      When pTrnMode = 'WIT';
         // DTITLE = '     BANKING MANAGEMENT SYSTEM';
         DSUBTITLE = ' WITHDRAWAL TRANSACTION';
         In88 = *Off;
         In89 = *Off;
      When pTrnMode = 'FND' Or pTrnMode = 'TRF';
         // DTITLE = '     BANKING MANAGEMENT SYSTEM';
         DSUBTITLE = 'FUND TRANSFER TRANSACTION';
         In88 = *Off;
         In89 = *Off;
   EndSl;

   In87 = *Off; // Unprotect ACCTNO
   In90 = *Off; // Hide amounts until account loaded
   In91 = *Off; // Hide insufficient funds message
   ValidAcc   = *Off;
   ValidToAcc = *Off;
   In31 = *Off;
   In32 = *Off;
   In33 = *Off;
   In38 = *Off;

   TRNID  = *Blanks;
   TRNREF = *Blanks;
End-Proc;

// =========================================================
// LoadAcct - Load account details on Enter
// =========================================================
Dcl-Proc LoadAcct;
   If pTrnMode = 'FND' Or pTrnMode = 'TRF';
      In31 = *Off;
      In32 = *Off;
      In33 = *Off;
      In91 = *Off;

      // 1. Sender Account (TACCTNO) Validation
      If TACCTNO = *Blanks;
         SendMsg('ADM0005');
         In31 = *On;
         ValidAcc = *Off;
         Return;
      EndIf;

      ValidAcc = BofGetAccount(TACCTNO: SdrAccDet);
      If ValidAcc;
         TSFRACCTYP = SdrAccDet.AccTyp;
         TSFRACCSTS = SdrAccDet.ActSts;
         TSFRACCBAL = %Char(SdrAccDet.Balance);
         If BofGetCustDetail(SdrAccDet.CustId: SdrCusDet);
            TSFRCUSID  = SdrCusDet.CustId;
            TSFRCUSNAM = SdrCusDet.CusName;
         EndIf;

         If SdrAccDet.ActSts <> 'A';
            SendMsg('BOF0001');
            In31 = *On;
            ValidAcc = *Off;
            SavedAcctNo = *Blanks;
            Return;
         Else;
            SavedAcctNo = TACCTNO;
         EndIf;
      Else;
         SendMsg('BOF0002');
         TSFRCUSNAM = *Blanks;
         TSFRCUSID  = *Blanks;
         TSFRACCSTS = *Blanks;
         TSFRACCBAL = *Blanks;
         TSFRACCTYP = *Blanks;
         In31 = *On;
         Return;
      EndIf;

      // 2. Receiver Account (TTOACCT) Validation
      If TTOACCT = *Blanks;
         SendMsg('ADM0005');
         In33 = *On;
         ValidToAcc = *Off;
         Return;
      EndIf;

      ValidToAcc = BofGetAccount(TTOACCT: RcvAccDet);
      If ValidToAcc;
         TRCVACCTYP = RcvAccDet.AccTyp;
         TRCVACCSTS = RcvAccDet.ActSts;
         TRCVACCBAL = %Char(RcvAccDet.Balance);
         If BofGetCustDetail(RcvAccDet.CustId: RcvCusDet);
            TRCVCUSID  = RcvCusDet.CustId;
            TRCVCUSNAM = RcvCusDet.CusName;
         EndIf;

         If RcvAccDet.ActSts <> 'A';
            SendMsg('BOF0001');
            In33 = *On;
            ValidToAcc = *Off;
            SavedToAcctNo = *Blanks;
            Return;
         Else;
            SavedToAcctNo = TTOACCT;
         EndIf;
      Else;
         SendMsg('BOF0002');
         TRCVCUSNAM = *Blanks;
         TRCVCUSID  = *Blanks;
         TRCVACCSTS = *Blanks;
         TRCVACCBAL = *Blanks;
         TRCVACCTYP = *Blanks;
         In33 = *On;
         Return;
      EndIf;

      // 3. Match Validation
      If TACCTNO = TTOACCT;
         SendMsg('ADM0015');
         In33 = *On;
         ValidAcc = *Off;
         ValidToAcc = *Off;
         Return;
      EndIf;

      If ValidAcc And ValidToAcc;
         In90 = *On;
         In38 = *On;  // Move cursor to Amount field
      EndIf;
      Return;
   EndIf;

   // Deposit / Withdrawal Account Loading
   If TACCTNO = *Blanks;
      SendMsg('ADM0005');
      In31 = *On;
      ValidAcc = *Off;
      In90 = *Off;
      Return;
   EndIf;

   ValidAcc = BofGetAccount(TACCTNO: AccDet);
   If ValidAcc;
      TACCTYP = AccDet.AccTyp;
      TACCSTS = AccDet.ActSts;
      TACCBAL = %Char(AccDet.Balance);
      TACCNO  = AccDet.AcctNo;

      If BofGetCustDetail(AccDet.CustId: CusDet);
         TCUSID  = CusDet.CustId;
         TCUSNAM = CusDet.CusName;
         TCPHONE = CusDet.CusPhn;
         TCEMAIL = CusDet.CusEmail;
         TCADDR  = CusDet.CusAddr;
      EndIf;

      If AccDet.ActSts <> 'A';
         SendMsg('BOF0001');
         In31 = *On;
         ValidAcc = *Off;
         In90 = *Off;
         SavedAcctNo = *Blanks;
      Else;
         SavedAcctNo = TACCTNO;
         In90 = *On;
         In31 = *Off;
         In38 = *On;  // Move cursor to Amount field
      EndIf;
   Else;
      SendMsg('BOF0002');
      TACCNO  = *Blanks;
      TCUSNAM = *Blanks;
      TCUSID  = *Blanks;
      TCPHONE = *Blanks;
      TCEMAIL = *Blanks;
      TCADDR  = *Blanks;
      TACCSTS = *Blanks;
      TACCBAL = *Blanks;
      TACCTYP = *Blanks;
      In31 = *On;
      In90 = *Off;
   EndIf;
End-Proc;

// =========================================================
// ValidateTrn - Validate fields before processing
// =========================================================
Dcl-Proc ValidateTrn;
   IsValid = *On;
   In31 = *Off;
   In32 = *Off;
   In33 = *Off;
   In38 = *Off;  // Clear cursor-to-amount indicator
   In91 = *Off;

   Select;
      // Sender Account Validation (All modes)
      When Not ValidAcc;
         SendMsg('BOF0004');
         In31 = *On;
         IsValid = *Off;

      // Receiver Account Validation (Fund Transfer only)
      When (pTrnMode = 'FND' Or pTrnMode = 'TRF') And Not ValidToAcc;
         SendMsg('BOF0004');
         In33 = *On;
         IsValid = *Off;

      // Sender and Receiver cannot be same (Fund Transfer only)
      When (pTrnMode = 'FND' Or pTrnMode = 'TRF') And TACCTNO = TTOACCT;
         SendMsg('BOF0007');
         In33 = *On;
         IsValid = *Off;

      // Amount Validation (All modes)
      When TTRNAMT = *Blanks;
         SendMsg('ADM0005');
         In32 = *On;
         In38 = *On;
         IsValid = *Off;

      Other;
         // Value-based Amount Validation
         Monitor;
            TrnAmount = %Dec(TTRNAMT:15:2);
         On-Error;
            // Non-numeric characters entered in amount field
            SendMsg('BOF0005');
            In32 = *On;
            In38 = *On;
            IsValid = *Off;
         EndMon;

         If IsValid;
            Select;
               When TrnAmount <= 0;
                  SendMsg('BOF0006');
                  In32 = *On;
                  In38 = *On;
                  IsValid = *Off;

               // Balance Validation (Withdrawal)
               When pTrnMode = 'WIT' And TrnAmount > AccDet.Balance;
                  SendMsg('BOF0007');
                  In32 = *On;
                  In38 = *On;
                  In91 = *On;
                  IsValid = *Off;
                  WriteAudit(%Subst(pUserId:1:8): 'WITHDRAWAL': TACCTNO:
                             %Char(TrnAmount): 'Insufficient Funds': 'F');

               // Balance Validation (Fund Transfer)
               When (pTrnMode = 'FND' Or pTrnMode = 'TRF') And TrnAmount > SdrAccDet.Balance;
                  SendMsg('BOF0007');
                  In32 = *On;
                  In38 = *On;
                  In91 = *On;
                  IsValid = *Off;
                  WriteAudit(%Subst(pUserId:1:8): 'TRANSFER': TACCTNO:
                             %Char(TrnAmount): 'Insufficient Funds': 'F');
            EndSl;
         EndIf;
   EndSl;
End-Proc;

// =========================================================
// ProcessTrn - Update balance and write transaction record
// =========================================================
Dcl-Proc ProcessTrn;
   Dcl-S NewBal Packed(15:2);
   Dcl-S NewSdrBal Packed(15:2);
   Dcl-S NewRcvBal Packed(15:2);

   GenerateTrnId();

   If pTrnMode = 'FND' Or pTrnMode = 'TRF';
      NewSdrBal = SdrAccDet.Balance - TrnAmount;
      NewRcvBal = RcvAccDet.Balance + TrnAmount;

      Exec Sql UPDATE ACCPF SET BALANCE = BALANCE - :TrnAmount WHERE ACCTNO = :TACCTNO;
      If SqlCode = 0;
         Exec Sql UPDATE ACCPF SET BALANCE = BALANCE + :TrnAmount WHERE ACCTNO = :TTOACCT;
         If SqlCode = 0;
            Exec Sql INSERT INTO TRANPF
                     (TRNID, ACCTNO, TRNTYP, TRNAMT, TRNDATE, TRNTIME, EMPID, TRNREF,
                     TRNSTS, AVLBAL)
                     VALUES(:NewTrnId, :TACCTNO, 'TRANSFER', :TrnAmount, :TrnDate,
                     :TrnTime, :WorkEmpId, :TTRNREF, 'S', :NewSdrBal);

            If SqlCode = 0;
               Exec Sql COMMIT;
               WriteAudit(%Subst(pUserId:1:8): 'TRANSFER': TACCTNO:
                          %Char(TrnAmount): %Char(NewSdrBal): 'S');
               SdrAccDet.Balance = NewSdrBal;
               RcvAccDet.Balance = NewRcvBal;
               TSFRACCBAL = %Char(SdrAccDet.Balance);
               TRCVACCBAL = %Char(RcvAccDet.Balance);
            Else;
               Exec Sql ROLLBACK;
               IsValid = *Off;
               WriteAudit(%Subst(pUserId:1:8): 'TRANSFER': TACCTNO:
                          %Char(TrnAmount): 'Transfer Failed': 'F');
            EndIf;
         Else;
            Exec Sql ROLLBACK;
            IsValid = *Off;
            WriteAudit(%Subst(pUserId:1:8): 'TRANSFER': TACCTNO:
                       %Char(TrnAmount): 'Transfer Failed': 'F');
         EndIf;
      Else;
         IsValid = *Off;
         WriteAudit(%Subst(pUserId:1:8): 'TRANSFER': TACCTNO:
                    %Char(TrnAmount): 'Transfer Failed': 'F');
      EndIf;
      Return;
   EndIf;

   // Deposit / Withdrawal Processing
   Select;
      When pTrnMode = 'DEP';
         NewBal = AccDet.Balance + TrnAmount;
         Exec Sql UPDATE ACCPF SET BALANCE = BALANCE + :TrnAmount WHERE ACCTNO = :TACCTNO;
         If SqlCode = 0;
            Exec Sql INSERT INTO TRANPF
                     (TRNID, ACCTNO, TRNTYP, TRNAMT, TRNDATE, TRNTIME, EMPID, TRNREF,
                     TRNSTS, AVLBAL)
                     VALUES(:NewTrnId, :TACCTNO, 'DEPOSIT', :TrnAmount, :TrnDate,
                     :TrnTime, :WorkEmpId, :TTRNREF, 'S', :NewBal);
            If SqlCode = 0;
               Exec Sql COMMIT;
               WriteAudit(%Subst(pUserId:1:8): 'DEPOSIT': TACCTNO:
                          %Char(TrnAmount): %Char(NewBal): 'S');
               AccDet.Balance = NewBal;
               TACCBAL = %Char(AccDet.Balance);
            Else;
               Exec Sql ROLLBACK;
               IsValid = *Off;
               WriteAudit(%Subst(pUserId:1:8): 'DEPOSIT': TACCTNO:
                          %Char(TrnAmount): 'Deposit Failed': 'F');
            EndIf;
         Else;
            IsValid = *Off;
            WriteAudit(%Subst(pUserId:1:8): 'DEPOSIT': TACCTNO:
                       %Char(TrnAmount): 'Deposit Failed': 'F');
         EndIf;
      When pTrnMode = 'WIT';
         NewBal = AccDet.Balance - TrnAmount;
         Exec Sql UPDATE ACCPF SET BALANCE = BALANCE - :TrnAmount WHERE ACCTNO = :TACCTNO;
         If SqlCode = 0;
            Exec Sql INSERT INTO TRANPF
                     (TRNID, ACCTNO, TRNTYP, TRNAMT, TRNDATE, TRNTIME, EMPID, TRNREF,
                     TRNSTS, AVLBAL)
                     VALUES(:NewTrnId, :TACCTNO, 'WITHDRAWAL', :TrnAmount, :TrnDate,
                     :TrnTime, :WorkEmpId, :TTRNREF, 'S', :NewBal);
            If SqlCode = 0;
               Exec Sql COMMIT;
               WriteAudit(%Subst(pUserId:1:8): 'WITHDRAWAL': TACCTNO:
                          %Char(TrnAmount): %Char(NewBal): 'S');
               AccDet.Balance = NewBal;
               TACCBAL = %Char(AccDet.Balance);
            Else;
               Exec Sql ROLLBACK;
               IsValid = *Off;
               WriteAudit(%Subst(pUserId:1:8): 'WITHDRAWAL': TACCTNO:
                          %Char(TrnAmount): 'Withdrawal Failed': 'F');
            EndIf;
         Else;
            IsValid = *Off;
            WriteAudit(%Subst(pUserId:1:8): 'WITHDRAWAL': TACCTNO:
                       %Char(TrnAmount): 'Withdrawal Failed': 'F');
         EndIf;
   EndSl;
End-Proc;

// =========================================================
// GenerateTrnId - Create unique Transaction ID and Reference Number
// DB key  (8 char) : TRN00013
// Reference (20 char): REF + YYMMDDHHMMSS + mode(3)
// =========================================================
Dcl-Proc GenerateTrnId;
   Dcl-S NextNo   Packed(5:0) Inz(1);
   Dcl-S TrnDate6 Char(6);
   Dcl-S TrnTime6 Char(6);

   Exec Sql
      SELECT COALESCE(MAX(
               CASE
                  WHEN TRNID LIKE 'TRN%'
                  THEN DECIMAL(SUBSTR(TRNID, 4, 5), 5, 0)
                  ELSE 0
               END), 0) + 1
      INTO   :NextNo
      FROM   TRANPF;

   If SqlCode <> 0 Or NextNo <= 0;
      NextNo = 1;
   EndIf;

   Exec Sql
      SELECT 'TRN' || DIGITS(DECIMAL(:NextNo, 5, 0))
      INTO   :NewTrnId
      FROM   SYSIBM.SYSDUMMY1;

   If SqlCode <> 0 Or NewTrnId = *Blanks;
      NewTrnId = 'TRN00001';
   EndIf;

   // Compute local Date and Time (+3 hours 30 minutes offset)
   TrnTS   = %Timestamp() + %Hours(3) + %Minutes(30);
   TrnDate = %Date(TrnTS);
   TrnTime = %Time(TrnTS);

   TrnDate6 = %Char(TrnDate: *YMD0); // YYMMDD
   TrnTime6 = %Char(TrnTime: *HMS0); // HHMMSS

   TTRNREF = 'REF' + TrnDate6 + TrnTime6 + pTrnMode;
End-Proc;

// =========================================================
// SendMsg - Send a message from BANKMSGF to message subfile
// =========================================================
Dcl-Proc SendMsg;
   Dcl-Pi *N;
      MsgId Char(7) Const;
   End-Pi;
   MsgSflEnd = *On;
   QMHSNDPM(MsgId: 'BANKMSGF  *LIBL     ': ' ': 0:
            '*DIAG     ': PgmName: 0: MsgKeyOut: ErrCode);
   MsgPending = *On;
End-Proc;

// =========================================================
// ShowMsgSfl - Write the message subfile control record
// =========================================================
Dcl-Proc ShowMsgSfl;
   SflPgmQ   = PgmName;
   MsgSflEnd = MsgPending; // Only enable SFLDSP when messages exist (avoids empty-SFL error)
   Write MsgCtl;
End-Proc;

// =========================================================
// ClearMsgs - Remove all messages from the message queue
// =========================================================
Dcl-Proc ClearMsgs;
   If MsgPending = *Off;
      Return;
   EndIf;
   QMHRMVPM(PgmName: 0: ApiRmvKey: ApiRmvType: ErrCode);
   MsgSflClr = *On;
   Write MsgCtl;
   MsgSflClr = *Off;
   MsgPending = *Off;
End-Proc;

// =========================================================
// ClearScreenPostTrn - Reset screen state after transaction success
// =========================================================
Dcl-Proc ClearScreenPostTrn;
   TRNID         = NewTrnId;
   TRNREF        = TTRNREF;
   TACCTNO       = *Blanks;
   TTOACCT       = *Blanks;
   SavedAcctNo   = *Blanks;
   SavedToAcctNo = *Blanks;
   TTRNAMT       = *Blanks;

   TCUSID      = *Blanks;
   TCUSNAM     = *Blanks;
   TCPHONE     = *Blanks;
   TCEMAIL     = *Blanks;
   TCADDR      = *Blanks;
   TACCNO      = *Blanks;
   TACCSTS     = *Blanks;
   TACCTYP     = *Blanks;

   TSFRCUSID   = *Blanks;
   TSFRCUSNAM  = *Blanks;
   TSFRACCSTS  = *Blanks;
   TSFRACCTYP  = *Blanks;
   TRCVCUSID   = *Blanks;
   TRCVCUSNAM  = *Blanks;
   TRCVACCSTS  = *Blanks;
   TRCVACCTYP  = *Blanks;

   If pTrnMode = 'FND' Or pTrnMode = 'TRF';
      TSFRACCBAL = %Char(SdrAccDet.Balance);
      TRCVACCBAL = %Char(RcvAccDet.Balance);
   Else;
      TACCBAL    = %Char(AccDet.Balance);
   EndIf;

   ValidAcc    = *Off;
   ValidToAcc  = *Off;
   In87        = *Off; // Unprotect inputs for next entry
   In90        = *Off; // Hide amount fields
   In91        = *Off;
   In31        = *Off;
   In32        = *Off;
   In33        = *Off;

   SendMsg('BOF0008');
End-Proc;





