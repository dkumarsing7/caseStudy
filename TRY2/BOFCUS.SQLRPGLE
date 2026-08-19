**FREE
//================================================================
// Program     : BOFCUS
// Description : Bank Officer - Customer Management
// Calls       : BOFSRV (BofGetCustDetail, BofUpdateCust,
//                        BofInactivateCust)
//               ADMINSRV (GetAdminHeader, GetDateTime, WriteAudit)
//               MGTSRV   (GetCusSflData)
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
Dcl-Pr LoadFooter End-Pr;
Dcl-Pr ReLoadSfl End-Pr;
Dcl-Pr ProcessOptions End-Pr;
Dcl-Pr DisplayCustomer;
   InCustId Char(8) Const;
End-Pr;
Dcl-Pr RestoreSflOut;
   Idx Int(5) Value;
End-Pr;
Dcl-Pr EditCustomer Ind;
   InCustId Char(8) Const;
End-Pr;
Dcl-Pr AddCustomer End-Pr;
Dcl-Pr ClearCustInd End-Pr;
Dcl-Pr ClearCustDtl End-Pr;
Dcl-Pr ValidateCust End-Pr;
Dcl-Pr SendMsg End-Pr;
Dcl-Pr ShowMsgSfl End-Pr;
Dcl-Pr ClearMsgs End-Pr;

// --- File Declaration ---
Dcl-F LOGINDSPF WorkStn Ignore(BOF3DSP) IndDs(Info) Sfile(BOF1SFL:Rrn) Sfile(IACSFL:IacRrn);
Dcl-Ds Info;
   Exit          Ind Pos(3);
   Refresh       Ind Pos(5);
   In06          Ind Pos(6);
   FoldDrop      Ind Pos(9);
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
   In83          Ind Pos(83);
   In84          Ind Pos(84);
   In85          Ind Pos(85);
   In87          Ind Pos(87);
   In89          Ind Pos(89);
   SflClr        Ind Pos(90);
   SflEnd        Ind Pos(91);
   SflDsp        Ind Pos(92);
   SflDspCtl     Ind Pos(93);
   SflNxtChg     Ind Pos(94);
   Col1Hi        Ind Pos(61);
   Col2Hi        Ind Pos(62);
   Col3Hi        Ind Pos(63);
   MsgSflClr     Ind Pos(98);
   MsgSflDsp     Ind Pos(99);
   Col4Hi        Ind Pos(44);
   Col5Hi        Ind Pos(45);
   Col6Hi        Ind Pos(46);
   FoldState     Ind Pos(49);
   OptCursor     Ind Pos(88);
   OptRevImg     Ind Pos(95);
   IacSflClr     Ind Pos(40);
   IacSflEnd     Ind Pos(41);
   IacSflDsp     Ind Pos(42);
   IacSflDspCtl  Ind Pos(43);
   Flt1Ri        Ind Pos(41);
   Flt2Ri        Ind Pos(42);
   Flt3Ri        Ind Pos(43);
   Flt4Ri        Ind Pos(44);
   Flt5Ri        Ind Pos(45);
   Flt6Ri        Ind Pos(46);
   AddModeOnly   Ind Pos(65);
End-Ds;

// --- Global Variables ---
Dcl-S BatchCancelled Ind Inz(*Off);
Dcl-S SavedCustId Char(8);
Dcl-Ds CusArray Likeds(CusSflData_t) Dim(9999);


Dcl-S CusCount Int(10);
Dcl-S LoopI    Int(10);
Dcl-S SearchLoop Int(10);
Dcl-S Rrn      Int(5)  Inz(0);
Dcl-S IacRrn   Int(5)  Inz(0);

Dcl-S OptOrder  Char(1) Dim(10);
Dcl-S OrderCnt  Int(5) Inz(0);
Dcl-S OrdIdx    Int(5) Inz(0);
Dcl-S CurOptTyp Char(1);
Dcl-S OptFound  Ind Inz(*Off);
Dcl-S OptJ      Int(5) Inz(0);

Dcl-S UserId      Char(20);
Dcl-S AdminUsrId  Char(8);

Dcl-S AdmMsgId      Char(7);
Dcl-S AdmMsgData    Char(256);
Dcl-S AdmMsgPending Ind Inz(*Off);

Dcl-S InvalidOpt  Ind     Inz(*Off);
Dcl-S ErrRrn      Int(5)  Inz(9999);
Dcl-S SelCount    Int(10) Inz(0);

Dcl-S SelOpt    Char(1) Dim(9999);
Dcl-S SelRrn    Int(5)  Dim(9999);
Dcl-S SelCustId Char(8) Dim(9999);
Dcl-S InactIds  Char(8) Dim(9999);
Dcl-S RtnInd    Ind;
Dcl-S ValidAdd  Ind Inz(*On);


Dcl-S Old_MF_1 Like(MF_1);
Dcl-S Old_MF_2 Like(MF_2);
Dcl-S Old_MF_3 Like(MF_3);
Dcl-S Old_MF_4 Like(MF_4);
Dcl-S Old_MF_5 Like(MF_5);
Dcl-S Old_MF_6 Like(MF_6);

