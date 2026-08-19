import os

def fix_bofcus():
    with open('BOFCUS.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Option 2
    old_opt2 = """               When SelOpt(LoopI) = '2';  // Edit
                  RtnInd = EditCustomer(SelCustId(LoopI));
                  Chain SelRrn(LoopI) BOF1SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF1SFL;
                  EndIf;
                  If Cancel;
                     Cancel = *Off;
                     Leave;
                  EndIf;"""
    
    new_opt2 = """               When SelOpt(LoopI) = '2';  // Edit
                  RtnInd = EditCustomer(SelCustId(LoopI));
                  Chain SelRrn(LoopI) BOF1SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF1SFL;
                  EndIf;
                  Cancel = *Off;
                  Leave;"""

    content = content.replace(old_opt2, new_opt2)

    # Option 5
    old_opt5 = """               When SelOpt(LoopI) = '5';  // Display
                  DisplayCustomer(SelCustId(LoopI));
                  Chain SelRrn(LoopI) BOF1SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF1SFL;
                  EndIf;
                  If Cancel;
                     Cancel = *Off;
                     Leave;
                  EndIf;"""

    new_opt5 = """               When SelOpt(LoopI) = '5';  // Display
                  DisplayCustomer(SelCustId(LoopI));
                  Chain SelRrn(LoopI) BOF1SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF1SFL;
                  EndIf;
                  Cancel = *Off;
                  Leave;"""

    content = content.replace(old_opt5, new_opt5)

    with open('BOFCUS.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)
    print("BOFCUS.SQLRPGLE fixed")

def fix_bofacc():
    with open('BOFACC.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Option 2
    old_opt2 = """               When SelOpt(LoopI) = '2';  // Edit
                  RtnInd = EditAccount(SelAcctNo(LoopI));
                  Chain SelRrn(LoopI) BOF2SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF2SFL;
                  EndIf;
                  If Cancel;
                     Cancel = *Off;
                     Leave;
                  EndIf;"""
    
    new_opt2 = """               When SelOpt(LoopI) = '2';  // Edit
                  RtnInd = EditAccount(SelAcctNo(LoopI));
                  Chain SelRrn(LoopI) BOF2SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF2SFL;
                  EndIf;
                  Cancel = *Off;
                  Leave;"""

    content = content.replace(old_opt2, new_opt2)

    # Option 5
    old_opt5 = """               When SelOpt(LoopI) = '5';  // Display
                  DisplayAccount(SelAcctNo(LoopI));
                  Chain SelRrn(LoopI) BOF2SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF2SFL;
                  EndIf;
                  If Cancel;
                     Cancel = *Off;
                     Leave;
                  EndIf;"""

    new_opt5 = """               When SelOpt(LoopI) = '5';  // Display
                  DisplayAccount(SelAcctNo(LoopI));
                  Chain SelRrn(LoopI) BOF2SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF2SFL;
                  EndIf;
                  Cancel = *Off;
                  Leave;"""

    content = content.replace(old_opt5, new_opt5)

    with open('BOFACC.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)
    print("BOFACC.SQLRPGLE fixed")

def fix_boflon():
    with open('BOFLON.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Option 2
    old_opt2 = """               When SelOpt(LoopI) = '2'; // Edit
                  RtnInd = EditLoan(SelLonId(LoopI));
                  Chain SelRrn(LoopI) BOF3SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF3SFL;
                  EndIf;
                  If Cancel;
                     Cancel = *Off;
                     Leave;
                  EndIf;"""
    
    new_opt2 = """               When SelOpt(LoopI) = '2'; // Edit
                  RtnInd = EditLoan(SelLonId(LoopI));
                  Chain SelRrn(LoopI) BOF3SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF3SFL;
                  EndIf;
                  Cancel = *Off;
                  Leave;"""

    content = content.replace(old_opt2, new_opt2)

    # Option 5
    old_opt5 = """               When SelOpt(LoopI) = '5'; // Display
                  DisplayLoan(SelLonId(LoopI));
                  Chain SelRrn(LoopI) BOF3SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF3SFL;
                  EndIf;
                  If Cancel;
                     Cancel = *Off;
                     Leave;
                  EndIf;"""

    new_opt5 = """               When SelOpt(LoopI) = '5'; // Display
                  DisplayLoan(SelLonId(LoopI));
                  Chain SelRrn(LoopI) BOF3SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = *Blanks;
                     SflNxtChg = *Off;
                     OptRevImg = *Off;
                     Update BOF3SFL;
                  EndIf;
                  Cancel = *Off;
                  Leave;"""

    content = content.replace(old_opt5, new_opt5)

    with open('BOFLON.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)
    print("BOFLON.SQLRPGLE fixed")

def fix_adminusr():
    with open('ADMINUSR.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Option 2
    # Let's search line by line or do a targeted replace
    # We want to replace the option 2 block so it does update first, then SetSflCol, and then LEAVE unconditionally
    old_opt2 = """     C                   WHEN      DOPT = '2'
     C                   EXSR      EditUsr
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        NOT %FOUND
     C                   EVAL      AdmMsgId = 'ADM0006'
     C                   EVAL      AdmMsgData = 'RRN CHAIN FAILED: ' + %CHAR(RRN)
     C                   CALLP     SendMsg
     C                   ENDIF
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   FOR       Idx = 1 TO UsrCount
     C                   IF        UsrArray(Idx).UsrId = USRID
     C                   EVAL      USRROLE = UsrArray(Idx).UsrRole
     C                   EVAL      USRSTS = UsrArray(Idx).UsrSts
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF"""

    new_opt2 = """     C                   WHEN      DOPT = '2'
     C                   EXSR      EditUsr
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   FOR       Idx = 1 TO UsrCount
     C                   IF        UsrArray(Idx).UsrId = USRID
     C                   EVAL      USRROLE = UsrArray(Idx).UsrRole
     C                   EVAL      USRSTS = UsrArray(Idx).UsrSts
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   SETOFF                                       12        Cancel
     C                   LEAVE"""

    # Replace old_opt2 with normalized line endings
    content = content.replace(old_opt2.replace('\n', '\r\n'), new_opt2.replace('\n', '\r\n'))

    # Option 5
    old_opt5 = """     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayUsr
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

    new_opt5 = """     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayUsr
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   SETOFF                                       12        Cancel
     C                   LEAVE"""

    content = content.replace(old_opt5.replace('\n', '\r\n'), new_opt5.replace('\n', '\r\n'))

    with open('ADMINUSR.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)
    print("ADMINUSR.SQLRPGLE fixed")

def fix_adminemp():
    with open('ADMINEMP.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Option 2
    old_opt2 = """     C                   WHEN      DOPT = '2'
     C                   EXSR      EditEmp
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        NOT %FOUND
     C                   EVAL      AdmMsgId = 'ADM0006'
     C                   EVAL      AdmMsgData = 'RRN CHAIN FAILED: ' + %CHAR(RRN)
     C                   CALLP     SendMsg
     C                   ENDIF
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   FOR       Idx = 1 TO EmpCount
     C                   IF        EmpArray(Idx).EmpId = EMPID
     C                   EVAL      EMPNAME = EmpArray(Idx).EmpName
     C                   EVAL      EMPSTS = EmpArray(Idx).EmpSts
     C                   EVAL      EMPDESG = EmpArray(Idx).EmpDesg
     C                   EVAL      EMPMAIL = EmpArray(Idx).EmpMail
     C                   EVAL      EMPPHN = EmpArray(Idx).EmpPhn
     C                   EVAL      EMPJOIN = EmpArray(Idx).EmpJoin
     C                   EVAL      EMPAADHR = EmpArray(Idx).EmpAadhr
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF"""

    new_opt2 = """     C                   WHEN      DOPT = '2'
     C                   EXSR      EditEmp
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   FOR       Idx = 1 TO EmpCount
     C                   IF        EmpArray(Idx).EmpId = EMPID
     C                   EVAL      EMPNAME = EmpArray(Idx).EmpName
     C                   EVAL      EMPSTS = EmpArray(Idx).EmpSts
     C                   EVAL      EMPDESG = EmpArray(Idx).EmpDesg
     C                   EVAL      EMPMAIL = EmpArray(Idx).EmpMail
     C                   EVAL      EMPPHN = EmpArray(Idx).EmpPhn
     C                   EVAL      EMPJOIN = EmpArray(Idx).EmpJoin
     C                   EVAL      EMPAADHR = EmpArray(Idx).EmpAadhr
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   SETOFF                                       12        Cancel
     C                   LEAVE"""

    content = content.replace(old_opt2.replace('\n', '\r\n'), new_opt2.replace('\n', '\r\n'))

    # Option 5
    old_opt5 = """     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayEmp
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

    new_opt5 = """     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayEmp
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   SETOFF                                       12        Cancel
     C                   LEAVE"""

    content = content.replace(old_opt5.replace('\n', '\r\n'), new_opt5.replace('\n', '\r\n'))

    with open('ADMINEMP.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)
    print("ADMINEMP.SQLRPGLE fixed")

if __name__ == '__main__':
    fix_bofcus()
    fix_bofacc()
    fix_boflon()
    fix_adminusr()
    fix_adminemp()
