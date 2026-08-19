import os

os.chdir(r'd:\CASE STUDY\TRY2')

def fix_adminusr():
    with open('ADMINUSR.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """     C                   IF        RRN = 1
     C                   SETON                                        88        Position Cursor
     C                   ELSE
     C                   SETOFF                                       88        Position Cursor
     C                   ENDIF"""

    new_code = """     C                   SETOFF                                       88        Position Cursor"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('ADMINUSR.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("ADMINUSR.SQLRPGLE updated.")
    else:
        print("ADMINUSR pattern not found.")

def fix_adminemp():
    with open('ADMINEMP.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """     C                   IF        RRN = 1
     C                   SETON                                        88        Position Cursor
     C                   ELSE
     C                   SETOFF                                       88        Position Cursor
     C                   ENDIF"""

    new_code = """     C                   SETOFF                                       88        Position Cursor"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('ADMINEMP.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("ADMINEMP.SQLRPGLE updated.")
    else:
        print("ADMINEMP pattern not found.")

def fix_bofcus():
    with open('BOFCUS.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """          Select;
             When %Trim(SavedCustId) <> *Blanks And
                  CusArray(LoopI).CustId = SavedCustId;
                FoundPos = Rrn;
                OptCursor = *On;
             When %Trim(SavedCustId) = *Blanks And Rrn = 1;
                OptCursor = *On;
          EndSl;"""

    new_code = """          OptCursor = *Off;
          If %Trim(SavedCustId) <> *Blanks And
             CusArray(LoopI).CustId = SavedCustId;
             FoundPos = Rrn;
          EndIf;"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('BOFCUS.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFCUS.SQLRPGLE updated.")
    else:
        print("BOFCUS pattern not found.")

def fix_bofacc():
    with open('BOFACC.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """          Select;
             When %Trim(SavedAcctNo) <> *Blanks And
                  AccArray(LoopI).AcctNo = SavedAcctNo;
                FoundPos = Rrn;
                OptCursor = *On;
             When %Trim(SavedAcctNo) = *Blanks And Rrn = 1;
                OptCursor = *On;
          EndSl;"""

    new_code = """          OptCursor = *Off;
          If %Trim(SavedAcctNo) <> *Blanks And
             AccArray(LoopI).AcctNo = SavedAcctNo;
             FoundPos = Rrn;
          EndIf;"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('BOFACC.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFACC.SQLRPGLE updated.")
    else:
        print("BOFACC pattern not found.")

if __name__ == '__main__':
    fix_adminusr()
    fix_adminemp()
    fix_bofcus()
    fix_bofacc()
