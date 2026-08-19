**FREE
//================================================================
// Program     : BOFACC
// Description : Bank Officer - Account Management
// Calls       : MGTSRV   (GetAccSflData)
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
Dcl-Pr LoadFooter End-Pr;
Dcl-Pr ReLoadSfl End-Pr;
Dcl-Pr ProcessOptions End-Pr;
Dcl-Pr DisplayAccount;
   InAcctNo Char(8) Const;
End-Pr;
Dcl-Pr RestoreSflOut;
   Idx Int(5) Value;
End-Pr;
Dcl-Pr EditAccount Ind;
   InAcctNo Char(8) Const;
End-Pr;
Dcl-Pr AddAccount End-Pr;
Dcl-Pr ClearAccInd End-Pr;
Dcl-Pr ClearAccDtl End-Pr;
Dcl-Pr ValidateAcc End-Pr;
Dcl-Pr SendMsg End-Pr;
Dcl-Pr ShowMsgSfl End-Pr;
Dcl-Pr ClearMsgs End-Pr;
Dcl-Pr ShowAccTypLkp End-Pr;

// --- File Declaration ---
Dcl-F LOGINDSPF WorkStn Ignore(BOF3DSP) IndDs(Info)
                Sfile(BOF2SFL:Rrn)
                Sfile(IACSFL:IacRrn)
                Sfile(F4SFL:F4Rrn);
Dcl-ds Info;
   Exit          Ind Pos(3);
   In04          Ind Pos(4);
   Refresh       Ind Pos(5);
   In06          Ind Pos(6);
   CANCEL        Ind Pos(12);
   In30          Ind Pos(30);
   In31          Ind Pos(31);
   In32          Ind Pos(32);
   In33          Ind Pos(33);
   In34          Ind Pos(34);
   In35          Ind Pos(35);
   In36          Ind Pos(36);
   In37          Ind Pos(37);
   In38          Ind Pos(38);
   In71          Ind Pos(71);
   In72          Ind Pos(72);
   In73          Ind Pos(73);
   In74          Ind Pos(74);
   In80          Ind Pos(80);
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
   In95          Ind Pos(95);
   Col1Hi        Ind Pos(61);
   Col2Hi        Ind Pos(62);
   Col3Hi        Ind Pos(63);
   MsgSflClr     Ind Pos(98);
   MsgSflDsp     Ind Pos(99);
   Col4Hi        Ind Pos(44);
   Col5Hi        Ind Pos(45);
   Col6Hi        Ind Pos(46);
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
   AddModeOnly   Ind Pos(65);
End-Ds;

// --- Global Variables ---
Dcl-S BatchCancelled Ind Inz(*Off);
Dcl-S SavedAcctNo Char(8);
Dcl-Ds AccArray Likeds(AccSflData_t) Dim(9999);
Dcl-S AccCount Int(10);
Dcl-S LoopI    Int(10);
Dcl-S SearchLoop Int(10);
Dcl-S OptOrder  Char(1) Dim(10);
Dcl-S OrderCnt  Int(5) Inz(0);
Dcl-S OrdIdx    Int(5) Inz(0);
Dcl-S CurOptTyp Char(1);
Dcl-S OptFound  Ind Inz(*Off);
Dcl-S OptJ      Int(5) Inz(0);
Dcl-S Rrn      Int(5)  Inz(0);
Dcl-S IacRrn   Int(5)  Inz(0);
Dcl-S F4Rrn    Int(5)  Inz(0);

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
Dcl-S SelAcctNo Char(8) Dim(9999);
Dcl-S InactIds  Char(8) Dim(9999);
Dcl-S RtnInd    Ind;
Dcl-S ValidAdd  Ind Inz(*On);

Dcl-S Old_AF_1 Like(AF_1);
Dcl-S Old_AF_2 Like(AF_2);
Dcl-S Old_AF_3 Like(AF_3);
Dcl-S Old_AF_4 Like(AF_4);
Dcl-S Old_AF_5 Like(AF_5);

