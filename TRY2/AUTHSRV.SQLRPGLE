**FREE

//---------------------------------------------------------------------
// Author       : Deepak
// Created Date : 30/06/2026
// Company      : Programmers.ai Pvt Ltd
//---------------------------------------------------------------------

Ctl-Opt Nomain;
Ctl-Opt Option(*SrcStmt:*NoDebugIO);

Dcl-Pr QMHSNDPM ExtPgm('QMHSNDPM');
   pm_MsgId        Char(7)    Const;
   pm_MsgFile      Char(20)   Const;
   pm_MsgData      Char(256)  Const Options(*VarSize);
   pm_MsgDataLen   Int(10)    Const;
   pm_MsgType      Char(10)   Const;
   pm_CallStkEnt   Char(10)   Const;
   pm_CallStkCnt   Int(10)    Const;
   pm_MsgKey       Char(4);
   pm_ErrDs        Char(1)    Options(*VarSize);
End-Pr;

Dcl-Pr QMHRMVPM ExtPgm('QMHRMVPM');
   rm_PgmQ         Char(10)   Const;
   rm_CallStkCnt   Int(10)    Const;
   rm_MsgKey       Char(4)    Const;
   rm_MsgRmvTyp    Char(10)   Const;
   rm_ErrDs        Char(1)    Options(*VarSize);
End-Pr;

Dcl-Pr UpdatePassword;
   UserId      Char(8) Const;
   SecQId      Varchar(50) Const;
   SecAns      Char(30) Const;
   NewPwd      Char(20) Const;
   Msg         Varchar(50);
End-Pr;

Dcl-Pr ValidateFgtPwd Ind;
   SecAns      Char(30) Const;
   NewPwd      Char(20) Const;
   CfmPwd      Char(20) Const;
   Msg         Varchar(50);
End-Pr;

Dcl-Pr ValidateSecurityAnswer Ind;
   UserId      Char(8) Const;
   SecAns      Char(30) Const;
   Msg         Varchar(50);
End-Pr;

Dcl-Pr GetValue Varchar(500);
   pTable        Varchar(128) Const;
   pSelectCol    Varchar(128) Const;
   pWhereCol     Varchar(128) Const;
   pWhereValue   Varchar(500) Const;
End-Pr;

//====================================================

Exec Sql Set Option Commit = *None;

//====================================================
// Validate Forgot Password
//====================================================

Dcl-Proc ValidateFgtPwd Export;

   Dcl-Pi *N Ind;

      SecAns     Char(30) Const;
      NewPwd     Char(20) Const;
      CfmPwd     Char(20) Const;
      Msg        Varchar(50);

   End-Pi;

    Dcl-S HasUpper Ind Inz(*Off);
    Dcl-S HasDigit Ind Inz(*Off);
    Dcl-S HasSpecial Ind Inz(*Off);
    Dcl-S I Int(10);
    Dcl-S Char Char(1);

    Clear Msg;

    Select;

       When %Trim(SecAns) = *Blanks;

          Msg = 'Security Answer cannot be blank';
          Return *Off;

       When %Trim(NewPwd) = *Blanks;

          Msg = 'New Password cannot be blank';
          Return *Off;

       When %Len(%Trim(NewPwd)) < 8 Or %Len(%Trim(NewPwd)) > 20;

          Msg = 'Password must be 8-20 chars';
          Return *Off;

    EndSl;

    For I = 1 to %Len(%Trim(NewPwd));
       Char = %Subst(NewPwd : I : 1);
       Select;
          When Char >= 'A' And Char <= 'Z';
             HasUpper = *On;
          When Char >= '0' And Char <= '9';
             HasDigit = *On;
          When (Char >= 'a' And Char <= 'z') Or Char = ' ';
             // ignore
          Other;
             HasSpecial = *On;
       EndSl;
    EndFor;

    If Not HasUpper Or Not HasDigit Or Not HasSpecial;
       Msg = 'Caps, digit & special required';
       Return *Off;
    EndIf;

    Select;

       When %Trim(CfmPwd) = *Blanks;

          Msg = 'Confirm Password cannot be blank';
          Return *Off;

       When %Trim(NewPwd) <> %Trim(CfmPwd);

          Msg = 'Passwords do not match';
          Return *Off;

    EndSl;

    Return *On;

End-Proc;

