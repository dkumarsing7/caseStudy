def generate_prtf():
    content = """     A*%%***********************************************************************
     A          R PRTHDR
     A                                     2'Date :'
     A            DATE            L  O    +1
     A                                    54'BANKING MANAGEMENT SYSTEM'
     A                                   +36'Time :'
     A            TIME            T  O    +1
     A          R RCD002
     A                                      SPACEB(001)
     A                                     2'User :'
     A            PRTUSR        10A  O    +1
     A            PRTTTL        20A  O   +40
     A                                   113'Emp Id :'
     A            PRTEMP         8A  O    +1
     A          R PRTSEP
     A                                      SPACEB(001)
     A                                     2'__________________________________-
     A                                      _______________________________'
     A                                    67'__________________________________-
     A                                      _______________________________'
     A          R PRTCUS
     A                                      SPACEB(001)
     A                                     2'Cust Id'
     A                                    +4'CusName'
     A                                   +26'CusDOB'
     A                                    +7'CusCity'
     A                                   +16'CusSts'
     A                                    +3'CrtDate'
     A                                    +7'CrtBy'
     A                                    +8'CusPhn'
     A          R RCD009
     A                                      SPACEB(001)
     A            CUSTID    R        O     2REFFLD(CUSTID *LIBL/CUSTPF)
     A            CUSNAME   R        O    +3REFFLD(CUSNAME *LIBL/CUSTPF)
     A            CUSDOB    R        O    46REFFLD(CUSDOB *LIBL/CUSTPF)
     A            CUSCITY   R        O    +3REFFLD(CUSCITY *LIBL/CUSTPF)
     A            CUSSTS    R        O    +5REFFLD(CUSSTS *LIBL/CUSTPF)
     A            CRTDATE   R        O    91REFFLD(CRTDATE *LIBL/CUSTPF)
     A            CRTBY     R        O    +4REFFLD(CRTBY *LIBL/CUSTPF)
     A            CUSPHN    R        O    +5REFFLD(CUSPHN *LIBL/CUSTPF)
     A          R RCD008
     A                                      SPACEB(001)
     A                                     2'Pan No.:'
     A            CUSPAN    R        O    +1REFFLD(CUSPAN *LIBL/CUSTPF)
     A                                    +2'Adhaar :'
     A            CUSAADHR  R        O    +1REFFLD(CUSAADHR *LIBL/CUSTPF)
     A                                    +3'E-Mail :'
     A            CUSEMAIL  R        O    +1REFFLD(CUSEMAIL *LIBL/CUSTPF)
     A                                    88'Address :'
     A            CUSADDR   R        O    98REFFLD(CUSADDR *LIBL/CUSTPF)
     A          R PRTACC
     A                                      SPACEB(001)
     A                                     2'Cust Id'
     A                                    +3'AcctNo'
     A                                    +4'AccTyp'
     A                                    +6'Balance'
     A                                   +11'ActOpnDt'
     A                                    +4'ActSts'
     A                                    +2'NomName'
     A                                   +26'NomRel'
     A                                   +11'CrtBy'
     A          R RCD012
     A                                      SPACEB(001)
     A            CUSTID    R        O     2REFFLD(CUSTID *LIBL/ACCPF)
     A            ACCTNO    R        O    12REFFLD(ACCTNO *LIBL/ACCPF)
     A            ACCTYP    R        O    +2REFFLD(ACCTYP *LIBL/ACCPF)
     A            BALANCE   R        O    +2REFFLD(BALANCE *LIBL/ACCPF)
     A            ACTOPNDT  R        O    +3REFFLD(ACTOPNDT *LIBL/ACCPF)
     A            ACTSTS    R        O    +4REFFLD(ACTSTS *LIBL/ACCPF)
     A            NOMNAME   R        O    +5REFFLD(NOMNAME *LIBL/ACCPF)
     A            NOMREL    R        O    +3REFFLD(NOMREL *LIBL/ACCPF)
     A            CRTBY     R        O    +2REFFLD(CRTBY *LIBL/ACCPF)
     A          R PRTTRN
     A                                      SPACEB(001)
     A                                     2'TrnId'
     A                                    +5'AcctNo'
     A                                    +4'TrnType'
     A                                    +5'EmpId'
     A                                    +5'TrnSts'
     A                                    +2'TrnDate'
     A                                    +5'TrnTime'
     A                                    +4'TrnAmt'
     A                                   +12'AvlBal'
     A                                   +11'TrnRef'
     A          R RCD015
     A                                      SPACEB(001)
     A            TRNID     R        O     2REFFLD(TRNID *LIBL/TRANPF)
     A            ACCTNO    R        O    +2REFFLD(ACCTNO *LIBL/TRANPF)
     A            TRNTYP    R        O    +2REFFLD(TRNTYP *LIBL/TRANPF)
     A            EMPID     R        O    +2REFFLD(EMPID *LIBL/TRANPF)
     A            TRNSTS    R        O    +4REFFLD(TRNSTS *LIBL/TRANPF)
     A            TRNDATE   R        O    +5REFFLD(TRNDATE *LIBL/TRANPF)
     A            TRNTIME   R        O    +2REFFLD(TRNTIME *LIBL/TRANPF)
     A            TRNAMT    R        O    +3REFFLD(TRNAMT *LIBL/TRANPF)
     A            AVLBAL    R        O    +3REFFLD(AVLBAL *LIBL/TRANPF)
     A            TRNREF    R        O    +2REFFLD(TRNREF *LIBL/TRANPF)
     A          R PRTLOAN
     A                                      SPACEB(001)
     A                                     2'LaonId   CustId   LoanType   Tenur-
     A                                      e  LnSts ApplDt     LoanAmt        -
     A                                       Intrest          EMIAmt          E-
     A                                      MIPaid  OutAmt'
     A          R RCD018
     A                                      SPACEB(001)
     A            LOANID    R        O     2REFFLD(LOANID *LIBL/LOANPF)
     A            CUSTID    R        O    +1REFFLD(CUSTID *LIBL/LOANPF)
     A            LOANTYP   R        O    +1REFFLD(LOANTYP *LIBL/LOANPF)
     A            TENURE    R        O    +3REFFLD(TENURE *LIBL/LOANPF)
     A            LOANSTS   R        O    +5REFFLD(LOANSTS *LIBL/LOANPF)
     A            APPLDT    R        O    +3REFFLD(APPLDT *LIBL/LOANPF)
     A            LOANAMT   R        O    +1REFFLD(LOANAMT *LIBL/LOANPF)
     A            INTREST   R        O    +1REFFLD(INTREST *LIBL/LOANPF)
     A            EMIAMT    R        O    +2REFFLD(EMIAMT *LIBL/LOANPF)
     A            EMIPAID   R        O    +3REFFLD(EMIPAID *LIBL/LOANPF)
     A            OUTAMT    R        O    +4REFFLD(OUTAMT *LIBL/LOANPF)
     A          R PRTAUD
     A                                      SPACEB(001)
     A                                     2'Audit Id  User Id  ENT Key   Actio-
     A                                      n Performed  Old Value             -
     A                                          New Value                Result-
     A                                        Audid Date'
     A                                    +2'Audid Time'
     A          R RCD021
     A                                      SPACEB(001)
     A            AUDID     R        O     2REFFLD(AUDID *LIBL/AUDITPF)
     A            USRID     R        O    +2REFFLD(USRID *LIBL/AUDITPF)
     A            ENTKEY    R        O    +1REFFLD(ENTKEY *LIBL/AUDITPF)
     A            ACTION    R        O    +2REFFLD(ACTION *LIBL/AUDITPF)
     A            OLDVAL    R        O    +8REFFLD(OLDVAL *LIBL/AUDITPF)
     A            NEWVAL    R        O    +1REFFLD(NEWVAL *LIBL/AUDITPF)
     A            RESULT    R        O    +3REFFLD(RESULT *LIBL/AUDITPF)
     A            AUDDATE   R        O    +4REFFLD(AUDDATE *LIBL/AUDITPF)
     A            AUDTIME   R        O    +2REFFLD(AUDTIME *LIBL/AUDITPF)
"""
    with open(r"d:\CASE STUDY\PRTF\ADMINPRT.PRTF", "w", encoding="utf-8") as f:
        f.write(content)

generate_prtf()