// --- Entry Parameter ---
Dcl-Pi BOFACC;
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
   AddAccount();
   *InLr = *On;
   Return;
EndIf;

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
   Exfmt BOF2CTL;
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   ClearMsgs();

   Select;
      When Exit Or Cancel;
         Leave;
      When Refresh;
         Clear AF_1;
         Clear AF_2;
         Clear AF_3;
         Clear AF_4;
         Clear AF_5;
         SelCount = 0;
         LoadHeader();
      Other;
         If AccCount > 0;
            ProcessOptions();
         EndIf;
         If In30 = *On Or AccCount = 0 Or
            AF_1 <> Old_AF_1 Or AF_2 <> Old_AF_2 Or
            AF_3 <> Old_AF_3 Or AF_4 <> Old_AF_4 Or
            AF_5 <> Old_AF_5;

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
   DTITLE = '    ACCOUNT MANAGEMENT';
   ReLoadSfl();
End-Proc;

Dcl-Proc LoadFooter;
   DCOMFTR = 'F3=Exit   F5=Refresh';
End-Proc;

Dcl-Proc ReLoadSfl;
   Dcl-S FoundPos Int(5) Inz(0);

   // Check for matching records BEFORE clearing the SFL.
   // If none found, keep the existing SFL content and just show the message.
   AccCount = GetAccSflData(AccArray:
                            AF_1:AF_2:AF_3:AF_4:AF_5:
                            d'0001-01-01':%Date());

   Flt1Ri = *Off;
   Flt2Ri = *Off;
   Flt3Ri = *Off;
   Flt4Ri = *Off;
   Flt5Ri = *Off;

   If AccCount = 0;
      Flt1Ri = (AF_1 <> *Blanks);
      Flt2Ri = (AF_2 <> *Blanks);
      Flt3Ri = (AF_3 <> *Blanks);
      Flt4Ri = (AF_4 <> *Blanks);
      Flt5Ri = (AF_5 <> *Blanks);
      AdmMsgId = 'ADM0023';
      SendMsg();
      Return;
   EndIf;

   // Records found: clear the SFL and reload
   SflClr    = *On;
   SflDsp    = *Off;
   SflDspCtl = *Off;
   Rrn       = 0;
   Write BOF2CTL;
   SflClr = *Off;

   For LoopI = 1 To AccCount;
      CUSTID   = AccArray(LoopI).CustId;
      ACCTNO   = AccArray(LoopI).AcctNo;
      ACCTYP   = AccArray(LoopI).AccTyp;
      BALANCE  = %Char(AccArray(LoopI).Balance);
      ACTOPNDT = AccArray(LoopI).ActOpnDt;
      ACTSTS   = AccArray(LoopI).ActSts;
      NOMNAME  = AccArray(LoopI).NomName;
      NOMREL   = AccArray(LoopI).NomRel;
      CRTBY    = AccArray(LoopI).CrtBy;

      In83 = (ACTSTS = 'A');
      In84 = (ACTSTS = 'I');

      Col1Hi = *Off;
      Col2Hi = *Off;
      Col3Hi = *Off;
      Col4Hi = *Off;
      Col5Hi = *Off;

      Rrn = Rrn + 1;
      OptCursor = *Off;
      If %Trim(SavedAcctNo) <> *Blanks And
         AccArray(LoopI).AcctNo = SavedAcctNo;
         FoundPos = Rrn;
      EndIf;

      Clear DOPT;
      SflNxtChg = *Off;
      OptRevImg = *Off;

      For SearchLoop = 1 To SelCount;
         If SelOpt(SearchLoop) <> *Blanks And SelAcctNo(SearchLoop) = ACCTNO;
            DOPT = SelOpt(SearchLoop);
            SflNxtChg = *On;
            Leave;
         EndIf;
      EndFor;
      SFLRRN = Rrn;
      Write BOF2SFL;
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

   Old_AF_1 = AF_1;
   Old_AF_2 = AF_2;
   Old_AF_3 = AF_3;
   Old_AF_4 = AF_4;
   Old_AF_5 = AF_5;
   Clear SavedAcctNo;
 End-Proc;

