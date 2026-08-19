**FREE
//================================================================
// Program     : BOFLON
// Description : Bank Officer - Loan Management
// Calls       : MGTSRV   (GetLoanSflData)
//               ADMINSRV (GetAdminHeader, GetDateTime, WriteAudit)
//               AUTHSRV  (SendProgramMsg, ClearProgramMsgs)
//================================================================
Ctl-Opt DftActGrp(*No) BndDir('BNDDIR1') Option(*SrcStmt:*NoDebugIO);

/COPY TRY2,PRCADM
/COPY TRY2,PRCMGT
/COPY TRY2,PRCBOF

Exec Sql Set Option Commit = *None, DatFmt = *ISO, TimFmt = *ISO;

// --- Forward declarations ---
Dcl-Pr SendProgramMsg ExtProc('SENDPROGRAMMSG');
   MsgId       Char(7) Const;
   MsgData     Varchar(256) Const;
   PgmQ        Char(10) Const;
End-Pr;
Dcl-Pr ClearProgramMsgs ExtProc('CLEARPROGRAMMSGS');
   PgmQ        Char(10) Const;
End-Pr;

Dcl-Pr LoadHeader End-Pr;
Dcl-Pr ReLoadSfl End-Pr;
Dcl-Pr ProcessOptions End-Pr;
Dcl-Pr SendMsg End-Pr;
Dcl-Pr ShowMsgSfl End-Pr;
Dcl-Pr ClearMsgs End-Pr;
Dcl-Pr DisplayLoan;
   InLonId Char(8) Const;
End-Pr;
Dcl-Pr RestoreSflOut;
   Idx Int(5) Value;
End-Pr;
Dcl-Pr EditLoan Ind;
   InLonId Char(8) Const;
End-Pr;

Dcl-Pr LoadLoanData End-Pr;
Dcl-Pr AddLoan End-Pr;
Dcl-Pr ValidateLoan Ind End-Pr;
Dcl-Pr CalcEmi Packed(10: 2);
   InAmt Packed(10: 2) Const;
   InRate Packed(5: 2) Const;
   InTenure Packed(3: 0) Const;
End-Pr;
Dcl-Pr StrToDec Packed(10: 2);
   InStr Char(15) Const;
End-Pr;


// --- File Declaration ---
Dcl-F LOGINDSPF WorkStn IndDs(Info)
                Sfile(BOF3SFL:Rrn) Sfile(IACSFL:IacRrn)
                Ignore(ADM44SFL) Ignore(ADM44CTL);

// --- Indicators DS ---
Dcl-Ds Info;
   Exit          Ind Pos(3);
   Refresh       Ind Pos(5);
   In06          Ind Pos(6);
   Cancel        Ind Pos(12);
   In30          Ind Pos(30);
   In31          Ind Pos(31);
   In32          Ind Pos(32);
   In33          Ind Pos(33);
   In34          Ind Pos(34);
   In35          Ind Pos(35);
   In36          Ind Pos(36);
   In37          Ind Pos(37);
   In38          Ind Pos(38);
   IacSflClr     Ind Pos(40);
   Col1Hi        Ind Pos(61);   // BOF3SFL LOANID   pink
   Col2Hi        Ind Pos(62);   // BOF3SFL CUSTID   pink
   Col3Hi        Ind Pos(63);   // BOF3SFL LOANTYP  pink
   Col4Hi        Ind Pos(44);   // BOF3SFL TENURE   pink
   Col5Hi        Ind Pos(45);   // BOF3SFL LOANSTS  pink
   Col6Hi        Ind Pos(46);   // BOF3SFL APPLDT   pink
   IacSflEnd     Ind Pos(41);
   IacSflDsp     Ind Pos(42);
   IacSflDspCtl  Ind Pos(43);
   Flt1Ri        Ind Pos(41);
   Flt2Ri        Ind Pos(42);
   Flt3Ri        Ind Pos(43);
   Flt4Ri        Ind Pos(44);
   Flt5Ri        Ind Pos(45);
   Flt6Ri        Ind Pos(46);
   SflClr        Ind Pos(90);
   SflEnd        Ind Pos(91);
   SflDsp        Ind Pos(92);
   SflDspCtl     Ind Pos(93);
   SflNxtChg     Ind Pos(94);
   MsgSflClr     Ind Pos(98);
   MsgSflDsp     Ind Pos(99);
   OptCursor     Ind Pos(88);
   In83          Ind Pos(83);
   In84          Ind Pos(84);
   In85          Ind Pos(85);
   In87          Ind Pos(87);
   In89          Ind Pos(89);
   OptRevImg     Ind Pos(95);
End-Ds;

// --- Global Variables ---
Dcl-S BatchCancelled Ind Inz(*Off);
Dcl-S SavedLonId Char(8);
Dcl-Ds LonArray Likeds(LoanSflData_t) Dim(9999);

Dcl-S LonCount Int(10);
Dcl-S LoopI    Int(10);
Dcl-S SearchLoop Int(10);
Dcl-S Rrn      Int(5)  Inz(0);
Dcl-S IacRrn   Int(5)  Inz(0);
Dcl-S MsgRrn   Int(5)  Inz(0);
Dcl-S OptOrder  Char(1) Dim(10);
Dcl-S OrderCnt  Int(5) Inz(0);
Dcl-S OrdIdx    Int(5) Inz(0);
Dcl-S CurOptTyp Char(1);
Dcl-S OptFound  Ind Inz(*Off);
Dcl-S OptJ      Int(5) Inz(0);

Dcl-S UserId      Char(20);
Dcl-S AdminUsrName Char(20);
Dcl-S EmpId       Char(8);
Dcl-S UserRole    Char(20);
Dcl-S Pwd         Char(20);
Dcl-S Sts         Char(1);
Dcl-S AdmMsgId    Char(7);
Dcl-S AdmMsgData  Char(256);
Dcl-S SelCount    Int(10) Inz(0);

