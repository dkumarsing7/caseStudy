import os

def fix_adminusr():
    with open('ADMINUSR.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """     C     DSPSFLCTL   BEGSR
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   EXSR      LoadFooter
     C                   WRITE     COMFTR
     C                   EXFMT     ADM1CTL

     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF"""

    new_code = """     C     DSPSFLCTL   BEGSR
     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   EXSR      LoadFooter
     C                   WRITE     COMFTR
     C                   EXFMT     ADM1CTL"""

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

    old_code = """     C     EmpLoop       TAG
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   EXSR      LoadFooter
     C                   WRITE     COMFTR
     C                   EXFMT     ADM2CTL

     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF"""

    new_code = """     C     EmpLoop       TAG
     C                   IF        CURPOS > 0
     C                   EVAL      CSRRRN = CURPOS
     C                   ENDIF
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   CALLP     ShowMsgSfl
     C                   EXSR      LoadFooter
     C                   WRITE     COMFTR
     C                   EXFMT     ADM2CTL"""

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

    old_code = """Dow Not Exit And Not Cancel;
   GetDateTime(DDATE:DTIME);
   LoadFooter();
   ShowMsgSfl();
   Write COMFTR;
   Exfmt BOF1CTL;

   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;"""

    new_code = """Dow Not Exit And Not Cancel;
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   GetDateTime(DDATE:DTIME);
   LoadFooter();
   ShowMsgSfl();
   Write COMFTR;
   Exfmt BOF1CTL;"""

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

    old_code = """Dow Not Exit And Not Cancel;
   GetDateTime(DDATE:DTIME);
   LoadFooter();
   ShowMsgSfl();
   Write COMFTR;
   Exfmt BOF2CTL;
   // Capture page position so Enter key stays on same page (same as ADMINUSR pattern)
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;"""

    new_code = """Dow Not Exit And Not Cancel;
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   GetDateTime(DDATE:DTIME);
   LoadFooter();
   ShowMsgSfl();
   Write COMFTR;
   Exfmt BOF2CTL;"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('BOFACC.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFACC.SQLRPGLE updated.")
    else:
        print("BOFACC pattern not found.")

def fix_boflon():
    with open('BOFLON.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """Dow Not Exit;

   LoadFooter();
   ShowMsgSfl();
   Exfmt BOF3CTL;
   // Capture page position so Enter key stays on same page (same as ADMINUSR pattern)
   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;"""

    new_code = """Dow Not Exit;

   If CURPOS > 0;
      CSRRRN = CURPOS;
   EndIf;
   LoadFooter();
   ShowMsgSfl();
   Exfmt BOF3CTL;"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('BOFLON.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFLON.SQLRPGLE updated.")
    else:
        print("BOFLON pattern not found.")

if __name__ == '__main__':
    fix_adminusr()
    fix_adminemp()
    fix_bofcus()
    fix_bofacc()
    fix_boflon()