Dcl-Proc ProcessOptions;
   Dcl-S NeedReload    Ind Inz(*Off);
   Dcl-S CurSelRrn     Int(5);
   Dcl-S WorkAcctNo    Char(8);
   Dcl-S WorkCustId    Char(8);
   Dcl-S ActiveLoanCnt Int(10);
   Dcl-S TmpOpt        Char(1);
   Dcl-S TmpRrn        Int(5);
   Dcl-S TmpAcctNo     Char(8);

   InvalidOpt = *Off;
   ErrRrn     = 9999;
   SelCount   = 0;
   IacRrn     = 0;

   Dow *On;
      ReadC BOF2SFL;
      If %Eof;
         Leave;
      EndIf;

      RestoreSflOut(SFLRRN);

      If DOPT = *Blanks;
         OptCursor = *Off;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         RestoreSflOut(SFLRRN);
         Update BOF2SFL;
         Iter;
      EndIf;

      If DOPT = '2' Or DOPT = '5' Or (DOPT = '4' And ACTSTS <> 'I');
         If DOPT = '4';
            WorkCustId = CUSTID;
            Exec Sql SELECT COUNT(*) INTO :ActiveLoanCnt
                     FROM LOANPF
                     WHERE CUSTID = :WorkCustId AND LOANSTS = 'A';
            If ActiveLoanCnt > 0;
               AdmMsgId = 'ADM0031';
               SendMsg();
               OptCursor = *Off;
               SflNxtChg = *On;
               OptRevImg = *On;
               RestoreSflOut(SFLRRN);
               Update BOF2SFL;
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
         SelAcctNo(SelCount) = AccArray(SFLRRN).AcctNo;
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *Off;
         RestoreSflOut(SFLRRN);
         Update BOF2SFL;
      ElseIf DOPT = '4' And ACTSTS = 'I';
         AdmMsgId = 'ADM0034';
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         RestoreSflOut(SFLRRN);
         Update BOF2SFL;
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
         Update BOF2SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
         Chain ErrRrn BOF2SFL;
         If %Found;
            RestoreSflOut(ErrRrn);
            OptCursor = *On;
            OptRevImg = *On;
            SflNxtChg = *On;
            Update BOF2SFL;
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

               TmpAcctNo        = SelAcctNo(LoopI);
               SelAcctNo(LoopI) = SelAcctNo(OptJ);
               SelAcctNo(OptJ)  = TmpAcctNo;
            EndIf;
         EndFor;
      EndFor;
   EndIf;

   For LoopI = 1 To SelCount;
      CurSelRrn = SelRrn(LoopI);
      Chain CurSelRrn BOF2SFL;
      If %Found;
         RestoreSflOut(CurSelRrn);
         DOPT = *Blanks;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         Update BOF2SFL;

         SavedAcctNo = ACCTNO;
         Select;
            When SelOpt(LoopI) = '2';  // Edit
               AddModeOnly = *Off;
               RtnInd = EditAccount(ACCTNO);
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
               DisplayAccount(ACCTNO);
               SelOpt(LoopI) = *Blanks;
               If Cancel;
                  CURPOS = CurSelRrn;
                  Cancel = *Off;
                  Leave;
               EndIf;

            When SelOpt(LoopI) = '4';  // Inactive
               If IacRrn = 0;
                  DFILE = 'ACCPF';
                  DLIB  = '*LIBL';
                  ICTHDG = 'Account No    Customer ID                         ' +
                           'Status   Type';
                  IacSflClr = *On;
                  Write INACTL;
                  IacSflClr = *Off;
               EndIf;
               IacRrn += 1;
               InactIds(IacRrn) = ACCTNO;
               IACID = ACCTNO;
               IACNAME = CUSTID;
               IACSTS = ACTSTS;
               IACROLE = ACCTYP;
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
            WorkAcctNo = InactIds(LoopI);
            If LoopI = 1;
               SavedAcctNo = WorkAcctNo;
            EndIf;
            RtnInd = BofInactivateAccount(WorkAcctNo);
            If RtnInd = *On;
               WriteAudit(%Subst(UserId:1:8):'INAACC':WorkAcctNo:
                          '-':'Inactive Account':'S');
            Else;
               WriteAudit(%Subst(UserId:1:8):'INAACC':WorkAcctNo:
                          '-':'Delete Failed':'F');
            EndIf;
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
               Chain SelRrn(OptJ) BOF2SFL;
               If %Found;
                  DOPT = '4';
                  SflNxtChg = *On;
                  Update BOF2SFL;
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
// ClearAccInd - Clear display attributes
//----------------------------------------------------------------
Dcl-Proc ClearAccInd;
   In31 = *Off;
   In32 = *Off;
   In33 = *Off;
   In34 = *Off;
