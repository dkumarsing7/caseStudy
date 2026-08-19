      *===================================================
      * Program: ADMINEMP
      * Description: Admin Employee Management Program
      *=========================================================
     H DFTACTGRP(*NO) ACTGRP(*CALLER) OPTION(*SRCSTMT:*NODEBUGIO)
     H BNDDIR('BNDDIR1')

      /COPY TRY2,PRCADM
      /COPY TRY2,PRCMGT


     FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP) SFILE(ADM2SFL:RRN)
     F                                     SFILE(IACSFL:IacRRN)
     F                                     SFILE(F4SFL:F4RRN)
     FDESGPF    IF   E           K DISK
     D F4RRN           S              4S 0 INZ(0)
     D SelCnt          S              5S 0 INZ(0)
     D ErrFlg          S               N   INZ(*OFF)
     D W_DesgName      S             30A
     D W_AudOld        S             25A
     D W_AudNew        S             25A

     D EmpArray        DS                  LIKEDS(EmpSflData_t) DIM(9999)
     D EmpCount        S             10I 0
     D LoopI           S             10I 0
     D Idx             S             10I 0
     D IacRRN          S              5S 0 INZ(0)
     D InactIds        S             10A   DIM(9999)
     D InvalidOpt      S               N   INZ(*OFF)

     D UserId          S             20A
     D AdminUsrId      S              8A
     D PrmAction       S              1A
     D PrmEmpId        S              8A
     D RRN             S              5S 0
     D DspTs           S               Z
     D ReLoadReq       S               N   INZ(*OFF)
     D SelOpts         S              1A   DIM(9999)
     D SelRRNs         S              5S 0 DIM(9999)
     D SelEmpIds       S             10A   DIM(9999)
     D TmpOptChar      S              1A
     D TmpRRNNum       S              5S 0
     D TmpEmpIdStr     S             10A
     D SelCount        S              5S 0 INZ(0)
     D ErrCnt          S              5S 0 INZ(0)
     D ErrRRNs         S              5S 0 DIM(9999)
     D LkpI            S              5S 0 INZ(0)
     D CurSelRRN       S              5S 0 INZ(0)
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
     D AlphaOnly       S             52A
     D DigitChars      S             10A   INZ('0123456789')
     D AddrChars       S             66A
     D MailChars       S             67A
     D UserPart        S             50A   VARYING
     D DomainPart      S             50A   VARYING
     D MailLen         S              3S 0 INZ(0)
     D ChkPos          S              3S 0 INZ(0)
     D AtPos           S              3S 0 INZ(0)
     D DotPos          S              3S 0 INZ(0)
     D LastDot         S              3S 0 INZ(0)
     D MailLoopI       S              3S 0 INZ(0)
     D DupMailCnt      S              5S 0 INZ(0)
     D OldEmpName      S                   LIKE(EMPNAME)
     D OldEmpPhn       S                   LIKE(EMPPHN)
     D OldEmpMail      S                   LIKE(EMPMAIL)
     D OldEmpDesg      S                   LIKE(EMPDESG)
     D OldEmpJoin      S                   LIKE(EMPJOIN)
     D OldEmpSts       S                   LIKE(EMPSTS)
     D OldEmpAadhr     S                   LIKE(EMPAADHR)
     D OldEmpAddr      S                   LIKE(EMPADDR)
     D OldFltId        S                   LIKE(DF_EMPID)
     D OldFltName      S                   LIKE(DF_EMPNAME)
     D OldFltDesg      S                   LIKE(DF_DESG)
     D WrkFltId        S                   LIKE(DF_EMPID)
     D WrkFltName      S                   LIKE(DF_EMPNAME)
     D WrkFltDesg      S                   LIKE(DF_DESG)
     D W_EmpName       S             50A
     D W_EmpDesg       S             50A
     D W_EmpAddr       S            100A
     D W_OldUsrR       S            500A   VARYING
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

     C                   EVAL      AlphaOnly =
     C                             'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
     C                             'abcdefghijklmnopqrstuvwxyz'
     C                   EVAL      AlphaChars = AlphaOnly + ' '
     C                   EVAL      AddrChars = AlphaChars + DigitChars + ',/-'
     C                   EVAL      MailChars =
     C                             AlphaOnly +
     C                             '0123456789@._-'
     C                   EXSR      LoadHeader
     C                   IF        PrmAction = '1'
     C                   EXSR      CreateEmp
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C                   EXSR      LoadEmployees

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
     C                   EXFMT(E)  ADM2CTL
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
     C     *IN06         CABEQ     *ON           AddEmp
     C     *IN08         CABEQ     *ON           ToggleFilter
     C                   IF        EmpCount > 0
     C                   EXSR      ProcessOptions
     C                   ENDIF
     C                   EVAL      WrkFltId = DF_EMPID
     C                   EVAL      WrkFltName = DF_EMPNAME
     C                   EVAL      WrkFltDesg = DF_DESG
     C*                   CLEAR                   DF_EMPID
     C*                   CLEAR                   DF_EMPNAME
     C                   IF        WrkFltId <> OldFltId OR
     C                             WrkFltName <> OldFltName OR
     C                             WrkFltDesg <> OldFltDesg
     C                   EVAL      OldFltId = WrkFltId
     C                   EVAL      OldFltName = WrkFltName
     C                   EVAL      OldFltDesg = WrkFltDesg
     C                   EVAL      ReLoadReq = *ON
     C                   ENDIF
     C                   IF        ReLoadReq = *ON OR EmpCount = 0
     C                   EVAL      ReLoadReq = *OFF
     C                   EXSR      LoadEmployees
     C                   ENDIF
     C                   GOTO      EmpLoop

     C     ReloadEmp     TAG
     C                   SETOFF                                       05        Refresh
     C                   EVAL      FilterSts = *BLANKS
     C                   CLEAR                   DF_EMPID
     C                   CLEAR                   DF_EMPNAME
     C                   CLEAR                   DF_DESG
     C                   CLEAR                   WrkFltId
     C                   CLEAR                   WrkFltName
     C                   CLEAR                   WrkFltDesg
     C                   EVAL      OldFltId = WrkFltId
     C                   EVAL      OldFltName = WrkFltName
     C                   EVAL      OldFltDesg = WrkFltDesg
     C                   EXSR      LoadEmployees
     C                   GOTO      EmpLoop

     C     AddEmp        TAG
     C                   SETOFF                                       06        Add / Reset
     C                   EXSR      CreateEmp
     C                   IF        ReLoadReq = *ON
     C                   EVAL      ReLoadReq = *OFF
     C                   EXSR      LoadEmployees
     C                   ENDIF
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
     C                   EXSR      LoadEmployees
     C                   GOTO      EmpLoop


      *---------------------------------------------------------
      * Subroutine: LOADHEADER
      *---------------------------------------------------------
     C     LoadHeader    BEGSR
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      AdminUsrId = %SUBST(UserId:1:8)
     C                   CALLP     GetAdminHeader(AdminUsrId:DUSERID:DEMP)
     C                   EVAL      DTITLE = '   EMPLOYEE MANAGEMENT'
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: LOADFOOTER
      *---------------------------------------------------------
     C     LoadFooter    BEGSR
     C                   SELECT
     C                   WHEN      FilterSts = *BLANKS
     C                   EVAL      DCOMFTR = 'F3=Exit    F5=Refresh    ' +
     C                             'F6=Add    F8=Active'
     C                   WHEN      FilterSts = 'A'
     C                   EVAL      DCOMFTR = 'F3=Exit    F5=Refresh    ' +
     C                             'F6=Add    F8=Inactive'
     C                   WHEN      FilterSts = 'I'
     C                   EVAL      DCOMFTR = 'F3=Exit    F5=Refresh    ' +
     C                             'F6=Add    F8=Active'
     C                   ENDSL
     C                   ENDSR

      *---------------------------------------------------------
      * Load Employees into Subfile
      *---------------------------------------------------------
     C     LoadEmployees BEGSR
     C     LoadEmpRpt    TAG
     C                   EXSR      LoadHeader
      * Check for matching records BEFORE clearing the SFL.
      * If none found, keep the existing SFL content and just show message.
     C                   EVAL      EmpCount = GetEmpSflData(EmpArray:
     C                                        WrkFltId:WrkFltName:WrkFltDesg)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   IF        EmpCount = 0
     C                   IF        WrkFltId <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        WrkFltName <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        WrkFltDesg <> *BLANKS
     C                   EVAL      *IN43 = *ON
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
     C                   WRITE     ADM2CTL
     C                   SETOFF                                       90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   Z-ADD     0             RRN
      * Loop to populate the subfile with employee records
     C                   EVAL      FoundPos = 0
     C                   FOR       LoopI = 1 TO EmpCount
     C                   IF        FilterSts = *BLANKS OR
     C                             EmpArray(LoopI).EmpSts = FilterSts
     C                   EVAL      EMPID = EmpArray(LoopI).EmpId
     C                   EVAL      EMPNAME = EmpArray(LoopI).EmpName
     C                   EVAL      EMPSTS = EmpArray(LoopI).EmpSts
     C                   EVAL      EMPPHN = EmpArray(LoopI).EmpPhn
     C                   EVAL      EMPDESG = EmpArray(LoopI).EmpDesg
     C                   EVAL      EMPJOIN = EmpArray(LoopI).EmpJoin
     C                   EVAL      EMPAADHR = EmpArray(LoopI).EmpAadhr
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   IF        WrkFltId <> *BLANKS
     C                   SETON                                        81        ID Pink
     C                   ELSE
     C                   SETOFF                                       81        ID Pink
     C                   ENDIF
     C                   IF        WrkFltName <> *BLANKS
     C                   SETON                                        82        Name Pink
     C                   ELSE
     C                   SETOFF                                       82        Name Pink
     C                   ENDIF
     C                   IF        WrkFltDesg <> *BLANKS
     C                   SETON                                        87        Desg Pink
     C                   ELSE
     C                   SETOFF                                       87        Desg Pink
     C                   ENDIF
     C                   SELECT
     C                   WHEN      EmpArray(LoopI).EmpSts = 'A'
     C                   SETON                                        83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   WHEN      EmpArray(LoopI).EmpSts = 'I'
     C                   SETOFF                                       83        Active Yellow
     C                   SETON                                        84        Inactive Red
     C                   OTHER
     C                   SETOFF                                       83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   ENDSL
     C                   ADD       1             RRN
     C                   EVAL      SFLRRN = RRN
     C                   CLEAR                   DOPT
     C                   SETOFF                                       88        Position Cursor
     C                   IF        %TRIM(SavedEmpId) <> *BLANKS AND
     C                             EmpArray(LoopI).EmpId = SavedEmpId
     C                   EVAL      FoundPos = RRN
     C                   ENDIF
     C                   WRITE     ADM2SFL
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

     C                   EVAL      InvalidOpt = *OFF
     C                   EVAL      ErrRRN = 9999
     C                   EVAL      SelCount = 0
     C                   EVAL      BatchCancelled = *OFF
     C     ReadVal       TAG
     C                   READC     ADM2SFL                                80
     C     *IN80         CABEQ     *ON           ValDone
     C                   IF        SFLRRN >= 1 AND SFLRRN <= EmpCount
     C                   EVAL      EMPSTS = EmpArray(SFLRRN).EmpSts
     C                   ENDIF
     C                   IF        DOPT = *BLANKS
     C                   SETOFF                                       88        Position Cursor
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   GOTO      ReadVal
     C                   ENDIF

     C                   SELECT
     C                   WHEN      DOPT='2' OR DOPT='5' OR
     C                             (DOPT='4' AND EMPSTS <> 'I')
     C                   EVAL      SelCount = SelCount + 1
     C                   EVAL      SelOpts(SelCount) = DOPT
     C                   EVAL      SelRRNs(SelCount) = SFLRRN
     C                   EVAL      SelEmpIds(SelCount) = EmpArray(SFLRRN).EmpId
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   WHEN      DOPT='4' AND EMPSTS = 'I'
     C                   EVAL      AdmMsgId='ADM0034'
     C                   CALLP     SendMsg
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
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
     C                   UPDATE    ADM2SFL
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
     C     ErrRRN        CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   SETON                                        88        Position Cursor
     C                   SETON                                        95        Reverse Image
     C                   SETON                                        94        SFLNXTCHG
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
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
     C                   EVAL      TmpEmpIdStr = SelEmpIds(LoopI)
     C                   EVAL      SelEmpIds(LoopI) = SelEmpIds(OptJ)
     C                   EVAL      SelEmpIds(OptJ) = TmpEmpIdStr
     C                   ENDIF
     C                   ENDFOR
     C                   ENDFOR
     C                   ENDIF

     C                   IF        SelCount > 0
     C                   FOR       LoopI = 1 TO SelCount
     C                   EVAL      CurSelRRN = SelRRNs(LoopI)
     C                   EVAL      RRN = CurSelRRN
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   FOR       Idx = 1 TO EmpCount
     C                   IF        EmpArray(Idx).EmpId = EMPID
     C                   EVAL      EMPNAME = EmpArray(Idx).EmpName
     C                   EVAL      EMPSTS = EmpArray(Idx).EmpSts
     C                   EVAL      EMPDESG = EmpArray(Idx).EmpDesg
     C                   EVAL      EMPMAIL = EmpArray(Idx).EmpMail
     C                   EVAL      EMPPHN = EmpArray(Idx).EmpPhn
     C                   EVAL      EMPJOIN = EmpArray(Idx).EmpJoin
     C                   EVAL      EMPAADHR = EmpArray(Idx).EmpAadhr
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   EVAL      SavedEmpId = EMPID
     C                   EVAL      DOPT = SelOpts(LoopI)
     C                   SELECT
     C                   WHEN      DOPT = '2'
     C                   EXSR      EditEmp
     C                   IF        *IN12 = *ON
     C                   EVAL      CURPOS = CurSelRRN
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF
     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayEmp
     C                   IF        *IN12 = *ON
     C                   EVAL      CURPOS = CurSelRRN
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF
     C                   WHEN      DOPT = '4'
     C                   IF        IacRRN = 0
     C                   EVAL      ICTHDG = 'Emp Id     Emp Name             ' +
     C                                      '            Status   Designation'
     C                   SETON                                        40        Clear SFL
     C                   WRITE     INACTL
     C                   SETOFF                                       40        Clear SFL
     C                   ENDIF
     C                   EVAL      IacRRN = IacRRN + 1
     C                   EVAL      InactIds(IacRRN) = EMPID
     C                   EVAL      IACID = EMPID
     C                   EVAL      IACNAME = EMPNAME
     C                   EVAL      IACSTS = EMPSTS
     C                   EVAL      IACROLE = EMPDESG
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
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = '4'
     C                   SETON                                        94        SFLNXTCHG
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   ENDIF
     C                   ENDIF
     C                   IF        ReLoadReq = *ON
     C                   EXSR      LoadEmployees
     C                   ENDIF
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: PROCINACT
      *---------------------------------------------------------
     C     ProcInact     BEGSR
      * Loop to process the list of inactive employees
     C                   FOR       LoopI = 1 TO IacRRN
     C                   EVAL      EMPID = InactIds(LoopI)
     C                   IF        LoopI = 1
     C                   EVAL      SavedEmpId = EMPID
     C                   ENDIF
     C                   EXSR      SrnInactEmp
     C                   ENDFOR
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: CLEAREMPDTL
      *---------------------------------------------------------
     C     ClearEmpDtl   BEGSR
     C                   EVAL      DspTs = %TIMESTAMP() +
     C                             %HOURS(3) + %MINUTES(30)
     C                   CLEAR                   EMPID
     C                   CLEAR                   EMPNAME
     C                   CLEAR                   EMPPHN
     C                   CLEAR                   EMPMAIL
     C                   CLEAR                   EMPDESG
     C                   EVAL      EMPJOIN = %DATE(DspTs)
     C                   EVAL      EMPSTS = 'A'
     C                   CLEAR                   EMPAADHR
     C                   CLEAR                   EMPADDR
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: GETNEXTEMPID
      *---------------------------------------------------------
     C     SrnGetNxtId   BEGSR
     C                   IF        PrmAction = '1'
     C                   EVAL      EMPID = PrmEmpId
     C                   ELSE
     C                   CALLP     GetNextEmpId(EMPID)
     C                   ENDIF
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: CREATEEMP
      *---------------------------------------------------------
     C     CreateEmp     BEGSR
     C                   EXSR      LoadHeader
     C                   EXSR      ClearEmpDtl
     C                   EXSR      SrnGetNxtId
     C                   SETOFF                                       89        Display Attribute
     C                   SETON                                        85        Protect Join Date
     C                   SETON                                        87        Show F4 Prompt
     C                   SETON                                        65        Add Mode Only
     C                   EVAL      DSUBTITLE='        ADD MODE'
     C                   EVAL      DCOMFTR =
     C                             'F3=Exit  F5=Refresh  F12=Cancel'
     C                   EXSR      ClearEmpInd
     C                   IF        PrmAction = '1'
     C                   EVAL      EMPDESG = GetValue('USERPF':'USRROLE':
     C                                                'EMPID':%Trim(EMPID))
     C                   SETON                                        86
     C                   SETOFF                                       87
     C                   ELSE
     C                   SETOFF                                       86
     C                   SETON                                        87
     C                   ENDIF
     C     AddLoop       TAG
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   WRITE     COMFTR
     C                   IF        EMPSTS = 'I'
     C                   EVAL      RDEMPSTS = 2
     C                   EVAL      DSPRDEMP = 'Inactive'
     C                   ELSE
     C                   EVAL      RDEMPSTS = 1
     C                   EVAL      DSPRDEMP = 'Active  '
     C                   ENDIF
     C                   EXFMT(E)  ADM2DSP
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      AddLoop
     C                   ENDIF
     C                   EVAL      *IN40 = *OFF
     C                   IF        *IN04 = *ON
     C                   IF        FLD = 'EMPDESG   ' AND *IN86 = *OFF
     C                   EXSR      ShowDesgLkp
     C                   ENDIF
     C                   GOTO      AddLoop
     C                   ENDIF
     C                   IF        RDEMPSTS = 2
     C                   EVAL      EMPSTS = 'I'
     C                   ELSE
     C                   EVAL      EMPSTS = 'A'
     C                   ENDIF
     C                   EXSR      ClearEmpInd
     C                   CALLP     ClearMsgs
     C                   IF        *IN03=*ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C     *IN12         CABEQ     *ON           AddExit
     C     *IN05         CABEQ     *ON           AddRefresh
     C                   EXSR      AddSave
     C                   IF        ValidAdd = *OFF
     C                   GOTO      AddLoop
     C                   ENDIF

     C                   IF        InsertEmp(EMPID: EMPNAME: EMPMAIL:
     C                                       EMPPHN: EMPDESG: EMPJOIN:
     C                                       EMPSTS: EMPADDR: EMPAADHR) = *ON
     C                   EVAL      AdmMsgId='ADM0007'
     C                   EVAL      ReLoadReq = *ON
     C                   CALLP     SendMsg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'ADDEMP':EMPID:
     C                                        '-':'Employee Created':'S')
     C                   IF        PrmAction = '1'
     C                   EVAL      PrmAction = 'Y'
     C                   GOTO      AddExit
     C                   ENDIF
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'ADDEMP':EMPID:
     C                                        '-':'Insert Failed':'F')
     C                   GOTO      AddLoop
     C                   ENDIF
     C                   GOTO      AddRefresh

     C     AddRefresh    TAG
     C                   SETOFF                                       05        Refresh
     C                   EXSR      ClearEmpDtl
     C                   EXSR      ClearEmpInd
     C                   EXSR      SrnGetNxtId
     C                   GOTO      AddLoop

     C     AddExit       TAG
     C                   SETOFF                                       87        Hide F4 Prompt
     C                   SETOFF                                       05        Refresh
     C                   SETOFF                                       12        Cancel
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: CLEAREMPIND
      *---------------------------------------------------------
     C     ClearEmpInd   BEGSR
     C                   EVAL      *IN31 = *OFF
     C                   EVAL      *IN32 = *OFF
     C                   EVAL      *IN33 = *OFF
     C                   EVAL      *IN34 = *OFF
     C                   EVAL      *IN35 = *OFF
     C                   EVAL      *IN36 = *OFF
     C                   EVAL      *IN37 = *OFF
     C                   EVAL      *IN40 = *ON
     C                   EVAL      *IN86 = *OFF
     C                   ENDSR

      *---------------------------------------------------------
      * Validate Employee Fields
      *---------------------------------------------------------
     C     ValidateEmp   BEGSR
     C                   EXSR      ClearEmpInd
     C                   EVAL      *IN40 = *OFF
     C                   EVAL      ValidAdd = *ON

     C                   IF        %TRIM(EMPNAME) = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   EVAL      *IN31 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      ChkPos = %CHECK(AlphaChars:%TRIM(EMPNAME))
     C                   IF        ChkPos > 0
     C                   EVAL      AdmMsgId='ADM0008'
     C                   EVAL      *IN31 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 1. Mandatory / Blank Check
     C                   IF        %TRIM(EMPMAIL) = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 2. No Spaces Check
     C                   IF        %SCAN(' ':%TRIM(EMPMAIL)) > 0
     C                   EVAL      AdmMsgId='ADM0030'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 3. Allowed Characters Check
     C                   EVAL      ChkPos = %CHECK(MailChars:%TRIM(EMPMAIL))
     C                   IF        ChkPos > 0
     C                   EVAL      AdmMsgId='ADM0029'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 4. Length Check (minimum 6 chars)
     C                   EVAL      MailLen = %LEN(%TRIM(EMPMAIL))
     C                   IF        MailLen < 6
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 5. Single '@' Check and Position Check
     C                   EVAL      AtPos = %SCAN('@':%TRIM(EMPMAIL))
     C                   IF        AtPos < 7 OR AtPos >= MailLen
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   IF        %SCAN('@':%TRIM(EMPMAIL):AtPos + 1) > 0
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 6. Username Structure Check
     C                   EVAL      UserPart = %SUBST(%TRIM(EMPMAIL):1:AtPos - 1)
     C                   IF        %SUBST(UserPart:1:1) = '.' OR
     C                             %SUBST(UserPart:%LEN(UserPart):1) = '.' OR
     C                             %SCAN('..':UserPart) > 0
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 7. Domain Structure Check
     C                   EVAL      DomainPart = %SUBST(%TRIM(EMPMAIL):AtPos + 1)
     C                   IF        %LEN(DomainPart) < 3 OR
     C                             %SUBST(DomainPart:1:1) = '.' OR
     C                             %SUBST(DomainPart:%LEN(DomainPart):1) = '.'
     C                             OR %SCAN('..':DomainPart) > 0
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * Find last dot in DomainPart
     C                   EVAL      LastDot = 0
     C                   FOR       MailLoopI = 1 TO %LEN(DomainPart)
     C                   IF        %SUBST(DomainPart:MailLoopI:1) = '.'
     C                   EVAL      LastDot = MailLoopI
     C                   ENDIF
     C                   ENDFOR

     C                   IF        LastDot = 0 OR
     C                             LastDot = 1 OR
     C                             LastDot >= %LEN(DomainPart) OR
     C                             (%LEN(DomainPart) - LastDot) < 2
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * TLD must be alphabetic
     C                   IF        %CHECK(AlphaOnly:
     C                             %SUBST(DomainPart:LastDot + 1)) > 0
     C                   EVAL      AdmMsgId='ADM0011'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

      * 8. Duplicate Email Check in EMPPF
     C                   EVAL      DupMailCnt = 0
     C/EXEC SQL
     C+                  SELECT COUNT(*) INTO :DupMailCnt FROM EMPPF
     C+                  WHERE UPPER(TRIM(EMPMAIL)) = UPPER(TRIM(:EMPMAIL))
     C+                    AND EMPID <> :EMPID
     C/END-EXEC
     C                   IF        DupMailCnt > 0
     C                   EVAL      AdmMsgId='ADM0012'
     C                   EVAL      *IN34 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

     C                   IF        %TRIM(EMPDESG) = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   EVAL      *IN32 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      ChkPos = %CHECK(AlphaChars:%TRIM(EMPDESG))
     C                   IF        ChkPos > 0
     C                   EVAL      AdmMsgId='ADM0008'
     C                   EVAL      *IN32 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF



     C                   IF        %TRIM(EMPPHN) = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   EVAL      *IN33 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      ChkPos = %CHECK(DigitChars:%TRIM(EMPPHN))
     C                   IF        ChkPos > 0
     C                   EVAL      AdmMsgId='ADM0028'
     C                   EVAL      *IN33 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   IF        %LEN(%TRIM(EMPPHN)) <> 10 OR
     C                             %SUBST(%TRIM(EMPPHN):1:1) < '6' OR
     C                             %SUBST(%TRIM(EMPPHN):1:1) > '9'
     C                   EVAL      AdmMsgId='ADM0009'
     C                   EVAL      *IN33 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

     C                   IF        %LEN(%TRIM(EMPAADHR)) <> 12
     C                   EVAL      AdmMsgId='ADM0013'
     C                   EVAL      *IN35 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      ChkPos = %CHECK(DigitChars:%TRIM(EMPAADHR))
     C                   IF        ChkPos > 0
     C                   EVAL      AdmMsgId='ADM0028'
     C                   EVAL      *IN35 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

     C                   IF        %TRIM(EMPADDR) = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   EVAL      *IN36 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      ChkPos = %CHECK(AddrChars:%TRIM(EMPADDR))
     C                   IF        ChkPos > 0
     C                   EVAL      AdmMsgId='ADM0014'
     C                   EVAL      *IN36 = *ON
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

     C                   IF        EMPSTS = *BLANKS
     C                   EVAL      AdmMsgId='ADM0005'
     C                   CALLP     SendMsg
     C                   EVAL      ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF

     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: ADDSAVE
      *---------------------------------------------------------
     C     AddSave       BEGSR
     C                   EXSR      ValidateEmp
     C                   IF        ValidAdd = *OFF
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      DspTs = %TIMESTAMP() +
     C                             %HOURS(3) + %MINUTES(30)
     C                   EVAL      EMPJOIN = %DATE(DspTs)
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: EDITEMP
      *---------------------------------------------------------
     C     EditEmp       BEGSR
     C                   CALLP     ClearMsgs
     C     EditReload    TAG
     C                   EVAL      W_EmpName = EMPNAME
     C                   EVAL      W_EmpDesg = EMPDESG
     C                   EVAL      W_EmpAddr = EMPADDR
     C                   IF        GetEmpDetails(EMPID: W_EmpName: EMPMAIL:
     C                                 EMPPHN: W_EmpDesg: EMPJOIN:
     C                                 EMPSTS: W_EmpAddr: EMPAADHR) = *OFF

     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      EMPNAME = W_EmpName
     C                   EVAL      EMPDESG = W_EmpDesg
     C                   EVAL      EMPADDR = W_EmpAddr

     C                   EVAL      OldEmpName = EMPNAME
     C                   EVAL      OldEmpPhn = EMPPHN
     C                   EVAL      OldEmpMail = EMPMAIL
     C                   EVAL      OldEmpDesg = EMPDESG
     C                   EVAL      OldEmpJoin = EMPJOIN
     C                   EVAL      OldEmpSts = EMPSTS
     C                   EVAL      OldEmpAadhr = EMPAADHR
     C                   EVAL      OldEmpAddr = EMPADDR
     C                   SETOFF                                       89        Display Attribute
     C                   SETON                                        85        Protect Join Date
     C                   SETOFF                                       65        Add Mode Only
     C                   IF        %TRIM(EMPDESG) = 'ADMIN' OR
     C                             %TRIM(EMPDESG) = 'BANK OFFICER' OR
     C                             %TRIM(EMPDESG) = 'CASHIER'
     C                   SETOFF                                       87        Hide F4 & No UL
     C                   ELSE
     C                   SETON                                        87        Show F4 & UL
     C                   ENDIF
     C                   EXSR      ClearEmpInd
     C                   SETON                                        40

     C     Edit1         TAG
     C                   EVAL      DSUBTITLE='        EDIT MODE'
     C                   EVAL      DCOMFTR =
     C                             'F3=Exit  F5=Refresh  F12=Cancel'
     C                   WRITE     COMFTR
     C                   IF        EMPSTS = 'I'
     C                   EVAL      RDEMPSTS = 2
     C                   EVAL      DSPRDEMP = 'Inactive'
     C                   ELSE
     C                   EVAL      RDEMPSTS = 1
     C                   EVAL      DSPRDEMP = 'Active  '
     C                   ENDIF
     C                   CALLP     ShowMsgSfl
     C                   EXFMT(E)  ADM2DSP
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      Edit1
     C                   ENDIF
     C                   EVAL      *IN40 = *OFF
     C                   IF        *IN04 = *ON
     C                   IF        *IN87 = *ON AND FLD = 'EMPDESG   '
     C                   EXSR      ShowDesgLkp
     C                   ENDIF
     C                   GOTO      Edit1
     C                   ENDIF
     C                   IF        *IN87 = *OFF
     C                   EVAL      EMPDESG = OldEmpDesg
     C                   ENDIF
     C                   IF        RDEMPSTS = 2
     C                   EVAL      EMPSTS = 'I'
     C                   ELSE
     C                   EVAL      EMPSTS = 'A'
     C                   ENDIF
     C                   EXSR      ClearEmpInd
     C                   CALLP     ClearMsgs

     C                   IF        *IN03=*ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C     *IN12         CABEQ     *ON           EditExit
     C     *IN05         CABEQ     *ON           EditRefresh

     C                   EVAL      SameData = *ON
     C                   IF        EMPNAME <> OldEmpName
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPPHN <> OldEmpPhn
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPMAIL <> OldEmpMail
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPDESG <> OldEmpDesg
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPJOIN <> OldEmpJoin
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPSTS <> OldEmpSts
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPAADHR <> OldEmpAadhr
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        EMPADDR <> OldEmpAddr
     C                   EVAL      SameData = *OFF
     C                   ENDIF
     C                   IF        SameData = *ON
     C                   EVAL      AdmMsgId='ADM0016'
     C                   CALLP     SendMsg
     C                   GOTO      Edit1
     C                   ENDIF

     C                   EXSR      ValidateEmp
     C                   IF        ValidAdd = *OFF
     C                   GOTO      Edit1
     C                   ENDIF

     C                   IF        UpdateEmp(EMPID: EMPNAME: EMPMAIL:
     C                                       EMPPHN: EMPDESG: EMPJOIN:
     C                                       EMPSTS: EMPADDR: EMPAADHR) = *ON
     C                   EVAL      AdmMsgId='ADM0017'
     C                   CALLP     SendMsg
     C                   EVAL      ReLoadReq = *ON
     C                   FOR       Idx = 1 TO EmpCount
     C                   IF        EmpArray(Idx).EmpId = EMPID
     C                   EVAL      EmpArray(Idx).EmpName = EMPNAME
     C                   EVAL      EmpArray(Idx).EmpSts = EMPSTS
     C                   EVAL      EmpArray(Idx).EmpDesg = EMPDESG
     C                   EVAL      EmpArray(Idx).EmpMail = EMPMAIL
     C                   EVAL      EmpArray(Idx).EmpPhn = EMPPHN
     C                   EVAL      EmpArray(Idx).EmpJoin = EMPJOIN
     C                   EVAL      EmpArray(Idx).EmpAadhr = EMPAADHR
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   IF        EMPNAME <> OldEmpName
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Name Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        OldEmpName:EMPNAME:'S')
     C                   ENDIF
     C                   IF        EMPADDR <> OldEmpAddr
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Address Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        OldEmpAddr:EMPADDR:'S')
     C                   ENDIF
     C                   IF        EMPPHN <> OldEmpPhn
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Phone Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        OldEmpPhn:EMPPHN:'S')
     C                   ENDIF
     C                   IF        EMPMAIL <> OldEmpMail
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Email Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        OldEmpMail:EMPMAIL:'S')
     C                   ENDIF
     C                   IF        EMPDESG <> OldEmpDesg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Desg Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        OldEmpDesg:EMPDESG:'S')
     C                   ENDIF
     C                   IF        EMPJOIN <> OldEmpJoin
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Join Date Updated':'S')
     C                   EVAL      W_AudOld = %CHAR(OldEmpJoin)
     C                   EVAL      W_AudNew = %CHAR(EMPJOIN)
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        W_AudOld:W_AudNew:'S')
     C                   ENDIF
     C                   IF        EMPSTS <> OldEmpSts
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Status Updated':'S')
     C                   EVAL      W_AudOld = 'Sts:' + OldEmpSts
     C                   EVAL      W_AudNew = 'Sts:' + EMPSTS
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        W_AudOld:W_AudNew:'S')
     C                   ENDIF
     C                   IF        EMPAADHR <> OldEmpAadhr
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        *BLANKS:'Aadhaar Updated':'S')
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        OldEmpAadhr:EMPAADHR:'S')
     C                   ENDIF
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'EDTEMP':EMPID:
     C                                        '-':'Update Failed':'F')
     C                   ENDIF

     C                   GOTO      EditExit

     C     EditRefresh   TAG
     C                   SETOFF                                       05        Refresh
     C                   GOTO      EditReload

     C     EditExit      TAG
     C                   SETOFF                                       87        Hide F4 Prompt
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: DISPLAYEMP
      *---------------------------------------------------------
     C     DisplayEmp    BEGSR
     C                   CALLP     ClearMsgs
     C                   SETOFF                                       87        Hide F4 & No UL
     C                   EVAL      W_EmpName = EMPNAME
     C                   EVAL      W_EmpDesg = EMPDESG
     C                   EVAL      W_EmpAddr = EMPADDR
     C                   IF        GetEmpDetails(EMPID: W_EmpName: EMPMAIL:
     C                                 EMPPHN: W_EmpDesg: EMPJOIN:
     C                                 EMPSTS: W_EmpAddr: EMPAADHR) = *OFF

     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EVAL      EMPNAME = W_EmpName
     C                   EVAL      EMPDESG = W_EmpDesg
     C                   EVAL      EMPADDR = W_EmpAddr

     C                   SETON                                        89        Display Attribute
     C                   EVAL      DSUBTITLE='      DISPLAY MODE'
     C                   EVAL      DCOMFTR =
     C                             'F3=Exit  F12=Cancel'
     C                   WRITE     COMFTR
     C                   IF        EMPSTS = 'I'
     C                   EVAL      RDEMPSTS = 2
     C                   EVAL      DSPRDEMP = 'Inactive'
     C                   ELSE
     C                   EVAL      RDEMPSTS = 1
     C                   EVAL      DSPRDEMP = 'Active  '
     C                   ENDIF
     C                   WRITE     ADM2DSP
     C                   CALLP     ShowMsgSfl
     C                   READ      ADM2DSP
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
     C     SrnInactEmp   BEGSR
     C                   IF        InactiveEmp(EMPID) = *ON
     C                   EVAL      AdmMsgId='ADM0004'
     C                   EVAL      ReLoadReq = *ON
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'DELEMP':EMPID:
     C                                        'A':'I':'S')
     C                   ELSE
     C                   EVAL      AdmMsgId='ADM0006'
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'DELEMP':EMPID:
     C                                        '-':'Delete Failed':'F')
     C                   ENDIF
     C                   CALLP     SendMsg
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: SHOWDESGLKP
      *---------------------------------------------------------
     C     ShowDesgLkp   BEGSR
     C     DesgLkpSt     TAG
     C                   SETON                                        73        Clear
     C                   SETOFF                                       71
     C                   SETOFF                                       72
     C                   EVAL      F4TITLE = '   Select Desig'
     C                   EVAL      F4COL   = 'Designation Name'
     C                   WRITE     F4WDW
     C                   WRITE     F4CTL
     C                   SETOFF                                       73
     C                   SETON                                        71
     C                   SETON                                        72
     C                   SETOFF                                       74
     C                   Z-ADD     0             F4RRN
     C     *START        SETLL     DESGPF
     C                   DOW       1=1
     C                   READ      DESGPFR
     C                   IF        %EOF(DESGPF)
     C                   SETON                                        74
     C                   LEAVE
     C                   ENDIF
     C                   IF        %TRIM(DESGNAME) = 'ADMIN' OR
     C                             %TRIM(DESGNAME) = 'BANK OFFICER' OR
     C                             %TRIM(DESGNAME) = 'CASHIER'
     C                   ITER
     C                   ENDIF
     C                   IF        F4RRN >= 15
     C                   LEAVE
     C                   ENDIF
     C                   EVAL      ROPTION = *BLANKS
     C                   EVAL      RCMNFLD = DESGNAME
     C                   SETOFF                                       9495
     C                   ADD       1             F4RRN
     C                   WRITE     F4SFL
     C                   ENDDO
     C                   EVAL      ROPTION = *BLANKS
     C                   EVAL      F4ERR = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C     DesgLkpLp     TAG
     C                   WRITE     F4WDW
     C                   EXFMT(E)  F4CTL
     C                   IF        %ERROR
     C                   EVAL      AdmMsgId = 'ADM0033'
     C                   EVAL      *IN30 = *ON
     C                   CALLP     SendMsg
     C                   GOTO      DesgLkpLp
     C                   ENDIF
     C                   EVAL      F4ERR = *BLANKS
     C                   IF        *IN12 = *ON
     C                   GOTO      DesgLkpEnd
     C                   ENDIF
     C                   IF        *IN03 = *ON
     C                   CALLP     ExitProg
     C                   RETURN
     C                   ENDIF
     C                   IF        *IN05 = *ON
     C                   GOTO      DesgLkpSt
     C                   ENDIF
     C                   EVAL      SelCnt = 0
     C                   EVAL      ErrCnt = 0
     C                   EVAL      ErrFlg = *OFF
     C     DesgReadLp    TAG
     C                   READC     F4SFL                                  99
     C                   IF        *IN99 = *OFF
     C                   IF        ROPTION = '1'
     C                   EVAL      SelCnt = SelCnt + 1
     C                   EVAL      SelRRNs(SelCnt) = F4RRN
     C                   EVAL      W_DesgName = RCMNFLD
     C                   ELSE
     C                   IF        ROPTION <> *BLANKS
     C                   EVAL      ErrFlg = *ON
     C                   EVAL      ErrCnt = ErrCnt + 1
     C                   EVAL      ErrRRNs(ErrCnt) = F4RRN
     C                   ELSE
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   ENDIF
     C                   GOTO      DesgReadLp
     C                   ENDIF
     C                   IF        ErrFlg = *ON OR SelCnt > 1
     C                   IF        ErrCnt > 0
     C                   FOR       LkpI = 1 TO ErrCnt
     C                   EVAL      F4RRN = ErrRRNs(LkpI)
     C     F4RRN         CHAIN     F4SFL
     C                   IF        %FOUND
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   IF        SelCnt > 0
     C                   FOR       LkpI = 1 TO SelCnt
     C                   EVAL      F4RRN = SelRRNs(LkpI)
     C     F4RRN         CHAIN     F4SFL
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
     C                   GOTO      DesgLkpLp
     C                   ENDIF
     C                   IF        SelCnt = 1
     C                   EVAL      F4RRN = SelRRNs(1)
     C     F4RRN         CHAIN     F4SFL
     C                   IF        %FOUND
     C                   EVAL      ROPTION = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   UPDATE    F4SFL
     C                   ENDIF
     C                   EVAL      EMPDESG = W_DesgName
     C                   GOTO      DesgLkpEnd
     C                   ENDIF
     C                   GOTO      DesgLkpLp
     C     DesgLkpEnd    TAG
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   SETOFF                                       12        Cancel
     C                   SETOFF                                       05        Refresh
     C                   ENDSR

      *---------------------------------------------------------
      * Subroutine: SETSFLCOL
      *---------------------------------------------------------
     C     SetSflCol     BEGSR
     C                   EVAL      *IN81 = (WrkFltId <> *BLANKS)
     C                   EVAL      *IN82 = (WrkFltName <> *BLANKS)
     C                   EVAL      *IN87 = (WrkFltDesg <> *BLANKS)
     C                   SELECT
     C                   WHEN      EMPSTS = 'A'
     C                   SETON                                        83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   WHEN      EMPSTS = 'I'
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
     C                             %TRIM(AdmMsgData):'ADMINEMP  ')
     C                   EVAL      AdmMsgPending = *ON
     C                   CLEAR                   AdmMsgData
     C                   CLEAR                   AdmMsgId
     P SendMsg         E

     P ShowMsgSfl      B
     D ShowMsgSfl      PI
     C                   EVAL      SFLPGMQ='ADMINEMP  '
     C                   SETOFF                                       99        SFLEND
     C                   SETON                                        98        Clear SFL
     C                   WRITE     MSGCTL
     C                   SETOFF                                       98        Clear SFL
     C                   SETON                                        99        SFLEND
     C                   WRITE     MSGCTL
     P ShowMsgSfl      E

     P ClearMsgs       B
     D ClearMsgs       PI
     C                   CALLP     ClearProgramMsgs('ADMINEMP  ')
     C                   EVAL      AdmMsgPending = *OFF
     P ClearMsgs       E

     P ExitProg        B
     C                   SETOFF                                       03        Exit
     C                   SETON                                        LR
     P ExitProg        E

