**FREE
//================================================================
// Program     : BOFSRV
// Description : Bank Officer Service Program
// Service     : BOFSRV (*SRVPGM)
// Binding     : BNDDIR1
//================================================================
Ctl-Opt Nomain Option(*SrcStmt:*NoDebugIO);

/COPY TRY2,PRCBOF

Exec Sql Set Option Commit = *None, DatFmt = *ISO, TimFmt = *ISO;

//================================================================
// BofGetCustDetail
// Fetch a single customer record into BofCusDetail_t DS
// Returns *On if found, *Off if not found or SQL error
//================================================================
Dcl-Proc BofGetCustDetail Export;
   Dcl-Pi *N Ind;
      InCustId  Char(8)               Const;
      OutDetail Likeds(BofCusDetail_t);
   End-Pi;

   Clear OutDetail;

   Exec Sql
      SELECT CUSTID, CUSNAME, CUSPHN, CUSEMAIL, CUSAADHR,
             CUSPAN, CUSDOB, CUSADDR, CUSCITY, CUSSTS,
             CRTDATE, CRTBY
      INTO   :OutDetail.CustId,   :OutDetail.CusName,  :OutDetail.CusPhn,
             :OutDetail.CusEmail, :OutDetail.CusAadhr, :OutDetail.CusPan,
             :OutDetail.CusDob,   :OutDetail.CusAddr,  :OutDetail.CusCity,
             :OutDetail.CusSts,   :OutDetail.CrtDate,  :OutDetail.CrtBy
      FROM   CUSTPF
      WHERE  CUSTID = :InCustId;

   Return (SqlCode = 0);
End-Proc;

//================================================================
// BofUpdateCust
// Update customer Name, Email, and Status by CustId
// Returns *On if SQL UPDATE succeeded (1 row affected)
//================================================================
Dcl-Proc BofUpdateCust Export;
   Dcl-Pi *N Ind;
      InDetail Likeds(BofCusDetail_t);
   End-Pi;

   Dcl-S primarySqlCode Int(10);

   Exec Sql
      UPDATE CUSTPF
      SET    CUSNAME  = :InDetail.CusName,
             CUSPHN   = :InDetail.CusPhn,
             CUSEMAIL = :InDetail.CusEmail,
             CUSAADHR = :InDetail.CusAadhr,
             CUSPAN   = :InDetail.CusPan,
             CUSDOB   = :InDetail.CusDob,
             CUSADDR  = :InDetail.CusAddr,
             CUSCITY  = :InDetail.CusCity,
             CUSSTS   = :InDetail.CusSts
      WHERE  CUSTID   = :InDetail.CustId;

   primarySqlCode = SQLCODE;

   If primarySqlCode = 0;
      Exec Sql
         UPDATE ACCPF
         SET    ACTSTS   = :InDetail.CusSts
         WHERE  CUSTID   = :InDetail.CustId;
   EndIf;

   Return (primarySqlCode = 0);
End-Proc;

//================================================================
// BofInactivateCust
// Set CUSSTS = 'I' for the given CustId
// Returns *On if SQL UPDATE succeeded
//================================================================
Dcl-Proc BofInactivateCust Export;
   Dcl-Pi *N Ind;
      InCustId Char(8) Const;
   End-Pi;

   Dcl-S primarySqlCode Int(10);

   Exec Sql
      UPDATE CUSTPF
      SET    CUSSTS = 'I'
      WHERE  CUSTID = :InCustId;

   primarySqlCode = SQLCODE;

   If primarySqlCode = 0;
      Exec Sql
         UPDATE ACCPF
         SET    ACTSTS = 'I'
         WHERE  CUSTID = :InCustId;
   EndIf;

   Return (primarySqlCode = 0);
End-Proc;

