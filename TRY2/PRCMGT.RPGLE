      *================================================================
      * Copybook: PRCMGT
      * Description: Prototypes for Management Service Program (MGTSRV)
      *================================================================

     D EmpSflData_t    DS                  QUALIFIED TEMPLATE
     D   EmpId                       10A
     D   EmpName                     50A
     D   EmpMail                     50A
     D   EmpSts                       1A
     D   EmpPhn                      10A
     D   EmpDesg                     50A
     D   EmpJoin                       D
     D   EmpAadhr                    12A

     D UsrSflData_t    DS                  QUALIFIED TEMPLATE
     D   EmpName                     50A
     D   UsrId                        8A
     D   EmpId                        8A
     D   UsrRole                     20A
     D   UsrSts                       1A
     D   UsrLgnDt                      Z
     D   UsrCrtBy                    20A


     D AccSflData_t    DS                  QUALIFIED TEMPLATE
     D   CustId                       8A
     D   AcctNo                       8A
     D   AccTyp                      10A
     D   Balance                     10P 2
     D   ActOpnDt                      D
     D   ActSts                       1A
     D   NomName                     25A
     D   NomRel                      10A
     D   CrtBy                       20A

     D CusSflData_t    DS                  QUALIFIED TEMPLATE
     D   CustId                       8A
     D   CusName                     30A
     D   CusSts                       1A
     D   CusPhn                      10A
     D   CrtDate                       D
     D   CusPan                      10A
     D   CusAadhr                    12A
     D   CusEmail                    50A
     D   CusAddr                    100A
     D   CusDob                        D
     D   CusCity                     20A
     D   CrtBy                       20A

     D TrnSflData_t    DS                  QUALIFIED TEMPLATE
     D   TrnId                        8A
     D   AcctNo                       8A
     D   TrnTyp                      10A
     D   EmpId                        8A
     D   TrnSts                       1A
     D   TrnDate                       D
     D   TrnTime                       T
     D   TrnAmt                      10P 2
     D   AvlBal                      10P 2
     D   TrnRef                      30A

     D LoanSflData_t   DS                  QUALIFIED TEMPLATE
     D   LoanId                       8A
     D   CustId                       8A
     D   LoanTyp                     10A
     D   Tenure                       3A
     D   LoanSts                      1A
     D   ApplDt                        D
     D   LoanAmt                     10P 2
     D   Intrest                      5P 2
     D   EmiAmt                      10P 2
     D   EmiPaid                      3P 0
     D   OutAmt                      10P 2

     D AuditSflData_t  DS                  QUALIFIED TEMPLATE
     D   AudId                        8A
     D   UsrId                        8A
     D   EntKey                       8A
     D   Action                      10A
     D   OldVal                      25A
     D   NewVal                      25A
     D   Result                       1A
     D   AudDate                       D
     D   AudTime                       T

     D GetAccSflData   PR            10I 0
     D  OutArray                           LIKEDS(AccSflData_t) DIM(9999)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpAcctNo                     8A   CONST OPTIONS(*NOPASS)
     D  InpAccTyp                    10A   CONST OPTIONS(*NOPASS)
     D  InpActOpnDt                  10A   CONST OPTIONS(*NOPASS)
     D  InpActSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D GetTrnSflData   PR            10I 0
     D  OutArray                           LIKEDS(TrnSflData_t) DIM(9999)
     D  InpTrnId                      8A   CONST OPTIONS(*NOPASS)
     D  InpAcctNo                     8A   CONST OPTIONS(*NOPASS)
     D  InpTrnTyp                    10A   CONST OPTIONS(*NOPASS)
     D  InpEmpId                      8A   CONST OPTIONS(*NOPASS)
     D  InpTrnSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpTrnDate                   10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D GetLoanSflData  PR            10I 0
     D  OutArray                           LIKEDS(LoanSflData_t) DIM(9999)
     D  InpLoanId                     8A   CONST OPTIONS(*NOPASS)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpLoanTyp                   10A   CONST OPTIONS(*NOPASS)
     D  InpTenure                     3A   CONST OPTIONS(*NOPASS)
     D  InpLoanSts                    1A   CONST OPTIONS(*NOPASS)
     D  InpApplDt                    10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D GetAuditSflDat  PR            10I 0
     D  OutArray                           LIKEDS(AuditSflData_t) DIM(9999)
     D  InpAudId                      8A   CONST OPTIONS(*NOPASS)
     D  InpUsrId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEntKey                     8A   CONST OPTIONS(*NOPASS)
     D  InpAction                    10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D GetCusSflData   PR            10I 0
     D  OutArray                           LIKEDS(CusSflData_t) DIM(9999)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpCusName                   30A   CONST OPTIONS(*NOPASS)
     D  InpCusDob                    10A   CONST OPTIONS(*NOPASS)
     D  InpCusCity                   20A   CONST OPTIONS(*NOPASS)
     D  InpCusSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpCrtDate                   10A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)

     D GetEmpSflData   PR            10I 0
     D  OutArray                           LIKEDS(EmpSflData_t) DIM(9999)
     D  InpEmpId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEmpName                   30A   CONST OPTIONS(*NOPASS)
     D  InpEmpDesg                   20A   CONST OPTIONS(*NOPASS)

     D GetUsrSflData   PR            10I 0
     D  OutArray                           LIKEDS(UsrSflData_t) DIM(9999)
     D  InpUsrId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEmpId                      8A   CONST OPTIONS(*NOPASS)
     D  InpEmpName                   30A   CONST OPTIONS(*NOPASS)
     D  InpUsrRole                   20A   CONST OPTIONS(*NOPASS)

     D GetNextEmpId    PR              N
     D  OutEmpId                      8A

     D GetNextUsrId    PR              N
     D  OutUsrId                      8A

     D InsertEmp       PR              N
     D  InEmpId                       8A   CONST
     D  InEmpName                    50A   CONST
     D  InEmpMail                    50A   CONST
     D  InEmpPhn                     10A   CONST
     D  InEmpDesg                    50A   CONST
     D  InEmpJoin                      D   CONST
     D  InEmpSts                      1A   CONST
     D  InEmpAddr                   100A   CONST
     D  InEmpAadhr                   12A   CONST

     D UpdateEmp       PR              N
     D  InEmpId                       8A   CONST
     D  InEmpName                    50A   CONST
     D  InEmpMail                    50A   CONST
     D  InEmpPhn                     10A   CONST
     D  InEmpDesg                    50A   CONST
     D  InEmpJoin                      D   CONST
     D  InEmpSts                      1A   CONST
     D  InEmpAddr                   100A   CONST
     D  InEmpAadhr                   12A   CONST

     D GetEmpDetails   PR              N
     D  InEmpId                       8A   CONST
     D  OutEmpName                   50A
     D  OutEmpMail                   50A
     D  OutEmpPhn                    10A
     D  OutEmpDesg                   50A
     D  OutEmpJoin                     D
     D  OutEmpSts                     1A
     D  OutEmpAddr                  100A
     D  OutEmpAadhr                  12A

     D InactiveEmp     PR              N
     D  InEmpId                       8A   CONST

     D InsertUsr       PR              N
     D  InUsrId                       8A   CONST
     D  InEmpId                       8A   CONST
     D  InUsrRole                    20A   CONST
     D  InUsrPwd                     20A   CONST
     D  InUsrSts                      1A   CONST
     D  InUsrCrtBy                   20A   CONST

     D UpdateUsr       PR              N
     D  InUsrId                       8A   CONST
     D  InEmpId                       8A   CONST
     D  InUsrRole                    20A   CONST
     D  InUsrPwd                     20A   CONST
     D  InUsrSts                      1A   CONST

     D GetUsrDetails   PR              N
     D  InUsrId                       8A   CONST
     D  OutEmpId                      8A
     D  OutUsrRole                   20A
     D  OutUsrPwd                    20A
     D  OutUsrSts                     1A
     D  OutCrtDt                       D   OPTIONS(*NOPASS)
     D  OutLgnDt                       D   OPTIONS(*NOPASS)
     D  OutLgnTm                       T   OPTIONS(*NOPASS)

     D InactiveUsr     PR              N
     D  InUsrId                       8A   CONST







