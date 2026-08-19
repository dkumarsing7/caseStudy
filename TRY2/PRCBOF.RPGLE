**FREE
//================================================================
// Copybook : PRCBOF
// Description: Prototypes for Bank Officer Service Program (BOFSRV)
//================================================================

// Customer Detail data structure template
Dcl-Ds BofCusDetail_t Qualified Template;
   CustId   Char(8);
   CusName  Char(30);
   CusPhn   Char(10);
   CusEmail Char(50);
   CusAadhr Char(12);
   CusPan   Char(10);
   CusDob   Date;
   CusAddr  Char(100);
   CusCity  Char(20);
   CusSts   Char(1);
   CrtDate  Date;
   CrtBy    Char(20);
End-Ds;

// Fetch one customer record by CustId
// Returns *On if found, *Off if not found
Dcl-Pr BofGetCustDetail Ind ExtProc('BOFGETCUSTDETAIL');
   InCustId  Char(8)               Const;
   OutDetail Likeds(BofCusDetail_t);
End-Pr;

// Update customer fields
// Returns *On if SQL succeeded
Dcl-Pr BofUpdateCust Ind ExtProc('BOFUPDATECUST');
   InDetail Likeds(BofCusDetail_t);
End-Pr;

// Set customer status to Inactive (CUSSTS = 'I')
// Returns *On if SQL succeeded
Dcl-Pr BofInactivateCust Ind ExtProc('BOFINACTIVATECUST');
   InCustId Char(8) Const;
End-Pr;

// Generate Next Customer ID (CUSxxxxx)
Dcl-Pr BofGetNextCustId Ind ExtProc('BOFGETNEXTCUSTID');
   OutCustId Char(8);
End-Pr;

// Insert a new Customer Record
Dcl-Pr BofInsertCust Ind ExtProc('BOFINSERTCUST');
   InDetail Likeds(BofCusDetail_t);
End-Pr;

// Account Detail data structure template
Dcl-Ds BofAccDetail_t Qualified Template;
   AcctNo   Char(8);
   CustId   Char(8);
   AccTyp   Char(10);
   Balance  Packed(15:2);
   ActOpnDt Date;
   ActSts   Char(1);
   NomName  Char(30);
   NomRel   Char(15);
   CrtBy    Char(20);
End-Ds;

// Fetch one account record by AcctNo
// Returns *On if found, *Off if not found
Dcl-Pr BofGetAccount Ind ExtProc('BOFGETACCOUNT');
   InAcctNo Char(8) Const;
   OutDetail Likeds(BofAccDetail_t);
End-Pr;
// Generate Next Account ID (ACCxxxxx)
Dcl-Pr BofGetNextAccId Ind ExtProc('BOFGETNEXTACCID');
   OutAcctNo Char(8);
End-Pr;

// Insert a new Account Record
Dcl-Pr BofInsertAcc Ind ExtProc('BOFINSERTACC');
   InDetail Likeds(BofAccDetail_t);
End-Pr;

// Get Next Loan ID
Dcl-Pr BofGetNextLoanId Ind ExtProc('BOFGETNEXTLOANID');
   OutLoanId Char(8);
End-Pr;

// Set account status to Inactive (ACTSTS = 'I')
// Returns *On if SQL succeeded
Dcl-Pr BofInactivateAccount Ind ExtProc('BOFINACTIVATEACCOUNT');
   InAcctNo Char(8) Const;
End-Pr;

// Update Account Record
Dcl-Pr BofUpdateAccount Ind ExtProc('BOFUPDATEACCOUNT');
   InDetail Likeds(BofAccDetail_t);
End-Pr;