//================================================================
// BofGetNextCustId
// Generate next CUSxxxxx ID
//================================================================
Dcl-Proc BofGetNextCustId Export;
   Dcl-Pi *N Ind;
      OutCustId Char(8);
   End-Pi;

   Dcl-S NextCustNo Zoned(5:0) Inz(0);

   NextCustNo = 1;
   Exec Sql
      SELECT COALESCE(MAX(
               CASE
                  WHEN UPPER(CUSTID) LIKE 'CUST%' THEN DECIMAL(SUBSTR(CUSTID, 5), 5, 0)
                  WHEN UPPER(CUSTID) LIKE 'CUS%'  THEN DECIMAL(SUBSTR(CUSTID, 4), 5, 0)
                  ELSE 0
               END
             ), 0) + 1
      INTO :NextCustNo
      FROM CUSTPF;

   If SqlCode < 0;
      NextCustNo = 1;
   EndIf;

   Exec Sql
      SELECT 'CUST' CONCAT DIGITS(DECIMAL(:NextCustNo, 4, 0))
      INTO :OutCustId
      FROM SYSIBM.SYSDUMMY1;

   If SqlCode < 0;
      OutCustId = 'CUST0001';
   EndIf;

   Return *On;
End-Proc;

//================================================================
// BofInsertCust
// Insert a new record into CUSTPF
//================================================================
Dcl-Proc BofInsertCust Export;
   Dcl-Pi *N Ind;
      InDetail Likeds(BofCusDetail_t);
   End-Pi;

   Exec Sql
      INSERT INTO CUSTPF
         (CUSTID, CUSNAME, CUSPHN, CUSEMAIL, CUSAADHR, CUSPAN,
          CUSDOB, CUSADDR, CUSCITY, CUSSTS, CRTDATE, CRTBY)
      VALUES
         (:InDetail.CustId, :InDetail.CusName, :InDetail.CusPhn,
          :InDetail.CusEmail, :InDetail.CusAadhr, :InDetail.CusPan,
          :InDetail.CusDob, :InDetail.CusAddr, :InDetail.CusCity,
          :InDetail.CusSts, :InDetail.CrtDate, :InDetail.CrtBy);

   Return (SqlCode = 0);
End-Proc;

//================================================================
// BofGetNextAccId
// Get next account ID format ACCYYNNN (e.g., ACC26001)
//================================================================
Dcl-Proc BofGetNextAccId Export;
   Dcl-Pi *N Ind;
      OutAcctNo Char(8);
   End-Pi;

   Dcl-S NextAccNo Zoned(3:0) Inz(0);
   Dcl-S CurrYear Char(2);

   Exec Sql SET :CurrYear = VARCHAR_FORMAT(CURRENT_TIMESTAMP, 'YY');

   NextAccNo = 1;
   Exec Sql
      SELECT COALESCE(MAX(DECIMAL(SUBSTR(ACCTNO, 6), 3, 0)), 0) + 1
      INTO :NextAccNo
      FROM ACCPF
      WHERE UPPER(ACCTNO) LIKE 'ACC' CONCAT :CurrYear CONCAT '%';

   If SqlCode < 0;
      NextAccNo = 1;
   EndIf;

   Exec Sql
      SELECT 'ACC' CONCAT :CurrYear CONCAT DIGITS(DECIMAL(:NextAccNo, 3, 0))
      INTO :OutAcctNo
      FROM SYSIBM.SYSDUMMY1;

   If SqlCode < 0;
      OutAcctNo = 'ACC' + CurrYear + '001';
   EndIf;

   Return *On;
End-Proc;

//================================================================
// BofInsertAcc
// Insert a new record into ACCPF
//================================================================
Dcl-Proc BofInsertAcc Export;
   Dcl-Pi *N Ind;
      InDetail Likeds(BofAccDetail_t);
   End-Pi;

   Exec Sql
      INSERT INTO ACCPF
         (ACCTNO, CUSTID, ACCTYP, BALANCE, ACTOPNDT, ACTSTS,
          NOMNAME, NOMREL, CRTBY)
      VALUES
         (:InDetail.AcctNo, :InDetail.CustId, :InDetail.AccTyp, :InDetail.Balance,
          :InDetail.ActOpnDt, :InDetail.ActSts, :InDetail.NomName,
          :InDetail.NomRel, :InDetail.CrtBy);

   Return (SqlCode = 0);
End-Proc;

