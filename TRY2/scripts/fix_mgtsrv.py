import sys
import re

file_path = 'd:/CASE STUDY/TRY2/MGTSRV.SQLRPGLE'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

getaccsfl = """
        *================================================================
        * Get Account Subfile Data
        *================================================================
     P GetAccSflData   B                   EXPORT
     D GetAccSflData   PI            10I 0
     D  OutArray                           LIKEDS(AccSflData_t) DIM(9999)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpAcctNo                     7A   CONST OPTIONS(*NOPASS)
     D  InpAccTyp                    10A   CONST OPTIONS(*NOPASS)
     D  InpActOpnDt                   10A   CONST OPTIONS(*NOPASS)
     D  InpActSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D H_CUSTID        S              8A
     D H_ACCTNO        S              7A
     D H_ACCTYP        S             10A
     D H_BALANCE       S             10P 2
     D H_ACTOPNDT      S               D
     D H_ACTSTS        S              1A
     D H_NOMNAME       S             25A
     D H_NOMREL        S             10A
     D H_CRTBY         S             20A
     D Count           S             10I 0 INZ(0)

     D W_CustId        S             12A   VARYING
     D W_AcctNo        S             11A   VARYING
     D W_AccTyp        S             14A   VARYING
     D W_ActOpnDt      S             12A   VARYING
     D W_ActSts        S              3A   VARYING
     D W_FromDt        S               D
     D W_ToDt          S               D

     C                   EVAL      W_CustId = '%'
     C                   EVAL      W_AcctNo = '%'
     C                   EVAL      W_AccTyp = '%'
     C                   EVAL      W_ActOpnDt = '%'
     C                   EVAL      W_ActSts = '%'
     C                   EVAL      W_FromDt = d'0001-01-01'
     C                   EVAL      W_ToDt = d'9999-12-31'

     C                   IF        %PARMS >= 2 AND InpCustId <> *BLANKS
     C                   EVAL      W_CustId = '%' + %TRIM(InpCustId) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 3 AND InpAcctNo <> *BLANKS
     C                   EVAL      W_AcctNo = '%' + %TRIM(InpAcctNo) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 4 AND InpAccTyp <> *BLANKS
     C                   EVAL      W_AccTyp = '%' + %TRIM(InpAccTyp) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 5 AND InpActOpnDt <> *BLANKS
     C                   EVAL      W_ActOpnDt = '%' + %TRIM(InpActOpnDt) + '%'
     C                   ENDIF
     C                   IF        %PARMS >= 6 AND InpActSts <> *BLANKS
     C                   EVAL      W_ActSts = InpActSts
     C                   ENDIF
     C                   IF        %PARMS >= 7 AND InpFromDt <> d'0001-01-01'
     C                   EVAL      W_FromDt = InpFromDt
     C                   ENDIF
     C                   IF        %PARMS >= 8 AND InpToDt <> d'0001-01-01'
     C                   EVAL      W_ToDt = InpToDt
     C                   ENDIF

     C/EXEC SQL
     C+ DECLARE ADMACCUR CURSOR FOR
     C+ SELECT CUSTID, ACCTNO, ACCTYP, BALANCE, ACTOPNDT,
     C+        ACTSTS, NOMNAME, NOMREL, CRTBY
     C+   FROM ACCPF
     C+  WHERE CUSTID LIKE :W_CustId
     C+    AND ACCTNO LIKE :W_AcctNo
     C+    AND ACCTYP LIKE :W_AccTyp
     C+    AND CHAR(ACTOPNDT) LIKE :W_ActOpnDt
     C+    AND ACTSTS LIKE :W_ActSts
     C+    AND ACTOPNDT >= :W_FromDt
     C+    AND ACTOPNDT <= :W_ToDt
     C+  ORDER BY CUSTID, ACCTNO
     C/END-EXEC

     C/EXEC SQL
     C+ OPEN ADMACCUR
     C/END-EXEC

     C                   IF        SQLCODE <> 0
     C                   RETURN    0
     C                   ENDIF

     C     ReadASfl      TAG
     C                   ADD       1             Count
     C/EXEC SQL
     C+ FETCH ADMACCUR INTO
     C+    :H_CUSTID, :H_ACCTNO, :H_ACCTYP, :H_BALANCE, :H_ACTOPNDT,
     C+    :H_ACTSTS, :H_NOMNAME, :H_NOMREL, :H_CRTBY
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

     C                   EVAL      OutArray(Count).CustId = H_CUSTID
     C                   EVAL      OutArray(Count).AcctNo = H_ACCTNO
     C                   EVAL      OutArray(Count).AccTyp = H_ACCTYP
     C                   EVAL      OutArray(Count).Balance = H_BALANCE
     C                   EVAL      OutArray(Count).ActOpnDt = H_ACTOPNDT
     C                   EVAL      OutArray(Count).ActSts = H_ACTSTS
     C                   EVAL      OutArray(Count).NomName = H_NOMNAME
     C                   EVAL      OutArray(Count).NomRel = H_NOMREL
     C                   EVAL      OutArray(Count).CrtBy = H_CRTBY

     C                   GOTO      ReadASfl

     C     ASflDone      TAG
     C/EXEC SQL
     C+ CLOSE ADMACCUR
     C/END-EXEC

     C                   RETURN    Count
     P GetAccSflData   E

"""

pattern_nextemp = r"(\s+\*\================================================================\r?\n\s+\*\ Get Next Employee ID)"
content = re.sub(pattern_nextemp, getaccsfl + r"\1", content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated MGTSRV.SQLRPGLE successfully.")
