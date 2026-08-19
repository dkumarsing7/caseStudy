**FREE
Ctl-Opt DftActGrp(*No) ActGrp(*Caller) BndDir('BNDDIR1') Option(*SrcStmt:*NoDebugIO);

Dcl-F LOGINDSPF Workstn Sfile(MSGCTL:MsgRrn) Sfile(BOF3SFL:Rrn);

/COPY TRY2,PRCADM

Dcl-S Exit    Ind Inz(*Off);
Dcl-S Cancel  Ind Inz(*Off);
Dcl-S Refresh Ind Inz(*Off);

Dcl-Pr SendProgramMsg ExtProc('SENDPROGRAMMSG');
   MsgId       Char(7) Const;
   MsgData     Varchar(256) Const;
   PgmQ        Char(10) Const;
End-Pr;
Dcl-Pr ClearProgramMsgs ExtProc('CLEARPROGRAMMSGS');
   PgmQ        Char(10) Const;
End-Pr;

Dcl-Pr ShowMsgSfl End-Pr;
Dcl-Pr ClearMsgs End-Pr;
Dcl-Pr SendMsg End-Pr;

Dcl-S AdmMsgId Char(7);
Dcl-S AdmMsgData Varchar(256);

Dcl-S UserId Char(20);
Dcl-S EmpId  Char(8);
Dcl-S AdminUsrName Char(20);

Dcl-Pi *N;
   InUserId Char(20);
End-Pi;

Dcl-S MsgRrn Int(10) Inz(0);
Dcl-S Rrn    Int(10) Inz(0);

Dcl-S wCustId Char(8);
Dcl-S wCusName Char(20);
Dcl-S wCusEmail Char(25);
Dcl-S wCusPhn Char(10);
Dcl-S wCusAddr Char(40);
Dcl-S wAccTyp Char(10);
Dcl-S wAccSts Char(1);
Dcl-S wBalance Packed(15:2);
Dcl-S wAccNo Char(8);

Dcl-S wTotLns Int(10);
Dcl-S wTotAmt Packed(15:2);
Dcl-S wOpened Int(10);
Dcl-S wClosed Int(10);
Dcl-S wCount Int(5);

Exec Sql Set Option Commit = *None, DatFmt = *ISO, TimFmt = *ISO;

UserId = InUserId;
GetAdminHeader(%Subst(UserId:1:8): AdminUsrName: EmpId);

