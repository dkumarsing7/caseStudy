import os

def clean_bofcus():
    with open('BOFCUS.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # Find from "If IacRrn > 0 And Not Exit" up to "If Not Exit And NeedReload;"
    start_str = "If IacRrn > 0 And Not Exit"
    end_str = "If Not Exit And NeedReload;"

    start_pos = content.find(start_str)
    end_pos = content.find(end_str)

    if start_pos != -1 and end_pos != -1:
        new_block = """If IacRrn > 0 And Not Exit And Not BatchCancelled;
         IacSflDsp = *On;
         IacSflDspCtl = *On;
         IacSflEnd = *On;
         DCOMFTR   = 'F3=Exit  F12=Cancel';
         Write COMFTR;
         Exfmt INACTL;

         IacSflDsp = *Off;
         IacSflDspCtl = *Off;
         IacSflEnd = *Off;

         If Not Exit And Not Cancel;
            For CnfLoopI = 1 To SelCount;
               If SelOpt(CnfLoopI) = '4';
                  RtnInd = BofInactivateCust(SelCustId(CnfLoopI));
                  WriteAudit(%Subst(UserId:1:8):'INACUS':SelCustId(CnfLoopI):
                             '-':'Inactive Customer':'S');
               EndIf;
            EndFor;
            AdmMsgId = 'ADM0004';
            SendMsg();
            NeedReload = *On;
         Else;
            Cancel = *Off;
            For CnfLoopI = 1 To SelCount;
               If SelOpt(CnfLoopI) = '4';
                  Chain SelRrn(CnfLoopI) BOF1SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(CnfLoopI));
                     DOPT = '4';
                     SflNxtChg = *On;
                     OptRevImg = *Off;
                     Update BOF1SFL;
                  EndIf;
               EndIf;
            EndFor;
         EndIf;
      ElseIf BatchCancelled And IacRrn > 0;
         For CnfLoopI = 1 To SelCount;
            If SelOpt(CnfLoopI) = '4';
               Chain SelRrn(CnfLoopI) BOF1SFL;
               If %Found;
                  RestoreSflOut(SelRrn(CnfLoopI));
                  DOPT = '4';
                  SflNxtChg = *On;
                  OptRevImg = *Off;
                  Update BOF1SFL;
               EndIf;
            EndIf;
         EndFor;
      EndIf;

      """
        content = content[:start_pos] + new_block + content[end_pos:]
        with open('BOFCUS.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFCUS cleaned")

def clean_bofacc():
    with open('BOFACC.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    start_str = "If IacRrn > 0 And Not Exit"
    end_str = "If Not Exit And NeedReload;"

    start_pos = content.find(start_str)
    end_pos = content.find(end_str)

    if start_pos != -1 and end_pos != -1:
        new_block = """If IacRrn > 0 And Not Exit And Not BatchCancelled;
         IacSflDsp = *On;
         IacSflDspCtl = *On;
         IacSflEnd = *On;
         DCOMFTR   = 'F3=Exit  F12=Cancel';
         Write COMFTR;
         Exfmt INACTL;

         IacSflDsp = *Off;
         IacSflDspCtl = *Off;
         IacSflEnd = *Off;

         If Not Exit And Not Cancel;
            For CnfLoopI = 1 To SelCount;
               If SelOpt(CnfLoopI) = '4';
                  RtnInd = BofInactivateAccount(SelAcctNo(CnfLoopI));
                  WriteAudit(%Subst(UserId:1:8):'INAACC':SelAcctNo(CnfLoopI):
                             '-':'Inactive Account':'S');
               EndIf;
            EndFor;
            AdmMsgId = 'ADM0004';
            SendMsg();
            NeedReload = *On;
         Else;
            Cancel = *Off;
            For CnfLoopI = 1 To SelCount;
               If SelOpt(CnfLoopI) = '4';
                  Chain SelRrn(CnfLoopI) BOF2SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(CnfLoopI));
                     DOPT = '4';
                     SflNxtChg = *On;
                     OptRevImg = *Off;
                     Update BOF2SFL;
                  EndIf;
               EndIf;
            EndFor;
         EndIf;
      ElseIf BatchCancelled And IacRrn > 0;
         For CnfLoopI = 1 To SelCount;
            If SelOpt(CnfLoopI) = '4';
               Chain SelRrn(CnfLoopI) BOF2SFL;
               If %Found;
                  RestoreSflOut(SelRrn(CnfLoopI));
                  DOPT = '4';
                  SflNxtChg = *On;
                  OptRevImg = *Off;
                  Update BOF2SFL;
               EndIf;
            EndIf;
         EndFor;
      EndIf;

      """
        content = content[:start_pos] + new_block + content[end_pos:]
        with open('BOFACC.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFACC cleaned")

def clean_boflon():
    with open('BOFLON.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    start_str = "If IacRrn > 0 And Not Exit"
    end_str = "End-Proc;"

    start_pos = content.find(start_str)
    end_pos = content.find(end_str, start_pos)

    if start_pos != -1 and end_pos != -1:
        new_block = """If IacRrn > 0 And Not Exit And Not BatchCancelled;
         IacSflEnd = *On;
         IacSflDsp = *On;
         IacSflDspCtl = *On;
         DCOMFTR = 'F3=Exit  F12=Cancel';
         Write COMFTR;
         Exfmt INACTL;

         IacSflEnd = *Off;
         IacSflDsp = *Off;
         IacSflDspCtl = *Off;

         If Not Exit And Not Cancel;
            For LoopI = 1 To IacRrn;
               Chain LoopI IACSFL;
               If %Found;
                  WorkId = IACID;
                  Exec Sql DELETE FROM LOANPF WHERE LOANID = :WorkId;
               EndIf;
            EndFor;

            AdmMsgId = 'ADM0018';
            SendMsg();
            ReLoadSfl();
         Else;
            Cancel = *Off;
            For LoopI = 1 To SelCount;
               If SelOpt(LoopI) = '4';
                  Chain SelRrn(LoopI) BOF3SFL;
                  If %Found;
                     RestoreSflOut(SelRrn(LoopI));
                     DOPT = '4';
                     SflNxtChg = *On;
                     OptRevImg = *Off;
                     Update BOF3SFL;
                  EndIf;
               EndIf;
            EndFor;
         EndIf;
      ElseIf BatchCancelled And IacRrn > 0;
         For LoopI = 1 To SelCount;
            If SelOpt(LoopI) = '4';
               Chain SelRrn(LoopI) BOF3SFL;
               If %Found;
                  RestoreSflOut(SelRrn(LoopI));
                  DOPT = '4';
                  SflNxtChg = *On;
                  OptRevImg = *Off;
                  Update BOF3SFL;
               EndIf;
            EndIf;
         EndFor;
      EndIf;
   EndIf;
"""
        content = content[:start_pos] + new_block + content[end_pos:]
        with open('BOFLON.SQLRPGLE', 'w', encoding='utf-8') as f:
            f.write(content)
        print("BOFLON cleaned")

if __name__ == '__main__':
    clean_bofcus()
    clean_bofacc()
    clean_boflon()