//====================================================
// Validate Security Answer
//====================================================
Dcl-Proc ValidateSecurityAnswer Export;

   Dcl-Pi *N Ind;
      UserId     Char(8) Const;
      SecAns     Char(30) Const;
      Msg        Varchar(50);
   End-Pi;

   Dcl-S DbSecAns Varchar(50);

   Clear Msg;

   If %Trim(UserId) = *Blanks;
      Msg = 'User ID cannot be blank';
      Return *Off;
   EndIf;

   If %Trim(SecAns) = *Blanks;
      Msg = 'Security Answer cannot be blank';
      Return *Off;
   EndIf;

   DbSecAns = GetValue(
                 'USERPF'
               : 'SECANS'
               : 'USRID'
               : %Trim(UserId));

   Select;
      When %Scan('SQL Error' : DbSecAns) = 1;
         Msg = DbSecAns;
         Return *Off;
      When DbSecAns = 'Not Found';
         Msg = 'Invalid User ID';
         Return *Off;
      When %Trim(DbSecAns) <> %Trim(SecAns);
         Msg = 'Invalid Security Answer';
         Return *Off;
      Other;
         Return *On;
   EndSl;

End-Proc;

//====================================================
// Reset Password
//====================================================

Dcl-Proc ResetPassword Export;

   Dcl-Pi *N;

      UserId     Char(8) Const;
      SecQId     Varchar(50) Const;
      SecAns     Char(30) Const;
      NewPwd     Char(20) Const;
      CfmPwd     Char(20) Const;
      Msg        Varchar(50);

   End-Pi;

   Dcl-S DbUserId  Varchar(50);
   Dcl-S DbSecAns  Varchar(50);
   Dcl-S DbStatus  Varchar(50);
   Dcl-S DbSecQId  Varchar(50);
   Dcl-S DbSecQSts Varchar(50);
   Dcl-S DbOldPwd  Varchar(50);

   If %Trim(UserId) = *Blanks;

      Msg = 'User ID cannot be blank';
      Return;

   EndIf;

   If ValidateFgtPwd(
         SecAns :
         NewPwd :
         CfmPwd :
         Msg) = *Off;

      Return;

   EndIf;

   DbUserId = GetValue(
                  'USERPF'
                : 'USRID'
                : 'USRID'
                : %Trim(UserId));

   Select;

      When %Scan('SQL Error' : DbUserId) = 1;

         Msg = DbUserId;
         Return;

      When DbUserId = 'Not Found';

         Msg = 'Invalid User ID';
         Return;

   EndSl;

   DbStatus = GetValue(
                 'USERPF'
               : 'USRSTS'
               : 'USRID'
               : %Trim(UserId));

   Select;

      When %Scan('SQL Error' : DbStatus) = 1;

         Msg = DbStatus;
         Return;

      When %Trim(DbStatus) <> 'A';

         Msg = 'User is inactive';
         Return;

   EndSl;

   DbSecQId = GetValue(
                 'USERPF'
               : 'SECQID'
               : 'USRID'
               : %Trim(UserId));

   If %Scan('SQL Error' : DbSecQId) = 1;

      Msg = DbSecQId;
      Return;

   EndIf;

   If DbSecQId = *Blanks;
      If %Trim(SecQId) = *Blanks;
         Msg = 'Please select a security question';
         Return;
      EndIf;
   EndIf;

   If DbSecQId <> *Blanks;
      DbSecQSts = GetValue(
                     'SECQPF'
                   : 'SECQSTS'
                   : 'SECQID'
                   : %Trim(DbSecQId));

      Select;

         When %Scan('SQL Error' : DbSecQSts) = 1;

            Msg = DbSecQSts;
            Return;

         When DbSecQSts = 'Not Found';

            Msg = 'Security question not found';
            Return;

         When %Trim(DbSecQSts) <> 'A';

            Msg = 'Security question inactive';
            Return;

      EndSl;

      DbSecAns = GetValue(
                    'USERPF'
                  : 'SECANS'
                  : 'USRID'
                  : %Trim(UserId));

      Select ;
          When %Scan('SQL Error' : DbSecAns) = 1;

            Msg = DbSecAns;
            Return;

         When %Trim(DbSecAns) <> %Trim(SecAns);

            Msg = 'Invalid Security Answer';
            Return;

      EndSl;
   EndIf;

   DbOldPwd = GetValue(
                 'USERPF'
               : 'USRPWD'
               : 'USRID'
               : %Trim(UserId));

   Select;
      When %Scan('SQL Error' : DbOldPwd) = 1;
         Msg = DbOldPwd;
         Return;
      When %Trim(DbOldPwd) = %Trim(NewPwd);
         Msg = 'New password same as previous';
         Return;
   EndSl;

   UpdatePassword(
      UserId :
      SecQId :
      SecAns :
      NewPwd :
      Msg);

End-Proc;

//====================================================
// Update Password
//====================================================