Dcl-S Old_LF_1 Like(LF_1);
Dcl-S Old_LF_2 Like(LF_2);
Dcl-S Old_LF_3 Like(LF_3);
Dcl-S Old_LF_4 Like(LF_4);
Dcl-S Old_TF_5 Like(TF_5);
Dcl-S Old_TF_6 Like(TF_6);

Dcl-S SelOpt    Char(1) Dim(9999);
Dcl-S SelRrn    Int(5)  Dim(9999);
Dcl-S SelLonId  Char(8) Dim(9999);
Dcl-S InactIds  Char(8) Dim(9999);

// --- Main Line ---
Dcl-Pi *N;
   InUserId Char(20);
End-Pi;

UserId = InUserId;
GetAdminHeader(UserId: AdminUsrName: EmpId);

LoadHeader();
ReLoadSfl();

Dow Not Exit;

   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   If CSRRRN < 1;
      CSRRRN = 1;
   EndIf;
   LoadFooter();
   ShowMsgSfl();
   Exfmt BOF3CTL;
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   ClearMsgs();

   Select;
      When Exit Or Cancel;
         Leave;
      When Refresh;
         Clear LF_1;
         Clear LF_2;
         Clear LF_3;
         Clear LF_4;
         Clear TF_5;
         Clear TF_6;
         SelCount = 0;
         LoadHeader();
         ReLoadSfl();
      When In06;
         AddLoan();
         If Exit;
            Leave;
         EndIf;
         ReLoadSfl();
      Other;
         If LonCount > 0;
            ProcessOptions();
         EndIf;
         If In30 = *On Or
            LF_1 <> Old_LF_1 Or LF_2 <> Old_LF_2 Or
            LF_3 <> Old_LF_3 Or LF_4 <> Old_LF_4 Or
            TF_5 <> Old_TF_5 Or TF_6 <> Old_TF_6;

            In30 = *Off;
            ReLoadSfl();
         EndIf;
   EndSl;
EndDo;

*Inlr = *On;
Return;

//----------------------------------------------------------------
// LoadHeader - Header details
//----------------------------------------------------------------
Dcl-Proc LoadHeader;
   DUSERID = AdminUsrName;
   DEMP    = EmpId;
   DTITLE  = '     LOAN MANAGEMENT     ';
   GetDateTime(DDATE: DTIME);
End-Proc;

//----------------------------------------------------------------
// LoadFooter - Screen footer
//----------------------------------------------------------------
Dcl-Proc LoadFooter;
   DCOMFTR = 'F3=Exit   F5=Refresh   F6=Add Loan';
   Write COMFTR;
End-Proc;

//----------------------------------------------------------------
// ReLoadSfl - Clear and load subfile
//----------------------------------------------------------------
Dcl-Proc ReLoadSfl;
   Dcl-S Date6 Date;
   Dcl-S FoundPos Int(5) Inz(0);

   // Resolve the date filter first (needed for the count check too)
   If TF_6 <> *Blanks;
      Monitor;
         Date6 = %Date(TF_6:*ISO);
      On-Error;
         Date6 = d'0001-01-01';
      EndMon;
   Else;
      Date6 = d'0001-01-01';
   EndIf;

   // Check for matching records BEFORE clearing the SFL.
   // If none found, keep the existing SFL content and just show the message.
   LonCount = GetLoanSflData(LonArray: LF_1: LF_2: LF_3: LF_4: TF_5: TF_6: Date6);

   Flt1Ri = *Off;
   Flt2Ri = *Off;
   Flt3Ri = *Off;
   Flt4Ri = *Off;
   Flt5Ri = *Off;
   Flt6Ri = *Off;

   If LonCount = 0;
      Flt1Ri = (LF_1 <> *Blanks);
      Flt2Ri = (LF_2 <> *Blanks);
      Flt3Ri = (LF_3 <> *Blanks);
      Flt4Ri = (LF_4 <> *Blanks);
      Flt5Ri = (TF_5 <> *Blanks);
      Flt6Ri = (TF_6 <> *Blanks);
      AdmMsgId = 'ADM0023';
      SendMsg();
      Return;
   EndIf;

   // Records found: clear the SFL and reload
   SflClr = *On;
   SflDsp = *Off;
   SflDspCtl = *Off;
   Write BOF3CTL;
   SflClr = *Off;
   Rrn = 0;

   For LoopI = 1 To LonCount;
      Rrn += 1;
      LOANID = LonArray(LoopI).LoanId;
      CUSTID = LonArray(LoopI).CustId;
      LOANTYP = LonArray(LoopI).LoanTyp;
      Monitor;
         TENURE = %Dec(LonArray(LoopI).Tenure: 3: 0);
      On-Error;
         TENURE = 0;
      EndMon;
      LOANSTS = LonArray(LoopI).LoanSts;
      APPLDT = LonArray(LoopI).ApplDt;

      SINTREST = %Trim(%EditC(LonArray(LoopI).Intrest:'3'));
      SEMIPAID = %Trim(%EditC(LonArray(LoopI).EmiPaid:'3'));
      SOUTAMT = %Trim(%EditC(LonArray(LoopI).OutAmt:'3'));
      SEMIAMT = %Trim(%EditC(LonArray(LoopI).EmiAmt:'3'));
      SLOANAMT = %Trim(%EditC(LonArray(LoopI).LoanAmt:'3'));

      DOPT = *Blanks;

      In83 = (LOANSTS = 'O');
      In84 = (LOANSTS = 'C');

      Col1Hi = *Off;
      Col2Hi = *Off;
      Col3Hi = *Off;
      Col4Hi = *Off;
      Col5Hi = *Off;
      Col6Hi = *Off;

      OptCursor = *Off;
      If %Trim(SavedLonId) <> *Blanks And
         LonArray(LoopI).LoanId = SavedLonId;
         FoundPos = Rrn;
      EndIf;

      Clear DOPT;
      SflNxtChg = *Off;
      OptRevImg = *Off;

      For SearchLoop = 1 To SelCount;
         If SelOpt(SearchLoop) <> *Blanks And SelLonId(SearchLoop) = LOANID;
            DOPT = SelOpt(SearchLoop);
            SflNxtChg = *On;
            Leave;
         EndIf;
      EndFor;
      SFLRRN = Rrn;
      Write BOF3SFL;
   EndFor;

   SflDsp = (Rrn > 0);
   SflEnd = *On;
   SflDspCtl = *On;
   If FoundPos > 0;
      CURPOS = FoundPos;
      CSRRRN = FoundPos;
   Else;
      CURPOS = 1;
      CSRRRN = 1;
   EndIf;

   Old_LF_1 = LF_1;
   Old_LF_2 = LF_2;
   Old_LF_3 = LF_3;
   Old_LF_4 = LF_4;
   Old_TF_5 = TF_5;
   Old_TF_6 = TF_6;
   Clear SavedLonId;
