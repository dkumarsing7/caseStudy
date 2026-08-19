      *===================================================
      * Program: ADMINAUD
      * Description: Admin Audit Log Program
      *=========================================================
     H DFTACTGRP(*NO) ACTGRP(*CALLER) OPTION(*SRCSTMT:*NODEBUGIO)
     H BNDDIR('BNDDIR1')

      /COPY TRY2,PRCADM

     FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP) SFILE(ADM3SFL:RRN)
     FADMINPRT  O    E             PRINTER OFLIND(*IN88)

     D AudArray        DS                  LIKEDS(AudSflData_t) DIM(9999)
     D AudCount        S             10I 0
     D LoopI           S             10I 0

     D UserId          S             20A
     D AdminUsrId      S              8A
     D PrmAction       S              1A
     D PrmEmpId        S              8A
     D RRN             S              5S 0
     D DspTs           S               Z
     D DateFr          S               D
     D DateTo          S               D
     D FilterRes       S              1A   INZ(*BLANKS)
     D PassUsrId       S              8A
     D MFilterActive   S               N   INZ(*OFF)
     D DateVal         S              8A
     D TimeVal         S              8A
     D DATE            S               D
     D TIME            S               T
     D PRTUSR          S             10A
     D PRTTTL          S             20A
     D PRTEMP          S              8A

      * API Variables
     D ApiCallCnt      S             10I 0 INZ(0)
     D ApiRmvType      S             10A   INZ('*ALL      ')
     D ApiRmvKey       S              4A   INZ(*BLANKS)
     D ApiBankMsgF     S             20A   INZ('BANKMSGF  deepsing31')
     D AdmMsgId        S              7A
     D AdmMsgData      S            256A
     D AdmMsgDataLen   S             10I 0 INZ(0)
     D AdmMsgKey       S              4A
     D AdmMsgPending   S               N   INZ(*OFF)
      * Old filter state variables (for Enter-key detection)
     D OldFltAudId     S                   LIKE(DF_AUDID)
     D OldFltUsrId     S                   LIKE(DF_USRID)
     D OldFltEntKey    S                   LIKE(DF_ENTKEY)
     D OldFltAct       S                   LIKE(DF_ACT)
     D OldFltMfUsr     S                   LIKE(MF_USRID)
     D OldFltFrDate    S               D   INZ(D'0001-01-01')
     D OldFltToDate    S               D   INZ(D'0001-01-01')
     D OldFltRes       S              1A   INZ(*BLANKS)
     D MF_FRDATE       S               D
     D MF_TODATE       S               D
     D PrintAudit      PR

     D SendProgramMsg  PR                  EXTPROC('SENDPROGRAMMSG')
     D  PmMsgId                       7A   CONST
     D  PmMsgData                   256A   CONST VARYING
     D  PmPgmQ                       10A   CONST

     D ClearProgramMsgs...
     D                 PR                  EXTPROC('CLEARPROGRAMMSGS')
     D  PmPgmQ                       10A   CONST

     C     *ENTRY        PLIST
     C                   PARM                    UserId
     C                   PARM                    PrmAction
     C                   PARM                    PrmEmpId

     C                   CALLP      LoadHeader
     C                   CALLP      LOADSFL

      *=========================================================
      * Main Program Loop
      *=========================================================
     C     MainLoop      TAG
     C                   CALLP     DSPSFLCTL

     C     *IN03         CABEQ     *ON           EndPgm
     C     *IN05         CABEQ     *ON           Refresh

      * Print Report (F8)
     C                   IF        *IN08 = *ON
     C                   SETOFF                                       08
     C                   CALLP     PrintAudit
     C                   EVAL      AdmMsgId = 'ADM0027'
     C                   CALLP     SendMsg
     C                   GOTO      MainLoop
     C                   ENDIF

      * Enter key: Reload subfile on Enter if no errors
     C                   IF        AdmMsgPending = *OFF
     C                   EVAL      OldFltAudId  = DF_AUDID
     C                   EVAL      OldFltUsrId  = DF_USRID
     C                   EVAL      OldFltEntKey = DF_ENTKEY
     C                   EVAL      OldFltAct    = DF_ACT
     C                   EVAL      OldFltMfUsr  = MF_USRID
     C                   EVAL      OldFltFrDate = MF_FRDATE
     C                   EVAL      OldFltToDate = MF_TODATE
     C                   EVAL      OldFltRes    = FilterRes
     C                   CALLP      LOADSFL
     C                   ENDIF

     C                   GOTO      MainLoop

     C     Refresh       TAG
     C                   EVAL      MF_USRID   = *BLANKS
     C                   EVAL      MF_FRDATE  = d'0001-01-01'
     C                   EVAL      MF_TODATE  = %DATE()
     C                   EVAL      FilterRes  = *BLANKS
     C                   EVAL      DF_AUDID   = *BLANKS
     C                   EVAL      DF_USRID   = *BLANKS
     C                   EVAL      DF_ENTKEY  = *BLANKS
     C                   EVAL      DF_ACT     = *BLANKS
      * Reset old filter state
     C                   EVAL      OldFltAudId  = *BLANKS
     C                   EVAL      OldFltUsrId  = *BLANKS
     C                   EVAL      OldFltEntKey = *BLANKS
     C                   EVAL      OldFltAct    = *BLANKS
     C                   EVAL      OldFltMfUsr  = *BLANKS
     C                   EVAL      OldFltFrDate = d'0001-01-01'
     C                   EVAL      OldFltToDate = d'0001-01-01'
     C                   EVAL      OldFltRes    = *BLANKS
     C                   SETOFF                                       05        Refresh
     C                   CALLP      LOADSFL
     C                   GOTO      MainLoop

     C     EndPgm        TAG
     C                   SETON                                        LR
     C                   RETURN

      *=========================================================
      * Procedure: ToggleFilter
      *=========================================================
     P   ToggleFilter  B
     D   ToggleFilter  PI
     C                   SETOFF                                       08
     C                   SELECT
     C                   WHEN      FilterRes = *BLANKS
     C                   EVAL      FilterRes = 'S'
     C                   WHEN      FilterRes = 'S'
     C                   EVAL      FilterRes = 'F'
     C                   WHEN      FilterRes = 'F'
     C                   EVAL      FilterRes = 'S'
     C                   ENDSL
     C                   EVAL      OldFltRes = FilterRes
     C                   CALLP      LOADSFL
     P   ToggleFilter  E

      *=========================================================
      * Procedure: CLRSFL
      * Description: Clears the Subfile
      *=========================================================
     P     CLRSFL      B
     D     CLRSFL      PI
     C                   SETON                                        90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   WRITE     ADM3CTL
     C                   SETOFF                                       90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     P     CLRSFL      E
      *=========================================================
      * Procedure: LOADSFL
      * Description: Loads the Audit Subfile from physical file
      *=========================================================
     P     LOADSFL     B
     D     LOADSFL     PI
     C                   IF        MF_FRDATE > MF_TODATE
     C                   SETOFF                                       92        SFLDSP
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   RETURN
     C                   ENDIF

     C                   EVAL      DateFr = MF_FRDATE
     C                   EVAL      DateTo = MF_TODATE
     C                   IF        DF_USRID <> *BLANKS
     C                   EVAL      PassUsrId = DF_USRID
     C                   ELSE
     C                   EVAL      PassUsrId = MF_USRID
     C                   ENDIF
     C                   IF        MF_USRID <> *BLANKS OR
     C                             MF_FRDATE <> d'0001-01-01' OR
     C                             MF_TODATE <> %DATE()
     C                   EVAL      MFilterActive = *ON
     C                   ELSE
     C                   EVAL      MFilterActive = *OFF
     C                   ENDIF

      * Check for matching records BEFORE clearing the SFL.
      * If none found, keep the existing SFL content and just show the message.
     C                   EVAL      AudCount = GetAudSflData(AudArray:
     C                                        PassUsrId:DateFr:DateTo:FilterRes:
     C                                        DF_ENTKEY:DF_ACT:DF_AUDID)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   IF        AudCount = 0
     C                   IF        DF_AUDID <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        DF_USRID <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        DF_ENTKEY <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        DF_ACT <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   IF        MF_USRID <> *BLANKS
     C                   EVAL      *IN45 = *ON
     C                   ENDIF
     C                   IF        MF_FRDATE <> d'0001-01-01'
     C                   EVAL      *IN47 = *ON
     C                   ENDIF
     C                   IF        MF_TODATE <> %DATE()
     C                   EVAL      *IN48 = *ON
     C                   ENDIF
     C                   EVAL      AdmMsgId='ADM0023'
     C                   CALLP     SendMsg
     C                   RETURN
     C                   ENDIF

      * Records found: clear the SFL and reload
     C                   CALLP      CLRSFL
     C                   Z-ADD     0             RRN
     C
     C                   FOR       LoopI = 1 TO AudCount
     C                   EVAL      AUDID = AudArray(LoopI).AudId
     C                   EVAL      USRID = AudArray(LoopI).UsrId
     C                   EVAL      ACTION = AudArray(LoopI).Action
     C                   EVAL      ENTKEY = AudArray(LoopI).EntKey
     C                   EVAL      OLDVAL = AudArray(LoopI).OldVal
     C                   EVAL      NEWVAL = AudArray(LoopI).NewVal
     C                   EVAL      RESULT = AudArray(LoopI).Result
     C                   EVAL      AUDDATE = AudArray(LoopI).AudDate
     C                   EVAL      AUDTIME = AudArray(LoopI).AudTime

     C                   IF        FilterRes <> *BLANKS
     C                   IF        RESULT = 'S'
     C                   SETON                                        70
     C                   SETOFF                                       71
     C                   ELSE
     C                   SETOFF                                       70
     C                   SETON                                        71
     C                   ENDIF
     C                   ELSE
     C                   SETOFF                                       70
     C                   SETOFF                                       71
     C                   ENDIF
     C
     C                   IF        DF_AUDID <> *BLANKS
     C                   SETON                                        72
     C                   ELSE
     C                   SETOFF                                       72
     C                   ENDIF
     C
     C                   IF        DF_USRID <> *BLANKS OR MF_USRID <> *BLANKS
     C                   SETON                                        73
     C                   ELSE
     C                   SETOFF                                       73
     C                   ENDIF
     C
     C                   IF        DF_ENTKEY <> *BLANKS
     C                   SETON                                        74
     C                   ELSE
     C                   SETOFF                                       74
     C                   ENDIF
     C
     C                   IF        DF_ACT <> *BLANKS
     C                   SETON                                        75
     C                   ELSE
     C                   SETOFF                                       75
     C                   ENDIF
     C
     C                   IF        MF_FRDATE <> d'0001-01-01' OR
     C                             MF_TODATE <> %DATE()
     C                   SETON                                        76
     C                   ELSE
     C                   SETOFF                                       76
     C                   ENDIF


     C
     C*                   SETOFF                                       94        SFLNXTCHG
     C*                   SETOFF                                       95        Reverse Image
     C
     C                   EVAL      RRN = RRN + 1
     C                   EVAL      SFLRRN = RRN
     C                   WRITE     ADM3SFL
     C                   ENDFOR
     C
     C                   SETON                                        91        SFLEND
     C                   IF        RRN > 0
     C                   SETON                                        92        SFLDSP
     C                   ELSE
     C                   SETOFF                                       92        SFLDSP
     C                   ENDIF
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      CSRRRN = 1
     C                   EVAL      CURPOS = 1
     p     LOADSFL     E

      *=========================================================
      * Procedure: DSPSFLCTL
      * Description: Displays the Subfile Control Record
      *=========================================================
     P DSPSFLCTL       B
     D DSPSFLCTL       PI
     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF
     C                   SETON                                        93        SFLDSPCTL
     C                   SETON                                        91        SFLEND
     C                   IF        RRN > 0
     C                   SETON                                        92        SFLDSP
     C                   ENDIF
     C
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   CALLP     LoadFooter
     C                   WRITE     COMFTR
      /FREE
                           if not *in47;
                             if MF_FRDATE = d'0001-01-01';
                               FRDATE_C = *Blanks;
                             else;
                               FRDATE_C = %Char(MF_FRDATE:*ISO);
                             endif;
                           endif;
                           if not *in48;
                             if MF_TODATE = d'0001-01-01';
                               TODATE_C = *Blanks;
                             else;
                               TODATE_C = %Char(MF_TODATE:*ISO);
                             endif;
                           endif;
      /END-FREE
     C                   EXFMT     ADM3CTL
     C                   CALLP     ClearMsgs
      /FREE
                           if FRDATE_C = *Blanks;
                             MF_FRDATE = d'0001-01-01';
                             *in47 = *off;
                           else;
                             Monitor;
                               MF_FRDATE = %Date(FRDATE_C:*ISO);
                               *in47 = *off;
                             On-Error;
                               AdmMsgId = 'ADM0036';
                               *in47 = *on;
                               SendMsg();
                               MF_FRDATE = d'0001-01-01';
                             EndMon;
                           endif;

                           if TODATE_C = *Blanks;
                             MF_TODATE = %Date();
                             *in48 = *off;
                           else;
                             Monitor;
                               MF_TODATE = %Date(TODATE_C:*ISO);
                               *in48 = *off;
                             On-Error;
                               AdmMsgId = 'ADM0036';
                               *in48 = *on;
                               SendMsg();
                               MF_TODATE = %Date();
                             EndMon;
                           endif;
      /END-FREE
     C
     P DSPSFLCTL       E

      *=========================================================
      * Procedure: PrintAudit
      * Description: Print Audit Log Report
      *=========================================================
     P PrintAudit      B
     D PrintAudit      PI
     C                   EVAL      PRTUSR = %SUBST(UserId:1:10)
     C                   EVAL      PRTEMP = DEMP
     C                   CALLP     GetDateTime(DateVal:TimeVal)
     C                   EVAL      DATE = %DATE(DateVal:*DMY)
     C                   EVAL      TIME = %TIME(TimeVal:*HMS)
     C                   EVAL      PRTTTL = ' Audit Log Report'
     C                   WRITE     PRTHDR
     C                   WRITE     RCD002
     C                   WRITE     PRTSEP
     C                   WRITE     PRTAUD
     C                   WRITE     PRTSEP
     C
     C                   IF        AudCount > 0
     C                   FOR       LoopI = 1 TO AudCount
     C                   EVAL      AUDID = AudArray(LoopI).AudId
     C                   EVAL      USRID = AudArray(LoopI).UsrId
     C                   EVAL      ENTKEY = AudArray(LoopI).EntKey
     C                   EVAL      ACTION = AudArray(LoopI).Action
     C                   EVAL      OLDVAL = AudArray(LoopI).OldVal
     C                   EVAL      NEWVAL = AudArray(LoopI).NewVal
     C                   EVAL      RESULT = AudArray(LoopI).Result
     C                   EVAL      AUDDATE = AudArray(LoopI).AudDate
     C                   EVAL      AUDTIME = AudArray(LoopI).AudTime
     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD037
     C                   EVAL      TOTALAD = AudCount
     C                   WRITE     RCD038
     C                   WRITE     RCD039
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'PRTAUD':'-':
     C                             '-':'Audit Report Printed':'S')
     P PrintAudit      E

      *=========================================================
      * Procedure: LoadHeader
      *=========================================================
     P     LoadHeader  B
     D     LoadHeader  PI
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      AdminUsrId = %SUBST(UserId:1:8)
     C                   CALLP     GetAdminHeader(AdminUsrId:DUSERID:DEMP)
     C                   EVAL      MF_FRDATE = d'0001-01-01'
     C                   EVAL      MF_TODATE = %DATE()
     C                   EVAL      DTITLE = '       AUDIT LOGS'
     P     LoadHeader  E

      *=========================================================
      * Procedure: LoadFooter
      *=========================================================
     P     LoadFooter  B
     D     LoadFooter  PI
     C                   EVAL      DCOMFTR = 'F3=Exit  F5=Refresh  F8=Print'
     P     LoadFooter  E

      *=========================================================
      * Send Message to Message Subfile
      *=========================================================
     P SendMsg         B
     D SendMsg         PI
     C                   SETON                                        99        SFLEND
     C                   CALLP     SendProgramMsg(AdmMsgId:
     C                             %TRIM(AdmMsgData):'ADMINAUD  ')
     C                   EVAL      AdmMsgPending = *ON
     P SendMsg         E

      *=========================================================
      * Show Message Subfile
      *=========================================================
     P ShowMsgSfl      B
     D ShowMsgSfl      PI
     C                   EVAL      SFLPGMQ='ADMINAUD  '
     C                   SETOFF                                       99        SFLEND
     C                   SETON                                        98        Clear SFL
     C                   WRITE     MSGCTL
     C                   SETOFF                                       98        Clear SFL
     C                   SETON                                        99        SFLDSP
     C                   WRITE     MSGCTL
     P ShowMsgSfl      E

      *=========================================================
      * Clear Messages from Program Queue
      *=========================================================
     P ClearMsgs       B
     D ClearMsgs       PI
     C                   IF        AdmMsgPending
     C                   CALLP     ClearProgramMsgs('ADMINAUD  ')
     C                   EVAL      AdmMsgPending = *OFF
     C                   EVAL      AdmMsgData = *BLANKS
     C                   ENDIF
     P ClearMsgs       E