Dcl-Proc UpdatePassword;

   Dcl-Pi *N;

      UserId     Char(8) Const;
      SecQId     Varchar(50) Const;
      SecAns     Char(30) Const;
      NewPwd     Char(20) Const;
      Msg         Varchar(50);

   End-Pi;

   If %Trim(SecQId) = *Blanks;
      Exec SQL
         UPDATE USERPF
            SET USRPWD = :NewPwd
          WHERE USRID  = :UserId;
   Else;
      Exec SQL
         UPDATE USERPF
            SET USRPWD = :NewPwd,
                SECQID = :SecQId,
                SECANS = :SecAns
          WHERE USRID  = :UserId;
   EndIf;

   Select;

      When SQLCODE = 0;

         Msg = 'Password Updated Successfully';

      When SQLCODE = 100;

         Msg = 'User Not Found';

      Other;

         Msg = 'SQL Error : ' + %Char(SQLCODE);

   EndSl;

End-Proc;


//====================================================
// Dynamic SQL GetValue()
//====================================================

Dcl-Proc GetValue Export;

   Dcl-Pi *N Varchar(500);

      pTable        Varchar(128) Const;
      pSelectCol    Varchar(128) Const;
      pWhereCol     Varchar(128) Const;
      pWhereValue   Varchar(500) Const;

   End-Pi;

   Dcl-S SqlStmt Varchar(1000);
   Dcl-S Result  Varchar(500);
   Dcl-S FetchCode Int(10);

   SqlStmt =
      'SELECT '
      + %Trim(pSelectCol)
      + ' FROM '
      + %Trim(pTable)
      + ' WHERE '
      + %Trim(pWhereCol)
      + ' = ?';

   Exec SQL
      Prepare S1 From :SqlStmt;

   If SQLCODE <> 0;

      Return 'SQL Error : ' + %Char(SQLCODE);

   EndIf;

   Exec SQL
      Declare C1 Cursor For S1;

   Exec SQL
      Open C1 Using :pWhereValue;

   Exec SQL
      Fetch C1 Into :Result;

   FetchCode = SQLCODE;

   Select;

      When FetchCode = 100;

         Exec SQL Close C1;
         Return 'Not Found';

      When FetchCode <> 0;

         Exec SQL Close C1;
         Return 'SQL Error : ' + %Char(FetchCode);

      Other;

         Exec SQL Close C1;
         Return %Trim(Result);

   EndSl;

End-Proc;

//====================================================
// Process Login
//====================================================