//----------------------------------------------------------------
// BofGetNextLoanId
//----------------------------------------------------------------
Dcl-Proc BofGetNextLoanId Export;
   Dcl-Pi *N Ind;
      OutLoanId Char(8);
   End-Pi;

   Dcl-S MaxId Char(8);
   Dcl-S NumId Zoned(5:0);

   Exec Sql
      Select Max(LoanId) Into :MaxId
      From LOANPF
      Where LoanId Like 'LON%';

   If SqlCode = 100 Or MaxId = *Blanks;
      OutLoanId = 'LON00001';
   Else;
      Monitor;
         NumId = %Int(%Subst(MaxId: 4: 5));
         NumId += 1;
         OutLoanId = 'LON' + %EditC(NumId: 'X');
      On-Error;
         OutLoanId = 'LON00001';
      EndMon;
   EndIf;

   Return *On;
End-Proc;
//================================================================
// BofGetAccount
// Fetch a single account record into BofAccDetail_t DS
// Returns *On if found, *Off if not found or SQL error
//================================================================
Dcl-Proc BofGetAccount Export;
   Dcl-Pi *N Ind;
      InAcctNo  Char(8)               Const;
      OutDetail Likeds(BofAccDetail_t);
   End-Pi;

   Clear OutDetail;

   Exec Sql
      SELECT ACCTNO, CUSTID, ACCTYP, BALANCE, ACTOPNDT, ACTSTS,
             NOMNAME, NOMREL, CRTBY
      INTO   :OutDetail.AcctNo,  :OutDetail.CustId,   :OutDetail.AccTyp,
             :OutDetail.Balance, :OutDetail.ActOpnDt, :OutDetail.ActSts,
             :OutDetail.NomName, :OutDetail.NomRel,   :OutDetail.CrtBy
      FROM   ACCPF
      WHERE  ACCTNO = :InAcctNo;

   Return (SqlCode = 0);
End-Proc;

//================================================================
// BofInactivateAccount
// Set ACTSTS = 'I' for the given AcctNo
// Returns *On if SQL UPDATE succeeded
//================================================================
Dcl-Proc BofInactivateAccount Export;
   Dcl-Pi *N Ind;
      InAcctNo Char(8) Const;
   End-Pi;

   Dcl-S primarySqlCode Int(10);

   Exec Sql
      UPDATE ACCPF
      SET    ACTSTS = 'I'
      WHERE  ACCTNO = :InAcctNo;

   primarySqlCode = SQLCODE;

   If primarySqlCode = 0;
      Exec Sql
         UPDATE CUSTPF
         SET    CUSSTS = 'I'
         WHERE  CUSTID = (SELECT CUSTID FROM ACCPF WHERE ACCTNO = :InAcctNo);

      Exec Sql
         UPDATE ACCPF
         SET    ACTSTS = 'I'
         WHERE  CUSTID = (SELECT CUSTID FROM ACCPF WHERE ACCTNO = :InAcctNo);
   EndIf;

   Return (primarySqlCode = 0);
End-Proc;

//================================================================
// BofUpdateAccount
// Update account record and synchronize customer status
//================================================================
Dcl-Proc BofUpdateAccount Export;
   Dcl-Pi *N Ind;
      InDetail Likeds(BofAccDetail_t);
   End-Pi;

   Dcl-S primarySqlCode Int(10);

   Exec Sql
      UPDATE ACCPF
      SET    CUSTID  = :InDetail.CustId,
             ACCTYP  = :InDetail.AccTyp,
             NOMNAME = :InDetail.NomName,
             NOMREL  = :InDetail.NomRel,
             ACTSTS  = :InDetail.ActSts
      WHERE  ACCTNO  = :InDetail.AcctNo;

   primarySqlCode = SQLCODE;

   If primarySqlCode = 0;
      Exec Sql
         UPDATE CUSTPF
         SET    CUSSTS = :InDetail.ActSts
         WHERE  CUSTID = :InDetail.CustId;

      Exec Sql
         UPDATE ACCPF
         SET    ACTSTS = :InDetail.ActSts
         WHERE  CUSTID = :InDetail.CustId;
   EndIf;

   Return (primarySqlCode = 0);
End-Proc;