// --- Entry Parameter ---
Dcl-Pi BOFCUS;
   pUserId Char(20);
   pAction Char(1);
   pCustId Char(8);
End-Pi;

Dcl-S g_ActionCall Ind Inz(*Off);

// === Main Logic ===
UserId    = pUserId;
AdminUsrId = %Subst(UserId:1:8);

If %Parms >= 2 And pAction = '1';
   g_ActionCall = *On;
   LoadHeader();
   GetDateTime(DDATE:DTIME);
   AddCustomer();
   *InLr = *On;
   Return;
EndIf;

FoldState = *On;
LoadHeader();

Dow Not Exit And Not Cancel;
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   If CSRRRN < 1;
      CSRRRN = 1;
   EndIf;
   GetDateTime(DDATE:DTIME);
   LoadFooter();
   ShowMsgSfl();
   Write COMFTR;
   Exfmt BOF1CTL;
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   ClearMsgs();

   Select;
      When Exit Or Cancel;
         Leave;
      When Refresh;
         Clear MF_1;
         Clear MF_2;
         Clear MF_3;
         Clear MF_4;
         Clear MF_5;
         Clear MF_6;
         SelCount = 0;
         LoadHeader();
      When FoldDrop;
         FoldState = Not FoldState;
      Other;
         If CusCount > 0;
            ProcessOptions();
         EndIf;
         If In30 = *On Or
            MF_1 <> Old_MF_1 Or MF_2 <> Old_MF_2 Or
            MF_3 <> Old_MF_3 Or MF_4 <> Old_MF_4 Or
            MF_5 <> Old_MF_5 Or MF_6 <> Old_MF_6;

            In30 = *Off;
            ReLoadSfl();
         EndIf;
   EndSl;
EndDo;

*InLr = *On;
Return;

//================================================================
// Subprocedures
//================================================================

Dcl-Proc LoadHeader;
   DUSERID = UserId;
   GetAdminHeader(AdminUsrId:DUSERID:DEMP);
   DTITLE = '   CUSTOMER MANAGEMENT';
   ReLoadSfl();
End-Proc;

Dcl-Proc LoadFooter;
   If FoldState;
      DCOMFTR = 'F3=Exit   F5=Refresh   F9=More Details';
   Else;
      DCOMFTR = 'F3=Exit   F5=Refresh   F9=Less Details';
   EndIf;
End-Proc;

Dcl-Proc ReLoadSfl;
   Dcl-S FoundPos Int(5) Inz(0);

   // Check for matching records BEFORE clearing the SFL.
   // If none found, keep the existing SFL content and just show the message.
   CusCount = GetCusSflData(CusArray:
                           MF_1:MF_2:MF_3:MF_4:MF_5:
                           MF_6:d'0001-01-01':%Date());

   Flt1Ri = *Off;
   Flt2Ri = *Off;
   Flt3Ri = *Off;
   Flt4Ri = *Off;
   Flt5Ri = *Off;
   Flt6Ri = *Off;

   If CusCount = 0;
      Flt1Ri = (MF_1 <> *Blanks);
      Flt2Ri = (MF_2 <> *Blanks);
      Flt3Ri = (MF_3 <> *Blanks);
      Flt4Ri = (MF_4 <> *Blanks);
      Flt5Ri = (MF_5 <> *Blanks);
      Flt6Ri = (MF_6 <> *Blanks);
      AdmMsgId = 'ADM0023';
      SendMsg();
      Return;
   EndIf;

   // Records found: clear the SFL and reload
   SflClr    = *On;
   SflDsp    = *Off;
   SflDspCtl = *Off;
   AddModeOnly = *On;
   Rrn       = 0;
   Write BOF1CTL;
   SflClr = *Off;

   For LoopI = 1 To CusCount;
      CUSTID   = CusArray(LoopI).CustId;
      CUSNAME  = CusArray(LoopI).CusName;
      CUSSTS   = CusArray(LoopI).CusSts;
      CUSPHN   = CusArray(LoopI).CusPhn;
      CRTDATE  = CusArray(LoopI).CrtDate;
      CUSPAN   = CusArray(LoopI).CusPan;
      CUSAADHR = CusArray(LoopI).CusAadhr;
      CUSEMAIL = CusArray(LoopI).CusEmail;
      CUSADDR  = CusArray(LoopI).CusAddr;
      CUSDOB_CHR = %CHAR(CusArray(LoopI).CusDob);
      CUSCITY  = CusArray(LoopI).CusCity;
      CRTBY    = CusArray(LoopI).CrtBy;

      In83 = (CUSSTS = 'A');
      In84 = (CUSSTS = 'I');

      Col1Hi = *Off;
      Col2Hi = *Off;
      Col3Hi = *Off;
      Col4Hi = *Off;
      Col5Hi = *Off;
      Col6Hi = *Off;

      Rrn = Rrn + 1;
      OptCursor = *Off;
      If %Trim(SavedCustId) <> *Blanks And
         CusArray(LoopI).CustId = SavedCustId;
         FoundPos = Rrn;
      EndIf;

      Clear DOPT;
      SflNxtChg = *Off;
      OptRevImg = *Off;

      For SearchLoop = 1 To SelCount;
         If SelOpt(SearchLoop) <> *Blanks And SelCustId(SearchLoop) = CUSTID;
            DOPT = SelOpt(SearchLoop);
            SflNxtChg = *On;
            Leave;
         EndIf;
      EndFor;
      SFLRRN = Rrn;
      Write BOF1SFL;
   EndFor;
   SflDsp    = (Rrn > 0);
   SflDspCtl = *On;
   SflEnd    = *On;

   If FoundPos > 0;
      CURPOS = FoundPos;
      CSRRRN = FoundPos;
   Else;
      CURPOS = 1;
      CSRRRN = 1;
   EndIf;

   Old_MF_1 = MF_1;
   Old_MF_2 = MF_2;
   Old_MF_3 = MF_3;
   Old_MF_4 = MF_4;
   Old_MF_5 = MF_5;
   Old_MF_6 = MF_6;
   Clear SavedCustId;
