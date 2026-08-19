      *===================================================
      * Program: ADMINRPT
      * Description: Admin Customer Report Program
      *=========================================================
     H DFTACTGRP(*NO) ACTGRP(*CALLER) OPTION(*SRCSTMT:*NODEBUGIO)
     H BNDDIR('BNDDIR1')

      /COPY TRY2,PRCADM
      /COPY TRY2,PRCMGT

     FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP) SFILE(ADM41SFL:RRN)
     F                                     SFILE(ADM42SFL:RRN)
     F                                     SFILE(ADM43SFL:RRN)
     F                                     SFILE(ADM44SFL:RRN)
     F                                     SFILE(ADM45SFL:RRN)
     FADMINPRT  O    E             PRINTER OFLIND(*IN88)

     D CusArray        DS                  LIKEDS(CusSflData_t) DIM(9999)
     D CusCount        S             10I 0
     D AccArray        DS                  LIKEDS(AccSflData_t) DIM(9999)
     D AccCount        S             10I 0
     D TrnArray        DS                  LIKEDS(TrnSflData_t) DIM(9999)
     D TrnCount        S             10I 0
     D LoanArray       DS                  LIKEDS(LoanSflData_t) DIM(9999)
     D LoanCount       S             10I 0
     D AuditArray      DS                  LIKEDS(AuditSflData_t) DIM(9999)
     D AuditCount      S             10I 0
     D LoopI           S             10I 0

     D UserId          S             20A
     D AdminUsrId      S              8A
     D PrmAction       S              1A
     D PrmEmpId        S              8A
     D RRN             S              5S 0
     D DspTs           S               Z
     D DateVal         S              8A
     D TimeVal         S              8A

      * API Variables
     D AdmMsgId        S              7A
     D AdmMsgData      S            256A
     D AdmMsgDataLen   S             10I 0 INZ(0)
     D AdmMsgKey       S              4A
     D AdmMsgPending   S               N   INZ(*OFF)
     D MF_8            S               D
     D MF_9            S               D
     D AF_8            S               D
     D AF_9            S               D
     D TF_8            S               D
     D TF_9            S               D
     D LF_8            S               D
     D LF_9            S               D
     D AUD_8           S               D
     D AUD_9           S               D
     D W_EmpName       S             50A
     D W_EmpMail       S             50A
     D W_EmpPhn        S             10A
     D W_EmpDesg       S             50A
     D W_EmpJoin       S               D
     D W_EmpSts        S              1A
     D W_EmpAddr       S            100A
     D W_EmpAadhr      S             12A
     D W_EmpId         S              8A
     D W_UsrRole       S             20A
     D W_UsrPwd        S             20A
     D W_UsrSts        S              1A
     D W_CrtDt         S               D
     D W_LgnDt         S               D
     D W_LgnTm         S               T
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

     C                   EXSR      LoadHeader
     C                   EVAL      *IN49 = *ON
     C                   GOTO      Refresh

      *=========================================================
      * Main Program Loop
      *=========================================================
     C     ReloadSfl     TAG
     C                   EXSR      LOADSFL
     C     MainLoop      TAG
     C     DispSfl       TAG
     C                   EXSR      DSPSFLCTL

     C                   IF        *IN03 = *ON
     C                   EVAL      PrmAction = 'Q'
     C                   GOTO      EndPgm
     C                   ENDIF
     C     *IN12         CABEQ     *ON           EndPgm
     C     *IN05         CABEQ     *ON           Refresh
      * Fold/Drop Toggle (F9)
     C                   IF        *IN09 = *ON
     C                   IF        PrmAction <> '2'
     C                   IF        *IN49 = *ON
     C                   EVAL      *IN49 = *OFF
     C                   ELSE
     C                   EVAL      *IN49 = *ON
     C                   ENDIF
     C                   ENDIF
     C                   SETOFF                                       09
     C                   EXSR      LoadFooter
     C                   GOTO      DispSfl
     C                   ENDIF
     C
      * Print Report (F8)
     C                   IF        *IN08 = *ON
     C                   SETOFF                                       08
     C                   EXSR      PRINT_RPT
     C                   EVAL      AdmMsgId='ADM0027'
     C                   CALLP     SendMsg
     C                   GOTO      DispSfl
     C                   ENDIF

     C                   IF        *IN30 = *ON
     C                   SETOFF                                       30
     C                   ENDIF
     C                   IF        AdmMsgPending = *OFF
     C                   GOTO      ReloadSfl
     C                   ELSE
     C                   GOTO      DispSfl
     C                   ENDIF

     C     Refresh       TAG
     C                   EVAL      MF_1 = *BLANKS
     C                   EVAL      MF_2 = *BLANKS
     C                   EVAL      MF_3 = *BLANKS
     C                   EVAL      MF_4 = *BLANKS
     C                   EVAL      MF_5 = *BLANKS
     C                   EVAL      MF_6 = *BLANKS
     C                   EVAL      MF_8 = d'0001-01-01'
     C                   EVAL      MF_9 = %DATE()
     C                   EVAL      AF_1 = *BLANKS
     C                   EVAL      AF_2 = *BLANKS
     C                   EVAL      AF_3 = *BLANKS
     C                   EVAL      AF_4 = *BLANKS
     C                   EVAL      AF_5 = *BLANKS
     C                   EVAL      AF_8 = d'0001-01-01'
     C                   EVAL      AF_9 = %DATE()
     C                   EVAL      TF_1 = *BLANKS
     C                   EVAL      TF_2 = *BLANKS
     C                   EVAL      TF_3 = *BLANKS
     C                   EVAL      TF_4 = *BLANKS
     C                   EVAL      TF_5 = *BLANKS
     C                   EVAL      TF_6 = *BLANKS
     C                   EVAL      TF_8 = d'0001-01-01'
     C                   EVAL      TF_9 = %DATE()
     C                   EVAL      LF_1 = *BLANKS
     C                   EVAL      LF_2 = *BLANKS
     C                   EVAL      LF_3 = *BLANKS
     C                   EVAL      LF_4 = *BLANKS
     C                   EVAL      LF_8 = d'0001-01-01'
     C                   EVAL      LF_9 = %DATE()
     C                   EVAL      AUD_1 = *BLANKS
     C                   EVAL      AUD_2 = *BLANKS
     C                   EVAL      AUD_3 = *BLANKS
     C                   EVAL      AUD_4 = *BLANKS
     C                   EVAL      AUD_8 = d'0001-01-01'
     C                   EVAL      AUD_9 = %DATE()
     C                   SETOFF                                       05        Refresh
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   GOTO      ReloadSfl

     C     EndPgm        TAG
     C                   SETON                                        LR
     C                   RETURN

      *=========================================================
      * Subroutine: CLRSFL
      * Description: Clears the Subfile
      *=========================================================
     C     CLRSFL        BEGSR
     C                   SETON                                        90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   SELECT
     C                   WHEN      PrmAction = '2'
     C                   WRITE     ADM42CTL
     C                   WHEN      PrmAction = '3'
     C                   WRITE     ADM43CTL
     C                   WHEN      PrmAction = '4'
     C                   WRITE     ADM44CTL
     C                   WHEN      PrmAction = '5'
     C                   WRITE     ADM45CTL
     C                   OTHER
     C                   WRITE     ADM41CTL
     C                   ENDSL
     C                   SETOFF                                       90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   ENDSR

      *=========================================================
      * Subroutine: LOADSFL
      * Description: Loads the Customer Subfile from physical file
      *=========================================================
     C     LOADSFL       BEGSR
     C                   SELECT
     C                   WHEN      PrmAction = '2'
     C                   EXSR      LOAD_ACC_SFL
     C                   WHEN      PrmAction = '3'
     C                   EXSR      LOAD_TRN_SFL
     C                   WHEN      PrmAction = '4'
     C                   EXSR      LOAD_LOAN_SFL
     C                   WHEN      PrmAction = '5'
     C                   EXSR      LOAD_AUD_SFL
     C                   OTHER
     C                   EXSR      LOAD_CUS_SFL
     C                   ENDSL
     C                   ENDSR

     C     LOAD_CUS_SFL  BEGSR
      * Validation: From Date > To Date
     C                   IF        MF_8 > MF_9
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C
     C* Validation: Date Formats (MF_3 and MF_6)
     C                   IF        MF_3 <> *BLANKS
     C                   IF        %CHECK('0123456789-' : %TRIM(MF_3)) > 0
     C                   EVAL      MF_3 = '9999-99-99'
     C                   ENDIF
     C                   ENDIF
     C
     C                   IF        MF_6 <> *BLANKS
     C                   IF        %CHECK('0123456789-' : %TRIM(MF_6)) > 0
     C                   EVAL      MF_6 = '9999-99-99'
     C                   ENDIF
     C                   ENDIF

     C                   EVAL      CusCount = GetCusSflData(CusArray:
     C                                        MF_1:MF_2:MF_3:MF_4:MF_5:
     C                                        MF_6:MF_8:MF_9)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   IF        MF_1 <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        MF_2 <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        MF_3 <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        MF_4 <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   IF        MF_5 <> *BLANKS
     C                   EVAL      *IN45 = *ON
     C                   ENDIF
     C                   IF        MF_6 <> *BLANKS
     C                   EVAL      *IN46 = *ON
     C                   ENDIF
     C                   IF        MF_8 <> d'0001-01-01'
     C                   EVAL      *IN47 = *ON
     C                   ENDIF
     C                   IF        MF_9 <> %DATE()
     C                   EVAL      *IN48 = *ON
     C                   ENDIF
     C                   IF        CusCount = 0
     C                   EVAL      AdmMsgId='ADM0023'
     C                   EVAL      AdmMsgData=*BLANKS
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EXSR      CLRSFL
     C                   Z-ADD     0             RRN
     C                   FOR       LoopI = 1 TO CusCount
     C                   EVAL      CUSTID = CusArray(LoopI).CustId
     C                   EVAL      CUSNAME = CusArray(LoopI).CusName
     C                   EVAL      CUSSTS = CusArray(LoopI).CusSts
     C                   EVAL      CUSPHN = CusArray(LoopI).CusPhn
     C                   EVAL      CRTDATE = CusArray(LoopI).CrtDate
     C                   EVAL      CUSPAN = CusArray(LoopI).CusPan
     C                   EVAL      CUSAADHR = CusArray(LoopI).CusAadhr
     C                   EVAL      CUSEMAIL = CusArray(LoopI).CusEmail
     C                   EVAL      CUSADDR = CusArray(LoopI).CusAddr
     C                   EVAL      CUSDOB = CusArray(LoopI).CusDob
     C                   EVAL      CUSCITY = CusArray(LoopI).CusCity
     C                   EVAL      CRTBY = CusArray(LoopI).CrtBy
     C
     C                   ADD       1             RRN
     C                   WRITE     ADM41SFL
     C                   ENDFOR
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   SETON                                        92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      CSRRRN = 1
     C                   ENDSR

      *=========================================================
      * Subroutine: DSPSFLCTL
      * Description: Displays the Subfile Control Record
      *=========================================================
     C     LOAD_ACC_SFL  BEGSR
      * Validation: From Date > To Date
     C                   IF        AF_8 > AF_9
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF

     C                   EVAL      AccCount = GetAccSflData(AccArray:
     C                                        AF_1:AF_2:AF_3:AF_4:AF_5:
     C                                        AF_8:AF_9)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   IF        AF_1 <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        AF_2 <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        AF_3 <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        AF_4 <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   IF        AF_5 <> *BLANKS
     C                   EVAL      *IN45 = *ON
     C                   ENDIF
     C                   IF        AF_8 <> d'0001-01-01'
     C                   EVAL      *IN47 = *ON
     C                   ENDIF
     C                   IF        AF_9 <> %DATE()
     C                   EVAL      *IN48 = *ON
     C                   ENDIF
     C                   IF        AccCount = 0
     C                   EVAL      AdmMsgId='ADM0023'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EXSR      CLRSFL
     C                   Z-ADD     0             RRN
     C                   FOR       LoopI = 1 TO AccCount
     C                   EVAL      CUSTID = AccArray(LoopI).CustId
     C                   EVAL      ACCTNO = AccArray(LoopI).AcctNo
     C                   EVAL      ACCTYP = AccArray(LoopI).AccTyp
     C                   EVAL      BALANCE = %EDITC(AccArray(LoopI).Balance:'3')
     C                   EVAL      BALANCE = %TRIM(BALANCE)
     C                   EVAL      ACTOPNDT = AccArray(LoopI).ActOpnDt
     C                   EVAL      ACTSTS = AccArray(LoopI).ActSts
     C                   EVAL      NOMNAME = AccArray(LoopI).NomName
     C                   EVAL      NOMREL = AccArray(LoopI).NomRel
     C                   EVAL      CRTBY = AccArray(LoopI).CrtBy
     C
     C                   ADD       1             RRN
     C                   WRITE     ADM42SFL
     C                   ENDFOR
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   SETON                                        92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      CSRRRN = 1
     C                   ENDSR

      *=========================================================
      * Subroutine: LOAD_TRN_SFL
      * Description: Loads the Transaction Subfile
      *=========================================================
     C     LOAD_TRN_SFL  BEGSR
      * Validation: From Date > To Date
     C                   IF        TF_8 > TF_9
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF

     C                   EVAL      TrnCount = GetTrnSflData(TrnArray:
     C                                        TF_1:TF_2:TF_3:TF_4:TF_5:
     C                                        TF_6:TF_8:TF_9)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   IF        TF_1 <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        TF_2 <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        TF_3 <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        TF_4 <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   IF        TF_5 <> *BLANKS
     C                   EVAL      *IN45 = *ON
     C                   ENDIF
     C                   IF        TF_6 <> *BLANKS
     C                   EVAL      *IN46 = *ON
     C                   ENDIF
     C                   IF        TF_8 <> d'0001-01-01'
     C                   EVAL      *IN47 = *ON
     C                   ENDIF
     C                   IF        TF_9 <> %DATE()
     C                   EVAL      *IN48 = *ON
     C                   ENDIF
     C                   IF        TrnCount = 0
     C                   EVAL      AdmMsgId='ADM0023'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EXSR      CLRSFL
     C                   Z-ADD     0             RRN
     C                   FOR       LoopI = 1 TO TrnCount
     C                   EVAL      TRNID = TrnArray(LoopI).TrnId
     C                   EVAL      ACCTNO = TrnArray(LoopI).AcctNo
     C                   EVAL      TRNTYP = TrnArray(LoopI).TrnTyp
     C                   EVAL      EMPID = TrnArray(LoopI).EmpId
     C                   EVAL      TRNSTS = TrnArray(LoopI).TrnSts
     C                   EVAL      TRNDATE = TrnArray(LoopI).TrnDate
     C                   EVAL      TRNTIME = TrnArray(LoopI).TrnTime
     C                   EVAL      TRNAMT = %EDITC(TrnArray(LoopI).TrnAmt:'3')
     C                   EVAL      TRNAMT = %TRIM(TRNAMT)
     C                   EVAL      AVLBAL = %EDITC(TrnArray(LoopI).AvlBal:'3')
     C                   EVAL      AVLBAL = %TRIM(AVLBAL)
     C                   EVAL      TRNREF = TrnArray(LoopI).TrnRef
     C
     C                   ADD       1             RRN
     C                   WRITE     ADM43SFL
     C                   ENDFOR
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   SETON                                        92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      CSRRRN = 1
     C                   ENDSR

      *=========================================================
      * Subroutine: LOAD_LOAN_SFL
      * Description: Loads the Loan Subfile
      *=========================================================
     C     LOAD_LOAN_SFL BEGSR
     C                   IF        LF_8 > LF_9
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF

     C* Check count BEFORE clearing SFL
     C                   EVAL      LoanCount = GetLoanSflData(LoanArray:
     C                                         LF_1:LF_2:LF_3:LF_4:TF_5:
     C                                         TF_6:LF_8:LF_9)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   IF        LF_1 <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        LF_2 <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        LF_3 <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        LF_4 <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   IF        TF_5 <> *BLANKS
     C                   EVAL      *IN45 = *ON
     C                   ENDIF
     C                   IF        TF_6 <> *BLANKS
     C                   EVAL      *IN46 = *ON
     C                   ENDIF
     C                   IF        LF_8 <> d'0001-01-01'
     C                   EVAL      *IN47 = *ON
     C                   ENDIF
     C                   IF        LF_9 <> %DATE()
     C                   EVAL      *IN48 = *ON
     C                   ENDIF
     C                   IF        LoanCount = 0
     C                   EVAL      AdmMsgId='ADM0023'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C
     C                   EXSR      CLRSFL
     C                   Z-ADD     0             RRN
     C                   FOR       LoopI = 1 TO LoanCount
     C                   EVAL      LOANID = LoanArray(LoopI).LoanId
     C                   EVAL      CUSTID = LoanArray(LoopI).CustId
     C                   EVAL      LOANTYP = LoanArray(LoopI).LoanTyp
     C                   IF        LoanArray(LoopI).Tenure = *BLANKS
     C                   EVAL      TENURE = 0
     C                   ELSE
     C                   EVAL      TENURE = %DEC(LoanArray(LoopI).Tenure:3:0)
     C                   ENDIF
     C                   EVAL      LOANSTS = LoanArray(LoopI).LoanSts
     C                   EVAL      APPLDT = LoanArray(LoopI).ApplDt
     C                   EVAL      LOANAMT =%EDITC(LoanArray(LoopI).LoanAmt:'3')
     C                   EVAL      LOANAMT = %TRIM(LOANAMT)
     C                   EVAL      INTREST=%EDITC(LoanArray(LoopI).Intrest:'3')
     C                   EVAL      INTREST = %TRIM(INTREST)
     C                   EVAL      EMIAMT = %EDITC(LoanArray(LoopI).EmiAmt:'3')
     C                   EVAL      EMIAMT = %TRIM(EMIAMT)
     C                   EVAL      EMIPAID = LoanArray(LoopI).EmiPaid
     C                   EVAL      OUTAMT = %EDITC(LoanArray(LoopI).OutAmt:'3')
     C                   EVAL      OUTAMT = %TRIM(OUTAMT)
     C                   ADD       1             RRN
     C                   WRITE     ADM44SFL
     C                   ENDFOR
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   SETON                                        92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      CSRRRN = 1
     C                   ENDSR

      *=========================================================
      * Subroutine: LOAD_AUD_SFL
      * Description: Loads the Audit Subfile
      *=========================================================
     C     LOAD_AUD_SFL  BEGSR
      * Date validation: From Date > To Date
     C                   IF        AUD_8 > AUD_9
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF

     C                   EVAL      AuditCount = GetAuditSflDat(AuditArray:
     C                                          AUD_1:AUD_2:AUD_3:AUD_4:
     C                                          AUD_8:AUD_9)
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   IF        AUD_1 <> *BLANKS
     C                   EVAL      *IN41 = *ON
     C                   ENDIF
     C                   IF        AUD_2 <> *BLANKS
     C                   EVAL      *IN42 = *ON
     C                   ENDIF
     C                   IF        AUD_3 <> *BLANKS
     C                   EVAL      *IN43 = *ON
     C                   ENDIF
     C                   IF        AUD_4 <> *BLANKS
     C                   EVAL      *IN44 = *ON
     C                   ENDIF
     C                   IF        AUD_8 <> d'0001-01-01'
     C                   EVAL      *IN47 = *ON
     C                   ENDIF
     C                   IF        AUD_9 <> %DATE()
     C                   EVAL      *IN48 = *ON
     C                   ENDIF
     C                   IF        AuditCount = 0
     C                   EVAL      AdmMsgId='ADM0023'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF
     C                   EXSR      CLRSFL
     C                   Z-ADD     0             RRN
     C                   FOR       LoopI = 1 TO AuditCount
     C                   EVAL      AUDID = AuditArray(LoopI).AudId
     C                   EVAL      USRID = AuditArray(LoopI).UsrId
     C                   EVAL      ACTION = AuditArray(LoopI).Action
     C                   EVAL      ENTKEY = AuditArray(LoopI).EntKey
     C                   EVAL      OLDVAL = AuditArray(LoopI).OldVal
     C                   EVAL      NEWVAL = AuditArray(LoopI).NewVal
     C                   EVAL      RESULT = AuditArray(LoopI).Result
     C                   EVAL      AUDDATE = AuditArray(LoopI).AudDate
     C                   EVAL      AUDTIME = AuditArray(LoopI).AudTime
     C
     C                   ADD       1             RRN
     C                   WRITE     ADM45SFL
     C                   ENDFOR
     C                   EVAL      *IN41 = *OFF
     C                   EVAL      *IN42 = *OFF
     C                   EVAL      *IN43 = *OFF
     C                   EVAL      *IN44 = *OFF
     C                   EVAL      *IN45 = *OFF
     C                   EVAL      *IN46 = *OFF
     C                   EVAL      *IN47 = *OFF
     C                   EVAL      *IN48 = *OFF
     C                   SETON                                        92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      CSRRRN = 1
     C                   ENDSR

     C     DSPSFLCTL     BEGSR
     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      SFLPGMQ='ADMINRPT  '
     C                   WRITE     MSGCTL
     C                   EXSR      LoadFooter
     C                   SETON                                        93        SFLDSPCTL
     C                   SETON                                        91        SFLEND
      /FREE
                           if not *in47;
                             if MF_8 = d'0001-01-01';
                                MF_8_C = *Blanks;
                             else;
                                MF_8_C = %Char(MF_8:*ISO);
                             endif;
                           endif;
                           if not *in48;
                             if MF_9 = d'0001-01-01';
                                MF_9_C = *Blanks;
                             else;
                                MF_9_C = %Char(MF_9:*ISO);
                             endif;
                           endif;
                           if not *in47;
                             if AF_8 = d'0001-01-01';
                                AF_8_C = *Blanks;
                             else;
                                AF_8_C = %Char(AF_8:*ISO);
                             endif;
                           endif;
                           if not *in48;
                             if AF_9 = d'0001-01-01';
                                AF_9_C = *Blanks;
                             else;
                                AF_9_C = %Char(AF_9:*ISO);
                             endif;
                           endif;
                           if not *in47;
                             if TF_8 = d'0001-01-01';
                                TF_8_C = *Blanks;
                             else;
                                TF_8_C = %Char(TF_8:*ISO);
                             endif;
                           endif;
                           if not *in48;
                             if TF_9 = d'0001-01-01';
                                TF_9_C = *Blanks;
                             else;
                                TF_9_C = %Char(TF_9:*ISO);
                             endif;
                           endif;
                           if not *in47;
                             if LF_8 = d'0001-01-01';
                                LF_8_C = *Blanks;
                             else;
                                LF_8_C = %Char(LF_8:*ISO);
                             endif;
                           endif;
                           if not *in48;
                             if LF_9 = d'0001-01-01';
                                LF_9_C = *Blanks;
                             else;
                                LF_9_C = %Char(LF_9:*ISO);
                             endif;
                           endif;
                           if not *in47;
                             if AUD_8= d'0001-01-01';
                                AUD_8_C= *Blanks;
                             else;
                                AUD_8_C= %Char(AUD_8:*ISO);
                             endif;
                           endif;
                           if not *in48;
                             if AUD_9= d'0001-01-01';
                                AUD_9_C= *Blanks;
                             else;
                                AUD_9_C= %Char(AUD_9:*ISO);
                             endif;
                           endif;
      /END-FREE
     C                   SELECT
     C                   WHEN      PrmAction = '2'
     C                   WRITE     COMFTR
     C                   EXFMT     ADM42CTL
     C                   WHEN      PrmAction = '3'
     C                   WRITE     COMFTR
     C                   EXFMT     ADM43CTL
     C                   WHEN      PrmAction = '4'
     C                   WRITE     COMFTR
     C                   EXFMT     ADM44CTL
     C                   WHEN      PrmAction = '5'
     C                   WRITE     COMFTR
     C                   EXFMT     ADM45CTL
     C                   OTHER
     C                   WRITE     COMFTR
     C                   EXFMT     ADM41CTL
     C                   ENDSL
     C                   CALLP     ClearMsgs
      /FREE
                           select;
                           when PrmAction = '2'; // Account Report
                                if AF_8_C = *Blanks;
                                   AF_8 = d'0001-01-01';
                                   *in47 = *off;
                                else;
                                   test(ed) *iso AF_8_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in47 = *on;
                                      SendMsg();
                                      AF_8 = d'0001-01-01';
                                   else;
                                      AF_8 = %Date(AF_8_C:*ISO);
                                      *in47 = *off;
                                   endif;
                                endif;
                                if AF_9_C = *Blanks;
                                   AF_9 = %Date();
                                   *in48 = *off;
                                else;
                                   test(ed) *iso AF_9_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in48 = *on;
                                      SendMsg();
                                      AF_9 = %Date();
                                   else;
                                      AF_9 = %Date(AF_9_C:*ISO);
                                      *in48 = *off;
                                   endif;
                                endif;

                           when PrmAction = '3'; // Transaction Report
                                if TF_8_C = *Blanks;
                                   TF_8 = d'0001-01-01';
                                   *in47 = *off;
                                else;
                                   test(ed) *iso TF_8_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in47 = *on;
                                      SendMsg();
                                      TF_8 = d'0001-01-01';
                                   else;
                                      TF_8 = %Date(TF_8_C:*ISO);
                                      *in47 = *off;
                                   endif;
                                endif;
                                if TF_9_C = *Blanks;
                                   TF_9 = %Date();
                                   *in48 = *off;
                                else;
                                   test(ed) *iso TF_9_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in48 = *on;
                                      SendMsg();
                                      TF_9 = %Date();
                                   else;
                                      TF_9 = %Date(TF_9_C:*ISO);
                                      *in48 = *off;
                                   endif;
                                endif;

                           when PrmAction = '4'; // Loan Report
                                if LF_8_C = *Blanks;
                                   LF_8 = d'0001-01-01';
                                   *in47 = *off;
                                else;
                                   test(ed) *iso LF_8_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in47 = *on;
                                      SendMsg();
                                      LF_8 = d'0001-01-01';
                                   else;
                                      LF_8 = %Date(LF_8_C:*ISO);
                                      *in47 = *off;
                                   endif;
                                endif;
                                if LF_9_C = *Blanks;
                                   LF_9 = %Date();
                                   *in48 = *off;
                                else;
                                   test(ed) *iso LF_9_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in48 = *on;
                                      SendMsg();
                                      LF_9 = %Date();
                                   else;
                                      LF_9 = %Date(LF_9_C:*ISO);
                                      *in48 = *off;
                                   endif;
                                endif;

                           when PrmAction = '5'; // Audit Report
                                if AUD_8_C= *Blanks;
                                   AUD_8= d'0001-01-01';
                                   *in47 = *off;
                                else;
                                   test(ed) *iso AUD_8_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in47 = *on;
                                      SendMsg();
                                      AUD_8 = d'0001-01-01';
                                   else;
                                      AUD_8 = %Date(AUD_8_C:*ISO);
                                      *in47 = *off;
                                   endif;
                                endif;
                                if AUD_9_C= *Blanks;
                                   AUD_9= %Date();
                                   *in48 = *off;
                                else;
                                   test(ed) *iso AUD_9_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in48 = *on;
                                      SendMsg();
                                      AUD_9 = %Date();
                                   else;
                                      AUD_9 = %Date(AUD_9_C:*ISO);
                                      *in48 = *off;
                                   endif;
                                endif;

                           other; // Customer Report (PrmAction = '1' or default)
                                if MF_8_C = *Blanks;
                                   MF_8 = d'0001-01-01';
                                   *in47 = *off;
                                else;
                                   test(ed) *iso MF_8_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in47 = *on;
                                      SendMsg();
                                      MF_8 = d'0001-01-01';
                                   else;
                                      MF_8 = %Date(MF_8_C:*ISO);
                                      *in47 = *off;
                                   endif;
                                endif;
                                if MF_9_C = *Blanks;
                                   MF_9 = %Date();
                                   *in48 = *off;
                                else;
                                   test(ed) *iso MF_9_C;
                                   if %error;
                                      AdmMsgId = 'ADM0036';
                                      *in48 = *on;
                                      SendMsg();
                                      MF_9 = %Date();
                                   else;
                                      MF_9 = %Date(MF_9_C:*ISO);
                                      *in48 = *off;
                                   endif;
                                endif;
                           endsl;
      /END-FREE
     C                   ENDSR

      *=========================================================
      * Subroutine: LoadHeader
      * Description: Loads the Header Information
      *=========================================================
     C     LoadHeader    BEGSR
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      AdminUsrId = %SUBST(UserId:1:8)
     C                   CALLP     GetAdminHeader(AdminUsrId:DUSERID:DEMP)
     C                   SELECT
     C                   WHEN      PrmAction = '2'
     C                   EVAL      DTITLE = '     ACCOUNT REPORT'
     C                   WHEN      PrmAction = '3'
     C                   EVAL      DTITLE = '   TRANSACTION REPORT'
     C                   WHEN      PrmAction = '4'
     C                   EVAL      DTITLE = '       LOAN REPORT'
     C                   WHEN      PrmAction = '5'
     C                   EVAL      DTITLE = '      AUDIT REPORT'
     C                   OTHER
     C                   EVAL      DTITLE = '     CUSTOMER REPORT'
     C                   EVAL      *IN49 = *ON
     C                   EXSR      LoadFooter
     C                   ENDSL
     C                   EVAL      MF_8 = d'0001-01-01'
     C                   EVAL      MF_9 = %DATE()
     C                   ENDSR

      *=========================================================
      * Subroutine: LoadFooter
      *=========================================================
     C     LoadFooter    BEGSR
     C                   IF        PrmAction = '2' OR
     C                             PrmAction = '3' OR
     C                             PrmAction = '4' OR
     C                             PrmAction = '5'
     C                   EVAL      DCOMFTR='F3=Exit  F5=Refresh  F8=Print  '+
     C                                     'F12=Cancel'
     C                   ELSE
     C                   IF        *IN49 = *OFF
     C                   EVAL      DCOMFTR='F3=Exit  F5=Refresh  F8=Print  '+
     C                                     'F9=Less Details  F12=Cancel'
     C                   ELSE
     C                   EVAL      *IN49 = *ON
     C                   EVAL      DCOMFTR='F3=Exit  F5=Refresh  F8=Print  '+
     C                                     'F9=More Details  F12=Cancel'
     C                   ENDIF
     C                   ENDIF
     C                   ENDSR

      *=========================================================
      * Subroutine: PRINT_RPT
      * Description: Prints active report using in-memory data
      *=========================================================
     C     PRINT_RPT     BEGSR
     C                   EVAL      PRTUSR = %SUBST(UserId:1:10)
     C                   EVAL      PRTEMP = DEMP
     C                   CALLP     GetDateTime(DateVal:TimeVal)
     C                   EVAL      DATE = %DATE(DateVal:*DMY)
     C                   EVAL      TIME = %TIME(TimeVal:*HMS)
     C
     C                   SELECT
     C                   WHEN      PrmAction = '1'
     C                   EVAL      PRTTTL = ' Customer Report'
     C                   EXSR      PRINT_CUS
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'PRTRPT':'-':
     C                             'CUSTOMER':'Report Printed':'S')
     C                   WHEN      PrmAction = '2'
     C                   EVAL      PRTTTL = '  Account Report'
     C                   EXSR      PRINT_ACC
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'PRTRPT':'-':
     C                             'ACCOUNT':'Report Printed':'S')
     C                   WHEN      PrmAction = '3'
     C                   EVAL      PRTTTL = 'Transaction Report'
     C                   EXSR      PRINT_TRN
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'PRTRPT':'-':
     C                             'TRANSACTION':'Report Printed':'S')
     C                   WHEN      PrmAction = '4'
     C                   EVAL      PRTTTL = '   Loan Report'
     C                   EXSR      PRINT_LOAN
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'PRTRPT':'-':
     C                             'LOAN':'Report Printed':'S')
     C                   WHEN      PrmAction = '5'
     C                   EVAL      PRTTTL = ' Audit Log Report'
     C                   EXSR      PRINT_AUDIT
     C                   CALLP     WriteAudit(%SUBST(UserId:1:8):'PRTRPT':'-':
     C                             'AUDIT':'Report Printed':'S')
     C                   ENDSL
     C                   ENDSR

      *---------------------------------------------------------
      * Print Customer Report
      *---------------------------------------------------------
     C     PRINT_CUS     BEGSR
     C                   EXSR      PRINT_HDR
     C                   WRITE     PRTCUS
     C                   WRITE     PRTSEP
     C
     C                   IF        CusCount > 0
     C                   FOR       LoopI = 1 TO CusCount
     C                   EVAL      CUSTID = CusArray(LoopI).CustId
     C                   EVAL      CUSNAME = CusArray(LoopI).CusName
     C                   EVAL      CUSDOB = CusArray(LoopI).CusDob
     C                   EVAL      CUSCITY = CusArray(LoopI).CusCity
     C                   EVAL      CUSSTS = CusArray(LoopI).CusSts
     C                   EVAL      CRTDATE = CusArray(LoopI).CrtDate
     C                   EVAL      CRTBY = CusArray(LoopI).CrtBy
     C                   EVAL      CUSPHN = CusArray(LoopI).CusPhn
     C                   EVAL      CUSPAN = CusArray(LoopI).CusPan
     C                   EVAL      CUSAADHR = CusArray(LoopI).CusAadhr
     C                   EVAL      CUSEMAIL = CusArray(LoopI).CusEmail
     C                   EVAL      CUSADDR = CusArray(LoopI).CusAddr
     C                   WRITE     RCD009
     C                   WRITE     RCD008
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD023
     C                   EVAL      TOTALCUST = CusCount
     C                   WRITE     RCD022
     C                   WRITE     RCD024
     C                   ENDSR

      *---------------------------------------------------------
      * Print Account Report
      *---------------------------------------------------------
     C     PRINT_ACC     BEGSR
     C                   EXSR      PRINT_HDR
     C                   WRITE     PRTACC
     C                   WRITE     PRTSEP
     C
     C                   EVAL      TOTALBLN = 0
     C                   IF        AccCount > 0
     C                   FOR       LoopI = 1 TO AccCount
     C                   EVAL      CUSTID = AccArray(LoopI).CustId
     C                   EVAL      ACCTNO = AccArray(LoopI).AcctNo
     C                   EVAL      ACCTYP = AccArray(LoopI).AccTyp
     C                   EVAL      BALANCE = %EDITC(AccArray(LoopI).Balance:'3')
     C                   EVAL      BALANCE = %TRIM(BALANCE)
     C                   EVAL      TOTALBLN = TOTALBLN + AccArray(LoopI).Balance
     C                   EVAL      ACTOPNDT = AccArray(LoopI).ActOpnDt
     C                   EVAL      ACTSTS = AccArray(LoopI).ActSts
     C                   EVAL      NOMNAME = AccArray(LoopI).NomName
     C                   EVAL      NOMREL = AccArray(LoopI).NomRel
     C                   EVAL      CRTBY = AccArray(LoopI).CrtBy
     C                   WRITE     RCD012
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD025
     C                   EVAL      TOTALACC = AccCount
     C                   WRITE     RCD026
     C                   WRITE     RCD027
     C                   ENDSR

      *---------------------------------------------------------
      * Print Transaction Report
      *---------------------------------------------------------
     C     PRINT_TRN     BEGSR
     C                   EXSR      PRINT_HDR
     C                   WRITE     PRTTRN
     C                   WRITE     PRTSEP
     C
     C                   EVAL      TOTALDPT = 0
     C                   EVAL      TOTALWDL = 0
     C                   EVAL      TOTALBLN = 0
     C                   IF        TrnCount > 0
     C                   FOR       LoopI = 1 TO TrnCount
     C                   EVAL      TRNID = TrnArray(LoopI).TrnId
     C                   EVAL      ACCTNO = TrnArray(LoopI).AcctNo
     C                   EVAL      TRNTYP = TrnArray(LoopI).TrnTyp
     C                   EVAL      EMPID = TrnArray(LoopI).EmpId
     C                   EVAL      TRNSTS = TrnArray(LoopI).TrnSts
     C                   EVAL      TRNDATE = TrnArray(LoopI).TrnDate
     C                   EVAL      TRNTIME = TrnArray(LoopI).TrnTime
     C                   EVAL      TRNAMT = %EDITC(TrnArray(LoopI).TrnAmt:'3')
     C                   EVAL      TRNAMT = %TRIM(TRNAMT)
     C                   IF        TrnArray(LoopI).TrnTyp = 'DEP' OR
     C                             TrnArray(LoopI).TrnTyp = 'D'
     C                   EVAL      TOTALDPT = TOTALDPT + TrnArray(LoopI).TrnAmt
     C                   ELSE
     C                   EVAL      TOTALWDL = TOTALWDL + TrnArray(LoopI).TrnAmt
     C                   ENDIF
     C                   EVAL      AVLBAL = %EDITC(TrnArray(LoopI).AvlBal:'3')
     C                   EVAL      AVLBAL = %TRIM(AVLBAL)
     C                   EVAL      TOTALBLN = TrnArray(LoopI).AvlBal
     C                   EVAL      TRNREF = TrnArray(LoopI).TrnRef
     C                   WRITE     RCD015
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD028
     C                   EVAL      TOTALACC = TrnCount
     C                   WRITE     RCD029
     C                   WRITE     RCD030
     C                   WRITE     RCD032
     C                   ENDSR

      *---------------------------------------------------------
      * Print Loan Report
      *---------------------------------------------------------
     C     PRINT_LOAN    BEGSR
     C                   EXSR      PRINT_HDR
     C                   WRITE     PRTLOAN
     C                   WRITE     PRTSEP
     C
     C                   EVAL      TOTALLNAMT = 0
     C                   EVAL      TOTALLNOUT = 0
     C                   IF        LoanCount > 0
     C                   FOR       LoopI = 1 TO LoanCount
     C                   EVAL      LOANID = LoanArray(LoopI).LoanId
     C                   EVAL      CUSTID = LoanArray(LoopI).CustId
     C                   EVAL      LOANTYP = LoanArray(LoopI).LoanTyp
     C                   IF        LoanArray(LoopI).Tenure = *BLANKS
     C                   EVAL      TENURE = 0
     C                   ELSE
     C                   EVAL      TENURE = %DEC(LoanArray(LoopI).Tenure:3:0)
     C                   ENDIF
     C                   EVAL      LOANSTS = LoanArray(LoopI).LoanSts
     C                   EVAL      APPLDT = LoanArray(LoopI).ApplDt
     C                   EVAL      LOANAMT=%EDITC(LoanArray(LoopI).LoanAmt:'3')
     C                   EVAL      LOANAMT = %TRIM(LOANAMT)
     C                   EVAL      TOTALLNAMT = TOTALLNAMT +
     C                             LoanArray(LoopI).LoanAmt
     C                   EVAL      INTREST=%EDITC(LoanArray(LoopI).Intrest:'3')
     C                   EVAL      INTREST = %TRIM(INTREST)
     C                   EVAL      EMIAMT=%EDITC(LoanArray(LoopI).EmiAmt:'3')
     C                   EVAL      EMIAMT = %TRIM(EMIAMT)
     C                   EVAL      EMIPAID = LoanArray(LoopI).EmiPaid
     C                   EVAL      OUTAMT = %EDITC(LoanArray(LoopI).OutAmt:'3')
     C                   EVAL      OUTAMT = %TRIM(OUTAMT)
     C                   EVAL      TOTALLNOUT = TOTALLNOUT +
     C                             LoanArray(LoopI).OutAmt
     C                   WRITE     RCD018
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD033
     C                   EVAL      TOTALLN = LoanCount
     C                   WRITE     RCD034
     C                   WRITE     RCD035
     C                   WRITE     RCD036
     C                   ENDSR

      *---------------------------------------------------------
      * Print Audit Report (Option 5 from Reports Menu)
      *---------------------------------------------------------
     C     PRINT_AUDIT   BEGSR
     C                   EXSR      PRINT_HDR
     C                   WRITE     PRTAUD
     C                   WRITE     PRTSEP
     C
     C                   IF        AuditCount > 0
     C                   FOR       LoopI = 1 TO AuditCount
     C                   EVAL      AUDID = AuditArray(LoopI).AudId
     C                   EVAL      USRID = AuditArray(LoopI).UsrId
     C                   EVAL      ENTKEY = AuditArray(LoopI).EntKey
     C                   EVAL      ACTION = AuditArray(LoopI).Action
     C                   EVAL      OLDVAL = AuditArray(LoopI).OldVal
     C                   EVAL      NEWVAL = AuditArray(LoopI).NewVal
     C                   EVAL      RESULT = AuditArray(LoopI).Result
     C                   EVAL      AUDDATE = AuditArray(LoopI).AudDate
     C                   EVAL      AUDTIME = AuditArray(LoopI).AudTime
     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD037
     C                   EVAL      TOTALAD = AuditCount
     C                   WRITE     RCD038
     C                   WRITE     RCD039
     C                   ENDSR

      *---------------------------------------------------------
      * Print Header
      *---------------------------------------------------------
     C     PRINT_HDR     BEGSR
     C                   EVAL      USRID = %SUBST(UserId:1:8)
     C                   IF        GetUsrDetails(%SUBST(UserId:1:8) : W_EmpId :
     C                                           W_UsrRole : W_UsrPwd :
     C                                           W_UsrSts : W_CrtDt :
     C                                           W_LgnDt : W_LgnTm)
     C                   EVAL      PRTEMP = W_EmpId
     C                   IF        GetEmpDetails(W_EmpId : W_EmpName :
     C                                           W_EmpMail : W_EmpPhn :
     C                                           W_EmpDesg : W_EmpJoin :
     C                                           W_EmpSts : W_EmpAddr :
     C                                           W_EmpAadhr)
     C                   EVAL      PRTUSR = %SUBST(W_EmpName:1:10)
     C                   ELSE
     C                   EVAL      PRTUSR = '*UNKNOWN*'
     C                   ENDIF
     C                   ELSE
     C                   EVAL      PRTEMP = '*UNKNOWN'
     C                   EVAL      PRTUSR = '*UNKNOWN*'
     C                   ENDIF
     C                   WRITE     PRTHDR
     C                   WRITE     RCD040
     C                   WRITE     RCD041
     C                   WRITE     RCD042
     C                   WRITE     RCD043
     C                   WRITE     RCD002
     C                   WRITE     PRTSEP
     C                   ENDSR

      *=========================================================
      * Send Message to Message Subfile
      *=========================================================
     P SendMsg         B
     D SendMsg         PI
     C                   SETON                                        99        SFLEND
     C                   CALLP     SendProgramMsg(AdmMsgId:
     C                             %TRIM(AdmMsgData):'ADMINRPT  ')
     C                   EVAL      AdmMsgPending = *ON
     C                   CLEAR                   AdmMsgData
     C                   CLEAR                   AdmMsgId
     P SendMsg         E

     P ClearMsgs       B
     D ClearMsgs       PI
     C                   CALLP     ClearProgramMsgs('ADMINRPT  ')
     C                   EVAL      AdmMsgPending = *OFF
     P ClearMsgs       E











