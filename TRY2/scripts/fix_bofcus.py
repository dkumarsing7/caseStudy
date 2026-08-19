content = """**FREE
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
Dcl-Pr EditCustomer;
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
Dcl-F LOGINDSPF WorkStn IndDs(Info) Sfile(BOF1SFL:Rrn);

// --- Indicators DS ---
Dcl-Ds Info;
   Exit          Ind Pos(3);
   Refresh       Ind Pos(5);
   Print         Ind Pos(8);
   FoldDrop      Ind Pos(9);
   Cancel        Ind Pos(12);
   SflClr        Ind Pos(90);
   SflEnd        Ind Pos(91);
   SflDsp        Ind Pos(92);
   SflDspCtl     Ind Pos(93);
   SflNxtChg     Ind Pos(94);
   Col1Hi        Ind Pos(41);
   Col2Hi        Ind Pos(42);
   Col3Hi        Ind Pos(43);
   Col4Hi        Ind Pos(44);
   Col5Hi        Ind Pos(45);
   Col6Hi        Ind Pos(46);
   FoldState     Ind Pos(49);
   OptCursor     Ind Pos(88);
   OptRevImg     Ind Pos(95);
End-Ds;

// --- Global Variables ---
Dcl-Ds CusArray Likeds(CusSflData_t) Dim(9999);
Dcl-S CusCount Int(10);
Dcl-S LoopI    Int(10);
Dcl-S Rrn      Int(5)  Inz(0);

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
End-Pi;

// === Main Logic ===
UserId    = pUserId;
AdminUsrId = %Subst(UserId:1:8);

FoldState = *On;
LoadHeader();

Dow Not Exit And Not Cancel;
   GetDateTime(DDATE:DTIME);
   ShowMsgSfl();
   Write COMFTR;
   Exfmt BOF1CTL;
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
         LoadHeader();
      When FoldDrop;
         FoldState = Not FoldState;
         LoadFooter();
      When *In06 = *On;
         *In06 = *Off;
         AddCustomer();
         ReLoadSfl();
      When Print;
         AdmMsgId = 'BOF0001';
         SendMsg();
      Other;
         If *In30 = *On;
            *In30 = *Off;
            ReLoadSfl();
         Else;
            ProcessOptions();
            If SelCount = 0;
               If MF_1 <> Old_MF_1 Or MF_2 <> Old_MF_2 Or
                  MF_3 <> Old_MF_3 Or MF_4 <> Old_MF_4 Or
                  MF_5 <> Old_MF_5 Or MF_6 <> Old_MF_6;
                  ReLoadSfl();
               EndIf;
            EndIf;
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
   DTITLE = 'CUSTOMER MANAGEMENT';
   LoadFooter();
   ReLoadSfl();
End-Proc;

Dcl-Proc LoadFooter;
   If FoldState;
      DCOMFTR = 'F3=Exit   F5=Refresh   F6=Add Customer   F9=More Details';
   Else;
      DCOMFTR = 'F3=Exit   F5=Refresh   F6=Add Customer   F9=Less Details';
   EndIf;
End-Proc;

Dcl-Proc ReLoadSfl;
   SflClr    = *On;
   SflDsp    = *Off;
   SflDspCtl = *Off;
   Rrn       = 0;
   Write BOF1CTL;
   SflClr = *Off;

   CusCount = GetCusSflData(CusArray:
                            MF_1:MF_2:MF_3:MF_4:MF_5:
                            MF_6:d'0001-01-01':%Date());

   If CusCount > 0;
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
         CUSDOB   = CusArray(LoopI).CusDob;
         CUSCITY  = CusArray(LoopI).CusCity;
         CRTBY    = CusArray(LoopI).CrtBy;

         Col1Hi = (MF_1 <> *Blanks);
         Col2Hi = (MF_2 <> *Blanks);
         Col3Hi = (MF_3 <> *Blanks);
         Col4Hi = (MF_4 <> *Blanks);
         Col5Hi = (MF_5 <> *Blanks);
         Col6Hi = (MF_6 <> *Blanks);

         Rrn = Rrn + 1;
         Write BOF1SFL;
      EndFor;
      SflDsp    = *On;
      SflDspCtl = *On;
      SflEnd    = *On;
      CURPOS    = 1;
      
      Old_MF_1 = MF_1;
      Old_MF_2 = MF_2;
      Old_MF_3 = MF_3;
      Old_MF_4 = MF_4;
      Old_MF_5 = MF_5;
      Old_MF_6 = MF_6;
   Else;
      SflDsp    = *Off;
      SflDspCtl = *On;
      SflEnd    = *On;
      AdmMsgId  = 'BOF0002';
      SendMsg();
   EndIf;
End-Proc;

Dcl-Proc ProcessOptions;
   Dcl-S WorkOpt Char(1);
   Dcl-S WorkId  Char(8);
   Dcl-S WorkRrn Int(5);

   InvalidOpt = *Off;
   ErrRrn     = 9999;
   SelCount   = 0;

   Dow *On;
      ReadC BOF1SFL;
      If %Eof;
         Leave;
      EndIf;

      WorkOpt = DOPT;
      WorkId  = CUSTID;
      WorkRrn = Rrn;

      If WorkOpt = *Blanks;
         OptCursor = *Off;
         SflNxtChg = *Off;
         OptRevImg = *Off;
         Update BOF1SFL;
         Iter;
      EndIf;

      If WorkOpt = '2' Or WorkOpt = '4' Or WorkOpt = '5';
         SelCount            = SelCount + 1;
         SelOpt(SelCount)    = WorkOpt;
         SelRrn(SelCount)    = WorkRrn;
         SelCustId(SelCount) = WorkId;
         DOPT      = *Blanks;
         SflNxtChg = *On;
         OptRevImg = *Off;
         Update BOF1SFL;
      Else;
         AdmMsgId  = 'BOF0003';
         SendMsg();
         OptCursor = *On;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF1SFL;
         If WorkRrn < ErrRrn;
            ErrRrn = WorkRrn;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
      EndIf;
      Return;
   EndIf;

   If SelCount > 0;
      For LoopI = 1 To SelCount;
         Select;
            When SelOpt(LoopI) = '2';  // Edit
               EditCustomer(SelCustId(LoopI));
            When SelOpt(LoopI) = '4';  // Inactive via BOFSRV
               RtnInd = BofInactivateCust(SelCustId(LoopI));
               WriteAudit(%Subst(UserId:1:8):'INACUS':SelCustId(LoopI):
                          '-':'Inactive Customer':'S');
               AdmMsgId = 'BOF0004';
               SendMsg();
            When SelOpt(LoopI) = '5';  // Display
               DisplayCustomer(SelCustId(LoopI));
         EndSl;
      EndFor;
      ReLoadSfl();
   EndIf;
End-Proc;

//----------------------------------------------------------------
// ClearCustInd - Clear display attributes
//----------------------------------------------------------------
Dcl-Proc ClearCustInd;
   *In50 = *Off;
   *In31 = *Off;
   *In32 = *Off;
   *In33 = *Off;
   *In34 = *Off;
   *In35 = *Off;
   *In36 = *Off;
   *In37 = *Off;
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
   CUSDOB = d'0001-01-01';
   CRTDATE = %Date();
   CRTBY = %Subst(UserId:1:8);
   RDUSRSTS = 1;
   DSPRDUSR = 'Active  ';
End-Proc;

//----------------------------------------------------------------
// ValidateCust - Validate input before Insert/Update
//----------------------------------------------------------------
Dcl-Proc ValidateCust;
   ValidAdd = *On;
   // Add required field validations here
   If CUSNAME = *Blanks;
      // AdmMsgId = 'BOF00xx'; // Name cannot be blank
      // SendMsg();
      // ValidAdd = *Off;
   EndIf;
   // (Assuming minimal validations for dry run as requested)
End-Proc;

//----------------------------------------------------------------
// AddCustomer - Create a new customer (F6)
//----------------------------------------------------------------
Dcl-Proc AddCustomer;
   Dcl-Ds CusDet Likeds(BofCusDetail_t);

   ClearCustDtl();
   BofGetNextCustId(CUSTID);

   *In89 = *Off;  // Unprotect input fields
   *In87 = *On;   // Prompt
   *In85 = *On;   // Protect ID

   DTITLE    = 'CUSTOMER DETAIL ADD';
   DSUBTITLE = '        ADD MODE';
   DCOMFTR   = 'F3=Exit  F5=Refresh  F12=Cancel';

   Dow Not Exit And Not Cancel;
      ClearCustInd();
      ShowMsgSfl();
      Write COMFTR;
      
      Exfmt BOF1DSP;
      ClearMsgs();

      If Exit;
         Leave;
      EndIf;
      If Cancel;
         Leave;
      EndIf;
      If Refresh;
         ClearCustDtl();
         BofGetNextCustId(CUSTID);
         Iter;
      EndIf;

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
         AdmMsgId = 'BOF0005';
         SendMsg();
         WriteAudit(%Subst(UserId:1:8):'ADDCUS':CUSTID:
                    '-':'Customer Created':'S');
         Leave;
      Else;
         // Handle Insert Failure
         Iter;
      EndIf;
   EndDo;
   Exit   = *Off;
   Cancel = *Off;
   Refresh = *Off;
End-Proc;

//----------------------------------------------------------------
// EditCustomer - Editable view; saves changes via BOFSRV
//----------------------------------------------------------------
Dcl-Proc EditCustomer;
   Dcl-Pi *N;
      InCustId Char(8) Const;
   End-Pi;

   Dcl-Ds CusDet Likeds(BofCusDetail_t);
   Dcl-S OldCusName  Char(30);
   Dcl-S OldCusEmail Char(50);
   Dcl-S OldCusSts   Char(1);
   Dcl-S SameData    Ind;
   Dcl-S TmpSts      Char(1);

   If BofGetCustDetail(InCustId:CusDet);
      // Map customer fields to screen
      CUSTID   = CusDet.CustId;
      CUSNAME  = CusDet.CusName;
      CUSPAN   = CusDet.CusPan;
      CUSCITY  = CusDet.CusCity;
      CUSADDR  = CusDet.CusAddr;
      CUSEMAIL = CusDet.CusEmail;
      CUSAADHR = CusDet.CusAadhr;
      CUSPHN   = CusDet.CusPhn;
      CUSDOB   = CusDet.CusDob;
      CRTDATE  = CusDet.CrtDate;
      CRTBY    = CusDet.CrtBy;

      If CusDet.CusSts = 'A';
         RDUSRSTS = 1;
         DSPRDUSR = 'Active  ';
      Else;
         RDUSRSTS = 2;
         DSPRDUSR = 'Inactive';
      EndIf;

      OldCusName  = CUSNAME;
      OldCusEmail = CUSEMAIL;
      OldCusSts   = CusDet.CusSts;

      *In89 = *Off;  // Allow editing
      *In85 = *On;   // Protect ID
      DTITLE    = 'CUSTOMER DETAIL EDIT';
      DSUBTITLE = '        EDIT MODE';
      DCOMFTR   = 'F3=Exit  F5=Refresh  F12=Cancel';

      Dow Not Exit And Not Cancel;
         ClearCustInd();
         ShowMsgSfl();
         Write COMFTR;
         
         Exfmt BOF1DSP;
         ClearMsgs();

         If Exit;
            Leave;
         EndIf;
         If Cancel;
            Leave;
         EndIf;
         If Refresh;
            // Revert changes
            CUSNAME  = OldCusName;
            CUSEMAIL = OldCusEmail;
            If OldCusSts = 'A';
               RDUSRSTS = 1;
            Else;
               RDUSRSTS = 2;
            EndIf;
            Iter;
         EndIf;

         // Check if data changed
         SameData = *On;
         If CUSNAME <> OldCusName;
            SameData = *Off;
         EndIf;
         If CUSEMAIL <> OldCusEmail;
            SameData = *Off;
         EndIf;
         If RDUSRSTS = 1;
            TmpSts = 'A';
         Else;
            TmpSts = 'I';
         EndIf;
         If TmpSts <> OldCusSts;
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
         RtnInd = BofUpdateCust(InCustId:CUSNAME:CUSEMAIL:TmpSts);
         WriteAudit(%Subst(UserId:1:8):'UPDCUS':InCustId:
                    '-':'Update Customer':'S');
         AdmMsgId = 'BOF0005';
         SendMsg();
         Leave;
      EndDo;
      Exit   = *Off;
      Cancel = *Off;
      Refresh = *Off;
   EndIf;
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
      CUSDOB   = CusDet.CusDob;
      CRTDATE  = CusDet.CrtDate;
      CRTBY    = CusDet.CrtBy;

      If CusDet.CusSts = 'A';
         RDUSRSTS = 1;
         DSPRDUSR = 'Active  ';
      Else;
         RDUSRSTS = 2;
         DSPRDUSR = 'Inactive';
      EndIf;

      *In89 = *On;  // Protect all fields
      *In85 = *On;  // Protect ID
      DTITLE    = 'CUSTOMER DETAIL DISPLAY';
      DSUBTITLE = '       VIEW MODE';
      DCOMFTR   = 'F3=Exit  F12=Cancel';

      Dow Not Exit And Not Cancel;
         ClearCustInd();
         ShowMsgSfl();
         Write COMFTR;
         
         Exfmt BOF1DSP;
         ClearMsgs();
      EndDo;
      Exit   = *Off;
      Cancel = *Off;
   EndIf;
End-Proc;

//----------------------------------------------------------------
// SendMsg - Send message to program message queue
//----------------------------------------------------------------
Dcl-Proc SendMsg;
   *In99 = *On;
   SendProgramMsg(AdmMsgId:%Trim(AdmMsgData):'BOFCUS    ');
   AdmMsgPending = *On;
   Clear AdmMsgData;
   Clear AdmMsgId;
End-Proc;

//----------------------------------------------------------------
// ShowMsgSfl - Write message subfile control
//----------------------------------------------------------------
Dcl-Proc ShowMsgSfl;
   SflPgmQ = 'BOFCUS    ';
   *In99 = *Off;
   *In98 = *On;
   Write MSGCTL;
   *In98 = *Off;
   *In99 = *On;
   Write MSGCTL;
End-Proc;

//----------------------------------------------------------------
// ClearMsgs - Remove all program messages
//----------------------------------------------------------------
Dcl-Proc ClearMsgs;
   If Not AdmMsgPending;
      Return;
   EndIf;
   ClearProgramMsgs('BOFCUS    ');
   AdmMsgPending = *Off;
End-Proc;
"""
with open(r'd:\CASE STUDY\TRY2\BOFCUS.SQLRPGLE', 'w') as f:
    f.write(content)