End-Proc;

Dcl-Proc ProcessOptions;
   Dcl-S NeedReload Ind Inz(*Off);
   Dcl-S CurSelRrn  Int(5);
   Dcl-S WorkCustId Char(8);
   Dcl-S ActiveLoanCnt Int(10);
   Dcl-S TmpOpt     Char(1);
   Dcl-S TmpRrn     Int(5);
   Dcl-S TmpCustId  Char(8);
   Dcl-S wCheckCustId Char(8);

   InvalidOpt     = *Off;
   ErrRrn         = 9999;
   SelCount       = 0;
   IacRrn         = 0;

   Dow *On;
      ReadC BOF1SFL;
      If %Eof;
         Leave;
      EndIf;

      RestoreSflOut(SFLRRN);

      If DOPT = *Blanks;
         OptCursor = *Off;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         RestoreSflOut(SFLRRN);
         Update BOF1SFL;
         Iter;
      EndIf;

      If DOPT = '2' Or DOPT = '5' Or (DOPT = '4' And CUSSTS <> 'I');
         If DOPT = '4';
            wCheckCustId = CusArray(SFLRRN).CustId;
            Exec Sql SELECT COUNT(*) INTO :ActiveLoanCnt
                     FROM LOANPF
                     WHERE CUSTID = :wCheckCustId AND LOANSTS = 'A';
            If ActiveLoanCnt > 0;
               AdmMsgId = 'ADM0031';
               SendMsg();
               OptCursor = *Off;
               SflNxtChg = *On;
               OptRevImg = *On;
               RestoreSflOut(SFLRRN);
               Update BOF1SFL;
               If SFLRRN < ErrRrn;
                  ErrRrn = SFLRRN;
               EndIf;
               InvalidOpt = *On;
               Iter;
            EndIf;
         EndIf;

         SelCount            += 1;
         SelOpt(SelCount)    = DOPT;
         SelRrn(SelCount)    = SFLRRN;
         SelCustId(SelCount) = CusArray(SFLRRN).CustId;
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *Off;
         RestoreSflOut(SFLRRN);
         Update BOF1SFL;
      ElseIf DOPT = '4' And CUSSTS = 'I';
         AdmMsgId = 'ADM0034';
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         RestoreSflOut(SFLRRN);
         Update BOF1SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      Else;
         AdmMsgId  = 'ADM0015';
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         RestoreSflOut(SFLRRN);
         Update BOF1SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
         Chain ErrRrn BOF1SFL;
         If %Found;
            RestoreSflOut(ErrRrn);
            OptCursor = *On;
            OptRevImg = *On;
            SflNxtChg = *On;
            Update BOF1SFL;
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

               TmpCustId        = SelCustId(LoopI);
               SelCustId(LoopI) = SelCustId(OptJ);
               SelCustId(OptJ)  = TmpCustId;
            EndIf;
         EndFor;
      EndFor;
   EndIf;

   For LoopI = 1 To SelCount;
      CurSelRrn = SelRrn(LoopI);
      Chain CurSelRrn BOF1SFL;
      If %Found;
         RestoreSflOut(CurSelRrn);
         DOPT = *Blanks;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         Update BOF1SFL;

         SavedCustId = CUSTID;
         Select;
            When SelOpt(LoopI) = '2';  // Edit
               AddModeOnly = *Off;
               RtnInd = EditCustomer(CUSTID);
               If RtnInd;
                  NeedReload = *On;
               EndIf;
               SelOpt(LoopI) = *Blanks;
               If Cancel;
                  CURPOS = CurSelRrn;
                  Cancel = *Off;
                  Leave;
               EndIf;

            When SelOpt(LoopI) = '5';  // Display
               DisplayCustomer(CUSTID);
               SelOpt(LoopI) = *Blanks;
               If Cancel;
                  CURPOS = CurSelRrn;
                  Cancel = *Off;
                  Leave;
               EndIf;

            When SelOpt(LoopI) = '4';  // Inactive
               If IacRrn = 0;
                  DFILE = 'CUSTPF';
                  DLIB  = '*LIBL';
                  ICTHDG = 'Customer ID   Customer Name                       ' +
                           'Status   City';
                  IacSflClr = *On;
                  Write INACTL;
                  IacSflClr = *Off;
               EndIf;
               IacRrn += 1;
               InactIds(IacRrn) = CUSTID;
               IACID = CUSTID;
               IACNAME = CUSNAME;
               IACSTS = CUSSTS;
               IACROLE = CUSCITY;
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
            WorkCustId = InactIds(LoopI);
            If LoopI = 1;
               SavedCustId = WorkCustId;
            EndIf;
            RtnInd = BofInactivateCust(WorkCustId);
            Exec Sql UPDATE ACCPF SET ACTSTS = 'I'
                     WHERE CUSTID = :WorkCustId AND ACTSTS = 'A';
            WriteAudit(%Subst(UserId:1:8):'INACUS':WorkCustId:
                     '-':'Inactive Customer':'S');
         EndFor;
         AdmMsgId = 'ADM0004';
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
               Chain SelRrn(OptJ) BOF1SFL;
               If %Found;
                  DOPT = '4';
                  SflNxtChg = *On;
                  Update BOF1SFL;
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
// ClearCustInd - Clear display attributes
//----------------------------------------------------------------
Dcl-Proc ClearCustInd;
   *In50 = *Off;
   In31 = *Off;
   In32 = *Off;
   In33 = *Off;
   In34 = *Off;
   In35 = *Off;
   In36 = *Off;
   In37 = *Off;
   In38 = *Off;
   In89 = *Off;
   In87 = *On;
   AddModeOnly = *Off;