Dcl-Proc ProcessLogin Export;

   Dcl-Pi *N;

      UserId      Char(8) Const;
      Password    Char(20) Const;

      Role        Char(15);
      Msg         Varchar(50);

   End-Pi;

   Dcl-S DbUserId     Varchar(50);
   Dcl-S DbPassword   Varchar(50);
   Dcl-S DbRole       Varchar(50);
   Dcl-S DbStatus     Varchar(50);
   Dcl-S DbEmpId      Varchar(50);
   Dcl-S DbSecQId     Varchar(50);
   Dcl-S DbSecAns     Varchar(50);
   Dcl-S DbDesg       Varchar(50);
   Dcl-S SysTS        Timestamp;
   Dcl-S SysDate      Date;
   Dcl-S SysTime      Time;

   Clear Msg;

   Select ;
      When %Trim(UserId) = *Blanks;

         Msg = 'User ID cannot be blank';
         Return;

      When %Trim(UserId) <> *Blanks;
         //--------------------------------------------------
         // Check User ID
         //--------------------------------------------------

         DbUserId = GetValue(
                        'USERPF'
                     : 'USRID'
                     : 'USRID'
                     : %Trim(UserId));

         Select ;

            When %Scan('SQL Error' : DbUserId) = 1;

               Msg = DbUserId;
               Return;

            When DbUserId = 'Not Found';

               Msg = 'Invalid User ID';
               Return;

         EndSl;

         //--------------------------------------------------
         // Check Status
         //--------------------------------------------------

         DbStatus = GetValue(
                     'USERPF'
                     : 'USRSTS'
                     : 'USRID'
                     : %Trim(UserId));

         Select;

            When %Scan('SQL Error' : DbStatus) = 1;

               Msg = DbStatus;
               Return;

            When %Trim(DbStatus) <> 'A';

               Msg = 'User is inactive';
               Return;

         EndSl;

   EndSl;

   // Fetch DB Password first to check for first-time setup
   DbPassword = GetValue(
                  'USERPF'
                  : 'USRPWD'
                  : 'USRID'
                  : %Trim(UserId));

   Select ;
      When %Scan('SQL Error' : DbPassword) = 1;
         Msg = DbPassword;
         Return;

      When %Trim(DbPassword) = 'WELCOME@123';
         DbSecQId = GetValue('USERPF':'SECQID':'USRID':%Trim(UserId));
         DbSecAns = GetValue('USERPF':'SECANS':'USRID':%Trim(UserId));

         If %Trim(DbSecQId) = *Blanks And %Trim(DbSecAns) = *Blanks;
            Msg = 'FIRST_TIME_LOGIN';
            Return;
         EndIf;
   EndSl;

   Select;

      When %Trim(Password) = *Blanks;

         Msg = 'Password cannot be blank';
         Return ;

      When %Trim(Password) <> *Blanks;
         //--------------------------------------------------
         // Check Password
         //--------------------------------------------------

         Select ;

            When %Trim(DbPassword) = 'WELCOME@123' And %Trim(DbPassword) <> %Trim(Password);
               Msg = 'Invalid Password';
               Return;

            When %Trim(DbPassword) <> %Trim(Password);

               Msg = 'Invalid Password';
               Return;

         EndSL;

   EndSl;

   //--------------------------------------------------
   // Get User Role
   //--------------------------------------------------

   DbRole = GetValue(
               'USERPF'
            : 'USRROLE'
            : 'USRID'
            : %Trim(UserId));

   If %Scan('SQL Error' : DbRole) = 1;

      Msg = DbRole;
      Return;

   EndIf;

   If %Trim(DbRole) <> 'ADMIN' And
      %Trim(DbRole) <> 'BANK OFFICER' And
      %Trim(DbRole) <> 'CASHIER';

      Msg = 'Invalid User Role';
      Return;

   EndIf;



   //--------------------------------------------------
   // Check if Role Matches Designation
   //--------------------------------------------------

   DbEmpId = GetValue(
               'USERPF'
            : 'EMPID'
            : 'USRID'
            : %Trim(UserId));

   If %Scan('SQL Error' : DbEmpId) = 1;
      Msg = DbEmpId;
      Return;
   EndIf;

   DbDesg = GetValue(
               'EMPPF'
            : 'EMPDESG'
            : 'EMPID'
            : %Trim(DbEmpId));

   If %Scan('SQL Error' : DbDesg) = 1;
      Msg = DbDesg;
      Return;
   EndIf;

   If %Trim(DbRole) <> %Trim(DbDesg);
      Msg = 'Role/Designation Mismatch';
      Return;
   EndIf;

   Role = %Trim(DbRole);

   SysTS = %Timestamp() + %Hours(3) + %Minutes(30);
   SysDate = %Date(SysTS);
   SysTime = %Time(SysTS);

   Exec SQL
      Update USERPF
         Set USRLGNDT = :SysDate,
             USRLGNTM = :SysTime
       Where USRID = :UserId;

   Msg = 'SUCCESS';

End-Proc;

//====================================================
// Get Security Question
//====================================================

Dcl-Proc GetSecQuestion Export;

   Dcl-Pi *N Varchar(50);
      UserId     Char(8) Const;
      SecQText   Varchar(500);
   End-Pi;

   Dcl-S SecQId Varchar(50);
   Dcl-S UserStatus Varchar(50);
   Dcl-S SecQStatus Varchar(50);
   Dcl-S Msg Varchar(50);

   Clear SecQText;
   Clear Msg;

   SecQId = GetValue(
               'USERPF'
               : 'SECQID'
               : 'USRID'
               : %Trim(UserId));

   Select;
      When %Scan('SQL Error' : SecQId) = 1;
         Msg = SecQId;
         Return Msg;
      When SecQId = 'Not Found';
         Msg = 'Invalid User ID';
         Return Msg;
      When %Trim(SecQId) = *Blanks;
         Msg = 'FIRST_TIME_SETUP';
         Return Msg;
   EndSl;

   UserStatus = GetValue(
                  'USERPF'
               : 'USRSTS'
               : 'USRID'
               : %Trim(UserId));

   Select;
      When %Scan('SQL Error' : UserStatus) = 1;
         Msg = UserStatus;
         Return Msg;
      When %Trim(UserStatus) <> 'A';
         Msg = 'User is inactive';
         Return Msg;
   EndSl;

   SecQStatus = GetValue(
                  'SECQPF'
               : 'SECQSTS'
               : 'SECQID'
               : %Trim(SecQId));

   Select;
      When %Scan('SQL Error' : SecQStatus) = 1;
         Msg = SecQStatus;
         Return Msg;
      When SecQStatus = 'Not Found';
         Msg = 'Security question not found';
         Return Msg;
      When %Trim(SecQStatus) <> 'A';
         Msg = 'Security question inactive';
         Return Msg;
   EndSl;

   SecQText = GetValue(
                  'SECQPF'
               : 'SECQUES'
               : 'SECQID'
               : %Trim(SecQId));

   Select;
      When %Scan('SQL Error' : SecQText) = 1;
         Msg = SecQText;
         Clear SecQText;
         Return Msg;
      When SecQText = 'Not Found';
         Msg = 'Security question not found';
         Clear SecQText;
         Return Msg;
   EndSl;

   Return Msg;

