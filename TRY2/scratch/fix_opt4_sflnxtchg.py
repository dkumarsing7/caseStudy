import os

def update_free_format(filename, sfl_name):
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Pattern to match end of If IacRrn > 0 And Not Exit And Not BatchCancelled block
    old_block = """      If IacRrn > 0 And Not Exit And Not BatchCancelled;
         IacSflDsp = *On;
         IacSflDspCtl = *On;
         IacSflEnd = *On;
         DCOMFTR   = 'F3=Exit  F12=Cancel';
         Write COMFTR;
         Exfmt INACTL;

         IacSflDsp = *Off;
         IacSflDspCtl = *Off;
         IacSflEnd = *Off;

         If Not Exit And Not Cancel;"""

    # We want to add ElseIf BatchCancelled And IacRrn > 0 at the end of this block
    old_end = """             EndFor;
          EndIf;
       EndIf;"""

    new_end = f"""             EndFor;
          EndIf;
       ElseIf BatchCancelled And IacRrn > 0;
          For CnfLoopI = 1 To SelCount;
             If SelOpt(CnfLoopI) = '4';
                Chain SelRrn(CnfLoopI) {sfl_name};
                If %Found;
                   RestoreSflOut(SelRrn(CnfLoopI));
                   DOPT = '4';
                   SflNxtChg = *On;
                   OptRevImg = *Off;
                   Update {sfl_name};
                EndIf;
             EndIf;
          EndFor;
       EndIf;"""

    # For BOFLON which has SQL DELETE instead of BofInactivate...
    if "BOFLON" in filename:
        old_end_lon = """             EndFor;
          EndIf;
       EndIf;"""
        if old_end_lon in content and "ElseIf BatchCancelled" not in content:
            content = content.replace(old_end_lon, new_end)
            print(f"Updated {filename}")
    else:
        if old_end in content and "ElseIf BatchCancelled" not in content:
            content = content.replace(old_end, new_end)
            print(f"Updated {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

def update_adminusr():
    filename = 'ADMINUSR.SQLRPGLE'
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_end = """     C                   ENDIF
     C                   ENDIF
     C                   ENDSR"""

    new_end = """     C                   ENDIF
     C                   ELSE
     C                   IF        IacRRN > 0 AND BatchCancelled = *ON
     C                   FOR       LoopI = 1 TO SelCount
     C                   IF        SelOpts(LoopI) = '4'
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = '4'
     C                   SETON                                        94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   ENDIF
     C                   ENDSR"""

    if old_end in content and "BatchCancelled = *ON" not in content.split("OptDone")[1]:
        content = content.replace(old_end, new_end)
        print(f"Updated {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

def update_adminemp():
    filename = 'ADMINEMP.SQLRPGLE'
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_end = """     C                   ENDIF
     C                   ENDIF
     C                   ENDSR"""

    new_end = """     C                   ENDIF
     C                   ELSE
     C                   IF        IacRRN > 0 AND BatchCancelled = *ON
     C                   FOR       LoopI = 1 TO SelCount
     C                   IF        SelOpts(LoopI) = '4'
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = '4'
     C                   SETON                                        94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   ENDIF
     C                   ENDFOR
     C                   ENDIF
     C                   ENDIF
     C                   ENDSR"""

    if old_end in content and "BatchCancelled = *ON" not in content.split("OptDone")[1]:
        content = content.replace(old_end, new_end)
        print(f"Updated {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

if __name__ == '__main__':
    update_free_format('BOFCUS.SQLRPGLE', 'BOF1SFL')
    update_free_format('BOFACC.SQLRPGLE', 'BOF2SFL')
    update_free_format('BOFLON.SQLRPGLE', 'BOF3SFL')
    update_adminusr()
    update_adminemp()