End-Proc;

//----------------------------------------------------------------
// ClearCustDtl - Clear detail fields for Add mode
//----------------------------------------------------------------
Dcl-Proc ClearCustDtl;
   Clear CUSTID;
   Clear CUSNAME;
   Clear CUSPAN;
   Clear CUSCITY;
   Clear CUSADDR;
   Clear CUSEMAIL;
   Clear CUSAADHR;
   Clear CUSPHN;
   CUSDOB_CHR = *Blanks;
   CRTDATE = %Date();
   CRTBY = %Subst(UserId:1:8);
   RDUSRSTS = 1;
   DSPRDUSR = 'Active  ';
End-Proc;

//----------------------------------------------------------------
// ValidateCust - Validate input before Insert/Update
//----------------------------------------------------------------
Dcl-Proc ValidateCust;
   Dcl-S AlphaOnly  Char(52);
   Dcl-S AlphaChars Char(53);
   Dcl-S DigitChars Char(10) Inz('0123456789');
   Dcl-S AddrChars  Char(100);
   Dcl-S MailChars  Char(100);
   Dcl-S DomainPart Varchar(50);
   Dcl-S AtPos      Int(10);
   Dcl-S LastDot    Int(10);
   Dcl-S MailLoopI  Int(10);
   Dcl-S DupMailCnt Int(10);
   Dcl-S wChkMail   Char(100);
   Dcl-S wChkCust   Char(8);

   AlphaOnly  = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
            + 'abcdefghijklmnopqrstuvwxyz';
   AlphaChars = AlphaOnly + ' ';
   AddrChars  = AlphaChars + DigitChars + ',/-';
   MailChars  = AlphaOnly + '0123456789@._-';

   ClearCustInd();
   ValidAdd = *On;

   // 1. Name Validation
   If ValidAdd;
      Select;
      When %Trim(CUSNAME) = *Blanks;
         AdmMsgId = 'ADM0005';
         In31 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Check(AlphaChars:%Trim(CUSNAME)) > 0;
         AdmMsgId = 'ADM0008';
         In31 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;

   // 2. PAN Validation
   If ValidAdd;
      Select;
      When %Trim(CUSPAN) = *Blanks;
         AdmMsgId = 'ADM0005';
         In38 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Len(%Trim(CUSPAN)) <> 10;
         AdmMsgId = 'ADM0025';
         In38 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;

   // 3. DOB Validation (character input)
   If ValidAdd;
      Select;
      When %Trim(CUSDOB_CHR) = *Blanks;
         AdmMsgId = 'ADM0005';
         In32 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %LEN(%TRIM(CUSDOB_CHR)) <> 10;
         AdmMsgId = 'ADM0036';
         In32 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %CHECK('0123456789-': CUSDOB_CHR) > 0;
         AdmMsgId = 'ADM0036';
         In32 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;

   If ValidAdd;
      Monitor;
         CUSDOB = %DATE(CUSDOB_CHR);
      On-Error;
         AdmMsgId = 'ADM0036';
         In32 = *On;
         SendMsg();
         ValidAdd = *Off;
      EndMon;
   EndIf;

   If ValidAdd;
      Select;
      When CUSDOB > %DATE();
         AdmMsgId = 'ADM0022';
         In32 = *On;
         SendMsg();
         ValidAdd = *Off;
      When CUSDOB > (%DATE() - %YEARS(18));
         AdmMsgId = 'ADM0035';
         In32 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;

   // 4. Phone Validation
   If ValidAdd;
      Select;
      When %Trim(CUSPHN) = *Blanks;
         AdmMsgId = 'ADM0005';
         In37 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Check(DigitChars:%Trim(CUSPHN)) > 0;
         AdmMsgId = 'ADM0028';
         In37 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Len(%Trim(CUSPHN)) <> 10 Or
         %Subst(%Trim(CUSPHN):1:1) < '6' Or %Subst(%Trim(CUSPHN):1:1) > '9';
         AdmMsgId = 'ADM0009';
         In37 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;


   // 6. City Validation
   If ValidAdd;
      Select;
      When %Trim(CUSCITY) = *Blanks;
         AdmMsgId = 'ADM0005';
         In33 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Check(AlphaChars:%Trim(CUSCITY)) > 0;
         AdmMsgId = 'ADM0008';
         In33 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;

   // 5. Aadhaar Validation
   If ValidAdd;
      Select;
      When %Trim(CUSAADHR) = *Blanks;
         AdmMsgId = 'ADM0005';
         In36 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Check(DigitChars:%Trim(CUSAADHR)) > 0;
         AdmMsgId = 'ADM0028';
         In36 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Len(%Trim(CUSAADHR)) <> 12;
         AdmMsgId = 'ADM0013';
         In36 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;

   // 7. Email Validation
   If ValidAdd;
      AtPos = %Scan('@':%Trim(CUSEMAIL));
      If AtPos > 1;
         DomainPart = %Subst(%Trim(CUSEMAIL):AtPos + 1);
         LastDot = 0;
         For MailLoopI = 1 To %Len(DomainPart);
            If %Subst(DomainPart:MailLoopI:1) = '.';
               LastDot = MailLoopI;
            EndIf;
         EndFor;
      EndIf;

      Select;
      When %Trim(CUSEMAIL) = *Blanks;
         AdmMsgId = 'ADM0005';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      When %Scan(' ':%Trim(CUSEMAIL)) > 0;
         AdmMsgId = 'ADM0030';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      When %Check(MailChars:%Trim(CUSEMAIL)) > 0;
         AdmMsgId = 'ADM0029';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      When %Len(%Trim(CUSEMAIL)) < 6;
         AdmMsgId = 'ADM0011';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      When AtPos < 7 Or AtPos >= %Len(%Trim(CUSEMAIL)) Or
         %Scan('@':%Trim(CUSEMAIL):AtPos + 1) > 0;
         AdmMsgId = 'ADM0011';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      When %Subst(%Trim(CUSEMAIL):1:1) = '.' Or
         %Subst(%Trim(CUSEMAIL):AtPos - 1:1) = '.' Or
         %Scan('..':%Subst(%Trim(CUSEMAIL):1:AtPos - 1)) > 0;
         AdmMsgId = 'ADM0011';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      When %Len(DomainPart) < 3 Or
         %Subst(DomainPart:1:1) = '.' Or
         %Subst(DomainPart:%Len(DomainPart):1) = '.' Or
         %Scan('..':DomainPart) > 0 Or
         LastDot = 0 Or LastDot = 1 Or LastDot >= %Len(DomainPart) Or
         (%Len(DomainPart) - LastDot) < 2 Or
         %Check(AlphaOnly:%Subst(DomainPart:LastDot + 1)) > 0;
         AdmMsgId = 'ADM0011';
         In35 = *On;
         SendMsg();
         ValidAdd = *Off;

      Other;
         wChkMail = CUSEMAIL;
         wChkCust = CUSTID;
         DupMailCnt = 0;
         Exec Sql SELECT COUNT(*) INTO :DupMailCnt FROM CUSTPF
                  WHERE UPPER(TRIM(CUSEMAIL)) = UPPER(TRIM(:wChkMail))
                     AND CUSTID <> :wChkCust;
         If DupMailCnt > 0;
            AdmMsgId = 'ADM0012';
            In35 = *On;
            SendMsg();
            ValidAdd = *Off;
         EndIf;
      Endsl;
   EndIf;

   // 8. Address Validation
   If ValidAdd;
      Select;
      When %Trim(CUSADDR) = *Blanks;
         AdmMsgId = 'ADM0005';
         In34 = *On;
         SendMsg();
         ValidAdd = *Off;
      When %Check(AddrChars:%Trim(CUSADDR)) > 0;
         AdmMsgId = 'ADM0014';
         In34 = *On;
         SendMsg();
         ValidAdd = *Off;
      Endsl;
   EndIf;
