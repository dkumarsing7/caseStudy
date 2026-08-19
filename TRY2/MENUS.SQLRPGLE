      *===================================================
      * Program: MENUS
      * Description: Consolidated Menus Processing Program
      *=========================================================
     H DFTACTGRP(*NO) ACTGRP(*CALLER) OPTION(*SRCSTMT:*NODEBUGIO)
     H BNDDIR('BNDDIR1')

     C/EXEC SQL
     C+ SET OPTION COMMIT = *NONE
     C/END-EXEC

      /COPY TRY2,PRCADM

     FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP)

     D MenuState       S             10A   INZ('MAIN')
     D UserId          S             20A
     D AdminUsrId      S              8A
     D ActionCode      S              1A
     D NewEmpId        S              8A
     D NewCustId       S              8A
     D DspTs           S               Z
     D AdmMsgId        S              7A
     D AdmMsgData      S            256A
     D AdmMsgDataLen   S             10I 0 INZ(0)
     D AdmMsgKey       S              4A
     D ErrCode         DS
     D  BytesProv                    10I 0 INZ(%SIZE(ErrCode))
     D  BytesAvail                   10I 0 INZ(0)
     D  MsgIdErr                      7A
     D  Reserved                      1A
     D  MsgDta                      200A
     D AdmMsgPending   S               N   INZ(*OFF)
     D ApiMsgType      S             10A   INZ('*DIAG     ')
     D ApiCallStk      S             10A   INZ('*         ')
     D ApiCallCnt      S             10I 0 INZ(0)
     D ApiRmvType      S             10A   INZ('*ALL      ')
     D ApiRmvKey       S              4A   INZ(*BLANKS)
     D ApiBankMsgF     S             20A   INZ('BANKMSGF  deepsing31')
     D UserRole        S             15A
     D TrnMode         S              3A

     D SendProgramMsg  PR                  EXTPROC('SENDPROGRAMMSG')
     D  PmMsgId                       7A   CONST
     D  PmMsgData                   256A   CONST VARYING
     D  PmPgmQ                       10A   CONST

     D ClearProgramMsgs...
     D                 PR                  EXTPROC('CLEARPROGRAMMSGS')
     D  PmPgmQ                       10A   CONST

     D SendMsg         PR
     D ShowMsgSfl      PR
     D ClearMsgs       PR

     C     *ENTRY        PLIST
     C                   PARM                    UserId

     C                   CALLP     LoadHeader

      *---------------------------------------------------------
      * Main Screen Loop
      *---------------------------------------------------------
     C     MainLoop      TAG
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C*                   WRITE     ADMIN
     C                   CALLP     ShowMsgSfl
     C*                   READ      ADMIN
     C                   EXFMT     ADMIN
     C                   EVAL      *IN90 = *OFF
     C                   CALLP     ClearMsgs
     C
     C                   SELECT
     C                   WHEN      *IN03 = *ON
     C                   IF        UserRole = 'ADMIN' AND MenuState = 'REPORTS'
     C                   EVAL      MenuState = 'MAIN'
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop
     C                   ELSE
     C                   GOTO      MainLoop
     C                   ENDIF

     C                   WHEN      *IN05 = *ON
     C                   GOTO      Refresh
     C                   WHEN      *IN08 = *ON
     C
     C                   SELECT
     C                   WHEN      UserRole = 'ADMIN'
     C                   GOTO      NewEmpSetup
     C                   WHEN      UserRole = 'BANK OFFICER'
     C                   GOTO      NewCusAccStp
     C                   ENDSL
     C
     C                   WHEN      UserRole = 'ADMIN' AND MenuState = 'MAIN'
     C                   SELECT
     C                   WHEN      DSelection = '1'
     C                   GOTO      ShowUsers
     C                   WHEN      DSelection = '2'
     C                   GOTO      ShowEmployees
     C                   WHEN      DSelection = '3'
     C                   GOTO      ShowAudit
     C                   WHEN      DSelection = '4'
     C                   GOTO      ShowReports
     C                   WHEN      DSelection = *BLANKS
     C                   GOTO      MainLoop
     C                   WHEN      DSelection = '90'
     C                   GOTO      EndPgm
     C                   OTHER
     C                   EVAL      AdmMsgId='ADM0001'
     C                   CALLP     SendMsg
     C                   EVAL      *IN90 = *ON
     C                   CLEAR                   DSelection
     C                   GOTO      MainLoop
     C                   ENDSL
     C
     C                   WHEN      UserRole = 'ADMIN' AND MenuState = 'REPORTS'
     C
     C                   SELECT
     C                   WHEN      DSelection = '1'
     C                   GOTO      ShowCusReport
     C                   WHEN      DSelection = '2'
     C                   GOTO      ShowAccReport
     C                   WHEN      DSelection = '3'
     C                   GOTO      ShowTrnReport
     C                   WHEN      DSelection = '4'
     C                   GOTO      ShowLoanReport
     C                   WHEN      DSelection = '5'
     C                   GOTO      ShowAudRpt
     C                   WHEN      DSelection = *BLANKS
     C                   GOTO      MainLoop
     C                   OTHER
     C                   EVAL      AdmMsgId='ADM0001'
     C                   CALLP     SendMsg
     C                   EVAL      *IN90 = *ON
     C                   CLEAR                   DSelection
     C                   GOTO      MainLoop
     C                   ENDSL
     C
     C                   WHEN      UserRole = 'BANK OFFICER'
     C
     C                   SELECT
     C                   WHEN      DSelection = '1'
     C                   GOTO      ShowCusMgt
     C                   WHEN      DSelection = '2'
     C                   GOTO      ShowAccMgt
     C                   WHEN      DSelection = '3'
     C                   GOTO      ShowLonMgt
     C                   WHEN      DSelection = '4'
     C                   GOTO      ShowCusEnq
     C                   WHEN      DSelection = *BLANKS
     C                   GOTO      MainLoop
     C                   WHEN      DSelection = '90'
     C                   GOTO      EndPgm
     C                   OTHER
     C                   EVAL      AdmMsgId='ADM0001'
     C                   CALLP     SendMsg
     C                   EVAL      *IN90 = *ON
     C                   CLEAR                   DSelection
     C                   GOTO      MainLoop
     C                   ENDSL
     C
     C                   WHEN      UserRole = 'CASHIER'
     C
     C                   SELECT
     C                   WHEN      DSelection = '1'
     C                   GOTO      ShowDeposit
     C                   WHEN      DSelection = '2'
     C                   GOTO      ShowWithdraw
     C                   WHEN      DSelection = '3'
     C                   GOTO      ShowFundTx
     C                   WHEN      DSelection = *BLANKS
     C                   GOTO      MainLoop
     C                   WHEN      DSelection = '90'
     C                   GOTO      EndPgm
     C                   OTHER
     C                   EVAL      AdmMsgId='ADM0001'
     C                   CALLP     SendMsg
     C                   EVAL      *IN90 = *ON
     C                   CLEAR                   DSelection
     C                   GOTO      MainLoop
     C                   ENDSL
     C
     C                   ENDSL

     C     Refresh       TAG
     C                   CALLP     LoadHeader
     C                   SETOFF                                       05        Refresh
     C                   GOTO      MainLoop

     C     ShowCusMgt    TAG
     C                   CLEAR                   DSelection
     C                   CALL      'BOFCUS'
     C                   PARM                    UserId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowAccMgt    TAG
     C                   CLEAR                   DSelection
     C                   CALL      'BOFACC'
     C                   PARM                    UserId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowLonMgt    TAG
     C                   CLEAR                   DSelection
     C                   CALL      'BOFLON'
     C                   PARM                    UserId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop
     C
     C     ShowDeposit   TAG
     C                   CLEAR                   DSelection
     C                   EVAL      TrnMode = 'DEP'
     C                   CALL      'BOFTRN'
     C                   PARM                    UserId
     C                   PARM                    TrnMode
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop
     C
     C     ShowWithdraw  TAG
     C                   CLEAR                   DSelection
     C                   EVAL      TrnMode = 'WIT'
     C                   CALL      'BOFTRN'
     C                   PARM                    UserId
     C                   PARM                    TrnMode
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop
     C
     C     ShowFundTx    TAG
     C                   CLEAR                   DSelection
     C                   EVAL      TrnMode = 'FND'
     C                   CALL      'BOFTRN'
     C                   PARM                    UserId
     C                   PARM                    TrnMode
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowCusEnq    TAG
     C                   CLEAR                   DSelection
     C                   CALL      'BOFENQ'
     C                   PARM                    UserId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowCusReport TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '1'
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINRPT'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        ActionCode = 'Q'
     C                   EVAL      MenuState = 'MAIN'
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowAccReport TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '2'
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINRPT'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        ActionCode = 'Q'
     C                   EVAL      MenuState = 'MAIN'
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowTrnReport TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '3'
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINRPT'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        ActionCode = 'Q'
     C                   EVAL      MenuState = 'MAIN'
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowLoanReportTAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '4'
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINRPT'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        ActionCode = 'Q'
     C                   EVAL      MenuState = 'MAIN'
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowAudRpt    TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '5'
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINRPT'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        ActionCode = 'Q'
     C                   EVAL      MenuState = 'MAIN'
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowUsers     TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = *BLANKS
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINUSR'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowEmployees TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = *BLANKS
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINEMP'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowAudit     TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = *BLANKS
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINAUD'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     ShowReports   TAG
     C                   EVAL      MenuState = 'REPORTS'
     C                   CALLP     LoadHeader
     C                   CLEAR                   DSelection
     C                   GOTO      MainLoop

     C     NewEmpSetup   TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '1'
     C                   EVAL      NewEmpId = *BLANKS
     C                   CALL      'ADMINUSR'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        NewEmpId <> *BLANKS
     C                   CALL      'ADMINEMP'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewEmpId
     C                   IF        ActionCode <> 'Y'
     C/EXEC SQL
     C+ DELETE FROM USERPF WHERE EMPID = :NewEmpId
     C/END-EXEC
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0007'
     C                   CALLP     SendMsg
     C                   ENDIF
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     NewCusAccStp  TAG
     C                   CLEAR                   DSelection
     C                   EVAL      ActionCode = '1'
     C                   EVAL      NewCustId = *BLANKS
     C                   CALL      'BOFCUS'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewCustId
     C                   IF        ActionCode = 'Y'
     C                   EVAL      ActionCode = '1'
     C                   CALL      'BOFACC'
     C                   PARM                    UserId
     C                   PARM                    ActionCode
     C                   PARM                    NewCustId
     C                   IF        ActionCode <> 'Y'
     C/EXEC SQL
     C+ DELETE FROM CUSTPF WHERE CUSTID = :NewCustId
     C/END-EXEC
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0007'
     C                   CALLP     SendMsg
     C                   ENDIF
     C                   ENDIF
     C                   CALLP     LoadHeader
     C                   GOTO      MainLoop

     C     EndPgm        TAG
     C                   SETON                                        LR
     C                   RETURN

      *---------------------------------------------------------
      * Load Screen Header Data
      *---------------------------------------------------------
     p     LoadHeader  B
     D     LoadHeader  PI
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CLEAR                   DSelection
     C                   EVAL      AdminUsrId = %SUBST(UserId:1:8)
     C                   CALLP     GetAdminHeader(AdminUsrId:DUSER:DEMP)
     C                   EVAL      UserRole = %trim(GetValue('USERPF':'USRROLE':
     C                             'USRID':AdminUsrId))
     C
     C                   SELECT
     C                   WHEN      UserRole = 'ADMIN' AND MenuState = 'MAIN'
     C                   SETOFF                                       89
     C                   EVAL      DTITLE = '       ADMIN MENU'
     C                   EVAL      D1 = ' 1. User Management'
     C                   EVAL      D2 = ' 2. Employee Management'
     C                   EVAL      D3 = ' 3. Audit Logs'
     C                   EVAL      D4 = ' 4. Reports'
     C                   EVAL      D5 = '90. Logout'
     C                   EVAL      DFTR = 'F5=Refresh  F8=New User Setup'
     C
     C                   WHEN      UserRole = 'ADMIN' AND MenuState = 'REPORTS'
     C                   SETON                                        89
     C                   EVAL      DTITLE = '    REPORT SELECTION'
     C                   EVAL      D1 = ' 1. Customer Report'
     C                   EVAL      D2 = ' 2. Account Report'
     C                   EVAL      D3 = ' 3. Transaction Report'
     C                   EVAL      D4 = ' 4. Loan Report'
     C                   EVAL      D5 = ' 5. Audit Report'
     C                   EVAL      DFTR = 'F3=Exit  F5=Refresh'
     C
     C                   WHEN      UserRole = 'BANK OFFICER'
     C                   SETOFF                                       89
     C                   EVAL      DTITLE = '    BANK OFFICER MENU'
     C                   EVAL      D1 = ' 1. Customer Management'
     C                   EVAL      D2 = ' 2. Account Management'
     C                   EVAL      D3 = ' 3. Loan Management'
     C                   EVAL      D4 = ' 4. Customer Inquiry'
     C                   EVAL      D5 = '90. Logout'
     C                   EVAL      DFTR='F5=Refresh   '+
     C                                  'F8=New Account Setup'
     C
     C                   WHEN      UserRole = 'CASHIER'
     C                   SETOFF                                       89
     C                   EVAL      DTITLE = '      CASHIER MENU'
     C                   EVAL      D1 = ' 1. Deposit'
     C                   EVAL      D2 = ' 2. Withdrawal'
     C                   EVAL      D3 = ' 3. Fund Transfer'
     C                   EVAL      D4 = '90. Logout'
     C                   EVAL      D5 = *BLANKS
     C                   EVAL      DFTR='F5=Refresh'
     C                   ENDSL
     p     LoadHeader  E

      *---------------------------------------------------------
      * Send Message to Message Subfile
      *---------------------------------------------------------
     P SendMsg         B
     D SendMsg         PI
     C                   SETON                                        99        SFLEND
     C                   CALLP     SendProgramMsg(AdmMsgId:
     C                             %TRIM(AdmMsgData):'MENUS     ')
     C                   EVAL      AdmMsgPending = *ON
     C                   CLEAR                   AdmMsgData
     C                   CLEAR                   AdmMsgId
     P SendMsg         E

     P ShowMsgSfl      B
     D ShowMsgSfl      PI
     C                   SETON                                        99        SFLEND
     C                   EVAL      SFLPGMQ='MENUS     '
     C                   WRITE     MSGCTL
     P ShowMsgSfl      E

     P ClearMsgs       B
     D ClearMsgs       PI
     C                   IF        AdmMsgPending = *OFF
     C                   RETURN
     C                   ENDIF
     C                   CALLP     ClearProgramMsgs('MENUS     ')
     C                   EVAL      AdmMsgPending = *OFF
     C                   SETON                                        98        Clear SFL
     C                   EVAL      SFLPGMQ='MENUS     '
     C                   WRITE     MSGCTL
     C                   SETOFF                                       98        Clear SFL
     P ClearMsgs       E





