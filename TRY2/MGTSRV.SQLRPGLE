      *================================================================
      * Program: MGTSRV
      * Description: Management Service Program (DB Operations)
      *================================================================
     H NOMAIN OPTION(*SRCSTMT:*NODEBUGIO)

      /COPY TRY2,PRCMGT

      * Global SQL Host Variables for GetAccSflData
     D HA_CUSTID       S              8A
     D HA_ACCTNO       S              8A
     D HA_ACCTYP       S             10A
     D HA_BALANCE      S             10P 2
     D HA_ACTOPNDT     S               D
     D HA_ACTSTS       S              1A
     D HA_NOMNAME      S             25A
     D HA_NOMREL       S             10A
     D HA_CRTBY        S             20A
     D WA_CustId       S             12A   VARYING
     D WA_AcctNo       S             11A   VARYING
     D WA_AccTyp       S             14A   VARYING
     D WA_ActOpnDt     S             12A   VARYING
     D WA_ActSts       S              3A   VARYING
     D WA_FromDt       S               D
     D WA_ToDt         S               D

      * Global SQL Host Variables for GetTrnSflData
     D HT_TRNID        S              8A
     D HT_ACCTNO       S              8A
     D HT_TRNTYP       S             10A
     D HT_EMPID        S              8A
     D HT_TRNSTS       S              1A
     D HT_TRNDATE      S               D
     D HT_TRNTIME      S               T
     D HT_TRNAMT       S             10P 2
     D HT_AVLBAL       S             10P 2
     D HT_TRNREF       S             30A

     D WT_TrnId        S             12A   VARYING
     D WT_AcctNo       S             11A   VARYING
     D WT_TrnTyp       S             14A   VARYING
     D WT_EmpId        S             12A   VARYING
     D WT_TrnSts       S              3A   VARYING
     D WT_TrnDate      S             12A   VARYING
     D WT_FromDt       S               D
     D WT_ToDt         S               D

      * Global SQL Host Variables for GetLoanSflData
     D HL_LOANID       S              8A
     D HL_CUSTID       S              8A
     D HL_LOANTYP      S             10A
     D HL_TENURE       S              3A
     D HL_LOANSTS      S              1A
     D HL_APPLDT       S               D
     D HL_LOANAMT      S             10P 2
     D HL_INTREST      S              5P 2
     D HL_EMIAMT       S             10P 2
     D HL_EMIPAID      S              3P 0
     D HL_OUTAMT       S             10P 2

     D WL_LoanId       S             12A   VARYING
     D WL_CustId       S             12A   VARYING
     D WL_LoanTyp      S             14A   VARYING
     D WL_Tenure       S              7A   VARYING
     D WL_LoanSts      S              3A   VARYING
     D WL_FromDt       S               D
     D WL_ToDt         S               D

      *================================================================
      * Get Employee Subfile Data
      *================================================================
     P GetEmpSflData   B                   EXPORT
     D GetEmpSflData   PI            10I 0
     D  OutArray                           LIKEDS(EmpSflData_t) DIM(9999)
     D  InpEmpId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEmpName                   30A   CONST OPTIONS(*NOPASS)
     D  InpEmpDesg                   20A   CONST OPTIONS(*NOPASS)

     D H_EMPID         S             10A
     D H_EMPNAME       S             50A
     D H_EMPMAIL       S             50A
     D H_EMPSTS        S              1A
     D H_EMPPHN        S             10A
     D H_EMPDESG       S             50A
     D H_EMPJOIN       S               D
     D H_EMPAADHR      S             12A
     D Count           S             10I 0 INZ(0)
     D W_EmpId         S             12A   VARYING
     D W_EmpName       S             32A   VARYING
     D W_EmpDesg       S             12A   VARYING
     D DigitChars      S             10A   INZ('0123456789')
     D ChkPos          S              3S 0
     D NumVal          S              5S 0
     D NormEmpId       S              8A

     C/EXEC SQL
     C+ SET OPTION COMMIT = *NONE, DATFMT = *ISO, TIMFMT = *ISO
     C/END-EXEC

     C                   EVAL      W_EmpId = '%'
     C                   EVAL      W_EmpName = '%'
     C                   EVAL      W_EmpDesg = '%'
     C                   IF        %PARMS >= 2 AND InpEmpId <> *BLANKS
     C                   EVAL      ChkPos = %CHECK(DigitChars:%TRIM(InpEmpId))
     C                   IF        ChkPos = 0 AND
     C                             %LEN(%TRIM(InpEmpId)) <= 5
     C                   EVAL      NumVal = %DEC(%TRIM(InpEmpId):5:0)
     C/EXEC SQL
     C+   VALUES ('EMP' CONCAT DIGITS(DECIMAL(:NumVal, 5, 0)))
     C+     INTO :NormEmpId
     C/END-EXEC
     C                   EVAL      W_EmpId = '%' + %TRIM(NormEmpId) + '%'
     C                   ELSE
     C                   EVAL      W_EmpId = '%' + %TRIM(InpEmpId) + '%'
     C                   ENDIF
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpEmpName <> *BLANKS
     C                   EVAL      W_EmpName = '%' + %TRIM(InpEmpName) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpEmpDesg <> *BLANKS
     C                   EVAL      W_EmpDesg = '%' + %TRIM(InpEmpDesg) + '%'
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE ADMEMPCUR CURSOR FOR
     C+ SELECT EMPID, EMPNAME, EMPMAIL, EMPSTS, EMPPHN, EMPDESG,
     C+        EMPJOIN, EMPAADHR
     C+   FROM EMPPF
     C+  WHERE EMPID LIKE :W_EmpId
     C+    AND EMPNAME LIKE :W_EmpName
     C+    AND EMPDESG LIKE :W_EmpDesg
     C+  ORDER BY EMPID
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN ADMEMPCUR
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadSfl       TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH ADMEMPCUR INTO
     C+    :H_EMPID, :H_EMPNAME, :H_EMPMAIL, :H_EMPSTS,
     C+    :H_EMPPHN, :H_EMPDESG, :H_EMPJOIN,
     C+    :H_EMPAADHR
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      SflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      SflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      SflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).EmpId = H_EMPID
     C                   EVAL      OutArray(Count).EmpName = H_EMPNAME
     C                   EVAL      OutArray(Count).EmpMail = H_EMPMAIL
     C                   EVAL      OutArray(Count).EmpSts = H_EMPSTS
     C                   EVAL      OutArray(Count).EmpPhn = H_EMPPHN
     C                   EVAL      OutArray(Count).EmpDesg = H_EMPDESG
     C                   EVAL      OutArray(Count).EmpJoin = H_EMPJOIN
     C                   EVAL      OutArray(Count).EmpAadhr = H_EMPAADHR

     C                   GOTO      ReadSfl

     C     SflDone       TAG
     C/EXEC SQL
     C+ CLOSE ADMEMPCUR
     C/END-EXEC

     C                   RETURN    Count
     P GetEmpSflData   E

      *================================================================
      * Get User Subfile Data
      *================================================================
     P GetUsrSflData   B                   EXPORT
     D GetUsrSflData   PI            10I 0
     D  OutArray                           LIKEDS(UsrSflData_t) DIM(9999)
     D  InpUsrId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEmpId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEmpName                   30A   CONST OPTIONS(*NOPASS)
     D  InpUsrRole                   20A   CONST OPTIONS(*NOPASS)

     D H_USRID         S              8A
     D H_EMPID         S              8A
     D H_EMPNAME       S             50A
     D H_USRROLE       S             20A
     D H_USRSTS        S              1A
     D H_USRLGNDT      S               Z
     D H_USRCRTBY      S             20A
     D IndLgnDt        S              5I 0 INZ(0)
     D Count           S             10I 0 INZ(0)
     D W_UsrId         S             12A   VARYING
     D W_EmpId         S             12A   VARYING
     D W_EmpName       S             32A   VARYING
     D W_UsrRole       S             12A   VARYING
     D ChkPos          S             10I 0
     D NumVal          S              5P 0
     D NormEmpId       S              8A
     D DigitChars      C                   '0123456789'

     C                   EVAL      W_UsrId = '%'
     C                   EVAL      W_EmpId = '%'
     C                   EVAL      W_EmpName = '%'
     C                   EVAL      W_UsrRole = '%'
     C                   IF        %PARMS >= 2 AND InpUsrId <> *BLANKS
     C                   EVAL      W_UsrId = '%' + %TRIM(InpUsrId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpEmpId <> *BLANKS
     C                   EVAL      ChkPos = %CHECK(DigitChars:%TRIM(InpEmpId))
     C                   IF        ChkPos = 0 AND
     C                             %LEN(%TRIM(InpEmpId)) <= 5
     C                   EVAL      NumVal = %DEC(%TRIM(InpEmpId):5:0)
     C/EXEC SQL
     C+   VALUES ('EMP' CONCAT DIGITS(DECIMAL(:NumVal, 5, 0)))
     C+     INTO :NormEmpId
     C/END-EXEC
     C                   EVAL      W_EmpId = '%' + %TRIM(NormEmpId) + '%'
     C                   ELSE
     C                   EVAL      W_EmpId = '%' + %TRIM(InpEmpId) + '%'
     C                   ENDIF
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpEmpName <> *BLANKS
     C                   EVAL      W_EmpName = '%' + %TRIM(InpEmpName) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpUsrRole <> *BLANKS
     C                   EVAL      W_UsrRole = '%' + %TRIM(InpUsrRole) + '%'
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE ADMUSRCUR CURSOR FOR
     C+ SELECT U.USRID, U.EMPID, COALESCE(E.EMPNAME, ' '), U.USRROLE, U.USRSTS,
     C+        U.USRLGNDT, U.USRCRTBY
     C+   FROM USERPF U
     C+   LEFT JOIN EMPPF E ON U.EMPID = E.EMPID
     C+  WHERE U.USRID LIKE :W_UsrId
     C+    AND U.EMPID LIKE :W_EmpId
     C+    AND COALESCE(E.EMPNAME, ' ') LIKE :W_EmpName
     C+    AND U.USRROLE LIKE :W_UsrRole
     C+  ORDER BY U.USRID
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN ADMUSRCUR
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadUSfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH ADMUSRCUR INTO
     C+    :H_USRID, :H_EMPID, :H_EMPNAME, :H_USRROLE, :H_USRSTS,
     C+    :H_USRLGNDT :IndLgnDt, :H_USRCRTBY
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      USflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      USflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      USflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).UsrId = H_USRID
     C                   EVAL      OutArray(Count).EmpId = H_EMPID
     C                   EVAL      OutArray(Count).EmpName = H_EMPNAME
     C                   EVAL      OutArray(Count).UsrRole = H_USRROLE
     C                   EVAL      OutArray(Count).UsrSts = H_USRSTS
     C                   IF        IndLgnDt < 0
     C                   EVAL      OutArray(Count).UsrLgnDt = *LOVAL
     C                   ELSE
     C                   EVAL      OutArray(Count).UsrLgnDt = H_USRLGNDT
     C                   ENDIF
     C                   EVAL      OutArray(Count).UsrCrtBy = H_USRCRTBY

     C                   GOTO      ReadUSfl

     C     USflDone      TAG
     C/EXEC SQL
     C+ CLOSE ADMUSRCUR
     C/END-EXEC

     C                   RETURN    Count
     P GetUsrSflData   E

      *================================================================
      * Get Customer Subfile Data
      *================================================================
     P GetCusSflData   B                   EXPORT
     D GetCusSflData   PI            10I 0
     D  OutArray                           LIKEDS(CusSflData_t) DIM(9999)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpCusName                   30A   CONST OPTIONS(*NOPASS)
     D  InpCusDob                    10A   CONST OPTIONS(*NOPASS)
     D  InpCusCity                   20A   CONST OPTIONS(*NOPASS)
     D  InpCusSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpCrtDate                   10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D H_CUSTID        S              8A
     D H_CUSNAME       S             30A
     D H_CUSSTS        S              1A
     D H_CUSPHN        S             10A
     D H_CRTDATE       S               D
     D H_CUSPAN        S             10A
     D H_CUSAADHR      S             12A
     D H_CUSEMAIL      S             50A
     D H_CUSADDR       S            100A
     D H_CUSDOB        S               D
     D H_CUSCITY       S             20A
     D H_CRTBY         S             20A
     D Count           S             10I 0 INZ(0)

     D W_CustId        S             12A   VARYING
     D W_CusName       S             32A   VARYING
     D W_CusDob        S             12A   VARYING
     D W_CusCity       S             22A   VARYING
     D W_CusSts        S              3A   VARYING
     D W_CrtDate       S             12A   VARYING
     D W_FromDt        S               D
     D W_ToDt          S               D

     C                   EVAL      W_CustId = '%'
     C                   EVAL      W_CusName = '%'
     C                   EVAL      W_CusDob = '%'
     C                   EVAL      W_CusCity = '%'
     C                   EVAL      W_CusSts = '%'
     C                   EVAL      W_CrtDate = '%'
     C                   EVAL      W_FromDt = d'0001-01-01'
     C                   EVAL      W_ToDt = d'9999-12-31'

     C                   IF        %PARMS >= 2 AND InpCustId <> *BLANKS
     C                   EVAL      W_CustId = '%' + %TRIM(InpCustId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpCusName <> *BLANKS
     C                   EVAL      W_CusName = '%' + %TRIM(InpCusName) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpCusDob <> *BLANKS
     C                   EVAL      W_CusDob = '%' + %TRIM(InpCusDob) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpCusCity <> *BLANKS
     C                   EVAL      W_CusCity = '%' + %TRIM(InpCusCity) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 6 AND InpCusSts <> *BLANKS
     C                   EVAL      W_CusSts = InpCusSts
     C                   ENDIF
     C                   IF        %PARMS >= 7 AND InpCrtDate <> *BLANKS
     C                   EVAL      W_CrtDate = '%' + %TRIM(InpCrtDate) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 8 AND InpFromDt <> d'0001-01-01'
     C                   EVAL      W_FromDt = InpFromDt
     C                   ENDIF
     C                   IF        %PARMS >= 9 AND InpToDt <> d'0001-01-01'
     C                   EVAL      W_ToDt = InpToDt
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE ADMCUSCUR CURSOR FOR
     C+ SELECT CUSTID, CUSNAME, CUSSTS, CUSPHN, CRTDATE,
     C+        CUSPAN, CUSAADHR, CUSEMAIL, CUSADDR, CUSDOB, CUSCITY, CRTBY
     C+   FROM CUSTPF
     C+  WHERE CUSTID LIKE :W_CustId
     C+    AND CUSNAME LIKE :W_CusName
     C+    AND CHAR(CUSDOB) LIKE :W_CusDob
     C+    AND CUSCITY LIKE :W_CusCity
     C+    AND CUSSTS LIKE :W_CusSts
     C+    AND CHAR(CRTDATE) LIKE :W_CrtDate
     C+    AND CRTDATE >= :W_FromDt
     C+    AND CRTDATE <= :W_ToDt
     C+  ORDER BY CUSTID
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN ADMCUSCUR
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadCSfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH ADMCUSCUR INTO
     C+    :H_CUSTID, :H_CUSNAME, :H_CUSSTS, :H_CUSPHN, :H_CRTDATE,
     C+    :H_CUSPAN, :H_CUSAADHR, :H_CUSEMAIL, :H_CUSADDR, :H_CUSDOB,
     C+    :H_CUSCITY, :H_CRTBY
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      CSflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      CSflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      CSflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).CustId = H_CUSTID
     C                   EVAL      OutArray(Count).CusName = H_CUSNAME
     C                   EVAL      OutArray(Count).CusSts = H_CUSSTS
     C                   EVAL      OutArray(Count).CusPhn = H_CUSPHN
     C                   EVAL      OutArray(Count).CrtDate = H_CRTDATE
     C                   EVAL      OutArray(Count).CusPan = H_CUSPAN
     C                   EVAL      OutArray(Count).CusAadhr = H_CUSAADHR
     C                   EVAL      OutArray(Count).CusEmail = H_CUSEMAIL
     C                   EVAL      OutArray(Count).CusAddr = H_CUSADDR
     C                   EVAL      OutArray(Count).CusDob = H_CUSDOB
     C                   EVAL      OutArray(Count).CusCity = H_CUSCITY
     C                   EVAL      OutArray(Count).CrtBy = H_CRTBY

     C                   GOTO      ReadCSfl

     C     CSflDone      TAG
     C/EXEC SQL
     C+ CLOSE ADMCUSCUR
     C/END-EXEC

     C                   RETURN    Count
     P GetCusSflData   E
      *================================================================
      * Get Account Subfile Data
      *================================================================
     P GetAccSflData   B                   EXPORT
     D GetAccSflData   PI            10I 0
     D  OutArray                           LIKEDS(AccSflData_t) DIM(9999)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpAcctNo                     8A   CONST OPTIONS(*NOPASS)
     D  InpAccTyp                    10A   CONST OPTIONS(*NOPASS)
     D  InpActOpnDt                  10A   CONST OPTIONS(*NOPASS)
     D  InpActSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D Count           S             10I 0 INZ(0)
     C                   EVAL      WA_CustId = '%'
     C                   EVAL      WA_AcctNo = '%'
     C                   EVAL      WA_AccTyp = '%'
     C                   EVAL      WA_ActOpnDt = '%'
     C                   EVAL      WA_ActSts = '%'
     C                   EVAL      WA_FromDt = d'0001-01-01'
     C                   EVAL      WA_ToDt = d'9999-12-31'

     C                   IF        %PARMS >= 2 AND InpCustId <> *BLANKS
     C                   EVAL      WA_CustId = '%' + %TRIM(InpCustId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpAcctNo <> *BLANKS
     C                   EVAL      WA_AcctNo = '%' + %TRIM(InpAcctNo) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpAccTyp <> *BLANKS
     C                   EVAL      WA_AccTyp = '%' + %TRIM(InpAccTyp) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpActOpnDt <> *BLANKS
     C                   EVAL      WA_ActOpnDt = '%' + %TRIM(InpActOpnDt) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 6 AND InpActSts <> *BLANKS
     C                   EVAL      WA_ActSts = InpActSts
     C                   ENDIF
     C                   IF        %PARMS >= 7 AND InpFromDt <> d'0001-01-01'
     C                   EVAL      WA_FromDt = InpFromDt
     C                   ENDIF
     C                   IF        %PARMS >= 8 AND InpToDt <> d'0001-01-01'
     C                   EVAL      WA_ToDt = InpToDt
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE CURACCS CURSOR FOR
     C+ SELECT CUSTID, ACCTNO, ACCTYP, BALANCE, ACTOPNDT,
     C+        ACTSTS, NOMNAME, NOMREL, CRTBY
     C+   FROM ACCPF
     C+  WHERE CUSTID LIKE :WA_CustId
     C+    AND ACCTNO LIKE :WA_AcctNo
     C+    AND ACCTYP LIKE :WA_AccTyp
     C+    AND CHAR(ACTOPNDT) LIKE :WA_ActOpnDt
     C+    AND ACTSTS LIKE :WA_ActSts
     C+    AND ACTOPNDT >= :WA_FromDt
     C+    AND ACTOPNDT <= :WA_ToDt
     C+  ORDER BY CUSTID, ACCTNO
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN CURACCS
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadASfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH CURACCS INTO
     C+    :HA_CUSTID, :HA_ACCTNO, :HA_ACCTYP, :HA_BALANCE, :HA_ACTOPNDT,
     C+    :HA_ACTSTS, :HA_NOMNAME, :HA_NOMREL, :HA_CRTBY
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      ASflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      ASflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      ASflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).CustId = HA_CUSTID
     C                   EVAL      OutArray(Count).AcctNo = HA_ACCTNO
     C                   EVAL      OutArray(Count).AccTyp = HA_ACCTYP
     C                   EVAL      OutArray(Count).Balance = HA_BALANCE
     C                   EVAL      OutArray(Count).ActOpnDt = HA_ACTOPNDT
     C                   EVAL      OutArray(Count).ActSts = HA_ACTSTS
     C                   EVAL      OutArray(Count).NomName = HA_NOMNAME
     C                   EVAL      OutArray(Count).NomRel = HA_NOMREL
     C                   EVAL      OutArray(Count).CrtBy = HA_CRTBY

     C                   GOTO      ReadASfl

     C     ASflDone      TAG
     C/EXEC SQL
     C+ CLOSE CURACCS
     C/END-EXEC

     C                   RETURN    Count
     P GetAccSflData   E

      *================================================================
      * Get Transaction Subfile Data
      *================================================================
     P GetTrnSflData   B                   EXPORT
     D GetTrnSflData   PI            10I 0
     D  OutArray                           LIKEDS(TrnSflData_t) DIM(9999)
     D  InpTrnId                      8A   CONST OPTIONS(*NOPASS)
     D  InpAcctNo                     8A   CONST OPTIONS(*NOPASS)
     D  InpTrnTyp                    10A   CONST OPTIONS(*NOPASS)
     D  InpEmpId                      8A   CONST OPTIONS(*NOPASS)
     D  InpTrnSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpTrnDate                   10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D Count           S             10I 0 INZ(0)
     C                   EVAL      WT_TrnId = '%'
     C                   EVAL      WT_AcctNo = '%'
     C                   EVAL      WT_TrnTyp = '%'
     C                   EVAL      WT_EmpId = '%'
     C                   EVAL      WT_TrnSts = '%'
     C                   EVAL      WT_TrnDate = '%'
     C                   EVAL      WT_FromDt = d'0001-01-01'
     C                   EVAL      WT_ToDt = d'9999-12-31'

     C                   IF        %PARMS >= 2 AND InpTrnId <> *BLANKS
     C                   EVAL      WT_TrnId = '%' + %TRIM(InpTrnId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpAcctNo <> *BLANKS
     C                   EVAL      WT_AcctNo = '%' + %TRIM(InpAcctNo) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpTrnTyp <> *BLANKS
     C                   EVAL      WT_TrnTyp = '%' + %TRIM(InpTrnTyp) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpEmpId <> *BLANKS
     C                   EVAL      WT_EmpId = '%' + %TRIM(InpEmpId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 6 AND InpTrnSts <> *BLANKS
     C                   EVAL      WT_TrnSts = InpTrnSts
     C                   ENDIF
     C                   IF        %PARMS >= 7 AND InpTrnDate <> *BLANKS
     C                   EVAL      WT_TrnDate = '%' + %TRIM(InpTrnDate) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 8 AND InpFromDt <> d'0001-01-01'
     C                   EVAL      WT_FromDt = InpFromDt
     C                   ENDIF
     C                   IF        %PARMS >= 9 AND InpToDt <> d'0001-01-01'
     C                   EVAL      WT_ToDt = InpToDt
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE CURTRNS CURSOR FOR
     C+ SELECT TRNID, ACCTNO, TRNTYP, EMPID, TRNSTS,
     C+        TRNDATE, TRNTIME, TRNAMT, AVLBAL, TRNREF
     C+   FROM TRANPF
     C+  WHERE TRNID LIKE :WT_TrnId
     C+    AND ACCTNO LIKE :WT_AcctNo
     C+    AND TRNTYP LIKE :WT_TrnTyp
     C+    AND EMPID LIKE :WT_EmpId
     C+    AND TRNSTS LIKE :WT_TrnSts
     C+    AND CHAR(TRNDATE) LIKE :WT_TrnDate
     C+    AND TRNDATE >= :WT_FromDt
     C+    AND TRNDATE <= :WT_ToDt
     C+  ORDER BY TRNDATE DESC, TRNTIME DESC
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN CURTRNS
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadTSfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH CURTRNS INTO
     C+    :HT_TRNID, :HT_ACCTNO, :HT_TRNTYP, :HT_EMPID, :HT_TRNSTS,
     C+    :HT_TRNDATE, :HT_TRNTIME, :HT_TRNAMT, :HT_AVLBAL, :HT_TRNREF
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      TSflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      TSflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      TSflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).TrnId = HT_TRNID
     C                   EVAL      OutArray(Count).AcctNo = HT_ACCTNO
     C                   EVAL      OutArray(Count).TrnTyp = HT_TRNTYP
     C                   EVAL      OutArray(Count).EmpId = HT_EMPID
     C                   EVAL      OutArray(Count).TrnSts = HT_TRNSTS
     C                   EVAL      OutArray(Count).TrnDate = HT_TRNDATE
     C                   EVAL      OutArray(Count).TrnTime = HT_TRNTIME
     C                   EVAL      OutArray(Count).TrnAmt = HT_TRNAMT
     C                   EVAL      OutArray(Count).AvlBal = HT_AVLBAL
     C                   EVAL      OutArray(Count).TrnRef = HT_TRNREF

     C                   GOTO      ReadTSfl

     C     TSflDone      TAG
     C/EXEC SQL
     C+ CLOSE CURTRNS
     C/END-EXEC

     C                   RETURN    Count
     P GetTrnSflData   E


      *================================================================
      * Get Next Employee ID
      *================================================================
     P GetNextEmpId    B                   EXPORT
     D GetNextEmpId    PI              N
     D  OutEmpId                      8A
     D NextEmpNo       S              5S 0 INZ(0)
     C                   Z-ADD     1             NextEmpNo
     C/EXEC SQL
     C+ SELECT COALESCE(MAX(
     C+          CASE
     C+             WHEN EMPID LIKE 'EMP%'
     C+             THEN DECIMAL(SUBSTR(EMPID, 4, 5), 5, 0)
     C+             ELSE DECIMAL(EMPID, 5, 0)
     C+          END), 0) + 1
     C+   INTO :NextEmpNo
     C+   FROM EMPPF
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   Z-ADD     1             NextEmpNo
     C                   ENDIF
     C/EXEC SQL
     C+ SELECT 'EMP' CONCAT DIGITS(DECIMAL(:NextEmpNo, 5, 0))
     C+   INTO :OutEmpId
     C+   FROM SYSIBM.SYSDUMMY1
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   EVAL      OutEmpId = 'EMP00001'
     C                   ENDIF
     C                   RETURN    *ON
     P GetNextEmpId    E

      *================================================================
      * Get Next User ID
      *================================================================
     P GetNextUsrId    B                   EXPORT
     D GetNextUsrId    PI              N
     D  OutUsrId                      8A
     D NextUsrNo       S              5S 0 INZ(0)
     C                   Z-ADD     1             NextUsrNo
     C/EXEC SQL
     C+ SELECT COALESCE(MAX(
     C+          CASE
     C+             WHEN USRID LIKE 'USR%'
     C+             THEN DECIMAL(SUBSTR(USRID, 4, 5), 5, 0)
     C+             ELSE DECIMAL(USRID, 5, 0)
     C+          END), 0) + 1
     C+   INTO :NextUsrNo
     C+   FROM USERPF
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   Z-ADD     1             NextUsrNo
     C                   ENDIF
     C/EXEC SQL
     C+ SELECT 'USR' CONCAT DIGITS(DECIMAL(:NextUsrNo, 5, 0))
     C+   INTO :OutUsrId
     C+   FROM SYSIBM.SYSDUMMY1
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   EVAL      OutUsrId = 'USR00001'
     C                   ENDIF
     C                   RETURN    *ON
     P GetNextUsrId    E

      *================================================================
      * Insert Employee
      *================================================================
     P InsertEmp       B                   EXPORT
     D InsertEmp       PI              N
     D  InEmpId                       8A   CONST
     D  InEmpName                    50A   CONST
     D  InEmpMail                    50A   CONST
     D  InEmpPhn                     10A   CONST
     D  InEmpDesg                    50A   CONST
     D  InEmpJoin                      D   CONST
     D  InEmpSts                      1A   CONST
     D  InEmpAddr                   100A   CONST
     D  InEmpAadhr                   12A   CONST
     C/EXEC SQL
     C+ INSERT INTO EMPPF
     C+        (EMPID, EMPNAME, EMPMAIL, EMPPHN, EMPDESG,
     C+         EMPJOIN, EMPSTS, EMPADDR, EMPAADHR)
     C+ VALUES (:InEmpId, :InEmpName, :InEmpMail, :InEmpPhn, :InEmpDesg,
     C+         :InEmpJoin, :InEmpSts, :InEmpAddr, :InEmpAadhr)
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P InsertEmp       E

      *================================================================
      * Update Employee
      *================================================================
     P UpdateEmp       B                   EXPORT
     D UpdateEmp       PI              N
     D  InEmpId                       8A   CONST
     D  InEmpName                    50A   CONST
     D  InEmpMail                    50A   CONST
     D  InEmpPhn                     10A   CONST
     D  InEmpDesg                    50A   CONST
     D  InEmpJoin                      D   CONST
     D  InEmpSts                      1A   CONST
     D  InEmpAddr                   100A   CONST
     D  InEmpAadhr                   12A   CONST
     C/EXEC SQL
     C+ UPDATE EMPPF
     C+    SET EMPNAME  = :InEmpName,
     C+        EMPPHN   = :InEmpPhn,
     C+        EMPMAIL  = :InEmpMail,
     C+        EMPDESG  = :InEmpDesg,
     C+        EMPJOIN  = :InEmpJoin,
     C+        EMPSTS   = :InEmpSts,
     C+        EMPAADHR = :InEmpAadhr,
     C+        EMPADDR  = :InEmpAddr
     C+  WHERE EMPID    = :InEmpId
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C/EXEC SQL
     C+ UPDATE USERPF SET USRSTS = :InEmpSts WHERE EMPID = :InEmpId
     C/END-EXEC
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P UpdateEmp       E

      *================================================================
      * Get Employee Details
      *================================================================
     P GetEmpDetails   B                   EXPORT
     D GetEmpDetails   PI              N
     D  InEmpId                       8A   CONST
     D  OutEmpName                   50A
     D  OutEmpMail                   50A
     D  OutEmpPhn                    10A
     D  OutEmpDesg                   50A
     D  OutEmpJoin                     D
     D  OutEmpSts                     1A
     D  OutEmpAddr                  100A
     D  OutEmpAadhr                  12A
     C/EXEC SQL
     C+ SELECT EMPNAME, EMPPHN, EMPMAIL, EMPDESG,
     C+        EMPJOIN, EMPSTS, EMPAADHR, EMPADDR
     C+   INTO :OutEmpName, :OutEmpPhn, :OutEmpMail, :OutEmpDesg,
     C+        :OutEmpJoin, :OutEmpSts, :OutEmpAadhr, :OutEmpAddr
     C+   FROM EMPPF
     C+  WHERE EMPID = :InEmpId
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P GetEmpDetails   E

      *================================================================
      * Inactive Employee
      *================================================================
     P InactiveEmp     B                   EXPORT
     D InactiveEmp     PI              N
     D  InEmpId                       8A   CONST
     C/EXEC SQL
     C+ UPDATE EMPPF SET EMPSTS = 'I' WHERE EMPID = :InEmpId
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C/EXEC SQL
     C+ UPDATE USERPF SET USRSTS = 'I' WHERE EMPID = :InEmpId
     C/END-EXEC
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P InactiveEmp     E

      *================================================================
      * Insert User
      *================================================================
     P InsertUsr       B                   EXPORT
     D InsertUsr       PI              N
     D  InUsrId                       8A   CONST
     D  InEmpId                       8A   CONST
     D  InUsrRole                    20A   CONST
     D  InUsrPwd                     20A   CONST
     D  InUsrSts                      1A   CONST
     D  InUsrCrtBy                   20A   CONST
     C/EXEC SQL
     C+ INSERT INTO USERPF
     C+        (USRID, EMPID, USRROLE, USRPWD, USRSTS, USRCRTBY, USRCRTDT,
     C+         USRLGNDT, USRLGNTM)
     C+ VALUES (:InUsrId, :InEmpId, :InUsrRole, :InUsrPwd,
     C+         :InUsrSts, :InUsrCrtBy, CURRENT_DATE,
     C+         '0001-01-01', '00.00.00')
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C/EXEC SQL
     C+ UPDATE EMPPF
     C+    SET EMPSTS  = :InUsrSts,
     C+        EMPDESG = CASE
     C+                    WHEN TRIM(:InUsrRole)
     C+                    IN ('ADMIN', 'BANK OFFICER', 'CASHIER')
     C+                    THEN :InUsrRole
     C+                    ELSE EMPDESG
     C+                  END
     C+  WHERE EMPID   = :InEmpId
     C/END-EXEC
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P InsertUsr       E

      *================================================================
      * Update User
      *================================================================
     P UpdateUsr       B                   EXPORT
     D UpdateUsr       PI              N
     D  InUsrId                       8A   CONST
     D  InEmpId                       8A   CONST
     D  InUsrRole                    20A   CONST
     D  InUsrPwd                     20A   CONST
     D  InUsrSts                      1A   CONST
     C/EXEC SQL
     C+ UPDATE USERPF
     C+    SET EMPID    = :InEmpId,
     C+        USRROLE  = :InUsrRole,
     C+        USRPWD   = :InUsrPwd,
     C+        USRSTS   = :InUsrSts
     C+  WHERE USRID    = :InUsrId
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C/EXEC SQL
     C+ UPDATE EMPPF
     C+    SET EMPSTS  = :InUsrSts,
     C+        EMPDESG = CASE
     C+                    WHEN TRIM(:InUsrRole)
     C+                    IN ('ADMIN', 'BANK OFFICER', 'CASHIER')
     C+                    THEN :InUsrRole
     C+                    ELSE EMPDESG
     C+                  END
     C+  WHERE EMPID   = :InEmpId
     C/END-EXEC

     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P UpdateUsr       E

      *================================================================
      * Get User Details
      *================================================================
     P GetUsrDetails   B                   EXPORT
     D GetUsrDetails   PI              N
     D  InUsrId                       8A   CONST
     D  OutEmpId                      8A
     D  OutUsrRole                   20A
     D  OutUsrPwd                    20A
     D  OutUsrSts                     1A
     D  OutCrtDt                       D   OPTIONS(*NOPASS)
     D  OutLgnDt                       D   OPTIONS(*NOPASS)
     D  OutLgnTm                       T   OPTIONS(*NOPASS)

     D L_CrtDt         S               D
     D L_LgnDt         S               D
     D L_LgnTm         S               T

     C                   EVAL      L_CrtDt = d'0001-01-01'
     C                   EVAL      L_LgnDt = d'0001-01-01'
     C                   EVAL      L_LgnTm = t'00.00.00'

     C/EXEC SQL
     C+ SELECT EMPID, USRROLE, USRPWD, USRSTS,
     C+        COALESCE(USRCRTDT, '0001-01-01'),
     C+        COALESCE(USRLGNDT, '0001-01-01'),
     C+        COALESCE(USRLGNTM, '00.00.00')
     C+   INTO :OutEmpId, :OutUsrRole, :OutUsrPwd, :OutUsrSts,
     C+        :L_CrtDt, :L_LgnDt, :L_LgnTm
     C+   FROM USERPF
     C+  WHERE USRID = :InUsrId
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C                   IF        %PARMS >= 6
     C                   EVAL      OutCrtDt = L_CrtDt
     C                   ENDIF
     C                   IF        %PARMS >= 7
     C                   EVAL      OutLgnDt = L_LgnDt
     C                   ENDIF
     C                   IF        %PARMS >= 8
     C                   EVAL      OutLgnTm = L_LgnTm
     C                   ENDIF
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P GetUsrDetails   E

      *================================================================
      * Inactive User
      *================================================================
     P InactiveUsr     B                   EXPORT
     D InactiveUsr     PI              N
     D  InUsrId                       8A   CONST
     C/EXEC SQL
     C+ UPDATE USERPF SET USRSTS = 'I' WHERE USRID = :InUsrId
     C/END-EXEC
     C                   IF        SQLCODE = 0
     C/EXEC SQL
     C+ UPDATE EMPPF SET EMPSTS = 'I'
     C+  WHERE EMPID = (SELECT EMPID FROM USERPF WHERE USRID = :InUsrId)
     C/END-EXEC
     C                   RETURN    *ON
     C                   ELSE
     C                   RETURN    *OFF
     C                   ENDIF
     P InactiveUsr     E

      *================================================================
      * Get Loan Subfile Data
      *================================================================
     P GetLoanSflData  B                   EXPORT
     D GetLoanSflData  PI            10I 0
     D  OutArray                           LIKEDS(LoanSflData_t) DIM(9999)
     D  InpLoanId                     8A   CONST OPTIONS(*NOPASS)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpLoanTyp                   10A   CONST OPTIONS(*NOPASS)
     D  InpTenure                     3A   CONST OPTIONS(*NOPASS)
     D  InpLoanSts                    1A   CONST OPTIONS(*NOPASS)
     D  InpApplDt                    10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D Count           S             10I 0 INZ(0)
     D HL_LOANID       S              8A
     D HL_CUSTID       S              8A
     D HL_LOANTYP      S             10A
     D HL_TENURE       S              3A
     D HL_LOANSTS      S              1A
     D HL_APPLDT       S               D
     D HL_LOANAMT      S             10P 2
     D HL_INTREST      S              5P 2
     D HL_EMIAMT       S             10P 2
     D HL_EMIPAID      S              3P 0
     D HL_OUTAMT       S             10P 2
     D WL_LoanId       S             12A   VARYING
     D WL_CustId       S             12A   VARYING
     D WL_LoanTyp      S             14A   VARYING
     D WL_Tenure       S              5A   VARYING
     D WL_LoanSts      S              3A   VARYING
     D WL_ApplDt       S             12A   VARYING
     D WL_FromDt       S               D
     D WL_ToDt         S               D
     C                   EVAL      WL_LoanId = '%'
     C                   EVAL      WL_CustId = '%'
     C                   EVAL      WL_LoanTyp = '%'
     C                   EVAL      WL_Tenure = '%'
     C                   EVAL      WL_LoanSts = '%'
     C                   EVAL      WL_ApplDt = '%'
     C                   EVAL      WL_FromDt = d'0001-01-01'
     C                   EVAL      WL_ToDt = d'9999-12-31'

     C                   IF        %PARMS >= 2 AND InpLoanId <> *BLANKS
     C                   EVAL      WL_LoanId = '%' + %TRIM(InpLoanId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpCustId <> *BLANKS
     C                   EVAL      WL_CustId = '%' + %TRIM(InpCustId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpLoanTyp <> *BLANKS
     C                   EVAL      WL_LoanTyp = '%' + %TRIM(InpLoanTyp) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpTenure <> *BLANKS
     C                   EVAL      WL_Tenure = '%' + %TRIM(InpTenure) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 6 AND InpLoanSts <> *BLANKS
     C                   EVAL      WL_LoanSts = InpLoanSts
     C                   ENDIF
     C                   IF        %PARMS >= 7 AND InpApplDt <> *BLANKS
     C                   EVAL      WL_ApplDt = '%' + %TRIM(InpApplDt) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 8 AND InpFromDt <> d'0001-01-01'
     C                   EVAL      WL_FromDt = InpFromDt
     C                   ENDIF
     C                   IF        %PARMS >= 9 AND InpToDt <> d'0001-01-01'
     C                   EVAL      WL_ToDt = InpToDt
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE CURLOAN CURSOR FOR
     C+ SELECT LOANID, CUSTID, LOANTYP, TENURE, LOANSTS,
     C+        APPLDT, LOANAMT, INTREST, EMIAMT, EMIPAID, OUTAMT
     C+   FROM LOANPF
     C+  WHERE LOANID LIKE :WL_LoanId
     C+    AND CUSTID LIKE :WL_CustId
     C+    AND LOANTYP LIKE :WL_LoanTyp
     C+    AND CHAR(TENURE) LIKE :WL_Tenure
     C+    AND LOANSTS LIKE :WL_LoanSts
     C+    AND CHAR(APPLDT) LIKE :WL_ApplDt
     C+    AND APPLDT >= :WL_FromDt
     C+    AND APPLDT <= :WL_ToDt
     C+  ORDER BY LOANID
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN CURLOAN
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadLSfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH CURLOAN INTO
     C+    :HL_LOANID, :HL_CUSTID, :HL_LOANTYP, :HL_TENURE, :HL_LOANSTS,
     C+    :HL_APPLDT, :HL_LOANAMT, :HL_INTREST, :HL_EMIAMT,
     C+    :HL_EMIPAID, :HL_OUTAMT
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      LSflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      LSflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      LSflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).LoanId = HL_LOANID
     C                   EVAL      OutArray(Count).CustId = HL_CUSTID
     C                   EVAL      OutArray(Count).LoanTyp = HL_LOANTYP
     C                   EVAL      OutArray(Count).Tenure = HL_TENURE
     C                   EVAL      OutArray(Count).LoanSts = HL_LOANSTS
     C                   EVAL      OutArray(Count).ApplDt = HL_APPLDT
     C                   EVAL      OutArray(Count).LoanAmt = HL_LOANAMT
     C                   EVAL      OutArray(Count).Intrest = HL_INTREST
     C                   EVAL      OutArray(Count).EmiAmt = HL_EMIAMT
     C                   EVAL      OutArray(Count).EmiPaid = HL_EMIPAID
     C                   EVAL      OutArray(Count).OutAmt = HL_OUTAMT

     C                   GOTO      ReadLSfl

     C     LSflDone      TAG
     C/EXEC SQL
     C+ CLOSE CURLOAN
     C/END-EXEC

     C                   RETURN    Count
     P GetLoanSflData  E

      *================================================================
      * Get Audit Subfile Data
      *================================================================
     P GetAuditSflDat  B                   EXPORT
     D GetAuditSflDat  PI            10I 0
     D  OutArray                           LIKEDS(AuditSflData_t) DIM(9999)
     D  InpAudId                      8A   CONST OPTIONS(*NOPASS)
     D  InpUsrId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEntKey                     8A   CONST OPTIONS(*NOPASS)
     D  InpAction                    10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D Count           S             10I 0 INZ(0)
     D HU_AUDID        S              8A
     D HU_USRID        S              8A
     D HU_ENTKEY       S              8A
     D HU_ACTION       S             10A
     D HU_OLDVAL       S             25A
     D HU_NEWVAL       S             25A
     D HU_RESULT       S              1A
     D HU_AUDDATE      S               D
     D HU_AUDTIME      S               T
     D WU_AudId        S             12A   VARYING
     D WU_UsrId        S             12A   VARYING
     D WU_EntKey       S             12A   VARYING
     D WU_Action       S             14A   VARYING
     D WU_AudTime      S             12A   VARYING
     D WU_FromDt       S               D
     D WU_ToDt         S               D
     C                   EVAL      WU_AudId = '%'
     C                   EVAL      WU_UsrId = '%'
     C                   EVAL      WU_EntKey = '%'
     C                   EVAL      WU_Action = '%'
     C                   EVAL      WU_AudTime = '%'
     C                   EVAL      WU_FromDt = d'0001-01-01'
     C                   EVAL      WU_ToDt = d'9999-12-31'

     C                   IF        %PARMS >= 2 AND InpAudId <> *BLANKS
     C                   EVAL      WU_AudId = '%' + %TRIM(InpAudId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpUsrId <> *BLANKS
     C                   EVAL      WU_UsrId = '%' + %TRIM(InpUsrId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpEntKey <> *BLANKS
     C                   EVAL      WU_EntKey = '%' + %TRIM(InpEntKey) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpAction <> *BLANKS
     C                   EVAL      WU_Action = '%' + %TRIM(InpAction) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 6 AND InpFromDt <> d'0001-01-01'
     C                   EVAL      WU_FromDt = InpFromDt
     C                   ENDIF
     C                   IF        %PARMS >= 7 AND InpToDt <> d'0001-01-01'
     C                   EVAL      WU_ToDt = InpToDt
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE CURAUDT CURSOR FOR
     C+ SELECT AUDID, USRID, ENTKEY, ACTION, OLDVAL, NEWVAL,
     C+        RESULT, AUDDATE, AUDTIME
     C+   FROM AUDITPF
     C+  WHERE AUDID LIKE :WU_AudId
     C+    AND USRID LIKE :WU_UsrId
     C+    AND ENTKEY LIKE :WU_EntKey
     C+    AND ACTION LIKE :WU_Action
     C+    AND CHAR(AUDTIME) LIKE :WU_AudTime
     C+    AND AUDDATE >= :WU_FromDt
     C+    AND AUDDATE <= :WU_ToDt
     C+  ORDER BY AUDDATE DESC, AUDTIME DESC
     C+  FOR READ ONLY
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN CURAUDT
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadUSfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH CURAUDT INTO
     C+    :HU_AUDID, :HU_USRID, :HU_ENTKEY, :HU_ACTION,
     C+    :HU_OLDVAL, :HU_NEWVAL, :HU_RESULT,
     C+    :HU_AUDDATE, :HU_AUDTIME
     C/END-EXEC

     C     SQLCODE       IFEQ      100
     C                   SUB       1             Count
     C                   GOTO      USflDone
     C                   ENDIF
     C                   IF        SQLCODE <> 0
     C                   SUB       1             Count
     C                   GOTO      USflDone
     C                   ENDIF
     C                   IF        Count >= 9999
     C                   GOTO      USflDone
     C                   ENDIF

     C                   EVAL      OutArray(Count).AudId = HU_AUDID
     C                   EVAL      OutArray(Count).UsrId = HU_USRID
     C                   EVAL      OutArray(Count).EntKey = HU_ENTKEY
     C                   EVAL      OutArray(Count).Action = HU_ACTION
     C                   EVAL      OutArray(Count).OldVal = HU_OLDVAL
     C                   EVAL      OutArray(Count).NewVal = HU_NEWVAL
     C                   EVAL      OutArray(Count).Result = HU_RESULT
     C                   EVAL      OutArray(Count).AudDate = HU_AUDDATE
     C                   EVAL      OutArray(Count).AudTime = HU_AUDTIME

     C                   GOTO      ReadUSfl

     C     USflDone      TAG
     C/EXEC SQL
     C+ CLOSE CURAUDT
     C/END-EXEC

     C                   RETURN    Count
     P GetAuditSflDat  E




