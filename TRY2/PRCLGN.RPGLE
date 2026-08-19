**FREE

Dcl-S MsgId        Char(7)   Inz('CPF9897');
Dcl-S MsgData      Char(256);
Dcl-S MsgDataLen   Int(10)   Inz(0);
Dcl-S MsgDummy     Char(1)   Inz(*Blanks);
Dcl-S MsgKey_Out   Char(4);
Dcl-S MsgPending   Ind       Inz(*Off);

Dcl-S ApiMsgType    Char(10)  Inz('*DIAG     ');
Dcl-S ApiCallStk    Char(10)  Inz('*         ');
Dcl-S ApiCallCnt    Int(10)   Inz(0);
Dcl-S ApiRmvType    Char(10)  Inz('*ALL      ');
Dcl-S ApiRmvKey     Char(4)   Inz(*Blanks);
Dcl-S ApiStuMsgF    Char(20)  Inz('BANKMSGF  deepsing31');
Dcl-S ApiCpfMsgF    Char(20)  Inz('QCPFMSG   *LIBL     ');
Dcl-S ApiCpfMsgId   Char(7)   Inz('CPF9897');

Dcl-Pr QMHSNDPM ExtPgm('QMHSNDPM');
    pm_MsgId        Char(7);
    pm_MsgFile      Char(20);
    pm_MsgData      Char(256)  Options(*VarSize);
    pm_MsgDataLen   Int(10);
    pm_MsgType      Char(10);
    pm_CallStkEnt   Char(10);
    pm_CallStkCnt   Int(10);
    pm_MsgKey       Char(4);
    pm_ErrDs        Char(1)    Options(*VarSize);
End-Pr;

Dcl-Pr QMHRMVPM ExtPgm('QMHRMVPM');
    rm_PgmQ         Char(10);
    rm_CallStkCnt   Int(10);
    rm_MsgKey       Char(4);
    rm_MsgRmvTyp    Char(10);
    rm_ErrDs        Char(1)    Options(*VarSize);
End-Pr;



Dcl-Pr ValidateLogin Ind ExtProc('VALIDATELOGIN');
    UserId    Char(8) Const;
    Password  Char(20) Const;
    Msg       Varchar(50);
End-Pr;

Dcl-Pr ProcessLogin ExtProc('PROCESSLOGIN');
    UserId    Char(8) Const;
    Password  Char(20) Const;
    Role      Char(15);
    Msg       Varchar(50);
End-Pr;

Dcl-Pr ResetPassword ExtProc('RESETPASSWORD');
    UserId      Char(8) Const;
    SecQId      Varchar(50) Const;
    SecAns      Char(30) Const;
    NewPwd      Char(20) Const;
    CfmPwd      Char(20) Const;
    Msg         Varchar(50);
End-Pr;

Dcl-Pr ValidateSecurityAnswer Ind ExtProc('VALIDATESECURITYANSWER');
    UserId      Char(8) Const;
    SecAns      Char(30) Const;
    Msg         Varchar(50);
End-Pr;

/IF NOT DEFINED(GETVALUE_PR)
/DEFINE GETVALUE_PR
Dcl-Pr GetValue Varchar(500) ExtProc('GETVALUE');
    pTable        Varchar(128) Const;
    pSelectCol    Varchar(128) Const;
    pWhereCol     Varchar(128) Const;
    pWhereValue   Varchar(500) Const;
End-Pr;
/ENDIF

Dcl-pr MENUS extpgm('MENUS');
userId char(20);
end-pr;

Dcl-Pr GetSecQuestion Varchar(50) ExtProc('GETSECQUESTION');
    UserId      Char(8) Const;
    SecQText    Varchar(500);
End-Pr;

Dcl-Pr SendProgramMsg ExtProc('SENDPROGRAMMSG');
    MsgId       Char(7) Const;
    MsgData     Varchar(256) Const;
    PgmQ        Char(10) Const;
End-Pr;

Dcl-Pr ClearProgramMsgs ExtProc('CLEARPROGRAMMSGS');
    PgmQ        Char(10) Const;
End-Pr;

Dcl-Pr GetActiveSecQList Int(10) ExtProc('GETACTIVESECQLIST');
    OutIds     Varchar(50) Dim(50);
    OutQues    Varchar(500) Dim(50);
End-Pr;

Dcl-Pr GetSecQByPrefix Varchar(500) ExtProc('GETSECQBYPREFIX');
    Prefix     Varchar(500) Const;
End-Pr;