End-Proc;

//----------------------------------------------------------------
// AddCustomer - Create a new customer (F6)
//----------------------------------------------------------------
Dcl-Proc AddCustomer;
   Dcl-Ds CusDet Likeds(BofCusDetail_t);

   ClearCustDtl();
   BofGetNextCustId(CUSTID);

   In89 = *Off;  // Unprotect input fields
   In87 = *On;   // Prompt
   In85 = *On;   // Protect ID
   AddModeOnly = *On; // Protect Status
   DSPRDUSR = 'Active  ';

   DSUBTITLE = '        ADD MODE';
   DCOMFTR   = 'F3=Exit  F5=Refresh  F12=Cancel';

   Dow Not Exit And Not Cancel;
      ShowMsgSfl();
      Write COMFTR;

      Monitor;
         Exfmt BOF1DSP;
      On-Error;
         CUSDOB_CHR = *Blanks;
         AdmMsgId = 'ADM0036'; // Invalid Date format
         In32 = *On; // Focus on DOB
         SendMsg();
         Iter;
      EndMon;
      ClearMsgs();

      If Exit;
         Leave;
      EndIf;
      If Cancel;
         Leave;
      EndIf;
      If Refresh;
         Refresh = *Off;
         ClearCustInd();
         ClearCustDtl();
         BofGetNextCustId(CUSTID);
         Iter;
      EndIf;

      // Always force Active status in Add Mode
      RDUSRSTS = 1;
      DSPRDUSR = 'Active  ';

      ValidateCust();
      If Not ValidAdd;
         Iter;
      EndIf;

      // Map screen to data structure
      CusDet.CustId   = CUSTID;
      CusDet.CusName  = CUSNAME;
      CusDet.CusPhn   = CUSPHN;
      CusDet.CusEmail = CUSEMAIL;
      CusDet.CusAadhr = CUSAADHR;
      CusDet.CusPan   = CUSPAN;
      CusDet.CusDob   = CUSDOB;
      CusDet.CusAddr  = CUSADDR;
      CusDet.CusCity  = CUSCITY;
      If RDUSRSTS = 1;
         CusDet.CusSts = 'A';
      Else;
         CusDet.CusSts = 'I';
      EndIf;
      CusDet.CrtDate  = CRTDATE;
      CusDet.CrtBy    = CRTBY;

      If BofInsertCust(CusDet);
         AdmMsgId = 'ADM0007';
         SendMsg();
         WriteAudit(%Subst(UserId:1:8):'ADDCUS':CUSTID:
                  '-':'Customer Created':'S');
         If g_ActionCall;
            pAction = 'Y';
            pCustId = CUSTID;
         EndIf;
         Leave;
      Else;
         AdmMsgId = 'ADM0006';
         SendMsg();
         WriteAudit(%Subst(UserId:1:8):'ADDCUS':CUSTID:
                  '-':'Insert Failed':'F');
         Iter;
      EndIf;
   EndDo;
   Cancel = *Off;
   Refresh = *Off;