End-Proc;

//----------------------------------------------------------------
// ProcessOptions - Handle subfile options
//----------------------------------------------------------------
Dcl-Proc ProcessOptions;
   Dcl-S InvalidOpt  Ind     Inz(*Off);
   Dcl-S ErrRrn      Int(5)  Inz(9999);
   Dcl-S NeedReload  Ind     Inz(*Off);
   Dcl-S CurSelRrn   Int(5);
   Dcl-S WorkLonId   Char(8);
   Dcl-S RtnInd      Ind;
   Dcl-S TmpOpt      Char(1);
   Dcl-S TmpRrn      Int(5);
   Dcl-S TmpLonId    Char(8);

   InvalidOpt = *Off;
   ErrRrn     = 9999;
   SelCount   = 0;
   IacRrn     = 0;

   If Rrn = 0;
      Return;
   EndIf;

   Dow *On;
      Readc BOF3SFL;
      If %Eof;
         Leave;
      EndIf;

      RestoreSflOut(SFLRRN);

      If DOPT = *Blanks;
         OptCursor = *Off;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         RestoreSflOut(SFLRRN);
         Update BOF3SFL;
         Iter;
      EndIf;

      If DOPT = '2' Or DOPT = '5' Or (DOPT = '4' And LOANSTS <> 'I');
         SelCount            += 1;
         SelOpt(SelCount)    = DOPT;
         SelRrn(SelCount)    = SFLRRN;
         SelLonId(SelCount)  = LonArray(SFLRRN).LoanId;
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *Off;
         RestoreSflOut(SFLRRN);
         Update BOF3SFL;
      ElseIf DOPT = '4' And LOANSTS = 'C';
         AdmMsgId = 'ADM0034';
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         RestoreSflOut(SFLRRN);
         Update BOF3SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      Else;
         AdmMsgId  = 'ADM0015'; // Invalid Option
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         RestoreSflOut(SFLRRN);
         Update BOF3SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
         Chain ErrRrn BOF3SFL;
         If %Found;
            RestoreSflOut(ErrRrn);
            OptCursor = *On;
            OptRevImg = *On;
            SflNxtChg = *On;
            Update BOF3SFL;
         EndIf;
      EndIf;
      Return;
   EndIf;

   // Sort options so non-4 options (2, 5) are processed first, and 4 is processed LAST
   If SelCount > 1;
      For LoopI = 1 To SelCount - 1;
         For OptJ = LoopI + 1 To SelCount;
            If SelOpt(LoopI) = '4' And SelOpt(OptJ) <> '4';
               TmpOpt           = SelOpt(LoopI);
               SelOpt(LoopI)    = SelOpt(OptJ);
               SelOpt(OptJ)     = TmpOpt;

               TmpRrn           = SelRrn(LoopI);
               SelRrn(LoopI)    = SelRrn(OptJ);
               SelRrn(OptJ)     = TmpRrn;

               TmpLonId         = SelLonId(LoopI);
               SelLonId(LoopI)  = SelLonId(OptJ);
               SelLonId(OptJ)   = TmpLonId;
            EndIf;
         EndFor;
      EndFor;
   EndIf;

   For LoopI = 1 To SelCount;
      CurSelRrn = SelRrn(LoopI);
      Chain CurSelRrn BOF3SFL;
      If %Found;
         RestoreSflOut(CurSelRrn);
         DOPT = *Blanks;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         Update BOF3SFL;

         SavedLonId = LOANID;
         Select;
            When SelOpt(LoopI) = '2'; // Edit
               RtnInd = EditLoan(LOANID);
               If RtnInd;
                  NeedReload = *On;
               EndIf;
               SelOpt(LoopI) = *Blanks;
               If Cancel;
                  CURPOS = CurSelRrn;
                  Cancel = *Off;
                  Leave;
               EndIf;

            When SelOpt(LoopI) = '5'; // Display
               DisplayLoan(LOANID);
               SelOpt(LoopI) = *Blanks;
               If Cancel;
                  CURPOS = CurSelRrn;
                  Cancel = *Off;
                  Leave;
               EndIf;

            When SelOpt(LoopI) = '4'; // Delete/Inactive
               If IacRrn = 0;
                  DFILE = 'LOANPF';
                  DLIB  = '*LIBL';
                  ICTHDG = 'Loan ID       Customer ID                         ' +
                           'Status   Type';
                  IacSflClr = *On;
                  Write INACTL;
                  IacSflClr = *Off;
               EndIf;
               IacRrn += 1;
               InactIds(IacRrn) = LOANID;
               IACID = LOANID;
               IACNAME = CUSTID;
               IACSTS = LOANSTS;
               IACROLE = LOANTYP;
               Write IACSFL;
         EndSl;
      EndIf;

      If Exit;
         Leave;
      EndIf;
   EndFor;

   If IacRrn > 0 And Not Exit;
      IacSflDsp    = *On;
      IacSflDspCtl = *On;
      IacSflEnd    = *On;
      DCOMFTR      = 'F3=Exit  F12=Cancel';
      ShowMsgSfl();
      Write COMFTR;
      Exfmt INACTL;

      IacSflDsp    = *Off;
      IacSflDspCtl = *Off;
      IacSflEnd    = *Off;

      If Exit;
         Return;
      EndIf;

      If Not Cancel;
         For LoopI = 1 To IacRrn;
            WorkLonId = InactIds(LoopI);
            If LoopI = 1;
               SavedLonId = WorkLonId;
            EndIf;
            Exec Sql DELETE FROM LOANPF WHERE LOANID = :WorkLonId;
            If SqlCode = 0;
               WriteAudit(%Subst(UserId:1:8):'CLSLON':WorkLonId:
                          '-':'Loan Closed/Deleted':'S');
            Else;
               WriteAudit(%Subst(UserId:1:8):'CLSLON':WorkLonId:
                          '-':'Close Loan Failed':'F');
            EndIf;
         EndFor;
         AdmMsgId = 'ADM0038';
         SendMsg();
         NeedReload = *On;
         For OptJ = 1 To SelCount;
            If SelOpt(OptJ) = '4';
               SelOpt(OptJ) = *Blanks;
            EndIf;
         EndFor;
      Else;
         Cancel = *Off;
         For OptJ = 1 To SelCount;
            If SelOpt(OptJ) = '4';
               Chain SelRrn(OptJ) BOF3SFL;
               If %Found;
                  DOPT = '4';
                  SflNxtChg = *On;
                  Update BOF3SFL;
               EndIf;
            EndIf;
         EndFor;
      EndIf;
   EndIf;

   If NeedReload;
      ReLoadSfl();
   EndIf;
