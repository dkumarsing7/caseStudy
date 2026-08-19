      *=========================================================
      * Program: ADMINSRV
      * Description: Admin Service Program
      *=========================================================
     H NOMAIN OPTION(*SRCSTMT:*NODEBUGIO)

      /COPY TRY2,PRCADM

      *====================================================
      * Get Admin Header
      *====================================================
     P GetAdminHeader  B                   EXPORT
     D GetAdminHeader  PI
     D  InUserId                      8A   CONST
     D  OutUserName                  20A
     D  OutEmpId                      8A

     D DbUserName      S             50A   VARYING
     D DbEmpId         S             50A   VARYING

     C/EXEC SQL
     C+ SET OPTION COMMIT = *NONE, DATFMT = *ISO, TIMFMT = *ISO
     C/END-EXEC

     C                   CLEAR                   OutUserName
     C                   CLEAR                   OutEmpId

     C/EXEC SQL
     C+ SELECT B.EMPNAME, A.EMPID
     C+ INTO :DbUserName, :DbEmpId
     C+ FROM deepsing31.USERPF A
     C+ JOIN deepsing31.EMPPF B
     C+   ON A.EMPID = B.EMPID
     C+ WHERE A.USRID = :InUserId
     C/END-EXEC

     C                   IF        SQLCODE = 0
     C                   EVAL      OutUserName = %SUBST(DbUserName:1:20)
     C                   EVAL      OutEmpId = DbEmpId
     C                   ELSE
     C                   EVAL      OutUserName = 'Unknown User'
     C                   EVAL      OutEmpId = *BLANKS
     C                   ENDIF
     P GetAdminHeader  E

      *====================================================
      * Get Date and Time
      *====================================================
     P GetDateTime     B                   EXPORT
     D GetDateTime     PI
     D  OutDate                       8A
     D  OutTime                       8A

     D SysDate         S               D   DATFMT(*ISO)
     D SysTime         S               T   TIMFMT(*HMS)
     D SysTS           S               Z

     C                   EVAL      SysTS = %TIMESTAMP() +
     C                             %HOURS(3) + %MINUTES(30)
     C                   EVAL      SysDate = %DATE(SysTS)
     C                   EVAL      SysTime = %TIME(SysTS)

     C                   EVAL      OutDate = %CHAR(SysDate : *DMY)
     C                   EVAL      OutTime = %CHAR(SysTime : *HMS)
     P GetDateTime     E

      *================================================================
      * Get Audit Subfile Data
      *================================================================
     P GetAudSflData   B                   EXPORT
     D GetAudSflData   PI            10I 0
     D  OutArray                           LIKEDS(AudSflData_t) DIM(9999)
     D  InpUsrId                      8A   CONST OPTIONS(*NOPASS)
     D  InpFrDate                      D   CONST OPTIONS(*NOPASS)
     D  InpToDate                      D   CONST OPTIONS(*NOPASS)
     D  InpResult                     1A   CONST OPTIONS(*NOPASS)
     D  InpEntKey                     8A   CONST OPTIONS(*NOPASS)
     D  InpAct                       10A   CONST OPTIONS(*NOPASS)
     D  InpAudId                      8A   CONST OPTIONS(*NOPASS)

     D H_AUDID         S              8A
     D H_USRID         S              8A
     D H_ACTION        S             10A
     D H_ENTKEY        S             20A
     D H_OLDVAL        S            100A
     D H_NEWVAL        S            100A
     D H_RESULT        S              1A
     D H_AUDDATE       S               D
     D H_AUDTIME       S               T
     D Count           S             10I 0 INZ(0)

     D W_UsrId         S             10A   VARYING
     D W_FrDate        S               D
     D W_ToDate        S               D
     D W_Result        S             10A   VARYING
     D W_EntKey        S             10A   VARYING
     D W_Act           S             12A   VARYING
     D W_AudId         S             10A   VARYING

     C/EXEC SQL
     C+ DECLARE C1 CURSOR FOR
     C+ SELECT *
     C+ FROM deepsing31.AUDITPF A
     C+ WHERE USRID LIKE :W_UsrId
     C+   AND AUDDATE >= :W_FrDate
     C+   AND AUDDATE <= :W_ToDate
     C+   AND RESULT LIKE :W_Result
     C+   AND ENTKEY LIKE :W_EntKey
     C+   AND A.ACTION LIKE :W_Act
     C+   AND AUDID LIKE :W_AudId
     C+ ORDER BY AUDID DESC
     C/END-EXEC

     C                   EVAL      Count = 0
     C                   EVAL      W_UsrId = '%'
     C                   EVAL      W_FrDate = d'0001-01-01'
     C                   EVAL      W_ToDate = d'9999-12-31'
     C                   EVAL      W_Result = '%'
     C                   EVAL      W_EntKey = '%'
     C                   EVAL      W_Act = '%'
     C                   EVAL      W_AudId = '%'

     C                   IF        %PARMS >= 2 AND InpUsrId <> *BLANKS
     C                   EVAL      W_UsrId = '%' + %TRIM(InpUsrId) + '%'
     C                   ENDIF

     C                   IF        %PARMS >= 3 AND InpFrDate <> d'0001-01-01'
     C                   EVAL      W_FrDate = InpFrDate
     C                   ENDIF

     C                   IF        %PARMS >= 4 AND InpToDate <> d'0001-01-01'
     C                   EVAL      W_ToDate = InpToDate
     C                   ENDIF
     C
     C                   IF        %PARMS >= 5 AND InpResult <> *BLANKS
     C                   EVAL      W_Result = InpResult
     C                   ENDIF

     C                   IF        %PARMS >= 6 AND InpEntKey <> *BLANKS
     C                   EVAL      W_EntKey = '%' + %TRIM(InpEntKey) + '%'
     C                   ENDIF

     C                   IF        %PARMS >= 7 AND InpAct <> *BLANKS
     C                   EVAL      W_Act = '%' + %TRIM(InpAct) + '%'
     C                   ENDIF

     C                   IF        %PARMS >= 8 AND InpAudId <> *BLANKS
     C                   EVAL      W_AudId = '%' + %TRIM(InpAudId) + '%'
     C                   ENDIF

      * Cursor C1 is declared above

     C/EXEC SQL
     C+ OPEN C1
     C/END-EXEC

     C                   DOU       SQLCODE <> 0 OR Count >= 9999
     C/EXEC SQL
     C+ FETCH C1 INTO :H_AUDID, :H_USRID, :H_ACTION, :H_ENTKEY,
     C+               :H_OLDVAL, :H_NEWVAL, :H_RESULT, :H_AUDDATE, :H_AUDTIME
     C/END-EXEC

     C                   IF        SQLCODE = 0
     C                   EVAL      Count = Count + 1
     C                   EVAL      OutArray(Count).AudId = H_AUDID
     C                   EVAL      OutArray(Count).UsrId = H_USRID
     C                   EVAL      OutArray(Count).Action = H_ACTION
     C                   EVAL      OutArray(Count).EntKey = H_ENTKEY
     C                   EVAL      OutArray(Count).OldVal = H_OLDVAL
     C                   EVAL      OutArray(Count).NewVal = H_NEWVAL
     C                   EVAL      OutArray(Count).Result = H_RESULT
     C                   EVAL      OutArray(Count).AudDate = H_AUDDATE
     C                   EVAL      OutArray(Count).AudTime = H_AUDTIME
     C                   ENDIF
     C                   ENDDO

     C/EXEC SQL
     C+ CLOSE C1
     C/END-EXEC

     C                   RETURN    Count
     P GetAudSflData   E

      *================================================================
      * Get Next Audit ID
      *================================================================
     P GetNextAudId    B
     D GetNextAudId    PI
     D  OutAudId                      8A
     D NextAudNo       S              5S 0 INZ(0)
     C                   Z-ADD     1             NextAudNo
     C/EXEC SQL
     C+ SELECT COALESCE(MAX(
     C+          CASE
     C+             WHEN AUDID LIKE 'AUD%'
     C+             THEN DECIMAL(SUBSTR(AUDID, 4, 5), 5, 0)
     C+             ELSE DECIMAL(AUDID, 5, 0)
     C+          END), 0) + 1
     C+   INTO :NextAudNo
     C+   FROM deepsing31.AUDITPF
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   Z-ADD     1             NextAudNo
     C                   ENDIF
     C/EXEC SQL
     C+ SELECT 'AUD' CONCAT DIGITS(DECIMAL(:NextAudNo, 5, 0))
     C+   INTO :OutAudId
     C+   FROM SYSIBM.SYSDUMMY1
     C/END-EXEC
     C                   IF        SQLCODE <> 0
     C                   EVAL      OutAudId = 'AUD00001'
     C                   ENDIF
     P GetNextAudId    E

      *================================================================
      * Write Audit Record
      *================================================================
     P WriteAudit      B                   EXPORT
     D WriteAudit      PI
     D  InUsrId                       8A   CONST
     D  InAction                     10A   CONST
     D  InEntKey                      8A   CONST
     D  InOldVal                     25A   CONST
     D  InNewVal                     25A   CONST
     D  InResult                      1A   CONST

     D W_AudId2        S              8A
     D W_SysTS         S               Z
     D W_AudDate       S               D
     D W_AudTime       S               T

     C                   CALLP     GetNextAudId(W_AudId2)

     C                   EVAL      W_SysTS = %TIMESTAMP() +
     C                             %HOURS(3) + %MINUTES(30)
     C                   EVAL      W_AudDate = %DATE(W_SysTS)
     C                   EVAL      W_AudTime = %TIME(W_SysTS)

     C/EXEC SQL
     C+ INSERT INTO deepsing31.AUDITPF
     C+   (AUDID, USRID, ACTION, ENTKEY, OLDVAL, NEWVAL,
     C+    RESULT, AUDDATE, AUDTIME)
     C+ VALUES
     C+   (:W_AudId2, :InUsrId, :InAction, :InEntKey,
     C+    :InOldVal, :InNewVal, :InResult,
     C+    :W_AudDate, :W_AudTime)
     C/END-EXEC

     P WriteAudit      E