End-Proc;

//----------------------------------------------------------------
// EditCustomer - Editable view; saves changes via BOFSRV
//----------------------------------------------------------------
Dcl-Proc EditCustomer;
   Dcl-Pi *N Ind;
      InCustId Char(8) Const;
   End-Pi;

   Dcl-S RtnVal Ind Inz(*Off);

   Dcl-Ds CusDet Likeds(BofCusDetail_t);
   Dcl-Ds OldCusDet Likeds(BofCusDetail_t);
   Dcl-S SameData    Ind;
   Dcl-S TmpSts      Char(1);
   Dcl-S SearchLoop  Int(10);

   If BofGetCustDetail(InCustId:CusDet);
      // Map customer fields to screen
      CUSTID   = CusDet.CustId;
      CUSNAME  = CusDet.CusName;
      CUSPAN   = CusDet.CusPan;
      CUSCITY  = CusDet.CusCity;
      CUSADDR  = CusDet.CusAddr;
      CUSEMAIL = CusDet.CusEmail;
      CUSAADHR = CusDet.CusAadhr;
      CUSPHN   = CusDet.CUSPHN;
      CUSDOB_CHR = %CHAR(CusDet.CusDob);
      CRTDATE  = CusDet.CrtDate;
      CRTBY    = CusDet.CrtBy;

      If CusDet.CusSts = 'A';
         RDUSRSTS = 1;
         DSPRDUSR = 'Active  ';
      Else;
         RDUSRSTS = 2;
         DSPRDUSR = 'Inactive';
      EndIf;

      OldCusDet = CusDet;

      In89 = *Off;  // Allow editing
      In85 = *On;   // Protect ID
      DSUBTITLE = '        EDIT MODE';
      DCOMFTR   = 'F3=Exit  F5=Refresh  F12=Cancel';

      Dow Not Exit And Not Cancel;
         ShowMsgSfl();
         Write COMFTR;

         Monitor;
         Exfmt BOF1DSP;
      On-Error;
         AdmMsgId = 'ADM0036'; // Invalid Date format
         In32 = *On; // Focus on DOB
         SendMsg();
         Iter;
      EndMon;
         ClearMsgs();

         If Exit;
            Leave;
         EndIf;
         If Cancel;
            Leave;
         EndIf;
         If Refresh;
            Refresh = *Off;
            ClearCustInd();
            // Revert changes
            CUSNAME  = OldCusDet.CusName;
            CUSPHN   = OldCusDet.CusPhn;
            CUSEMAIL = OldCusDet.CusEmail;
            CUSAADHR = OldCusDet.CusAadhr;
            CUSPAN   = OldCusDet.CusPan;
            CUSDOB_CHR = %CHAR(OldCusDet.CusDob);
            CUSADDR  = OldCusDet.CusAddr;
            CUSCITY  = OldCusDet.CusCity;
            If OldCusDet.CusSts = 'A';
               RDUSRSTS = 1;
            Else;
               RDUSRSTS = 2;
            EndIf;
            Iter;
         EndIf;

         // Map screen fields to DS
         CusDet.CusName  = CUSNAME;
         CusDet.CusPhn   = CUSPHN;
         CusDet.CusEmail = CUSEMAIL;
         CusDet.CusAadhr = CUSAADHR;
         CusDet.CusPan   = CUSPAN;
         Monitor;
            CusDet.CusDob   = %DATE(CUSDOB_CHR);
         On-Error;
            CusDet.CusDob   = %DATE('0001-01-01');
         EndMon;
         CusDet.CusAddr  = CUSADDR;
         CusDet.CusCity  = CUSCITY;
         If RDUSRSTS = 1;
            CusDet.CusSts = 'A';
         Else;
            CusDet.CusSts = 'I';
         EndIf;

         // Check if data changed
         SameData = *On;
         If CusDet.CusName <> OldCusDet.CusName Or
            CusDet.CusPhn <> OldCusDet.CusPhn Or
            CusDet.CusEmail <> OldCusDet.CusEmail Or
            CusDet.CusAadhr <> OldCusDet.CusAadhr Or
            CusDet.CusPan <> OldCusDet.CusPan Or
            CusDet.CusDob <> OldCusDet.CusDob Or
            CusDet.CusAddr <> OldCusDet.CusAddr Or
            CusDet.CusCity <> OldCusDet.CusCity Or
            CusDet.CusSts <> OldCusDet.CusSts;
            SameData = *Off;
         EndIf;

         If SameData = *On;
            AdmMsgId = 'ADM0016'; // Nothing to change
            SendMsg();
            Iter;
         EndIf;

      ValidateCust();
         If Not ValidAdd;
            Iter;
         EndIf;

         // Delegate update to BOFSRV
         RtnInd = BofUpdateCust(CusDet);
         If RtnInd;
            For SearchLoop = 1 To CusCount;
               If CusArray(SearchLoop).CustId = InCustId;
                  CusArray(SearchLoop).CusName = CusDet.CusName;
                  CusArray(SearchLoop).CusCity = CusDet.CusCity;
                  CusArray(SearchLoop).CusSts  = CusDet.CusSts;
                  CusArray(SearchLoop).CusPhn  = CusDet.CusPhn;
                  CusArray(SearchLoop).CusEmail = CusDet.CusEmail;
                  CusArray(SearchLoop).CusAadhr = CusDet.CusAadhr;
                  CusArray(SearchLoop).CusPan   = CusDet.CusPan;
                  Leave;
               EndIf;
            EndFor;
            If CusDet.CusName <> OldCusDet.CusName;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'Name Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        OldCusDet.CusName:CusDet.CusName:'S');
            EndIf;

            If CusDet.CusPhn <> OldCusDet.CusPhn;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'Phone Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        OldCusDet.CusPhn:CusDet.CusPhn:'S');
            EndIf;

            If CusDet.CusEmail <> OldCusDet.CusEmail;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'Email Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        OldCusDet.CusEmail:CusDet.CusEmail:'S');
            EndIf;

            If CusDet.CusAadhr <> OldCusDet.CusAadhr;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'Aadhaar Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        OldCusDet.CusAadhr:CusDet.CusAadhr:'S');
            EndIf;

            If CusDet.CusPan <> OldCusDet.CusPan;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'PAN Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        OldCusDet.CusPan:CusDet.CusPan:'S');
            EndIf;

            If CusDet.CusDob <> OldCusDet.CusDob;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'DOB Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        %Char(OldCusDet.CusDob):%Char(CusDet.CusDob):'S');
            EndIf;

            If CusDet.CusAddr <> OldCusDet.CusAddr;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'Address Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        %Subst(OldCusDet.CusAddr:1:50):%Subst(CusDet.CusAddr:1:50):'S');
            EndIf;

            If CusDet.CusCity <> OldCusDet.CusCity;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'City Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        OldCusDet.CusCity:CusDet.CusCity:'S');
            EndIf;

            If CusDet.CusSts <> OldCusDet.CusSts;
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        *Blanks:'Status Updated':'S');
               WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                        'Sts:' + OldCusDet.CusSts:'Sts:' + CusDet.CusSts:'S');
            EndIf;

            AdmMsgId = 'ADM0017';
            SendMsg();
            RtnVal = *On;
            Leave;
         Else;
            WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                     '-':'Update Failed':'F');
            AdmMsgId = 'ADM0006';
            SendMsg();
         EndIf;
      EndDo;
      Refresh = *Off;
   EndIf;
   Return RtnVal;
