import os

os.chdir(r'd:\CASE STUDY\TRY2')

def fix_boflon():
    with open('BOFLON.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """      Else;
         AdmMsgId  = 'ADM0015'; // Invalid Option
         SendMsg();
         RestoreSflOut(SFLRRN);
         OptCursor = *On;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF3SFL;
         If WorkRrn < ErrRrn;
            ErrRrn = WorkRrn;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
      EndIf;
      Return;
   EndIf;"""

    new_code = """      Else;
         AdmMsgId  = 'ADM0015'; // Invalid Option
         SendMsg();
         RestoreSflOut(SFLRRN);
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF3SFL;
         If WorkRrn < ErrRrn;
            ErrRrn = WorkRrn;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
         Chain ErrRrn BOF3SFL;
         If %Found;
            OptCursor = *On;
            Update BOF3SFL;
         EndIf;
      EndIf;
      Return;
   EndIf;"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('BOFLON.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFLON.SQLRPGLE updated.")
    else:
        print("BOFLON pattern not found.")

def fix_bofcus():
    with open('BOFCUS.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """      Else;
         AdmMsgId  = 'ADM0015';
         SendMsg();
         OptCursor = *On;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF1SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
      EndIf;
      Return;
   EndIf;"""

    new_code = """      Else;
         AdmMsgId  = 'ADM0015';
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF1SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
         Chain ErrRrn BOF1SFL;
         If %Found;
            OptCursor = *On;
            Update BOF1SFL;
         EndIf;
      EndIf;
      Return;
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

    old_code = """      Else;
         AdmMsgId  = 'ADM0015';
         SendMsg();
         OptCursor = *On;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF2SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
      EndIf;
      Return;
   EndIf;"""

    new_code = """      Else;
         AdmMsgId  = 'ADM0015';
         SendMsg();
         OptCursor = *Off;
         SflNxtChg = *On;
         OptRevImg = *On;
         Update BOF2SFL;
         If SFLRRN < ErrRrn;
            ErrRrn = SFLRRN;
         EndIf;
         InvalidOpt = *On;
      EndIf;
   EndDo;

   If InvalidOpt = *On;
      If ErrRrn <> 9999;
         CURPOS = ErrRrn;
         Chain ErrRrn BOF2SFL;
         If %Found;
            OptCursor = *On;
            Update BOF2SFL;
         EndIf;
      EndIf;
      Return;
   EndIf;"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('BOFACC.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFACC.SQLRPGLE updated.")
    else:
        print("BOFACC pattern not found.")

def fix_adminusr():
    with open('ADMINUSR.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_code = """      C                   OTHER
     C                   EVAL      AdmMsgId='ADM0015'
     C                   CALLP     SendMsg
     C                   SETON                                        88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   IF        SFLRRN < ErrRRN
     C                   EVAL      ErrRRN = SFLRRN
     C                   ENDIF
     C                   EVAL      InvalidOpt = *ON
     C                   ENDSL
     C                   GOTO      ReadVal

     C     ValDone       TAG
     C                   IF        InvalidOpt = *ON
     C                   IF        ErrRRN <> 9999
     C                   EVAL      CURPOS = ErrRRN
     C                   ENDIF
     C                   LEAVESR
     C                   ENDIF"""

    new_code = """      C                   OTHER
     C                   EVAL      AdmMsgId='ADM0015'
     C                   CALLP     SendMsg
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   IF        SFLRRN < ErrRRN
     C                   EVAL      ErrRRN = SFLRRN
     C                   ENDIF
     C                   EVAL      InvalidOpt = *ON
     C                   ENDSL
     C                   GOTO      ReadVal

     C     ValDone       TAG
     C                   IF        InvalidOpt = *ON
     C                   IF        ErrRRN <> 9999
     C                   EVAL      CURPOS = ErrRRN
     C     ErrRRN        CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   SETON                                        88        Position Cursor
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   ENDIF
     C                   LEAVESR
     C                   ENDIF"""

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

    old_code = """      C                   OTHER
     C                   EVAL      AdmMsgId='ADM0015'
     C                   CALLP     SendMsg
     C                   SETON                                        88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   IF        SFLRRN < ErrRRN
     C                   EVAL      ErrRRN = SFLRRN
     C                   ENDIF
     C                   EVAL      InvalidOpt = *ON
     C                   ENDSL
     C                   GOTO      ReadVal

     C     ValDone       TAG
     C                   IF        InvalidOpt = *ON
     C                   IF        ErrRRN <> 9999
     C                   EVAL      CURPOS = ErrRRN
     C                   ENDIF
     C                   LEAVESR
     C                   ENDIF"""

    new_code = """      C                   OTHER
     C                   EVAL      AdmMsgId='ADM0015'
     C                   CALLP     SendMsg
     C                   SETOFF                                       88        Position Cursor
     C                   SETON                                        94        SFLNXTCHG
     C                   SETON                                        95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   IF        SFLRRN < ErrRRN
     C                   EVAL      ErrRRN = SFLRRN
     C                   ENDIF
     C                   EVAL      InvalidOpt = *ON
     C                   ENDSL
     C                   GOTO      ReadVal

     C     ValDone       TAG
     C                   IF        InvalidOpt = *ON
     C                   IF        ErrRRN <> 9999
     C                   EVAL      CURPOS = ErrRRN
     C     ErrRRN        CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   SETON                                        88        Position Cursor
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   ENDIF
     C                   LEAVESR
     C                   ENDIF"""

    if old_code in content:
        content = content.replace(old_code, new_code)
        with open('ADMINEMP.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("ADMINEMP.SQLRPGLE updated.")
    else:
        print("ADMINEMP pattern not found.")

if __name__ == '__main__':
    fix_boflon()
    fix_bofcus()
    fix_bofacc()
    fix_adminusr()
    fix_adminemp()