End-Proc;

//----------------------------------------------------------------
// ShowMsgSfl - Display message subfile
//----------------------------------------------------------------
Dcl-Proc ShowMsgSfl;
   SflPgmQ = 'BOFLON    ';
   MsgSflDsp = *Off;
   MsgSflClr = *On;
   Write MSGCTL;
   MsgSflClr = *Off;
   MsgSflDsp = *On;
   Write MSGCTL;
End-Proc;

//----------------------------------------------------------------
// ClearMsgs - Clear program messages
//----------------------------------------------------------------
Dcl-Proc ClearMsgs;
   ClearProgramMsgs('BOFLON    ');
   MsgSflDsp = *Off;
   MsgSflClr = *On;
   SflPgmQ = 'BOFLON    ';
   Write MSGCTL;
   MsgSflClr = *Off;

   In30 = *Off;
   In31 = *Off;
   In32 = *Off;
   In33 = *Off;
   In34 = *Off;
   In35 = *Off;
   In36 = *Off;
   In37 = *Off;
   In38 = *Off;
End-Proc;

//----------------------------------------------------------------
// SendMsg - Wrapper to send program message
//----------------------------------------------------------------
Dcl-Proc SendMsg;
   If AdmMsgId <> *Blanks;
      SendProgramMsg(AdmMsgId: AdmMsgData: 'BOFLON    ');
      AdmMsgId = *Blanks;
      AdmMsgData = *Blanks;
   EndIf;
End-Proc;


//----------------------------------------------------------------
// DisplayLoan - Read-only view
//----------------------------------------------------------------
Dcl-Proc DisplayLoan;
   Dcl-Pi *N;
      InLonId Char(8) Const;
   End-Pi;

   Dcl-S wLoanId   Char(8);
   Dcl-S wCustId   Char(8);
   Dcl-S wLoanTyp  Char(10);
   Dcl-S wTenure   Packed(3:0);
   Dcl-S wLoanSts  Char(1);
   Dcl-S wApplDt   Date;
   Dcl-S wLoanAmt  Packed(10:2);
   Dcl-S wIntrest  Packed(5:2);
   Dcl-S wEmiAmt   Packed(10:2);
   Dcl-S wEmiPaid  Packed(3:0);
   Dcl-S wOutAmt   Packed(10:2);

   In89 = *On; // Protect all fields
   In85 = *On;
   In87 = *On;
   DSUBTITLE = '       DISPLAY MODE';
   DCOMFTR = 'F3=Exit  F12=Cancel';
   Write COMFTR;
   Exec Sql
      SELECT LOANID, CUSTID, LOANTYP, TENURE, LOANSTS, APPLDT,
             LOANAMT, INTREST, EMIAMT, EMIPAID, OUTAMT
      INTO :wLoanId, :wCustId, :wLoanTyp, :wTenure, :wLoanSts, :wApplDt,
           :wLoanAmt, :wIntrest, :wEmiAmt, :wEmiPaid, :wOutAmt
      FROM LOANPF
      WHERE LOANID = :InLonId
      FETCH FIRST 1 ROW ONLY;

   If SQLCODE = 0;
      LOANID = wLoanId;
      CUSTID = wCustId;
      LOANTYP = wLoanTyp;
      DTENURE = %Trim(%EditC(wTenure:'3'));
      If wLoanSts = 'O';
         DSPLOANSTS = 'Open    ';
      Else;
         DSPLOANSTS = 'Closed  ';
      EndIf;
      APPLDT = wApplDt;
      DLOANAMT = %Trim(%EditC(wLoanAmt:'3'));
      DINTREST = %Trim(%EditC(wIntrest:'3'));
      DEMIAMT = %Trim(%EditC(wEmiAmt:'3'));
      DEMIPAID = %Trim(%EditC(wEmiPaid:'3'));
      DOUTAMT = %Trim(%EditC(wOutAmt:'3'));
   Else;
      DSUBTITLE = 'ERR: ' + %Char(SQLCODE);
   EndIf;

   Dow Not Exit And Not Cancel;
   ShowMsgSfl();
         Exfmt BOF3DSP;
         ClearMsgs();
         Refresh = *Off;
         Leave;
      EndDo;

   Refresh = *Off;
End-Proc;