End-Proc;

//----------------------------------------------------------------
// DisplayCustomer - Read-only view of customer detail
//----------------------------------------------------------------
Dcl-Proc DisplayCustomer;
   Dcl-Pi *N;
      InCustId Char(8) Const;
   End-Pi;

   Dcl-Ds CusDet Likeds(BofCusDetail_t);

   If BofGetCustDetail(InCustId:CusDet);
      CUSTID   = CusDet.CustId;
      CUSNAME  = CusDet.CusName;
      CUSPAN   = CusDet.CusPan;
      CUSCITY  = CusDet.CusCity;
      CUSADDR  = CusDet.CusAddr;
      CUSEMAIL = CusDet.CusEmail;
      CUSAADHR = CusDet.CusAadhr;
      CUSPHN   = CusDet.CusPhn;
      CUSDOB_CHR = %CHAR(CusDet.CusDob);
      CRTDATE  = CusDet.CrtDate;
      CRTBY    = CusDet.CrtBy;

      If CusDet.CusSts = 'A';
         RDUSRSTS = 1;
         DSPRDUSR = 'Active  ';
      Else;
         RDUSRSTS = 2;
         DSPRDUSR = 'Inactive';
      EndIf;

      In89 = *On;  // Protect all fields
      In85 = *On;  // Protect ID
      DSUBTITLE = '       VIEW MODE';
      DCOMFTR   = 'F3=Exit  F12=Cancel';

      Dow Not Exit And Not Cancel;
         ShowMsgSfl();
         Write COMFTR;

         Monitor;
         Exfmt BOF1DSP;
      On-Error;
         AdmMsgId = 'ADM0036'; // Invalid Date format
         In32 = *On; // Focus on DOB
         SendMsg();
         Iter;
      EndMon;
         ClearMsgs();

         If Exit Or Cancel;
            Leave;
         EndIf;

         // If Enter is pressed, both Exit and Cancel will be *Off.
         // We exit the Display screen and return to SFL.
         Leave;
      EndDo;
   EndIf;
