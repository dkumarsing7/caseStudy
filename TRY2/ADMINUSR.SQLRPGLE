      *===================================================
      * Program: ADMINUSR
      * Description: Admin Employee Management Program
      *=========================================================
     H DFTACTGRP(*NO) ACTGRP(*CALLER) OPTION(*SRCSTMT:*NODEBUGIO)
     H BNDDIR('BNDDIR1')

      /COPY TRY2,PRCADM
      /COPY TRY2,PRCMGT


     FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP) SFILE(ADM1SFL:RRN)
     F                                     SFILE(IACSFL:IacRRN)
     F                                     SFILE(F4SFL:RoleRRN)
     D UsrArray        DS                  LIKEDS(UsrSflData_t) DIM(9999)
     D UsrCount        S             10I 0
     D LoopI           S             10I 0
     D Idx             S             10I 0
     D IacRRN          S              5S 0 INZ(0)
     D RoleRRN         S              4S 0 INZ(0)
     D InactIds        S             10A   DIM(9999)
     D InvalidOpt      S               N   INZ(*OFF)
     D W_AudOld        S             25A
     D W_AudNew        S             25A

     D UserId          S             20A
     D AdminUsrId      S              8A
     D PrmAction       S              1A
     D PrmEmpId        S              8A
     D RRN             S              5S 0
     D DspTs           S               Z
     D ReLoadReq       S               N   INZ(*OFF)
     D SelOpts         S              1A   DIM(9999)
     D SelRRNs         S              5S 0 DIM(9999)
     D SelUsrIds       S             10A   DIM(9999)
     D TmpOptChar      S              1A
     D TmpRRNNum       S              5S 0
     D TmpUsrIdStr     S             10A
     D SelCount        S              5S 0 INZ(0)
     D BatchCancelled  S               N   INZ(*OFF)
     D OptOrder        S              1A   DIM(10)
     D OrderCnt        S              5S 0 INZ(0)
     D OrdIdx          S              5S 0 INZ(0)
     D CurOptTyp       S              1A
     D OptFound        S               N   INZ(*OFF)
     D OptJ            S              5S 0 INZ(0)
     D FilterSts       S              1A   INZ(*BLANKS)
     D CurOpen         S               N   INZ(*OFF)
     D SameData        S               N   INZ(*OFF)
     D NextEmpNo       S              5S 0 INZ(0)
     D ErrRRN          S              4S 0 INZ(9999)
     D CSRRRN          S              4S 0
     D CURPOS          S              5S 0
     D SavedEmpId      S                   LIKE(EMPID)
     D FoundPos        S             10I 0 INZ(0)
     D ValidAdd        S               N   INZ(*OFF)
     D AlphaChars      S             53A
     D DigitChars      S             10A   INZ('0123456789')
     D AddrChars       S             66A
     D MailChars       S             67A
     D MailLen         S              3S 0 INZ(0)
     D ChkPos          S              3S 0 INZ(0)
     D AtPos           S              3S 0 INZ(0)
     D DotPos          S              3S 0 INZ(0)
     D W_USRPWD        S             20A
     D W_USRCRTBY      S             20A
     D W_USRROLE       S             20A
     D W_EMPID         S              8A
     D W_USRSTS        S              1A
     D W_USRCRTDT      S               D
     D W_USRLGNDT      S               D
     D W_USRLGNTM      S               T
     D OldUsrRole      S                   LIKE(USRROLE)
     D OldUsrSts       S                   LIKE(USRSTS)
     D SelCnt          S              5S 0 INZ(0)
     D ErrCnt          S              5S 0 INZ(0)
     D ErrFlg          S               N   INZ(*OFF)
     D ErrRRNs         S              5S 0 DIM(9999)
     D LkpI            S              5S 0 INZ(0)
     D CurSelRRN       S              5S 0 INZ(0)
     D W_RoleName      S             15A
     D OldFltId        S                   LIKE(DF_USRID)
     D OldFltEmpId     S                   LIKE(DF_EMPID)
     D OldFltName      S                   LIKE(DF_EMPNAME)
     D OldFltRole      S                   LIKE(DF_ROLE)
     D WrkFltId        S                   LIKE(DF_USRID)
     D WrkFltEmpId     S                   LIKE(DF_EMPID)
     D WrkFltName      S                   LIKE(DF_EMPNAME)
     D WrkFltRole      S                   LIKE(DF_ROLE)
     D W_OldEmpD       S            500A   VARYING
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
     D ExitProg        PR

     C     *ENTRY        PLIST
     C                   PARM                    UserId
     C                   PARM                    PrmAction
     C                   PARM                    PrmEmpId

     C/EXEC SQL
     C+ SET OPTION COMMIT = *NONE
     C/END-EXEC

     C                   EVAL      AlphaChars =
     C                             'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
     C                             'abcdefghijklmnopqrstuvwxyz '
     C                   EVAL      AddrChars = AlphaChars + DigitChars + ',/-'
     C                   EVAL      MailChars =
     C                             'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
     C                             'abcdefghijklmnopqrstuvwxyz' +
     C                             '0123456789@._-'
     C                   EXSR      LoadHeader
     C                   IF        PrmAction = '1'
     C                   EXSR      CreateUsr
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C                   EXSR      LoadUsers

      *---------------------------------------------------------
      * Employee Processing Loop
      *---------------------------------------------------------
     C     EmpLoop       TAG
     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF
     C                   IF        CSRRRN < 1
     C                   EVAL      CSRRRN = 1
     C                   ENDIF
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   EXSR      LoadFooter
     C                   WRITE     COMFTR
     C                   EXFMT(E)  ADM1CTL
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      EmpLoop
     C                   ENDIF
     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF

     C                   CALLP     ClearMsgs
     C                   IF        *IN03=*ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C     *IN05         CABEQ     *ON           ReloadEmp
      * F6 Add option removed
      * C     *IN06         CABEQ     *ON           AddEmp
     C     *IN08         CABEQ     *ON           ToggleFilter
     C                   IF        UsrCount > 0
     C                   EXSR      ProcessOptions
     C                   ENDIF
     C                   EVAL      WrkFltId = DF_USRID
     C                   EVAL      WrkFltEmpId = DF_EMPID
     C                   EVAL      WrkFltName = DF_EMPNAME
     C                   EVAL      WrkFltRole = DF_ROLE
     C*                   CLEAR                   DF_USRID
     C*                   CLEAR                   DF_EMPID
     C*                   CLEAR                   DF_EMPNAME
     C                   IF        WrkFltId <> OldFltId OR
     C                             WrkFltEmpId <> OldFltEmpId OR
     C                             WrkFltName <> OldFltName OR
     C                             WrkFltRole <> OldFltRole
     C                   EVAL      OldFltId = WrkFltId
     C                   EVAL      OldFltEmpId = WrkFltEmpId
     C                   EVAL      OldFltName = WrkFltName
     C                   EVAL      OldFltRole = WrkFltRole
     C                   EVAL      ReLoadReq = *ON
     C                   ENDIF
     C                   IF        ReLoadReq = *ON OR UsrCount = 0
     C                   EVAL      ReLoadReq = *OFF
     C                   EXSR      LoadUsers
     C                   ENDIF
     C                   GOTO      EmpLoop

     C     ReloadEmp     TAG
     C                   SETOFF                                       05        Refresh
     C                   EVAL      FilterSts = *BLANKS
     C                   CLEAR                   DF_USRID
     C                   CLEAR                   DF_EMPID
     C                   CLEAR                   DF_EMPNAME
     C                   CLEAR                   DF_ROLE
     C                   CLEAR                   WrkFltId
     C                   CLEAR                   WrkFltEmpId
     C                   CLEAR                   WrkFltName
     C                   CLEAR                   WrkFltRole
     C                   EVAL      OldFltId = WrkFltId
     C                   EVAL      OldFltEmpId = WrkFltEmpId
     C                   EVAL      OldFltName = WrkFltName
     C                   EVAL      OldFltRole = WrkFltRole
     C                   EXSR      LoadUsers
     C                   GOTO      EmpLoop

     C     ToggleFilter  TAG
     C                   SETOFF                                       08
     C                   SELECT
     C                   WHEN      FilterSts = *BLANKS
     C                   EVAL      FilterSts = 'A'
     C                   WHEN      FilterSts = 'A'
     C                   EVAL      FilterSts = 'I'
     C                   WHEN      FilterSts = 'I'
     C                   EVAL      FilterSts = 'A'
     C                   ENDSL
     C                   EXSR      LoadUsers
     C                   GOTO      EmpLoop


      *---------------------------------------------------------
      * Subroutine: LOADHEADER
      *---------------------------------------------------------
     C     LoadHeader    BEGSR
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      AdminUsrId = %SUBST(UserId:1:8)
     C                   CALLP     GetAdminHeader(AdminUsrId:DUSERID:DEMP)
     C                   EVAL      DTITLE = '     USER MANAGEMENT'
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: LOADFOOTER
      *---------------------------------------------------------
     C     LoadFooter    BEGSR
     C                   SELECT
     C                   WHEN      FilterSts = *BLANKS
     C                   EVAL      DCOMFTR = 'F3=Exit    F5=Refresh    ' +
     C                             'F8=Active'
     C                   WHEN      FilterSts = 'A'
     C                   EVAL      DCOMFTR = 'F3=Exit    F5=Refresh    ' +
     C                             'F8=Inactive'
     C                   WHEN      FilterSts = 'I'
     C                   EVAL      DCOMFTR = 'F3=Exit    F5=Refresh    ' +
     C                             'F8=Active'
     C                   ENDSL
     C                   ENDSR

      *---------------------------------------------------------
      * Load Employees into Subfile
      *---------------------------------------------------------
     C     LoadUsers     BEGSR
     C     LoadUsrRpt    TAG
     C                   EXSR      LoadHeader
      * Check for matching records BEFORE clearing the SFL.
      * If none found, keep the existing SFL content and just show message.
     C                   EVAL      UsrCount = GetUsrSflData(UsrArray:
     C                                        WrkFltId:WrkFltEmpId:WrkFltName:
     C                                        WrkFltRole)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   IF        UsrCount = 0
     C                   IF        WrkFltId <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        WrkFltEmpId <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        WrkFltName <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        WrkFltRole <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   EVAL      AdmMsgId = 'ADM0023'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
      * Records found: clear the SFL and reload
     C                   SETOFF                                       91        SFLEND
     C                   SETON                                        90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   WRITE     ADM1CTL
     C                   SETOFF                                       90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   Z-ADD     0             RRN
      * Loop to populate the subfile with user records
     C                   EVAL      FoundPos = 0
     C                   FOR       LoopI = 1 TO UsrCount
     C                   IF        FilterSts = *BLANKS OR
     C                             UsrArray(LoopI).UsrSts = FilterSts
     C                   EVAL      USRID = UsrArray(LoopI).UsrId
     C                   EVAL      EMPID = UsrArray(LoopI).EmpId
     C                   EVAL      EMPNAME = UsrArray(LoopI).EmpName
     C                   EVAL      USRROLE = UsrArray(LoopI).UsrRole
     C                   EVAL      USRSTS = UsrArray(LoopI).UsrSts
     C                   EVAL      USRLGNDT = %DATE(UsrArray(LoopI).UsrLgnDt)
     C                   EVAL      USRCRTBY = UsrArray(LoopI).UsrCrtBy
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   IF        WrkFltId <> *BLANKS
     C                   SETON                                        81        UsrId Pink
     C                   ELSE
     C                   SETOFF                                       81        UsrId Pink
     C                   ENDIF
     C                   IF        WrkFltEmpId <> *BLANKS
     C                   SETON                                        86        EmpId Pink
     C                   ELSE
     C                   SETOFF                                       86        EmpId Pink
     C                   ENDIF
     C                   IF        WrkFltName <> *BLANKS
     C                   SETON                                        82        Name Pink
     C                   ELSE
     C                   SETOFF                                       82        Name Pink
     C                   ENDIF
     C                   IF        WrkFltRole <> *BLANKS
     C                   SETON                                        87        Role Pink
     C                   ELSE
     C                   SETOFF                                       87        Role Pink
     C                   ENDIF
     C                   SELECT
     C                   WHEN      UsrArray(LoopI).UsrSts = 'A'
     C                   SETON                                        83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   WHEN      UsrArray(LoopI).UsrSts = 'I'
     C                   SETOFF                                       83        Active Yellow
     C                   SETON                                        84        Inactive Red
     C                   OTHER
     C                   SETOFF                                       83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   ENDSL
     C                   ADD       1             RRN
     C                   EVAL      SFLRRN = RRN
     C                   CLEAR                   DSELECTION
     C                   CLEAR                   DOPT
     C                   SETOFF                                       88        Position Cursor
     C                   IF        %TRIM(SavedEmpId) <> *BLANKS AND
     C                             UsrArray(LoopI).EmpId = SavedEmpId
     C                   EVAL      FoundPos = RRN
     C                   ENDIF
     C                   WRITE     ADM1SFL
     C                   SETON                                        98
     C                   SETON                                        99
     C                   ENDIF
     C                   ENDFOR
     C                   IF        RRN = 0 AND FilterSts <> *BLANKS
     C                   EVAL      FilterSts = *BLANKS
     C                   EVAL      AdmMsgId = 'ADM0023'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   IF        FoundPos > 0
     C                   EVAL      CSRRRN = FoundPos
     C                   EVAL      CURPOS = FoundPos
     C                   ELSE
     C                   EVAL      CSRRRN = 1
     C                   EVAL      CURPOS = 1
     C                   ENDIF
     C                   CLEAR                   SavedEmpId
     C                   SETON                                        93        SFLDSPCTL
     C                   SETON                                        91        SFLEND
     C                   IF        RRN > 0
     C                   SETON                                        92        SFLDSP
     C                   ELSE
     C                   SETOFF                                       92        SFLDSP
     C                   ENDIF
     C                   ENDSR

      *---------------------------------------------------------
      * Process User Selected Options
      *---------------------------------------------------------
     C     ProcessOptionsBEGSR
     C                   EVAL      ReLoadReq = *OFF
     C                   EVAL      IacRRN = 0
     C                   EVAL      DFILE = 'EMPPF'
     C                   EVAL      DLIB = '*LIBL'
     C                   SETOFF                                       98
     C                   SETOFF                                       99

     C                   EVAL      InvalidOpt = *OFF
     C                   EVAL      ErrRRN = 9999
     C                   EVAL      SelCount = 0
     C                   EVAL      BatchCancelled = *OFF
     C     ReadVal       TAG
     C                   READC     ADM1SFL                                80
     C     *IN80         CABEQ     *ON           ValDone
     C                   IF        SFLRRN >= 1 AND SFLRRN <= UsrCount
     C                   EVAL      USRSTS = UsrArray(SFLRRN).UsrSts
     C                   ENDIF
     C                   IF        DOPT = *BLANKS
     C                   SETOFF                                       88        Position Cursor
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   GOTO      ReadVal
     C                   ENDIF

     C                   SELECT
     C                   WHEN      DOPT='2' OR DOPT='5' OR
     C                             (DOPT='4' AND USRSTS <> 'I')
     C                   EVAL      SelCount = SelCount + 1
     C                   EVAL      SelOpts(SelCount) = DOPT
     C                   EVAL      SelRRNs(SelCount) = SFLRRN
     C                   EVAL      SelUsrIds(SelCount) = UsrArray(SFLRRN).UsrId
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   WHEN      DOPT='4' AND USRSTS = 'I'
     C                   EVAL      AdmMsgId='ADM0034'
     C                   CALLP     SendMsg
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   IF        SFLRRN < ErrRRN
     C                   EVAL      ErrRRN = SFLRRN
     C                   ENDIF
     C                   EVAL      InvalidOpt = *ON
     C                   OTHER
     C                   EVAL      AdmMsgId='ADM0015'
     C                   CALLP     SendMsg
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   IF        SFLRRN < ErrRRN
     C                   EVAL      ErrRRN = SFLRRN
     C                   ENDIF
     C                   EVAL      InvalidOpt = *ON
     C                   ENDSL
     C                   GOTO      ReadVal

     C     ValDone       TAG
     C                   IF        InvalidOpt = *ON
     C                   IF        ErrRRN <> 9999
     C                   EVAL      CURPOS = ErrRRN
     C     ErrRRN        CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   SETON                                        88        Position Cursor
     C                   SETON                                        95        Reverse Image
     C                   SETON                                        94        SFLNXTCHG
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   ENDIF
     C                   LEAVESR
     C                   ENDIF

     C* Sort options so non-4 options (2, 5) are processed first, and 4 is processed LAST
     C                   IF        SelCount > 1
     C                   FOR       LoopI = 1 TO SelCount - 1
     C                   FOR       OptJ = LoopI + 1 TO SelCount
     C                   IF        SelOpts(LoopI) = '4' AND SelOpts(OptJ) <> '4'
     C                   EVAL      TmpOptChar = SelOpts(LoopI)
     C                   EVAL      SelOpts(LoopI) = SelOpts(OptJ)
     C                   EVAL      SelOpts(OptJ) = TmpOptChar
     C                   EVAL      TmpRRNNum = SelRRNs(LoopI)
     C                   EVAL      SelRRNs(LoopI) = SelRRNs(OptJ)
     C                   EVAL      SelRRNs(OptJ) = TmpRRNNum
     C                   EVAL      TmpUsrIdStr = SelUsrIds(LoopI)
     C                   EVAL      SelUsrIds(LoopI) = SelUsrIds(OptJ)
     C                   EVAL      SelUsrIds(OptJ) = TmpUsrIdStr
     C                   ENDIF
     C                   ENDFOR
     C                   ENDFOR
     C                   ENDIF

     C                   IF        SelCount > 0
     C                   FOR       LoopI = 1 TO SelCount
     C                   EVAL      CurSelRRN = SelRRNs(LoopI)
     C                   EVAL      RRN = CurSelRRN
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   FOR       Idx = 1 TO UsrCount
     C                   IF        UsrArray(Idx).UsrId = USRID
     C                   EVAL      EMPNAME = UsrArray(Idx).EmpName
     C                   EVAL      USRSTS = UsrArray(Idx).UsrSts
     C                   EVAL      USRROLE = UsrArray(Idx).UsrRole
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   EVAL      SavedEmpId = EMPID
     C                   EVAL      DOPT = SelOpts(LoopI)
     C                   SELECT
     C                   WHEN      DOPT = '2'
     C                   EXSR      EditUsr
     C                   IF        *IN12 = *ON
     C                   EVAL      CURPOS = CurSelRRN
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF
     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayUsr
     C                   IF        *IN12 = *ON
     C                   EVAL      CURPOS = CurSelRRN
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF
     C                   WHEN      DOPT = '4'
     C                   IF        IacRRN = 0
     C                   EVAL      ICTHDG = 'User Id       Emp Name      ' +
     C                                      '                      Status   '+
     C                                      'User Role'
     C                   SETON                                        40        Clear SFL
     C                   WRITE     INACTL
     C                   SETOFF                                       40        Clear SFL
     C                   ENDIF
     C                   EVAL      IacRRN = IacRRN + 1
     C                   EVAL      InactIds(IacRRN) = USRID
     C                   EVAL      IACID = USRID
     C                   EVAL      IACNAME = EMPNAME
     C                   EVAL      IACSTS = USRSTS
     C                   EVAL      IACROLE = USRROLE
     C                   WRITE     IACSFL
     C                   ENDSL
     C                   ENDIF
     C                   IF        *IN03 = *ON
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR

     C     OptDone       TAG
     C                   IF        IacRRN > 0 AND *IN03 = *OFF
     C                   SETON                                        41        SFLEND
     C                   SETON                                        42        SFLDSP
     C                   SETON                                        43        SFLDSPCTL
     C                   EVAL      DCOMFTR = 'F3=Exit  F12=Cancel'
     C                   CALLP     ShowMsgSfl
     C                   WRITE     COMFTR
     C                   EXFMT(E)  INACTL
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      OptDone
     C                   ENDIF
     C                   SETOFF                                       41        SFLEND
     C                   SETOFF                                       42        SFLDSP
     C                   SETOFF                                       43        SFLDSPCTL
     C                   IF        *IN03 = *ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C                   IF        *IN12 = *OFF
     C                   EXSR      ProcInact
     C                   EVAL      ReLoadReq = *ON
     C                   ELSE
     C                   SETOFF                                       12        Cancel
     C                   FOR       OptJ = 1 TO SelCount
     C                   IF        SelOpts(OptJ) = '4'
     C                   EVAL      RRN = SelRRNs(OptJ)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = '4'
     C                   SETON                                        94        SFLNXTCHG
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   ENDIF
     C                   ENDIF
     C                   IF        ReLoadReq = *ON
     C                   EXSR      LoadUsers
     C                   ENDIF
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: PROCINACT
      *---------------------------------------------------------
     C     ProcInact     BEGSR
      * Loop to process the list of inactive employees
     C                   FOR       LoopI = 1 TO IacRRN
     C                   EVAL      USRID = InactIds(LoopI)
     C                   IF        LoopI = 1
     C                   EVAL      SavedEmpId = USRID
     C                   ENDIF
     C                   EXSR      SrnInactUsr
     C                   ENDFOR
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: CLEAREMPDTL
      *---------------------------------------------------------
     C     ClearUsrDtl   BEGSR
     C                   EVAL      DspTs = %TIMESTAMP() +
     C                             %HOURS(3) + %MINUTES(30)
     C                   CLEAR                   USRID
     C                   CLEAR                   EMPID
     C                   CLEAR                   EMPNAME
     C                   CLEAR                   USRROLE
     C                   EVAL      USRSTS = 'A'
     C                   EVAL      USRLGNDT = d'0001-01-01'
     C                   EVAL      USRLGNTM = t'00.00.00'
     C                   EVAL      USRCRTDT = %DATE()
     C                   EVAL      USRCRTBY = UserId
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: GETNEXTEMPID
      *---------------------------------------------------------
     C     SrnGetNxtId   BEGSR
     C                   EVAL      *IN99 = GetNextEmpId(EMPID)
     C                   EVAL      *IN99 = GetNextUsrId(USRID)
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: CREATEEMP
      *---------------------------------------------------------
     C     CreateUsr     BEGSR
     C                   EXSR      LoadHeader
     C                   EXSR      ClearUsrDtl
     C                   EXSR      SrnGetNxtId
     C                   SETOFF                                       89        Display Attribute
     C                   SETON                                        87        Show F4 Prompt
     C                   SETON                                        85        Protect EMPID in Add
     C                   SETON                                        65        Add Mode Only
     C                   EVAL      DSUBTITLE='        ADD MODE'
     C                   EVAL      DCOMFTR =
     C                             'F3=Exit  F5=Refresh  F12=Cancel'
     C                   EXSR      ClearUsrInd
     C                   SETON                                        24

     C     AddLoop       TAG
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   WRITE     COMFTR
     C                   IF        USRSTS = 'I'
     C                   EVAL      RDUSRSTS = 2
     C                   EVAL      DSPRDUSR = 'Inactive'
     C                   ELSE
     C                   EVAL      RDUSRSTS = 1
     C                   EVAL      DSPRDUSR = 'Active  '
     C                   ENDIF
     C                   SETON                                        78        Hide User Role UL
     C                   EXFMT(E)  ADM1DSP
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      AddLoop
     C                   ENDIF
     C                   SETOFF                                         24
     C                   IF        RDUSRSTS = 2
     C                   EVAL      USRSTS = 'I'
     C                   ELSE
     C                   EVAL      USRSTS = 'A'
     C                   ENDIF
     C                   EXSR      ClearUsrInd
     C                   CALLP     ClearMsgs
     C                   IF        *IN03=*ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C     *IN12         CABEQ     *ON           AddExit
     C     *IN05         CABEQ     *ON           AddRefresh
     C                   IF        *IN04 = *ON
     C                   SETOFF                                       04        Prompt
     C                   IF        %TRIM(FLD) = 'USRROLE'
     C                   EXSR      ShowRoleLkp
     C                   ENDIF
     C                   GOTO      AddLoop
     C                   ENDIF
     C                   EXSR      AddSave
     C                   IF        ValidAdd = *OFF
     C                   GOTO      AddLoop
     C                   ENDIF

     C                   EVAL      W_USRPWD = 'WELCOME@123'
     C                   EVAL      W_USRCRTBY = UserId
     C                   IF        InsertUsr(USRID: EMPID: USRROLE:
     C                                       W_USRPWD: USRSTS: W_USRCRTBY) = *ON
     C                   EVAL      AdmMsgId='ADM0007'
     C                   EVAL      ReLoadReq = *ON
     C                   CALLP     SendMsg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'ADDUSR':USRID:
     C                                        '-':'User Created':'S')
     C                   IF        PrmAction = '1'
     C                   EVAL      PrmEmpId = EMPID
     C                   ENDIF
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'ADDUSR':USRID:
     C                                        '-':'Insert Failed':'F')
     C                   GOTO      AddLoop
     C                   ENDIF
     C                   GOTO      AddExit

     C     AddRefresh    TAG
     C                   SETOFF                                       05        Refresh
     C                   EXSR      ClearUsrDtl
     C                   EXSR      ClearUsrInd
     C                   EXSR      SrnGetNxtId
     C                   GOTO      AddLoop

     C     AddExit       TAG
     C                   SETOFF                                       05        Refresh
     C                   SETOFF                                       12        Cancel
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: CLEAREMPIND
      *---------------------------------------------------------
     C     ClearUsrInd   BEGSR
     C                   EVAL      *IN50 = *OFF
     C                   EVAL      *IN31 = *OFF
     C                   EVAL      *IN32 = *OFF
     C                   EVAL      *IN33 = *OFF
     C                   EVAL      *IN34 = *OFF
     C                   EVAL      *IN35 = *OFF
     C                   EVAL      *IN36 = *OFF
     C                   EVAL      *IN37 = *OFF
     C                   EVAL      *IN24 = *OFF
     C                   EVAL      *IN38 = *OFF
     C                   ENDSR

      *---------------------------------------------------------
      * Validate Employee Fields
      *---------------------------------------------------------
     C     ValidateUsr   BEGSR
     C                   EVAL      ValidAdd = *ON
     C                   IF        USRROLE = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   EVAL      *IN24 = *ON
     C                   EVAL      *IN38 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   ENDIF
     C                   IF        USRSTS = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   ENDIF


     C                   ENDSR

     C     ShowRoleLkp   BEGSR
     C     RoleLkpSt     TAG
     C                   SETON                                        73        Clear
     C                   SETOFF                                       71
     C                   SETOFF                                       72
     C                   EVAL      F4TITLE = '   Select Role'
     C                   EVAL      F4COL   = 'Role Name'
     C                   WRITE     F4WDW
     C                   WRITE     F4CTL
     C                   SETOFF                                       73
     C                   SETON                                        71
     C                   SETON                                        72
     C                   SETOFF                                       74
     C                   Z-ADD     0             RoleRRN
     C/EXEC SQL
     C+ DECLARE RoleCur CURSOR FOR
     C+   SELECT ROLENAME FROM ROLEPF
     C+   ORDER BY ROLENAME
     C/END-EXEC
     C/EXEC SQL
     C+ OPEN RoleCur
     C/END-EXEC
     C                   DOW       1=1
     C/EXEC SQL
     C+ FETCH NEXT FROM RoleCur INTO :RCMNFLD
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   SETON                                        74
     C                   LEAVE
     C                   ENDIF
     C                   IF        RoleRRN >= 15
     C                   LEAVE
     C                   ENDIF
     C                   EVAL      ROPTION = *BLANKS
     C                   SETOFF                                       9495
     C                   ADD       1             RoleRRN
     C                   WRITE     F4SFL
     C                   ENDDO
     C/EXEC SQL
     C+ CLOSE RoleCur
     C/END-EXEC
     C                   EVAL      ROPTION = *BLANKS
     C                   EVAL      F4ERR = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C     RoleLkpLp     TAG
     C                   WRITE     F4WDW
     C                   EXFMT(E)  F4CTL
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      RoleLkpLp
     C                   ENDIF
     C                   EVAL      F4ERR = *BLANKS
     C                   IF        *IN12 = *ON
     C                   GOTO      RoleLkpEnd
     C                   ENDIF
     C                   IF        *IN03 = *ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C                   IF        *IN05 = *ON
     C                   GOTO      RoleLkpSt
     C                   ENDIF
     C                   EVAL      SelCnt = 0
     C                   EVAL      ErrCnt = 0
     C                   EVAL      ErrFlg = *OFF
     C     RoleReadLp    TAG
     C                   READC     F4SFL                                  99
     C                   IF        *IN99 = *OFF
     C                   IF        ROPTION = '1'
     C                   EVAL      SelCnt = SelCnt + 1
     C                   EVAL      SelRRNs(SelCnt) = RoleRRN
     C                   EVAL      W_RoleName = RCMNFLD
     C                   ELSE
     C                   IF        ROPTION <> *BLANKS
     C                   EVAL      ErrFlg = *ON
     C                   EVAL      ErrCnt = ErrCnt + 1
     C                   EVAL      ErrRRNs(ErrCnt) = RoleRRN
     C                   ELSE
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   ENDIF
     C                   GOTO      RoleReadLp
     C                   ENDIF
     C                   IF        ErrFlg = *ON OR SelCnt > 1
     C                   IF        ErrCnt > 0
     C                   FOR       LkpI = 1 TO ErrCnt
     C                   EVAL      RoleRRN = ErrRRNs(LkpI)
     C     RoleRRN       CHAIN     F4SFL
     C                   IF        %FOUND
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   IF        SelCnt > 0
     C                   FOR       LkpI = 1 TO SelCnt
     C                   EVAL      RoleRRN = SelRRNs(LkpI)
     C     RoleRRN       CHAIN     F4SFL
     C                   IF        %FOUND
     C                   SETON                                        94        SFLNXTCHG
     C                   IF        SelCnt > 1
     C                   SETON                                        95        Reverse Image
     C                   ELSE
     C                   SETOFF                                       95        Reverse Image
     C                   ENDIF
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   EVAL      F4ERR = 'Invalid Option'
     C                   GOTO      RoleLkpLp
     C                   ENDIF
     C                   IF        SelCnt = 1
     C                   EVAL      RoleRRN = SelRRNs(1)
     C     RoleRRN       CHAIN     F4SFL
     C                   IF        %FOUND
     C                   EVAL      ROPTION = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   EVAL      USRROLE = W_RoleName
     C                   GOTO      RoleLkpEnd
     C                   ENDIF
     C                   GOTO      RoleLkpLp
     C     RoleLkpEnd    TAG
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   SETOFF                                       12        Cancel
     C                   SETOFF                                       05        Refresh
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: ADDSAVE
      *---------------------------------------------------------
     C     AddSave       BEGSR
     C                   EXSR      ValidateUsr
     C                   IF        ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: EDITEMP
      *---------------------------------------------------------
     C     EditUsr       BEGSR
     C                   CALLP     ClearMsgs
     C     EditReload    TAG
     C                   IF        GetUsrDetails(USRID: W_EMPID: W_USRROLE:
     C                                           W_USRPWD: W_USRSTS:
     C                                           W_USRCRTDT: W_USRLGNDT:
     C                                           W_USRLGNTM) = *OFF
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      EMPID = W_EMPID
     C                   EVAL      USRROLE = W_USRROLE
     C                   EVAL      USRSTS = W_USRSTS
     C                   EVAL      USRCRTDT = W_USRCRTDT
     C                   EVAL      USRLGNDT = W_USRLGNDT
     C                   EVAL      USRLGNTM = W_USRLGNTM

     C                   EVAL      OldUsrRole = USRROLE
     C                   EVAL      OldUsrSts = USRSTS
     C                   SETOFF                                       89        Display Attribute
     C                   SETON                                        87        Hide F4 Prompt
     C                   SETON                                        85        Protect EMPID
     C                   SETOFF                                       65        Not Add Mode
     C                   EXSR      ClearUsrInd
     C                   SETON                                        24

     C     Edit1         TAG
     C                   EVAL      DSUBTITLE='        EDIT MODE'
     C                   EVAL      DCOMFTR =
     C                             'F3=Exit  F5=Refresh  F12=Cancel'
     C                   SETON                                        50        Hide Sec Fields
     C                   CALLP     ShowMsgSfl
     C                   WRITE     COMFTR
     C                   IF        USRSTS = 'I'
     C                   EVAL      RDUSRSTS = 2
     C                   EVAL      DSPRDUSR = 'Inactive'
     C                   ELSE
     C                   EVAL      RDUSRSTS = 1
     C                   EVAL      DSPRDUSR = 'Active  '
     C                   ENDIF
     C                   SETON                                        78        Hide User Role UL
     C                   EXFMT(E)  ADM1DSP
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      Edit1
     C                   ENDIF
     C                   SETOFF                                       24
     C                   EVAL      CSRROW = 0
     C                   EVAL      CSRCOL = 0
     C                   IF        RDUSRSTS = 2
     C                   EVAL      USRSTS = 'I'
     C                   ELSE
     C                   EVAL      USRSTS = 'A'
     C                   ENDIF
     C                   EXSR      ClearUsrInd
     C                   CALLP     ClearMsgs

     C                   IF        *IN03=*ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C     *IN12         CABEQ     *ON           EditExit
     C     *IN05         CABEQ     *ON           EditRefresh
     C                   IF        *IN04 = *ON
     C                   SETOFF                                       04        Prompt
     C                   IF        %TRIM(FLD) = 'USRROLE'
     C                   EXSR      ShowRoleLkp
     C                   SETON                                        24
     C                   ENDIF
     C                   GOTO      Edit1
     C                   ENDIF

     C                   EVAL      SameData = *ON
     C                   IF        USRROLE <> OldUsrRole
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        USRSTS <> OldUsrSts
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        SameData = *ON
     C                   EVAL      AdmMsgId='ADM0016'
     C                   CALLP     SendMsg
     C                   SETON                                        24
     C                   GOTO      Edit1
     C                   ENDIF

     C                   EXSR      ValidateUsr
     C                   IF        ValidAdd = *OFF
     C                   GOTO      Edit1
     C                   ENDIF

     C                   IF        UpdateUsr(USRID: EMPID: USRROLE:
     C                                       W_USRPWD: USRSTS) = *ON
     C                   EVAL      AdmMsgId='ADM0017'
     C                   CALLP     SendMsg
     C                   EVAL      ReLoadReq = *ON
     C                   FOR       Idx = 1 TO UsrCount
     C                   IF        UsrArray(Idx).UsrId = USRID
     C                   EVAL      UsrArray(Idx).UsrRole = USRROLE
     C                   EVAL      UsrArray(Idx).UsrSts = USRSTS
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   IF        USRSTS <> OldUsrSts
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTUSR':USRID:
     C                                        *BLANKS:'Status Updated':'S')
     C                   EVAL      W_AudOld = 'Sts:' + OldUsrSts
     C                   EVAL      W_AudNew = 'Sts:' + USRSTS
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTUSR':USRID:
     C                                        W_AudOld:W_AudNew:'S')
     C                   ENDIF
     C                   IF        USRROLE <> OldUsrRole
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTUSR':USRID:
     C                                        *BLANKS:'Role Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTUSR':USRID:
     C                                        OldUsrRole:USRROLE:'S')
     C                   IF        %TRIM(USRROLE) = 'ADMIN' OR
     C                             %TRIM(USRROLE) = 'BANK OFFICER' OR
     C                             %TRIM(USRROLE) = 'CASHIER'
     C/EXEC SQL
     C+                  UPDATE EMPPF SET EMPDESG = :USRROLE
     C+                  WHERE EMPID = :EMPID
     C/END-EXEC
     C                   ENDIF
     C                   ENDIF
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTUSR':USRID:
     C                                        '-':'Update Failed':'F')
     C                   ENDIF

     C                   GOTO      EditExit

     C     EditRefresh   TAG
     C                   SETOFF                                       05        Refresh
     C                   GOTO      EditReload

     C     EditExit      TAG
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: DISPLAYEMP
      *---------------------------------------------------------
     C     DisplayUsr    BEGSR
     C                   CALLP     ClearMsgs
     C                   IF        GetUsrDetails(USRID: W_EMPID: W_USRROLE:
     C                                           W_USRPWD: W_USRSTS:
     C                                           W_USRCRTDT: W_USRLGNDT:
     C                                           W_USRLGNTM) = *OFF
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      EMPID = W_EMPID
     C                   EVAL      USRROLE = W_USRROLE
     C                   EVAL      USRSTS = W_USRSTS
     C                   EVAL      USRCRTDT = W_USRCRTDT
     C                   EVAL      USRLGNDT = W_USRLGNDT
     C                   EVAL      USRLGNTM = W_USRLGNTM

     C                   SETON                                        89        Display Attribute
     C                   SETOFF                                       87        Hide F4 Prompt
     C                   SETON                                        50        Hide Sec Fields
     C                   SETON                                        85        Protect EMPID in Dsp
     C                   SETOFF                                       65        Not Add Mode
     C                   EVAL      DSUBTITLE='      DISPLAY MODE'
     C                   EVAL      DCOMFTR =
     C                             'F3=Exit  F12=Cancel'
     C                   WRITE     COMFTR
     C                   IF        USRSTS = 'I'
     C                   EVAL      RDUSRSTS = 2
     C                   EVAL      DSPRDUSR = 'Inactive'
     C                   ELSE
     C                   EVAL      RDUSRSTS = 1
     C                   EVAL      DSPRDUSR = 'Active  '
     C                   ENDIF
     C                   WRITE     ADM1DSP
     C                   CALLP     ShowMsgSfl
     C                   READ      ADM1DSP
     C                   EVAL      CSRROW = 0
     C                   EVAL      CSRCOL = 0
     C                   SETOFF                                       89        Display Attribute
     C                   IF        *IN03=*ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: INACTIVEEMP
      *---------------------------------------------------------
     C     SrnInactUsr   BEGSR
     C                   IF        InactiveUsr(USRID) = *ON
     C                   EVAL      AdmMsgId='ADM0004'
     C                   EVAL      ReLoadReq = *ON
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'INCUSR':USRID:
     C                                        'A':'I':'S')
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'INCUSR':USRID:
     C                                        '-':'Delete Failed':'F')
     C                   ENDIF
     C                   CALLP     SendMsg
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: SETSFLCOL
      *---------------------------------------------------------
     C     SetSflCol     BEGSR
     C                   EVAL      *IN81 = (WrkFltId <> *BLANKS)
     C                   EVAL      *IN86 = (WrkFltEmpId <> *BLANKS)
     C                   EVAL      *IN82 = (WrkFltName <> *BLANKS)
     C                   EVAL      *IN87 = (WrkFltRole <> *BLANKS)
     C                   SELECT
     C                   WHEN      USRSTS = 'A'
     C                   SETON                                        83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   WHEN      USRSTS = 'I'
     C                   SETOFF                                       83        Active Yellow
     C                   SETON                                        84        Inactive Red
     C                   OTHER
     C                   SETOFF                                       83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   ENDSL
     C                   ENDSR
     P SendMsg         B
     D SendMsg         PI
     C                   SETON                                        99        SFLEND
     C                   CALLP     SendProgramMsg(AdmMsgId:
     C                             %TRIM(AdmMsgData):'ADMINUSR  ')
     C                   EVAL      AdmMsgPending = *ON
     C                   CLEAR                   AdmMsgData
     C                   CLEAR                   AdmMsgId
     P SendMsg         E

     P ShowMsgSfl      B
     D ShowMsgSfl      PI
     C                   EVAL      SFLPGMQ='ADMINUSR  '
     C                   SETOFF                                       99        SFLEND
     C                   SETON                                        98        Clear SFL
     C                   WRITE     MSGCTL
     C                   SETOFF                                       98        Clear SFL
     C                   SETON                                        99        SFLEND
     C                   WRITE     MSGCTL
     P ShowMsgSfl      E

     P ClearMsgs       B
     D ClearMsgs       PI
     C                   CALLP     ClearProgramMsgs('ADMINUSR  ')
     C                   EVAL      AdmMsgPending = *OFF
     P ClearMsgs       E

     P ExitProg        B
     C                   SETOFF                                       03        Exit
     C                   SETON                                        LR
     P ExitProg        E