End-Proc;

//----------------------------------------------------------------
// ClearAccDtl - Clear detail fields for Add mode
//----------------------------------------------------------------
Dcl-Proc ClearAccDtl;
   Clear CUSTID;
   Clear ACCTNO;
   Clear ACCTYP;
   Clear NOMNAME;
   Clear NOMREL;
   BALANCE = '0.00';
   ACTOPNDT = %Date();
   RDACTSTS = 1;
   DSPACTSTS = 'Active  ';
End-Proc;

//----------------------------------------------------------------
// ValidateAcc - Validate input before Insert/Update
//----------------------------------------------------------------
Dcl-Proc ValidateAcc;
   Dcl-S AlphaChars Char(53);
   Dcl-S ValidCus Ind;
   Dcl-S wCustId  Char(8);

   AlphaChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz ';

   ClearAccInd();
   ValidAdd = *On;

   If ValidAdd;
       Select;
       // 2. ACCTYP Validation
       When %Trim(ACCTYP) = *Blanks;
          AdmMsgId = 'ADM0005';
          In32 = *On;
          SendMsg();
          ValidAdd = *Off;

       // 3. NOMNAME Validation
       When %Trim(NOMNAME) = *Blanks;
          AdmMsgId = 'ADM0005';
          In33 = *On;
          SendMsg();
          ValidAdd = *Off;
       When %Check(AlphaChars:%Trim(NOMNAME)) > 0;
          AdmMsgId = 'ADM0008';
          In33 = *On;
          SendMsg();
          ValidAdd = *Off;

       // 4. NOMREL Validation
       When %Trim(NOMREL) = *Blanks;
          AdmMsgId = 'ADM0005';
          In34 = *On;
          SendMsg();
          ValidAdd = *Off;
       When %Check(AlphaChars:%Trim(NOMREL)) > 0;
          AdmMsgId = 'ADM0008';
          In34 = *On;
          SendMsg();
          ValidAdd = *Off;
       EndSl;
   EndIf;
End-Proc;