End-Proc;

//----------------------------------------------------------------
// SendMsg - Send message to program message queue
//----------------------------------------------------------------
Dcl-Proc SendMsg;
   MsgSflDsp = *On;
   SendProgramMsg(AdmMsgId:%Trim(AdmMsgData):'BOFCUS    ');
   AdmMsgPending = *On;
   Clear AdmMsgData;
   Clear AdmMsgId;
End-Proc;

//----------------------------------------------------------------
// ShowMsgSfl - Write message subfile control
//----------------------------------------------------------------
Dcl-Proc ShowMsgSfl;
   If AdmMsgPending;
      SflPgmQ = 'BOFCUS    ';
      MsgSflDsp = *Off;
      MsgSflClr = *On;
      Write MSGCTL;
      MsgSflClr = *Off;
      MsgSflDsp = *On;
      Write MSGCTL;
   EndIf;
End-Proc;

//----------------------------------------------------------------
// ClearMsgs - Remove all program messages
//----------------------------------------------------------------
Dcl-Proc ClearMsgs;
   If Not AdmMsgPending;
      Return;
   EndIf;
   ClearProgramMsgs('BOFCUS    ');
   MsgSflDsp = *Off;
   MsgSflClr = *On;
   Write MSGCTL;
   MsgSflClr = *Off;
   MsgSflDsp = *On;
   Write MSGCTL;
   MsgSflDsp = *Off;
   AdmMsgPending = *Off;
End-Proc;

//----------------------------------------------------------------
// RestoreSflOut - Restore subfile output fields & pink indicators
//----------------------------------------------------------------
Dcl-Proc RestoreSflOut;
   Dcl-Pi *N;
      Idx Int(5) Value;
   End-Pi;

   If Idx >= 1 And Idx <= CusCount;
      CUSTID   = CusArray(Idx).CustId;
      CUSNAME  = CusArray(Idx).CusName;
      CUSSTS   = CusArray(Idx).CusSts;
      CUSPHN   = CusArray(Idx).CusPhn;
      CRTDATE  = CusArray(Idx).CrtDate;
      CUSPAN   = CusArray(Idx).CusPan;
      CUSAADHR = CusArray(Idx).CusAadhr;
      CUSEMAIL = CusArray(Idx).CusEmail;
      CUSADDR  = CusArray(Idx).CusAddr;
      CUSDOB_CHR = %CHAR(CusArray(Idx).CusDob);
      CUSCITY  = CusArray(Idx).CusCity;

      In83 = (CUSSTS = 'A');
      In84 = (CUSSTS = 'I');
      CRTBY    = CusArray(Idx).CrtBy;

      Col1Hi = *Off;
      Col2Hi = *Off;
      Col3Hi = *Off;
      Col4Hi = *Off;
      Col5Hi = *Off;
      Col6Hi = *Off;
   EndIf;
End-Proc;