Dow Not Exit;
   DUSERID = AdminUsrName;
   DEMP = EmpId;
   DTITLE = '    CUSTOMER ENQUIRY';
   DSUBTITLE = ' ';
   GetDateTime(DDATE: DTIME);

   DCOMFTR = 'F3=Exit  F5=Refresh';
   Write COMFTR;

   ShowMsgSfl();
   Exfmt BOF4DSP;
   ClearMsgs();

   *In31 = *Off;
   *In32 = *Off;

   If *In03;
      Exit = *On;
      Leave;
   EndIf;

   If *In05;
      QCUSTID = *Blanks;
      QACCNO = *Blanks;
   EndIf;

   QCNAME = *Blanks;
   QCPHONE = *Blanks;
   QCEMAIL = *Blanks;
   QCADDRESS = *Blanks;
   QCUSTID2 = *Blanks;
   QACCNO2 = *Blanks;
   QAACCSTS = *Blanks;
   QAACCTYP = *Blanks;
   QABALANCE = *Blanks;
   QLTOTLNS = *Blanks;
   QLOPENED = *Blanks;
   QLCLOSED = *Blanks;
   QLTOTAMT = *Blanks;

   If *In05;
      Iter;
   EndIf;

   If QCUSTID = *Blanks And QACCNO = *Blanks;
      *In31 = *On;
      *In32 = *On;
      AdmMsgId = 'ADM0005';
      SendMsg();
      Iter;
   EndIf;

   If QCUSTID <> *Blanks And QACCNO <> *Blanks;
      *In31 = *On;
      *In32 = *On;
      AdmMsgId = 'ADM0015'; // Invalid selection.
      SendMsg();
      Iter;
   EndIf;

   *In95 = *Off; // Reset bottom panels

   If QCUSTID <> *Blanks And QACCNO = *Blanks;
      Exec Sql SELECT 1 INTO :wCount FROM CUSTPF WHERE CUSTID = :QCUSTID FETCH FIRST 1 ROW ONLY;
      If SQLCODE <> 0;
         *In31 = *On;
         AdmMsgId = 'LGN0003';
         SendMsg();
         Iter;
      EndIf;
   EndIf;

   If QCUSTID <> *Blanks;
      wCustId = QCUSTID;
   EndIf;

   // Resolve Customer ID if only Account Number was provided
   If QACCNO <> *Blanks And QCUSTID = *Blanks;
      wAccNo = QACCNO;
      Exec Sql SELECT CUSTID INTO :wCustId FROM ACCPF WHERE ACCTNO = :wAccNo FETCH FIRST 1 ROW ONLY;
      If SQLCODE <> 0;
         *In32 = *On;
         AdmMsgId = 'ADM0002';
         SendMsg();
         Iter;
      EndIf;
   EndIf;

   QCUSTID2 = wCustId;

   // Fetch Customer Details
   Exec Sql
      SELECT CUSNAME, CUSEMAIL, CUSPHN, CUSADDR
      INTO :wCusName, :wCusEmail, :wCusPhn, :wCusAddr
      FROM CUSTPF
      WHERE CUSTID = :wCustId
      FETCH FIRST 1 ROW ONLY;

   If SQLCODE = 0;
      QCNAME = wCusName;
      QCEMAIL = wCusEmail;
      QCPHONE = wCusPhn;
      QCADDRESS = wCusAddr;

      // Fetch Account Details (taking the first account if multiple)
      Exec Sql
         SELECT ACCTYP, ACTSTS, BALANCE, ACCTNO
         INTO :wAccTyp, :wAccSts, :wBalance, :wAccNo
         FROM ACCPF
         WHERE CUSTID = :wCustId
         FETCH FIRST 1 ROW ONLY;

      If SQLCODE = 0;
         QAACCTYP = wAccTyp;
         If wAccSts = 'A';
            QAACCSTS = 'Active';
         Else;
            QAACCSTS = 'Inactive';
         EndIf;
         QABALANCE = %Trim(%EditC(wBalance:'3'));
      Else;
         QAACCTYP = 'None';
         QAACCSTS = 'None';
         QABALANCE = '0.00';
         wAccNo = 'None';
      EndIf;

      // Fetch Loan Aggregations
      wTotLns = 0;
      wTotAmt = 0;
      wOpened = 0;
      wClosed = 0;

      Exec Sql
         SELECT COUNT(*), COALESCE(SUM(LOANAMT), 0),
                COALESCE(SUM(CASE WHEN UPPER(TRIM(LOANSTS)) IN ('O', 'A') THEN 1 ELSE 0 END), 0),
                COALESCE(SUM(CASE WHEN UPPER(TRIM(LOANSTS)) IN ('C', 'I') THEN 1 ELSE 0 END), 0)
         INTO :wTotLns, :wTotAmt, :wOpened, :wClosed
         FROM LOANPF
         WHERE CUSTID = :wCustId;

      QACCNO2 = wAccNo;
      QLTOTLNS = %Char(wTotLns);
      If wTotAmt > 0;
         QLTOTAMT = %Trim(%EditC(wTotAmt:'3'));
      Else;
         QLTOTAMT = '0.00';
      EndIf;
      QLOPENED = %Char(wOpened);
      QLCLOSED = %Char(wClosed);

      *In95 = *On; // Turn on display of details
   EndIf;

EndDo;

*Inlr = *On;
Return;

Dcl-Proc ShowMsgSfl;
   SFLPGMQ = 'BOFENQ    ';
   *In99 = *Off;
   *In98 = *On;
   Write MSGCTL;
   *In98 = *Off;
   *In99 = *On;
   Write MSGCTL;
End-Proc;

Dcl-Proc ClearMsgs;
   ClearProgramMsgs('BOFENQ    ');
   *In99 = *Off;
   *In98 = *On;
   Write MSGCTL;
End-Proc;

Dcl-Proc SendMsg;
   If AdmMsgId <> *Blanks;
      SendProgramMsg(AdmMsgId: AdmMsgData: 'BOFENQ    ');
      AdmMsgId = *Blanks;
   EndIf;
End-Proc;