//----------------------------------------------------------------
// AddAccount - Create a new account (F6)
//----------------------------------------------------------------
Dcl-Proc AddAccount;
   Dcl-S NewId Char(8);
   Dcl-S InitialCustId Char(8);
   Dcl-Ds AccDet Likeds(BofAccDetail_t);
   Dcl-S ExistAccCnt Int(10);

   ClearAccDtl();

   // Generate Next Account No and Customer ID
   BofGetNextAccId(NewId);
   ACCTNO = NewId;

   If g_ActionCall;
      CUSTID = pCustId;
   Else;
      BofGetNextCustId(CUSTID);
   EndIf;
   InitialCustId = CUSTID;

   // One-Account-Per-Customer Check
   If g_ActionCall;
      Exec Sql SELECT COUNT(*) INTO :ExistAccCnt FROM ACCPF WHERE CUSTID = :InitialCustId;
      If ExistAccCnt > 0;
         AdmMsgId = 'ADM0032';
         SendMsg();
         pAction = 'N';
         Cancel = *Off;
         Return;
      EndIf;
   EndIf;


   In89 = *Off;  // Unprotect input fields
   In85 = *On;   // Protect ID
   In80 = *On;   // Hide Account Type underline
   AddModeOnly = *On;

   DSUBTITLE = '        ADD MODE';

   Dow Not Exit And Not Cancel;
      ShowMsgSfl();
      Exfmt BOF2DSP;
      ClearMsgs();

      If Exit Or Cancel;
         Leave;
      EndIf;
      If Refresh;
         Refresh = *Off;
         ClearAccInd();
         ClearAccDtl();
         ACCTNO = NewId;
         CUSTID = InitialCustId;
         Iter;
      EndIf;
      If In04;
         In04 = *Off;
         If FLD = 'ACCTYP';
            ShowAccTypLkp();
         EndIf;
         Iter;
      EndIf;

       // Always force Active status in Add Mode
       RDACTSTS = 1;
       DSPACTSTS = 'Active  ';

       ValidateAcc();
       If Not ValidAdd;
          Iter;
       EndIf;
      // Map screen to data structure
      AccDet.AcctNo   = ACCTNO;
      AccDet.CustId   = CUSTID;
      AccDet.AccTyp   = ACCTYP;
      AccDet.ActOpnDt = ACTOPNDT;
      If RDACTSTS = 1;
         AccDet.ActSts = 'A';
      Else;
         AccDet.ActSts = 'I';
      EndIf;
      AccDet.NomName  = NOMNAME;
      AccDet.NomRel   = NOMREL;
      AccDet.CrtBy    = AdminUsrId;
      AccDet.Balance  = 0;

      If BofInsertAcc(AccDet);
         AdmMsgId = 'ADM0007';
         SendMsg();
         WriteAudit(%Subst(UserId:1:8):'ADDACC':ACCTNO:
                    '-':'Account Created':'S');
         If g_ActionCall;
            pAction = 'Y';
         EndIf;
         Leave;
      Else;
         // Handle Insert Failure
         WriteAudit(%Subst(UserId:1:8):'ADDACC':ACCTNO:
                    '-':'Add Failed':'F');
         AdmMsgId = 'ADM0006';
         SendMsg();
         Iter;
      EndIf;
   EndDo;
    Cancel = *Off;
    Refresh = *Off;
End-Proc;

