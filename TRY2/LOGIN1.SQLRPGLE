**FREE
//=========================================================
// Program: LOGIN1
// Description: Source program
//=========================================================
   //---------------------------------------------------------------------
   // Author       : Deepak
   // Created Date : 30/06/2026
   // Company      : Programmers.ai Pvt Ltd
   //---------------------------------------------------------------------

   Ctl-Opt DftActGrp(*NO) BndDir('BNDDIR1');
   Ctl-Opt Option(*SrcStmt:*NoDebugIO);

   Dcl-F LOGINDSPF WorkStn Ignore(BOF3DSP) INDDS(Info) Sfile(F4SFL:F4Rrn);

   Exec Sql Set Option Commit = *None, DatFmt = *ISO, TimFmt = *ISO;

   //----------------------------------------------------
   // Indicators
   //----------------------------------------------------
   Dcl-Ds Info;
      IndExit          Ind Pos(3);
      IndRefresh       Ind Pos(5);
      IndPrompt        Ind Pos(4);
      IndFgtPwd        Ind Pos(9);
      IndCancel        Ind Pos(12);

      IndCSRUsrId      Ind Pos(21);
      IndCSRPassword   Ind Pos(22);
      IndCSRFPSECQ     Ind Pos(23);
      IndCSRFPUSRID    Ind Pos(24);
      IndCSRFPSECANS   Ind Pos(25);
      IndCSRFPNEWPWD   Ind Pos(26);
      IndCSRFPCFMPWD   Ind Pos(27);
      IndCSRFPSECANSPC Ind Pos(28);
      IndRIFPMSG       Ind Pos(29);
      IndRIFPSECQ      Ind Pos(30);

      IndFpProtect     Ind Pos(50);
      IndFpInputProt   Ind Pos(51);
      IndFpPwdProt     Ind Pos(52);
      IndFpAnsProt     Ind Pos(54);

      MsgSflClr        Ind Pos(98);
      MsgSflEnd        Ind Pos(99);

      IndF4SflDsp      Ind Pos(71);
      IndF4SflDspCtl   Ind Pos(72);
      IndF4SflClr      Ind Pos(73);
      IndF4SflEnd      Ind Pos(74);

      IndF4SflNxtChg   Ind Pos(94);
      IndF4SflOptRI    Ind Pos(95);
   End-Ds;

   //----------------------------------------------------
   // Working Variables
   //----------------------------------------------------
   Dcl-S Valid Ind;
   Dcl-S Role Char(15);
   Dcl-S Msg Varchar(50);
   Dcl-S SecQId Varchar(50);
   Dcl-S W_SecQId Varchar(50);
   Dcl-S SecQText Varchar(500);
   Dcl-S UserStatus Varchar(50);
   Dcl-S SecQStatus Varchar(50);
   Dcl-S W_LastFpUsrId Char(8);
   Dcl-S IsSubmit Ind Inz(*Off);
   Dcl-S IsFirstTimeSetup Ind Inz(*Off);
   Dcl-S IsAnswerValid Ind Inz(*Off);
   Dcl-S FgtMsgText Char(30);
   Dcl-S IsUserValid Ind Inz(*Off);
   Dcl-S PgmName Char(10) Inz('LOGIN1');


   Dcl-S DspTs Timestamp;
   Dcl-S F4Rrn Int(10) Inz(0);

   Dcl-S Arr_SecQId Varchar(50) Dim(50);
   Dcl-S Arr_SecQues Varchar(500) Dim(50);
   Dcl-S NumQues Int(10) Inz(0);
   Dcl-S Idx Int(10) Inz(0);

   //----------------------------------------------------
   // Program Prototypes
   //----------------------------------------------------
   Dcl-Pr LoadSecQuestion End-Pr;
   Dcl-Pr ClearLoginScreen End-Pr;

   /COPY TRY2,PRCLGN
   /COPY TRY2,PRCADM

   //====================================================
   // Main Loop to repeatedly display the login screen and process user input
   //====================================================
   Dow *On;

   DspTs = %Timestamp() + %Hours(3) + %Minutes(30);
   DDATE = %Char(%Date(DspTs):*MDY);
   DTIME = %Char(%Time(DspTs):*HMS);
   ShowMsgSfl();
   ExFmt LOGINR;
   ClearMsgs();

   Select;

      When IndExit;                // Exit
         If %Trim(DUserId) <> *Blanks;
            WriteAudit(DUserId:'LOGOUT':DUserId:'-':'Logout':'S');
         EndIf;
         Leave;
       When IndRefresh;             // Refresh
          ClearLoginScreen();

          MsgSflClr = *On;
          Write MsgCtl;
          MsgSflClr = *Off;

       When IndFgtPwd;               // Forgot Password
          ShowFgtPwd();
          IndFgtPwd = *Off;
          ClearLoginScreen();
      Other;

      // Login

         Reset IndCSRUsrId;
         Reset IndCSRPassword;

         // Authenticate User
         If %Len(%Trim(DUserId)) > 8;
            Msg = 'Invalid User ID';
         Else;
            ProcessLogin(
                  DUserId :
                  DPassword :
                  Role :
                  Msg);
         EndIf;


         // Successful Login
         If Msg = 'SUCCESS';
            WriteAudit(DUserId:'LOGIN':DUserId:'-':
                       'Login Successful':'S');

            Select;
               When Role = 'ADMIN' Or Role = 'BANK OFFICER' Or Role = 'CASHIER';

                  MENUS(DUserId);

               Other;

            EndSl;
            WriteAudit(DUserId:'LOGOUT':DUserId:'-':
                       'Logout Successful':'S');

            Clear DUserId;
            Clear DPassword;
            Clear Role;

            MsgSflClr = *On;
            Write MsgCtl;
            MsgSflClr = *Off;

         Else;
            // Error Handling
            Select;
                  When Msg = 'FIRST_TIME_LOGIN';
                  ShowFgtPwd();

                  When Msg = 'User ID cannot be blank';
                  IndCSRUsrId = *On;
                  MsgId = 'LGN0001';
                  SendMsgId();

               When Msg = 'Invalid User ID';
                  IndCSRUsrId = *On;
                  MsgId = 'LGN0003';
                  SendMsgId();

               When Msg = 'User is inactive';
                  IndCSRUsrId = *On;
                  MsgId = 'LGN0004';
                  SendMsgId();

               When Msg = 'Password cannot be blank';
                  IndCSRPassword = *On;
                  MsgId = 'LGN0002';
                  SendMsgId();

               When Msg = 'Invalid Password';
                  IndCSRPassword = *On;
                  MsgId = 'LGN0005';
                  SendMsgId();
                  Clear DPASSWORD;

               When Msg = 'Invalid User Role';
                  IndCSRUsrId = *On;
                  MsgId = 'LGN0014';
                  SendMsgId();

               When Msg = 'Role/Designation Mismatch';
                  IndCSRUsrId = *On;
                  MsgId = 'LGN0015';
                  SendMsgId();
                  Clear DPassword;

            EndSl;

         EndIf;

      EndSl;

   EndDo;

   *InLR = *On;
   Return;

   //====================================================
   // Forgot Password Screen
   //====================================================
   Dcl-Proc ShowFgtPwd;

   RefreshFgtPwd();

   If Msg = 'FIRST_TIME_LOGIN' And %Trim(DUserId) <> *Blanks;
      FPUSRID = DUserId;
      LoadSecQuestion();
   EndIf;

   // Loop to repeatedly display the forgot password screen and process user actions
   Dow *On;

      ShowMsgSfl();

       If IsFirstTimeSetup = *On;
          IndFpProtect = *Off;
       Else;
          IndFpProtect = *On;
       EndIf;

      If IsFirstTimeSetup = *On Or %Trim(FPSECQ) <> *Blanks;
         IndFpInputProt = *Off;
      Else;
         IndFpInputProt = *On;
         Clear FPSECANS;
         Clear FPNEWPWD;
         Clear FPCFMPWD;
      EndIf;

      If IsFirstTimeSetup = *On Or (IsAnswerValid = *Off And %Trim(FPSECQ) <> *Blanks);
         IndFpAnsProt = *Off;
      Else;
         IndFpAnsProt = *On;
      EndIf;

       If IsFirstTimeSetup = *On Or IsAnswerValid = *On;
          IndFpPwdProt = *Off;
       Else;
          IndFpPwdProt = *On;
       EndIf;

       ExFmt FGTPWD;
      ClearMsgs();

      Select;

         When IndCancel;
            IndCancel = *Off;
            Leave;

         When IndRefresh;
            RefreshFgtPwd();

            IndRefresh = *Off;
            ResetFgtPwd();

         When IndPrompt;
            IndPrompt = *Off;
            If IsFirstTimeSetup = *On;
               ShowSecQLkp();
            EndIf;

         Other;
            Clear FPMSG;
            ResetFgtPwd();

            If %Trim(FPUSRID) = *Blanks;
               Clear FPSECQ;
               Clear FPSECANS;
               Clear FPNEWPWD;
               Clear FPCFMPWD;
               IndCSRFPUSRID = *On;
               MsgId = 'LGN0001';
               Clear FPMSG;
               SetFgtMsg();
               W_LastFpUsrId = *Blanks;
               IsAnswerValid = *Off;
               IsUserValid = *Off;

            Else;
                IsSubmit = *Off;
                If %Trim(FPUSRID) <> %Trim(W_LastFpUsrId) Or IsUserValid = *Off;
                  Clear FPSECANS;
                  Clear FPNEWPWD;
                  Clear FPCFMPWD;
                  LoadSecQuestion();
                  W_LastFpUsrId = FPUSRID;
                  IsAnswerValid = *Off;

                  If %Trim(FPMSG) = *Blanks;
                     If IsFirstTimeSetup = *On;
                        IndCSRFPSECQ = *On;
                     Else;
                        IndCSRFPSECANSPC = *On;
                     EndIf;
                  EndIf;
               Else;
                  IsSubmit = *On;
               EndIf;

               If %Trim(FPMSG) <> *Blanks;
                  Select;
                     When FPMSG = 'Invalid User ID';
                        MsgId = 'LGN0003';

                     When FPMSG = 'User is inactive';
                        MsgId = 'LGN0004';

                     When FPMSG = 'Security question inactive'
                        Or FPMSG = 'Security question not found';
                        MsgId = 'LGN0009';

                     Other;
                        MsgId = 'LGN0009';
                  EndSl;

                  SetFgtMsg();

               Else;
                   If IsSubmit = *On;
                      If IsFirstTimeSetup = *On And %Trim(FPSECQ) = *Blanks;
                         IndCSRFPSECQ = *On;
                         IndRIFPSECQ = *On;
                         MsgId = 'LGN0019';
                         SetFgtMsg();
                      ElseIf IsFirstTimeSetup = *Off And IsAnswerValid = *Off;
                         If ValidateSecurityAnswer(FPUSRID : FPSECANS : Msg) = *On;
                           IsAnswerValid = *On;
                           IndCSRFPNEWPWD = *On;
                        Else;
                           IndCSRFPSECANS = *On;
                           IndCSRFPSECANSPC = *On;
                           MsgId = 'LGN0006';
                           SetFgtMsg();
                        EndIf;
                     Else;
                        ResetPassword(
                           FPUSRID :
                           W_SecQId :
                           FPSECANS :
                           FPNEWPWD :
                           FPCFMPWD :
                           Msg);

                        Select;
                            When Msg = 'Password Updated Successfully';
                               MsgId = 'LGN0013';
                               SendMsgId();
                               WriteAudit(FPUSRID:'PWDRST':FPUSRID:
                                          '-':'Password Reset':'S');
                               Leave;

                           When Msg = 'Invalid User ID';
                              Clear FPSECQ;
                              IndCSRFPUSRID = *On;
                              MsgId = 'LGN0003';
                              SetFgtMsg();

                           When Msg = 'User is inactive';
                              Clear FPSECQ;
                              IndCSRFPUSRID = *On;
                              MsgId = 'LGN0004';
                              SetFgtMsg();

                           When Msg = 'Security question inactive'
                              Or Msg = 'Security question not found';
                              Clear FPSECQ;
                              IndCSRFPUSRID = *On;
                              MsgId = 'LGN0009';
                              SetFgtMsg();

                           When Msg = 'Invalid Security Answer'
                              Or Msg = 'Security Answer cannot be blank';
                              IndCSRFPSECANS = *On;
                              IndCSRFPSECANSPC = *On;
                              MsgId = 'LGN0006';
                              SetFgtMsg();

                           When Msg = 'New Password cannot be blank';
                              IndCSRFPNEWPWD = *On;
                              MsgId = 'LGN0007';
                              SetFgtMsg();

                           When Msg = 'Confirm Password cannot be blank';
                              IndCSRFPCFMPWD = *On;
                              MsgId = 'LGN0008';
                              SetFgtMsg();

                           When Msg = 'Passwords do not match';
                              IndCSRFPNEWPWD = *On;
                              IndCSRFPCFMPWD = *On;
                              MsgId = 'LGN0010';
                              SetFgtMsg();
                              Clear FPNEWPWD;
                              Clear FPCFMPWD;

                           When Msg = 'New password same as previous';
                              IndCSRFPNEWPWD = *On;
                              MsgId = 'LGN0016';
                              SetFgtMsg();

                           When Msg = 'Password must be 8-20 chars';
                              IndCSRFPNEWPWD = *On;
                              MsgId = 'LGN0017';
                              SetFgtMsg();

                           When Msg = 'Caps, digit & special required';
                              IndCSRFPNEWPWD = *On;
                              MsgId = 'LGN0018';
                              SetFgtMsg();
                        EndSl;
                     EndIf;
                  EndIf;
               EndIf;
            EndIf;

      EndSl;

   EndDo;

   End-Proc;

   //====================================================
   // Load Security Question
   //====================================================
   Dcl-Proc LoadSecQuestion;

   Clear SecQId;
   Clear SecQText;
   Clear UserStatus;
   Clear SecQStatus;
   Clear FPMSG;
   Clear FPSECANS;
   Clear FPNEWPWD;
   Clear FPCFMPWD;

    FPMSG = GetSecQuestion(FPUSRID : SecQText);
    Select;
       When FPMSG = 'FIRST_TIME_SETUP';
          IsFirstTimeSetup = *On;
          IsUserValid = *On;
          Clear FPSECQ;
          Clear FPMSG;
       When FPMSG = '';
          IsFirstTimeSetup = *Off;
          IsUserValid = *On;
          FPSECQ = %Trim(SecQText);
       Other;
          IsFirstTimeSetup = *Off;
          IsUserValid = *Off;
          Clear FPSECQ;
          If FPMSG = 'Invalid User ID' Or FPMSG = 'User is inactive';
             IndCSRFPUSRID = *On;
          EndIf;
    EndSl;

   End-Proc;

   Dcl-Proc RefreshFgtPwd;
   Clear FPUSRID;
   Clear FPSECQ;
   Clear FPSECANS;
   Clear FPNEWPWD;
   Clear FPCFMPWD;
   Clear FPMSG;
   Clear W_LastFpUsrId;
   IsFirstTimeSetup = *Off;
   IsAnswerValid = *Off;
    IsUserValid = *Off;
   IndCSRFPUSRID = *Off;
   IndRIFPMSG = *Off;
   IndRIFPSECQ = *Off;
   End-Proc;

   Dcl-Proc ResetFgtPwd;
   Reset IndCSRFPUSRID;
   Reset IndCSRFPSECQ;
   Reset IndCSRFPSECANS;
   Reset IndCSRFPNEWPWD;
   Reset IndCSRFPCFMPWD;
   Reset IndCSRFPSECANSPC;
   Reset IndRIFPMSG;
   Reset IndRIFPSECQ;
   End-Proc;

   Dcl-Proc SetFgtMsg;
   FgtMsgText = *Blanks;

   Select;
      When MsgId = 'LGN0001';
         FgtMsgText = 'User ID cannot be blank';
      When MsgId = 'LGN0003';
         FgtMsgText = 'Invalid User ID';
      When MsgId = 'LGN0004';
         FgtMsgText = 'User is inactive';
      When MsgId = 'LGN0006';
         If Msg = 'Invalid Security Answer';
            FgtMsgText = 'Invalid security answer';
         Else;
            FgtMsgText = 'Security answer is blank';
         EndIf;
      When MsgId = 'LGN0007';
         FgtMsgText = 'New password is blank';
      When MsgId = 'LGN0008';
         FgtMsgText = 'Confirm password is blank';
      When MsgId = 'LGN0009';
         FgtMsgText = 'Security question invalid';
      When MsgId = 'LGN0010';
         FgtMsgText = 'Passwords do not match';
      When MsgId = 'LGN0011';
         FgtMsgText = 'Enter answer and password';
      When MsgId = 'LGN0013';
         FgtMsgText = 'Password updated';
      When MsgId = 'LGN0016';
         FgtMsgText = 'New password same as previous';
      When MsgId = 'LGN0017';
         FgtMsgText = 'Password must be 8-20 chars';
      When MsgId = 'LGN0018';
         FgtMsgText = 'Caps, digit & special required';
      When MsgId = 'LGN0019';
         FgtMsgText = 'Select security question';
      Other;
         FgtMsgText = %Trim(Msg);
   EndSl;

   FPMSG = FgtMsgText;
   MsgId = *Blanks;
   If %Trim(FPMSG) <> *Blanks;
      IndRIFPMSG = *On;
   Else;
      IndRIFPMSG = *Off;
   EndIf;
   End-Proc;


   Dcl-Proc SendMsgId;
      MsgSflEnd  = *On;
      SendProgramMsg( MsgId : MsgData : PgmName );
      MsgPending = *On;
      MsgData = *Blanks;
      MsgId   = *Blanks;
   End-Proc;

   Dcl-Proc ShowMsgSfl;
      MsgSflEnd = *On;
      SflPgmQ   = PgmName;
      Write MsgCtl;
   End-Proc;

   Dcl-Proc ClearMsgs;
      If MsgPending = *Off;
         Return;
      EndIf;
      ClearProgramMsgs( PgmName );
      MsgPending = *Off;
   End-Proc;

   //====================================================
   // Show Security Question Lookup
   //====================================================
   Dcl-Proc ShowSecQLkp;
      Dcl-Pi *N;
      End-Pi;

      Dcl-S ValidCount Int(10);
      Dcl-S InvalidCount Int(10);
      Dcl-S SelectedSecQ Varchar(500);
      Dcl-S Arr_SelRrn Int(10) Dim(15);
      Dcl-S Arr_ErrRrn Int(10) Dim(15);

      IndRefresh = *On;

      Dou IndRefresh = *Off;
         IndRefresh = *Off;

         IndF4SflClr = *On;
         IndF4SflDsp = *Off;
         IndF4SflDspCtl = *Off;

         F4TITLE = 'Select Question';
         F4COL   = 'Security Question Text';
         Write F4WDW;
         Write F4CTL;

         IndF4SflClr = *Off;
         IndF4SflDsp = *On;
         IndF4SflDspCtl = *On;
         IndF4SflEnd = *On; // Load all at once, always bottom

         IndF4SflOptRI = *Off;
         IndF4SflNxtChg = *Off;
         F4Rrn = 0;
         NumQues = GetActiveSecQList(Arr_SecQId : Arr_SecQues);

      If NumQues = 0;
         FPMSG = 'No active questions found';
         Return;
      EndIf;

      If NumQues > 0;
         For Idx = 1 To NumQues;
            If F4Rrn >= 15;
               Leave;
            EndIf;

            W_SecQId = Arr_SecQId(Idx);
            F4Rrn += 1;
            RCMNFLD = Arr_SecQues(Idx);
            ROPTION = *Blanks;
            Write F4SFL;
         EndFor;
      Else;
         IndF4SflEnd = *On;
      EndIf;

         If F4Rrn = 0;
            IndF4SflDsp = *Off;
         EndIf;

         IndCancel = *Off;

         Dow IndCancel = *Off And IndExit = *Off And IndRefresh = *Off;
            Exfmt F4CTL;

            If IndCancel = *On Or IndExit = *On Or IndRefresh = *On;
               Leave;
            EndIf;

            F4ERR = *Blanks;
            ValidCount = 0;
            InvalidCount = 0;
            SelectedSecQ = *Blanks;

            ReadC F4SFL;
            Dow Not %Eof();
               If ROPTION = '1';
                  ValidCount += 1;
                  Arr_SelRrn(ValidCount) = F4Rrn;

                  // Find the full text and ID from the array
                  For Idx = 1 to NumQues;
                     If %Scan(%Trim(RCMNFLD) : Arr_SecQues(Idx)) = 1;
                        SelectedSecQ = Arr_SecQues(Idx);
                        W_SecQId = Arr_SecQId(Idx);
                        Leave;
                     EndIf;
                  EndFor;

               ElseIf ROPTION <> *Blanks;
                  InvalidCount += 1;
                  Arr_ErrRrn(InvalidCount) = F4Rrn;
               Else;
                  IndF4SflOptRI = *Off;
                  IndF4SflNxtChg = *Off;
                  Update F4SFL;
               EndIf;

               ReadC F4SFL;
            EndDo;

            If InvalidCount > 0 Or ValidCount > 1;
               // Turn ON SFLNXTCHG and Reverse Image for all invalid options
               If InvalidCount > 0;
                  For Idx = 1 to InvalidCount;
                     F4Rrn = Arr_ErrRrn(Idx);
                     Chain F4Rrn F4SFL;
                     If %Found();
                        IndF4SflOptRI = *On;
                        IndF4SflNxtChg = *On;
                        Update F4SFL;
                     EndIf;
                  EndFor;
               EndIf;

               // Turn ON SFLNXTCHG for all selected options
               If ValidCount > 0;
                  For Idx = 1 to ValidCount;
                     F4Rrn = Arr_SelRrn(Idx);
                     Chain F4Rrn F4SFL;
                     If %Found();
                        If ValidCount > 1;
                           IndF4SflOptRI = *On;
                        Else;
                           IndF4SflOptRI = *Off;
                        EndIf;
                        IndF4SflNxtChg = *On;
                        Update F4SFL;
                     EndIf;
                  EndFor;
               EndIf;

               F4ERR = 'Invalid Option';
               Write F4WDW;

            ElseIf ValidCount = 1;
               F4Rrn = Arr_SelRrn(1);
               Chain F4Rrn F4SFL;
               If %Found();
                  ROPTION = *Blanks;
                  IndF4SflOptRI = *Off;
                  IndF4SflNxtChg = *Off;
                  Update F4SFL;
               EndIf;
               FPSECQ = SelectedSecQ;
               IndCancel = *On; // Force exit
            EndIf;
         EndDo;
      EndDo;

      IndCancel = *Off;
      IndExit = *Off;
      IndRefresh = *Off;

   End-Proc;

   //====================================================
   // Clear Login Screen
   //====================================================
   Dcl-Proc ClearLoginScreen;
      Clear DUserId;
      Clear DPassword;

      IndRefresh = *Off;
      Reset IndCSRUsrId;
      Reset IndCSRPassword;
   End-Proc;





