import os

def update_adminaud():
    with open('ADMINAUD.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # In PrintAudit, replace trailing WRITE PRTSEP with summary write
    old_end = """     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     P PrintAudit      E"""

    new_end = """     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD037
     C                   EVAL      TOTALAD = AudCount
     C                   WRITE     RCD038
     C                   WRITE     RCD039
     P PrintAudit      E"""

    if old_end in content:
        content = content.replace(old_end, new_end)
        print("ADMINAUD.SQLRPGLE updated with summary records.")

    with open('ADMINAUD.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)

def update_adminrpt():
    with open('ADMINRPT.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # 1. Update PRINT_CUS
    old_cus = """     C                   WRITE     RCD009
     C                   WRITE     RCD008
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     C                   ENDSR"""

    new_cus = """     C                   WRITE     RCD009
     C                   WRITE     RCD008
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD023
     C                   EVAL      TOTALCUST = CusCount
     C                   WRITE     RCD022
     C                   WRITE     RCD024
     C                   ENDSR"""

    if old_cus in content:
        content = content.replace(old_cus, new_cus)

    # 2. Update PRINT_ACC
    old_acc = """     C                   IF        AccCount > 0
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
     C                   WRITE     RCD012
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     C                   ENDSR"""

    new_acc = """     C                   EVAL      TOTALBLN = 0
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
     C                   ENDSR"""

    if old_acc in content:
        content = content.replace(old_acc, new_acc)

    # 3. Update PRINT_TRN
    old_trn = """     C                   IF        TrnCount > 0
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
     C                   WRITE     RCD015
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     C                   ENDSR"""

    new_trn = """     C                   EVAL      TOTALDPT = 0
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
     C                   ENDSR"""

    if old_trn in content:
        content = content.replace(old_trn, new_trn)

    # 4. Update PRINT_LOAN
    old_loan = """     C                   IF        LoanCount > 0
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
     C                   EVAL      INTREST=%EDITC(LoanArray(LoopI).Intrest:'3')
     C                   EVAL      INTREST = %TRIM(INTREST)
     C                   EVAL      EMIAMT=%EDITC(LoanArray(LoopI).EmiAmt:'3')
     C                   EVAL      EMIAMT = %TRIM(EMIAMT)
     C                   EVAL      EMIPAID = LoanArray(LoopI).EmiPaid
     C                   EVAL      OUTAMT = %EDITC(LoanArray(LoopI).OutAmt:'3')
     C                   EVAL      OUTAMT = %TRIM(OUTAMT)
     C                   WRITE     RCD018
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     C                   ENDSR"""

    new_loan = """     C                   EVAL      TOTALLNAMT = 0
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
     C                   EVAL      TOTALLNAMT = TOTALLNAMT + LoanArray(LoopI).LoanAmt
     C                   EVAL      INTREST=%EDITC(LoanArray(LoopI).Intrest:'3')
     C                   EVAL      INTREST = %TRIM(INTREST)
     C                   EVAL      EMIAMT=%EDITC(LoanArray(LoopI).EmiAmt:'3')
     C                   EVAL      EMIAMT = %TRIM(EMIAMT)
     C                   EVAL      EMIPAID = LoanArray(LoopI).EmiPaid
     C                   EVAL      OUTAMT = %EDITC(LoanArray(LoopI).OutAmt:'3')
     C                   EVAL      OUTAMT = %TRIM(OUTAMT)
     C                   EVAL      TOTALLNOUT = TOTALLNOUT + LoanArray(LoopI).OutAmt
     C                   WRITE     RCD018
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD033
     C                   EVAL      TOTALLN = LoanCount
     C                   WRITE     RCD034
     C                   WRITE     RCD035
     C                   WRITE     RCD036
     C                   ENDSR"""

    if old_loan in content:
        content = content.replace(old_loan, new_loan)

    # 5. Update PRINT_AUDIT
    old_aud = """     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     C                   ENDSR"""

    new_aud = """     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     RCD037
     C                   EVAL      TOTALAD = AuditCount
     C                   WRITE     RCD038
     C                   WRITE     RCD039
     C                   ENDSR"""

    if old_aud in content:
        content = content.replace(old_aud, new_aud)

    with open('ADMINRPT.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)
        print("ADMINRPT.SQLRPGLE updated with summary records.")

if __name__ == '__main__':
    update_adminaud()
    update_adminrpt()