//----------------------------------------------------------------
// EditLoan - Editable view
//----------------------------------------------------------------
Dcl-Proc EditLoan;
   Dcl-Pi *N Ind;
      InLonId Char(8) Const;
   End-Pi;

   Dcl-S RtnVal Ind Inz(*Off);

   Dcl-S wLoanId   Char(8);
   Dcl-S wCustId   Char(8);
   Dcl-S wAmtToDeduct Packed(10:2);
   Dcl-S wAcctNo   Char(15);
   Dcl-S wBalance  Packed(15:2);
   Dcl-S wTrnId    Char(8);
   Dcl-S wTrnDate  Date;
   Dcl-S wTrnTime  Time;
   Dcl-S wRefMsg   Char(50);
   Dcl-S wTrnTyp   Char(10);
   Dcl-S wTrnSts   Char(10);
   Dcl-S wUsrId    Char(8);
   Dcl-S wLoanTyp  Char(10);
   Dcl-S wTenure   Packed(3:0);
   Dcl-S wLoanSts  Char(1);
   Dcl-S wApplDt   Date;
   Dcl-S wLoanAmt  Packed(10:2);
   Dcl-S wIntrest  Packed(5:2);
   Dcl-S wEmiAmt   Packed(10:2);
   Dcl-S wEmiPaid  Packed(3:0);
   Dcl-S wOutAmt   Packed(10:2);
   Dcl-S inpTenure Packed(3:0);
   Dcl-S inpEmiPaid Packed(3:0);
   Dcl-S inpOutAmt Packed(10:2);
   Dcl-S inpLoanSts Char(1);
   Dcl-S HasError  Ind Inz(*Off);
   Dcl-S SearchLoop Int(10);

   Exec Sql
      SELECT LOANID, CUSTID, LOANTYP, TENURE, LOANSTS, APPLDT,
             LOANAMT, INTREST, EMIAMT, EMIPAID, OUTAMT
      INTO :wLoanId, :wCustId, :wLoanTyp, :wTenure, :wLoanSts, :wApplDt,
           :wLoanAmt, :wIntrest, :wEmiAmt, :wEmiPaid, :wOutAmt
      FROM LOANPF
      WHERE LOANID = :InLonId
      FETCH FIRST 1 ROW ONLY;

   If SQLCODE = 0;
      LOANID = wLoanId;
      CUSTID = wCustId;
      LOANTYP = wLoanTyp;
      DTENURE = %Trim(%EditC(wTenure:'3'));
      If wLoanSts = 'O';
         DSPLOANSTS = 'Open    ';
      ElseIf wLoanSts = 'C';
         DSPLOANSTS = 'Closed  ';
      Else;
         DSPLOANSTS = 'Closed  ';
      EndIf;
      APPLDT = wApplDt;
      DLOANAMT = %Trim(%EditC(wLoanAmt:'3'));
      DINTREST = %Trim(%EditC(wIntrest:'3'));
      DEMIAMT = %Trim(%EditC(wEmiAmt:'3'));
      DEMIPAID = %Trim(%EditC(wEmiPaid:'3'));
      DOUTAMT = %Trim(%EditC(wOutAmt:'3'));
   Else;
      DSUBTITLE = 'ERR: ' + %Char(SQLCODE);
   EndIf;

   // If loan is Completed, display read-only and return
   If wLoanSts = 'C';
      In89 = *On; // Protect all fields
      In85 = *On;
      In87 = *On;
      DSUBTITLE = '   COMPLETED LOAN (View Only)';
      DCOMFTR = 'F3=Exit  F12=Cancel';
      Write COMFTR;
      Dow Not Exit And Not Cancel;
         ShowMsgSfl();
         Exfmt BOF3DSP;
         ClearMsgs();
         If Exit Or Cancel;
            Leave;
         EndIf;
      EndDo;
      Cancel = *Off;
      Return RtnVal;
   EndIf;

   In89 = *Off; // Allow editing
   In85 = *On;  // Protect ID
   In87 = *On;  // Protect Add-only fields
   DSUBTITLE = '        EDIT MODE';
   DCOMFTR = 'F3=Exit  F5=Refresh  F12=Cancel';
   Write COMFTR;

   Dow Not Exit And Not Cancel;
      DCOMFTR = 'F3=Exit  F5=Refresh  F12=Cancel';
      Write COMFTR;
      ShowMsgSfl();
      Exfmt BOF3DSP;
      ClearMsgs();

      If Exit Or Cancel;
         Leave;
      EndIf;

      If Refresh;
         Refresh = *Off;
         LOANTYP = wLoanTyp;
         DTENURE = %Trim(%EditC(wTenure:'3'));
         If wLoanSts = 'O';
            DSPLOANSTS = 'Open    ';
         ElseIf wLoanSts = 'C';
            DSPLOANSTS = 'Closed  ';
         Else;
            DSPLOANSTS = 'Closed  ';
         EndIf;
         DEMIPAID = %Trim(%EditC(wEmiPaid:'3'));
         DOUTAMT = %Trim(%EditC(wOutAmt:'3'));
         Iter;
      EndIf;

      // Parse string inputs back to numerics
      inpTenure = StrToDec(DTENURE);
      inpEmiPaid = StrToDec(DEMIPAID);
      inpOutAmt = StrToDec(DOUTAMT);

      // Validation
      If Not ValidateLoan();
         Iter;
      EndIf;

      // Check if EMI Paid decreased
      If inpEmiPaid < wEmiPaid;
         In36 = *On;
         AdmMsgId = 'BOF0012'; // EMI Paid cannot be decreased
         SendMsg();
         Iter;
      EndIf;

      // Deduct balance and create transaction if EMI paid increased
      If inpEmiPaid > wEmiPaid;
         wAmtToDeduct = (inpEmiPaid - wEmiPaid) * wEmiAmt;

         Exec Sql SELECT ACCTNO, BALANCE INTO :wAcctNo, :wBalance
                  FROM ACCPF WHERE CUSTID = :wCustId AND ACTSTS = 'A'
                  FETCH FIRST 1 ROW ONLY;

         If SQLCODE <> 0;
            AdmMsgId = 'BOF0011'; // Customer or Account is not active
            SendMsg();
            Iter;
         ElseIf wBalance < wAmtToDeduct;
            In36 = *On;
            AdmMsgId = 'BOF0013'; // Insufficient account balance for EMI.
            SendMsg();
            Iter;
         Else;
            // Proceed to deduct
            wBalance = wBalance - wAmtToDeduct;
            Exec Sql UPDATE ACCPF SET BALANCE = :wBalance WHERE ACCTNO = :wAcctNo;

            // Insert into TRANPF
            Exec Sql SELECT 'TRN' CONCAT LPAD(
                           COALESCE(
                              MAX(
                                 CASE
                                   WHEN TRNID LIKE 'TRN%'
                                   THEN DECIMAL(SUBSTR(TRNID, 4, 5), 5, 0)
                                   ELSE 0
                                 END
                              ), 0
                           ) + 1, 5, '0')
                     INTO :wTrnId FROM TRANPF;

            If SQLCODE <> 0 Or wTrnId = *Blanks;
               wTrnId = 'TRN00001';
            EndIf;

            wTrnDate = %Date();
            wTrnTime = %Time();
            wRefMsg = 'LOAN EMI PAYMENT';
            wTrnTyp = 'WITHDRAWAL';
            wTrnSts = 'SUCCESS';
            wUsrId = %Subst(UserId:1:8);

            Exec Sql INSERT INTO TRANPF
                     (TRNID, ACCTNO, TRNTYP, TRNAMT, TRNDATE, TRNTIME, EMPID, TRNREF,
                     TRNSTS, AVLBAL)
                     VALUES(:wTrnId, :wAcctNo, :wTrnTyp, :wAmtToDeduct, :wTrnDate,
                     :wTrnTime, :wUsrId, :wRefMsg, :wTrnSts, :wBalance);
         EndIf;
      EndIf;

      // Status is automatically maintained
      inpLoanSts = wLoanSts;

      // Auto-complete loan when all EMIs are paid
      If inpEmiPaid = inpTenure And inpTenure > 0;
         inpLoanSts = 'C';
         inpOutAmt  = 0;
         DOUTAMT    = '0';
         DSPLOANSTS = 'Closed  ';
      EndIf;

      // Check if anything actually changed
      If LOANTYP = wLoanTyp And inpTenure = wTenure And
         inpLoanSts = wLoanSts And inpEmiPaid = wEmiPaid And
         inpOutAmt = wOutAmt;
         AdmMsgId = 'ADM0016'; // Nothing to change
         SendMsg();
         Iter;
      EndIf;

      // Update Record
      wLoanTyp = LOANTYP;
      wTenure = inpTenure;
      wLoanSts = inpLoanSts;
      wEmiPaid = inpEmiPaid;

      // Recalculate dependent values
      wEmiAmt = CalcEmi(wLoanAmt: wIntrest: wTenure);
      wOutAmt = wEmiAmt * (wTenure - wEmiPaid);
      If wOutAmt < 0;
         wOutAmt = 0;
      EndIf;
      // If loan is complete override OutAmt
      If wLoanSts = 'C';
         wOutAmt = 0;
      EndIf;

      wLoanId = LOANID;


      Exec Sql
         UPDATE LOANPF
         SET LOANTYP = :wLoanTyp,
               TENURE  = :wTenure,
               LOANSTS = :wLoanSts,
               EMIAMT  = :wEmiAmt,
               EMIPAID = :wEmiPaid,
               OUTAMT  = :wOutAmt
         WHERE LOANID = :wLoanId;

      If SQLCODE = 0;
          For SearchLoop = 1 To LonCount;
             If LonArray(SearchLoop).LoanId = InLonId;
                LonArray(SearchLoop).LoanTyp = wLoanTyp;
                LonArray(SearchLoop).Tenure  = %Char(wTenure);
                LonArray(SearchLoop).LoanSts = wLoanSts;
                LonArray(SearchLoop).EmiAmt  = wEmiAmt;
                LonArray(SearchLoop).EmiPaid = wEmiPaid;
                LonArray(SearchLoop).OutAmt  = wOutAmt;
                Leave;
             EndIf;
          EndFor;
         WriteAudit(%Subst(UserId:1:8):'UPDLON':wLoanId:
                    '-':'Loan Updated':'S');
         AdmMsgId = 'ADM0017'; // Updated successfully
         SendMsg();
         RtnVal = *On;
         Leave;
      Else;
         WriteAudit(%Subst(UserId:1:8):'UPDLON':wLoanId:
                    '-':'Edit Loan Failed':'F');
         AdmMsgId = 'ADM0006'; // File operation failed
         SendMsg();
      EndIf;
   EndDo;

   Refresh = *Off;
   In30 = *Off;
   Return RtnVal;