End-Proc;

//====================================================
// Send Program Message
//====================================================

Dcl-Proc SendProgramMsg Export;

   Dcl-Pi *N;
      MsgId       Char(7) Const;
      MsgData     Varchar(256) Const;
      PgmQ        Char(10) Const;
   End-Pi;

   Dcl-S ApiMsgFile Char(20) Inz('BANKMSGF  *LIBL     ');
   Dcl-S ApiMsgType Char(10) Inz('*DIAG     ');
   Dcl-S ApiCallCnt Int(10) Inz(0);
   Dcl-S MsgKeyOut Char(4);
   Dcl-Ds ErrCode;
      BytesProv Int(10) Inz(0);
      BytesAvail Int(10) Inz(0);
   End-Ds;
   Dcl-S MsgDataLen Int(10);
   Dcl-S MsgDataChar Char(256);

   MsgDataLen = %Len(%TrimR(MsgData));
   If MsgDataLen = 0;
      MsgDataLen = 1;
   EndIf;
   MsgDataChar = MsgData;

   QMHSNDPM( MsgId
           : ApiMsgFile
           : MsgDataChar
           : MsgDataLen
           : ApiMsgType
           : PgmQ
           : ApiCallCnt
           : MsgKeyOut
           : ErrCode );

End-Proc;

//====================================================
// Clear Program Messages
//====================================================

Dcl-Proc ClearProgramMsgs Export;

   Dcl-Pi *N;
      PgmQ        Char(10) Const;
   End-Pi;

   Dcl-S ApiCallCnt Int(10) Inz(0);
   Dcl-S ApiRmvKey Char(4) Inz(*Blanks);
   Dcl-S ApiRmvType Char(10) Inz('*ALL      ');
   Dcl-Ds ErrCode;
      BytesProv Int(10) Inz(0);
      BytesAvail Int(10) Inz(0);
   End-Ds;

   QMHRMVPM( PgmQ
           : ApiCallCnt
           : ApiRmvKey
           : ApiRmvType
           : ErrCode );

End-Proc;


//====================================================
// Get Active Security Questions
//====================================================

Dcl-Proc GetActiveSecQList Export;

   Dcl-Pi *N Int(10);
      OutIds     Varchar(50) Dim(50);
      OutQues    Varchar(500) Dim(50);
   End-Pi;

   Dcl-S Rrn Int(10) Inz(0);
   Dcl-S L_Id Varchar(50);
   Dcl-S L_Ques Varchar(500);

   Exec SQL DECLARE GET_SECQ_CUR CURSOR FOR
            SELECT SECQID, SECQUES
              FROM SECQPF
             WHERE SECQSTS = 'A'
             ORDER BY SECQUES;

   Exec SQL OPEN GET_SECQ_CUR;

   If SQLCODE = 0;
      Dow 1 = 1;
         Exec SQL FETCH GET_SECQ_CUR INTO :L_Id, :L_Ques;

         If SQLCODE <> 0 Or SQLCODE = 100;
            Leave;
         EndIf;

         Rrn += 1;
         OutIds(Rrn) = L_Id;
         OutQues(Rrn) = L_Ques;

         If Rrn >= 50;
            Leave;
         EndIf;
      EndDo;
   EndIf;

   Exec SQL CLOSE GET_SECQ_CUR;
   Return Rrn;

End-Proc;

//====================================================
// Get Security Question By Prefix
//====================================================

Dcl-Proc GetSecQByPrefix Export;

   Dcl-Pi *N Varchar(500);
      Prefix Varchar(500) Const;
   End-Pi;

   Dcl-S L_Ques Varchar(500);
   Dcl-S L_Prefix Varchar(500);

   L_Prefix = %Trim(Prefix) + '%';
   Clear L_Ques;

   Exec SQL SELECT SECQUES INTO :L_Ques
              FROM SECQPF
             WHERE SECQUES LIKE :L_Prefix
             FETCH FIRST 1 ROWS ONLY;

   Return L_Ques;

End-Proc;