//----------------------------------------------------------------
// EditAccount - Editable view
//----------------------------------------------------------------
Dcl-Proc EditAccount;
   Dcl-Pi *N Ind;
      InAcctNo Char(8) Const;
   End-Pi;

   Dcl-S RtnVal Ind Inz(*Off);

   Dcl-S wAcctNo   Char(8);
   Dcl-S wCustId   Char(8);
   Dcl-S wAccTyp   Char(10);
   Dcl-S wActOpnDt Date;
   Dcl-S wActSts   Char(1);
   Dcl-S wNomName  Char(30);
   Dcl-S wNomRel   Char(15);
   Dcl-S wCrtBy    Char(20);

   Dcl-S oCustId   Char(8);
   Dcl-S oAccTyp   Char(10);
   Dcl-S oActSts   Char(1);
   Dcl-S oNomName  Char(30);
   Dcl-S oNomRel   Char(15);

   Dcl-S SameData  Ind;
   Dcl-S SearchLoop Int(10);
   Dcl-Ds AccDet   Likeds(BofAccDetail_t);
   Dcl-S RtnInd    Ind;

   Exec Sql
      SELECT ACCTNO, CUSTID, ACCTYP, ACTOPNDT, ACTSTS,
             NOMNAME, NOMREL, CRTBY
      INTO :wAcctNo, :wCustId, :wAccTyp, :wActOpnDt, :wActSts,
           :wNomName, :wNomRel, :wCrtBy
      FROM ACCPF
      WHERE ACCTNO = :InAcctNo;

   If SQLCODE = 0;
      CUSTID   = wCustId;
      ACCTNO   = wAcctNo;
      ACCTYP   = wAccTyp;
      ACTOPNDT = wActOpnDt;
      NOMNAME  = wNomName;
      NOMREL   = wNomRel;

      BALANCE = '0.00';

      If wActSts = 'A';
         RDACTSTS = 1;
         DSPACTSTS = 'Active  ';
      Else;
         RDACTSTS = 2;
         DSPACTSTS = 'Inactive';
      EndIf;

      oCustId  = wCustId;
      oAccTyp  = wAccTyp;
      oActSts  = wActSts;
      oNomName = wNomName;
      oNomRel  = wNomRel;

      In89 = *Off;  // Allow editing
      In85 = *On;   // Protect ID
      In80 = *On;   // Hide Account Type underline
      AddModeOnly = *Off;
      DSUBTITLE = '        EDIT MODE';
      DCOMFTR = 'F3=Exit   F5=Refresh   F12=Cancel';
      Write COMFTR;

      Dow Not Exit And Not Cancel;
         ShowMsgSfl();
         Exfmt BOF2DSP;
         ClearMsgs();

         If Exit Or Cancel;
            Leave;
         EndIf;
         If Refresh;
            Refresh = *Off;
            ClearAccInd();
            CUSTID   = oCustId;
            ACCTYP   = oAccTyp;
            NOMNAME  = oNomName;
            NOMREL   = oNomRel;
            If oActSts = 'A';
               RDACTSTS = 1;
            Else;
               RDACTSTS = 2;
            EndIf;
            Iter;
         EndIf;
         If In04;
            In04 = *Off;
            If FLD = 'ACCTYP';
               ShowAccTypLkp();
            EndIf;
            Iter;
         EndIf;

         wCustId  = CUSTID;
         wAccTyp  = ACCTYP;
         wNomName = NOMNAME;
         wNomRel  = NOMREL;
         If RDACTSTS = 1;
            wActSts = 'A';
         Else;
            wActSts = 'I';
         EndIf;

         SameData = *On;
         If wCustId <> oCustId Or
            wAccTyp <> oAccTyp Or
            wNomName <> oNomName Or
            wNomRel <> oNomRel Or
            wActSts <> oActSts;
            SameData = *Off;
         EndIf;

         If SameData = *On;
            AdmMsgId = 'ADM0016'; // Nothing to change
            SendMsg();
            Iter;
         EndIf;

         ValidateAcc();
         If Not ValidAdd;
            Iter;
         EndIf;

         AccDet.AcctNo  = InAcctNo;
         AccDet.CustId  = wCustId;
         AccDet.AccTyp  = wAccTyp;
         AccDet.NomName = wNomName;
         AccDet.NomRel  = wNomRel;
         AccDet.ActSts  = wActSts;

         RtnInd = BofUpdateAccount(AccDet);
         If RtnInd;

            For SearchLoop = 1 To AccCount;
               If AccArray(SearchLoop).AcctNo = InAcctNo;
                  AccArray(SearchLoop).CustId  = CUSTID;
                  AccArray(SearchLoop).AccTyp  = ACCTYP;
                  AccArray(SearchLoop).ActSts  = wActSts;
                  AccArray(SearchLoop).NomName = NOMNAME;
                  AccArray(SearchLoop).NomRel  = NOMREL;
                  Leave;
               EndIf;
            EndFor;
            WriteAudit(%Subst(UserId:1:8):'UPDACC':InAcctNo:
                       '-':'Account Updated':'S');
            AdmMsgId = 'ADM0017';
            SendMsg();
            RtnVal = *On;
            Leave;
         Else;
            WriteAudit(%Subst(UserId:1:8):'UPDACC':InAcctNo:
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
// DisplayAccount - Read-only view
//----------------------------------------------------------------
Dcl-Proc DisplayAccount;
   Dcl-Pi *N;
      InAcctNo Char(8) Const;
   End-Pi;

   Dcl-S wAcctNo   Char(8);
   Dcl-S wCustId   Char(8);
   Dcl-S wAccTyp   Char(10);
   Dcl-S wActOpnDt Date;
   Dcl-S wActSts   Char(1);
   Dcl-S wNomName  Char(30);
   Dcl-S wNomRel   Char(15);
   Dcl-S wCrtBy    Char(20);

   Exec Sql
      SELECT ACCTNO, CUSTID, ACCTYP, ACTOPNDT, ACTSTS,
             NOMNAME, NOMREL, CRTBY
      INTO :wAcctNo, :wCustId, :wAccTyp, :wActOpnDt, :wActSts,
           :wNomName, :wNomRel, :wCrtBy
      FROM ACCPF
      WHERE ACCTNO = :InAcctNo;

   If SQLCODE = 0;
      CUSTID   = wCustId;
      ACCTNO   = wAcctNo;
      ACCTYP   = wAccTyp;
      ACTOPNDT = wActOpnDt;
      NOMNAME  = wNomName;
      NOMREL   = wNomRel;
      BALANCE = '0.00';

      If wActSts = 'A';
         RDACTSTS = 1;
         DSPACTSTS = 'Active  ';
      Else;
         RDACTSTS = 2;
         DSPACTSTS = 'Inactive';
      EndIf;

      In89 = *On;  // Protect all fields
      In85 = *On;  // Protect ID
      In80 = *On;  // Hide Account Type underline
      DSUBTITLE = '       VIEW MODE';
      DCOMFTR = 'F3=Exit   F12=Cancel';
      Write COMFTR;
      Dow Not Exit And Not Cancel;
         ShowMsgSfl();
         Exfmt BOF2DSP;
         ClearMsgs();

         If Exit Or Cancel;
            Leave;
         EndIf;
         Leave;
      EndDo;
   EndIf;
End-Proc;



//----------------------------------------------------------------
// SendMsg - Send message to program message queue
//----------------------------------------------------------------
Dcl-Proc SendMsg;
   MsgSflDsp = *On;
   SendProgramMsg(AdmMsgId:%Trim(AdmMsgData):'BOFACC    ');
   AdmMsgPending = *On;
   Clear AdmMsgData;
   Clear AdmMsgId;
End-Proc;

//----------------------------------------------------------------
// ShowMsgSfl - Write message subfile control
//----------------------------------------------------------------
Dcl-Proc ShowMsgSfl;
   If AdmMsgPending;
      SflPgmQ = 'BOFACC    ';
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
   ClearProgramMsgs('BOFACC    ');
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
// ShowAccTypLkp - F4 Prompt for Account Type
//----------------------------------------------------------------
Dcl-Proc ShowAccTypLkp;
   Dcl-S AccTypes Char(20) Dim(3);
   Dcl-S i Int(10);
   Dcl-S SelCnt Int(10);
   Dcl-S ErrFlg Ind;
   Dcl-S ErrCnt Int(10);
   Dcl-S SelRRNs Int(10) Dim(99);
   Dcl-S ErrRRNs Int(10) Dim(99);
   Dcl-S LkpI Int(10);
   Dcl-S SelectedAcct Char(20);

   AccTypes(1) = 'SAVINGS';
   AccTypes(2) = 'CURRENT';
   AccTypes(3) = 'SALARY';

   Refresh = *On;
   Dou Not Refresh;
      Refresh = *Off;

      In73 = *On;  // Clear
      In71 = *Off;
      In72 = *Off;
      F4TITLE = '   Select Acct';
      F4COL   = 'Account Type';
      Write F4WDW;
      Write F4CTL;
      In73 = *Off;
      In71 = *On;
      In72 = *On;
      In74 = *On;

      F4Rrn = 0;
      For i = 1 to 3;
         RCMNFLD = AccTypes(i);
         ROPTION = *Blanks;
         SflNxtChg = *Off;
         In95 = *Off;
         F4Rrn += 1;
         Write F4SFL;
      EndFor;

      ROPTION = *Blanks;
      F4ERR = *Blanks;

      Dow 1=1;
         Write F4WDW;
         Exfmt F4CTL;
         F4ERR = *Blanks;

         If Cancel;
            Leave;
         EndIf;
         If Exit;
            Leave;
         EndIf;
         If Refresh;
            Leave;
         EndIf;

      SelCnt = 0;
      ErrCnt = 0;
      ErrFlg = *Off;

      ReadC F4SFL;
      Dow Not %Eof(LOGINDSPF);
         If ROPTION = '1';
            SelCnt += 1;
            SelRRNs(SelCnt) = F4Rrn;
            SelectedAcct = RCMNFLD;
         ElseIf ROPTION <> *Blanks;
            ErrFlg = *On;
            ErrCnt += 1;
            ErrRRNs(ErrCnt) = F4Rrn;
         Else;
            SflNxtChg = *Off;
            In95 = *Off;
            Update F4SFL;
         EndIf;
         ROPTION = *Blanks;
         ReadC F4SFL;
      EndDo;

      If ErrFlg Or SelCnt > 1;
         If ErrCnt > 0;
            For LkpI = 1 to ErrCnt;
               F4Rrn = ErrRRNs(LkpI);
               Chain F4Rrn F4SFL;
               If %Found;
                  SflNxtChg = *On;
                  In95 = *On;
                  Update F4SFL;
               EndIf;
            EndFor;
         EndIf;
         If SelCnt > 0;
            For LkpI = 1 to SelCnt;
               F4Rrn = SelRRNs(LkpI);
               Chain F4Rrn F4SFL;
               If %Found;
                  SflNxtChg = *On;
                  If SelCnt > 1;
                     In95 = *On;
                  Else;
                     In95 = *Off;
                  EndIf;
                  Update F4SFL;
               EndIf;
            EndFor;
         EndIf;
         F4ERR = 'Invalid Option';
         Iter;
      EndIf;

      If SelCnt = 1;
         ACCTYP = SelectedAcct;
         Cancel = *On; // To exit the outer Dou loop properly! Wait, we can just Leave
         Leave;
      EndIf;
   EndDo;
   EndDo;
   Cancel = *Off;
End-Proc;

//----------------------------------------------------------------
// RestoreSflOut - Restore subfile output fields & pink indicators
//----------------------------------------------------------------
Dcl-Proc RestoreSflOut;
   Dcl-Pi *N;
      Idx Int(5) Value;
   End-Pi;

   If Idx >= 1 And Idx <= AccCount;
      CUSTID   = AccArray(Idx).CustId;
      ACCTNO   = AccArray(Idx).AcctNo;
      ACCTYP   = AccArray(Idx).AccTyp;
      BALANCE  = %Char(AccArray(Idx).Balance);
      ACTOPNDT = AccArray(Idx).ActOpnDt;
      ACTSTS   = AccArray(Idx).ActSts;
      NOMNAME  = AccArray(Idx).NomName;
      NOMREL   = AccArray(Idx).NomRel;
      CRTBY    = AccArray(Idx).CrtBy;

      In83 = (ACTSTS = 'A');
      In84 = (ACTSTS = 'I');

      Col1Hi = *Off;
      Col2Hi = *Off;
      Col3Hi = *Off;
      Col4Hi = *Off;
      Col5Hi = *Off;
   EndIf;
End-Proc;