End-Proc;

//----------------------------------------------------------------
// AddLoan - Create a new loan (F6)
//----------------------------------------------------------------
Dcl-Proc AddLoan;
   Dcl-S NewId Char(8);
   Dcl-S wLoanId   Char(8);
   Dcl-S wCustId   Char(8);
   Dcl-S wLoanTyp  Char(10);
   Dcl-S wTenure   Packed(3:0);
   Dcl-S wLoanSts  Char(1);
   Dcl-S wApplDt   Date;
   Dcl-S wLoanAmt  Packed(10:2);
   Dcl-S wIntrest  Packed(5:2);
   Dcl-S wEmiAmt   Packed(10:2);
   Dcl-S wEmiPaid  Packed(3:0);
   Dcl-S wOutAmt   Packed(10:2);
   Dcl-S HasError  Ind Inz(*Off);
   Dcl-S SearchLoop Int(10);

   // Clear fields
   LOANTYP = *Blanks;
   DTENURE = *Blanks;
   DSPLOANSTS = 'Open    ';
   DLOANAMT = *Blanks;
   DINTREST = *Blanks;
   DEMIPAID = '  0';
   DEMIAMT = '  0';
   DOUTAMT = '  0';
   CUSTID = *Blanks;

   // Generate Next Loan ID
   If BofGetNextLoanId(NewId);
      LOANID = NewId;
   EndIf;

   // Get current date for Application Date
   APPLDT = %Date();

   In89 = *Off;  // Unprotect input fields
   In87 = *Off;  // Unprotect Add-only fields (CUSTID, LOANAMT, INTREST)
   In85 = *On;   // Protect ID


   DSUBTITLE = '        ADD MODE';

   Dow Not Exit And Not Cancel;
      DCOMFTR = 'F3=Exit  F5=Refresh  F12=Cancel';
      Write COMFTR;
      ShowMsgSfl();
      Exfmt BOF3DSP;
      ClearMsgs();

      If Exit Or Cancel;
         Leave;
      EndIf;

      If Refresh;
         Refresh = *Off;
         LOANTYP = *Blanks;
         DTENURE = *Blanks;
         DSPLOANSTS = 'Open    ';
         DLOANAMT = *Blanks;
         DINTREST = *Blanks;
         DEMIPAID = '  0';
         DEMIAMT = '  0';
         DOUTAMT = '  0';
         CUSTID = *Blanks;
         LOANID = NewId;
         APPLDT = %Date();
         Iter;
      EndIf;

      // Parse inputs
      wLoanAmt = StrToDec(DLOANAMT);
      wIntrest = StrToDec(DINTREST);
      wTenure = StrToDec(DTENURE);

      // Validation
      If Not ValidateLoan();
         Iter;
      EndIf;

      // Auto-calculations
      wEmiAmt = CalcEmi(wLoanAmt: wIntrest: wTenure);
      DEMIAMT = %Trim(%EditC(wEmiAmt:'3'));

      // Outstanding Amount is total amount to be paid
      wOutAmt = wEmiAmt * wTenure;
      DOUTAMT = %Trim(%EditC(wOutAmt:'3'));

      wEmiPaid = 0;
      DEMIPAID = '0';

      // Map to host variables for SQL
      wLoanId = LOANID;
      wCustId = CUSTID;
      wLoanTyp = LOANTYP;
      // wTenure is already parsed
      // Default loan status to Open
      wLoanSts = 'O';
      wApplDt = APPLDT;
      // wLoanAmt is already parsed
      // wIntrest is already parsed
      // wEmiAmt is already computed
      // wEmiPaid is already 0
      // wOutAmt is already copied

      // Insert Record
      Exec Sql
         INSERT INTO LOANPF
         (LOANID, CUSTID, LOANTYP, TENURE, LOANSTS,
         APPLDT, LOANAMT, INTREST, EMIAMT, EMIPAID, OUTAMT)
         VALUES (:wLoanId, :wCustId, :wLoanTyp, :wTenure,
         :wLoanSts, :wApplDt, :wLoanAmt, :wIntrest,
         :wEmiAmt, :wEmiPaid, :wOutAmt);

      If SQLCODE = 0;
         SavedLonId = wLoanId;
         AdmMsgId = 'ADM0007'; // Added successfully
         SendMsg();
         WriteAudit(%Subst(UserId:1:8):'ADDLON':wLoanId:
                    '-':'Loan Created':'S');
         If BofGetNextLoanId(NewId);
            LOANID = NewId;
         EndIf;
         LOANTYP = *Blanks;
         DTENURE = *Blanks;
         DSPLOANSTS = 'Open    ';
         DLOANAMT = *Blanks;
         DINTREST = *Blanks;
         DEMIPAID = '  0';
         CUSTID = *Blanks;
         APPLDT = %Date();
         Iter;
      Else;
         WriteAudit(%Subst(UserId:1:8):'ADDLON':wLoanId:
                    '-':'Add Loan Failed':'F');
         AdmMsgId = 'ADM0006'; // File operation failed
         SendMsg();
      EndIf;
   EndDo;

   Cancel = *Off;
   Refresh = *Off;
   In30 = *Off;
End-Proc;

//----------------------------------------------------------------
// CalcEmi - Calculate EMI Amount
//----------------------------------------------------------------
Dcl-Proc CalcEmi;
   Dcl-Pi *N Packed(10: 2);
      InAmt Packed(10: 2) Const;
      InRate Packed(5: 2) Const;
      InTenure Packed(3: 0) Const;
   End-Pi;

   Dcl-S MonthRate Float(8);
   Dcl-S PowerCalc Float(8);
   Dcl-S EmiFloat  Float(8);
   Dcl-S OutEmi    Packed(10: 2);

   If InTenure <= 0 Or InAmt <= 0;
      Return 0;
   EndIf;

   If InRate <= 0;
      Return (InAmt / InTenure);
   EndIf;

   MonthRate = (InRate / 100) / 12;
   PowerCalc = (1 + MonthRate) ** InTenure;

   If PowerCalc = 1;
      OutEmi = (InAmt / InTenure);
   Else;
      EmiFloat = InAmt * MonthRate * PowerCalc / (PowerCalc - 1);
      OutEmi = %Dech(EmiFloat: 10: 2);
   EndIf;

   Return OutEmi;
End-Proc;

//----------------------------------------------------------------
// StrToDec - Safe string to decimal conversion
//----------------------------------------------------------------
Dcl-Proc StrToDec;
   Dcl-Pi *N Packed(10: 2);
      InStr Char(15) Const;
   End-Pi;

   If InStr = *Blanks;
      Return 0;
   EndIf;

   If %Check('0123456789.-': %Trim(InStr)) > 0;
      Return 0;
   EndIf;

   Monitor;
      Return %Dec(%Trim(InStr): 10: 2);
   On-Error;
      Return 0;
   EndMon;
End-Proc;

//----------------------------------------------------------------
// ValidateLoan - Validate user input on BOF3DSP
//----------------------------------------------------------------
Dcl-Proc ValidateLoan;
   Dcl-Pi *N Ind End-Pi;

   Dcl-S RtnVal Ind Inz(*On);
   Dcl-S MsgSent Ind Inz(*Off);
   Dcl-S ValTenure Packed(3:0);
   Dcl-S ValLoanAmt Packed(10:2);
   Dcl-S ValIntrest Packed(5:2);
   Dcl-S ValEmiPaid Packed(3:0);
   Dcl-Ds DummyCustDetail Likeds(BofCusDetail_t);
   Dcl-S CusSts      Char(1);
   Dcl-S ActAccCnt   Int(10);
   Dcl-S ValOutAmt   Packed(10:2);
   Dcl-S wCustId     Char(8);

   ValTenure = StrToDec(DTENURE);
   ValLoanAmt = StrToDec(DLOANAMT);
   ValIntrest = StrToDec(DINTREST);
   ValEmiPaid = StrToDec(DEMIPAID);
   ValOutAmt  = StrToDec(DOUTAMT);

   If Not In87;
      // Add-mode checks: Customer validity, status, and active account
      If CUSTID = *Blanks;
         In32 = *On;
         RtnVal = *Off;
      ElseIf Not BofGetCustDetail(CUSTID: DummyCustDetail);
         In32 = *On;
         RtnVal = *Off;
         AdmMsgId = 'LGN0003'; // Invalid Customer ID
         SendMsg();
         MsgSent = *On;
      ElseIf DummyCustDetail.CusSts <> 'A';
         In32 = *On;
         RtnVal = *Off;
         AdmMsgId = 'BOF0011'; // Customer not active
         SendMsg();
         MsgSent = *On;
      Else;
         wCustId = CUSTID;
         Exec Sql SELECT COUNT(*) INTO :ActAccCnt FROM ACCPF
                  WHERE CUSTID = :wCustId AND ACTSTS = 'A';
         If ActAccCnt = 0;
            In32 = *On;
            RtnVal = *Off;
            AdmMsgId = 'BOF0011'; // No active account
            SendMsg();
            MsgSent = *On;
         EndIf;
      EndIf;
      If RtnVal;
         If DLOANAMT = *Blanks;
            In31 = *On;
            RtnVal = *Off;
         ElseIf %Check('0123456789.': %Trim(DLOANAMT)) > 0;
            In31 = *On;
            RtnVal = *Off;
            AdmMsgId = 'ADM0028';
            SendMsg();
            MsgSent = *On;
         ElseIf ValLoanAmt < 10000;
            In31 = *On;
            RtnVal = *Off;
            AdmMsgId = 'BOF0015';
            SendMsg();
            MsgSent = *On;
         ElseIf DINTREST = *Blanks;
            In33 = *On;
            RtnVal = *Off;
         ElseIf %Check('0123456789.': %Trim(DINTREST)) > 0;
            In33 = *On;
            RtnVal = *Off;
            AdmMsgId = 'ADM0028';
            SendMsg();
            MsgSent = *On;
         ElseIf ValIntrest < 5 Or ValIntrest > 30;
            In33 = *On;
            RtnVal = *Off;
            AdmMsgId = 'BOF0016';
            SendMsg();
            MsgSent = *On;
         EndIf;
      EndIf;
   EndIf;

   If RtnVal;
      If LOANTYP = *Blanks;
         In34 = *On;
         RtnVal = *Off;
      ElseIf DTENURE = *Blanks;
         In35 = *On;
         RtnVal = *Off;
      ElseIf %Check('0123456789': %Trim(DTENURE)) > 0;
         In35 = *On;
         RtnVal = *Off;
         AdmMsgId = 'ADM0028';
         SendMsg();
         MsgSent = *On;
      ElseIf ValTenure < 6 Or ValTenure > 360;
         In35 = *On;
         RtnVal = *Off;
         AdmMsgId = 'BOF0017';
         SendMsg();
         MsgSent = *On;
      ElseIf In87 And DEMIPAID = *Blanks;
         In36 = *On;
         RtnVal = *Off;
      ElseIf In87 And %Check('0123456789': %Trim(DEMIPAID)) > 0;
         In36 = *On;
         RtnVal = *Off;
         AdmMsgId = 'ADM0028';
         SendMsg();
         MsgSent = *On;
      ElseIf In87 And ValEmiPaid > ValTenure;
         In36 = *On;
         In35 = *On;
         RtnVal = *Off;
         AdmMsgId = 'BOF0009'; // EMI Paid cannot exceed Tenure
         SendMsg();
         MsgSent = *On;
      ElseIf In87 And ValOutAmt < 0;
         In37 = *On;
         RtnVal = *Off;
         AdmMsgId = 'BOF0010'; // Outstanding Amount cannot be negative
         SendMsg();
         MsgSent = *On;
      EndIf;
   EndIf;

   If Not RtnVal;
      In30 = *On;
      If Not MsgSent;
         AdmMsgId = 'ADM0005'; // Field cannot be empty or invalid
         SendMsg();
      EndIf;
   EndIf;


   Return RtnVal;
End-Proc;

//----------------------------------------------------------------
// RestoreSflOut - Restore subfile output fields & pink indicators
//----------------------------------------------------------------
Dcl-Proc RestoreSflOut;
   Dcl-Pi *N;
      Idx Int(5) Value;
   End-Pi;

   If Idx >= 1 And Idx <= LonCount;
      LOANID   = LonArray(Idx).LoanId;
      CUSTID   = LonArray(Idx).CustId;
      LOANTYP  = LonArray(Idx).LoanTyp;
      Monitor;
         TENURE = %Dec(LonArray(Idx).Tenure: 3: 0);
      On-Error;
         TENURE = 0;
      EndMon;
      LOANSTS  = LonArray(Idx).LoanSts;
      APPLDT   = LonArray(Idx).ApplDt;
      SINTREST = %Trim(%EditC(LonArray(Idx).Intrest:'3'));
      SEMIPAID = %Trim(%EditC(LonArray(Idx).EmiPaid:'3'));
      SOUTAMT  = %Trim(%EditC(LonArray(Idx).OutAmt:'3'));
      SEMIAMT  = %Trim(%EditC(LonArray(Idx).EmiAmt:'3'));
      SLOANAMT = %Trim(%EditC(LonArray(Idx).LoanAmt:'3'));

      In83 = (LOANSTS = 'O');
      In84 = (LOANSTS = 'C');

      Col1Hi = *Off;
      Col2Hi = *Off;
      Col3Hi = *Off;
      Col4Hi = *Off;
      Col5Hi = *Off;
      Col6Hi = *Off;
   EndIf;
End-Proc;







