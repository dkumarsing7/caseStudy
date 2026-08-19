import sys
import re

file_path = 'd:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add AccArray and AccCount
pattern_arr = r"(       D CusArray        DS                  LIKEDS\(CusSflData_t\) DIM\(9999\)\r?\n       D CusCount        S             10I 0)"
acc_arr = """\\1
       D AccArray        DS                  LIKEDS(AccSflData_t) DIM(9999)
       D AccCount        S             10I 0"""
content = re.sub(pattern_arr, acc_arr, content)

# 2. Update CLRSFL
pattern_clrsfl = r"(       C     CLRSFL        BEGSR\r?\n       C                   SETON                                        90        Clear SFL\r?\n       C                   SETOFF                                       92        SFLDSP\r?\n       C                   SETOFF                                       93        SFLDSPCTL\r?\n)       C                   WRITE     ADM41CTL"
clrsfl_repl = """\\1       C                   IF        PrmAction = '2'
       C                   WRITE     ADM42CTL
       C                   ELSE
       C                   WRITE     ADM41CTL
       C                   ENDIF"""
content = re.sub(pattern_clrsfl, clrsfl_repl, content)

# 3. Update DSPSFLCTL
pattern_dsp = r"(       C     DSPSFLCTL     BEGSR\r?\n       C                   CALLP     GetDateTime\(DDATE:DTIME\)\r?\n       C                   EVAL      SFLPGMQ='ADMINRPT  '\r?\n       C                   WRITE     MSGCTL\r?\n       C                   WRITE     COMFTR\r?\n)       C                   EXFMT     ADM41CTL"
dsp_repl = """\\1       C                   IF        PrmAction = '2'
       C                   EXFMT     ADM42CTL
       C                   ELSE
       C                   EXFMT     ADM41CTL
       C                   ENDIF"""
content = re.sub(pattern_dsp, dsp_repl, content)

# 4. Refactor LOADSFL to delegate
# Find the start of LOADSFL and end of it.
pattern_loadsfl = r"(       \*\=========================================================\r?\n       \*\ Subroutine: LOADSFL\r?\n       \*\ Description: Loads the Customer Subfile from physical file\r?\n       \*\=========================================================\r?\n       C     LOADSFL       BEGSR\r?\n)(.*?)(       C                   ENDSR)"

def repl_loadsfl(m):
    orig_body = m.group(2)
    new_loadsfl = """       C                   IF        PrmAction = '2'
       C                   EXSR      LOAD_ACC_SFL
       C                   ELSE
       C                   EXSR      LOAD_CUS_SFL
       C                   ENDIF\n"""
    
    cus_sfl = "       C     LOAD_CUS_SFL  BEGSR\n" + orig_body + "       C                   ENDSR\n\n"
    
    acc_sfl = """       C     LOAD_ACC_SFL  BEGSR
       C                   EXSR      CLRSFL
       C                   Z-ADD     0             RRN
       C                   IF        MF_8 > MF_9
       C                   SETOFF                                       92        SFLDSP
       C                   EVAL      AdmMsgId='ADM0022'
       C                   CALLP     SendMsg
       C                   LEAVESR
       C                   ENDIF
       C                   EVAL      AccCount = GetAccSflData(AccArray:
       C                                        MF_1:MF_2:MF_3:MF_4:MF_5:
       C                                        MF_8:MF_9)
       C                   IF        AccCount > 0
       C                   FOR       LoopI = 1 TO AccCount
       C                   EVAL      CUSTID = AccArray(LoopI).CustId
       C                   EVAL      ACCTNO = AccArray(LoopI).AcctNo
       C                   EVAL      ACCTYP = AccArray(LoopI).AccTyp
       C                   EVAL      BALANCE = AccArray(LoopI).Balance
       C                   EVAL      ACTOPNDT = AccArray(LoopI).ActOpnDt
       C                   EVAL      ACTSTS = AccArray(LoopI).ActSts
       C                   EVAL      NOMNAME = AccArray(LoopI).NomName
       C                   EVAL      NOMREL = AccArray(LoopI).NomRel
       C                   EVAL      CRTBY = AccArray(LoopI).CrtBy
       C                   ADD       1             RRN
       C                   WRITE     ADM42SFL
       C                   ENDFOR
       C                   SETON                                        92        SFLDSP
       C                   SETON                                        93        SFLDSPCTL
       C                   EVAL      CSRRRN = 1
       C                   ELSE
       C                   SETOFF                                       92        SFLDSP
       C                   EVAL      AdmMsgId='ADM0023'
       C                   CALLP     SendMsg
       C                   ENDIF
       C                   ENDSR\n\n"""
    
    return m.group(1) + new_loadsfl + m.group(3) + "\n\n" + cus_sfl + acc_sfl

content = re.sub(pattern_loadsfl, repl_loadsfl, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated ADMINRPT.SQLRPGLE successfully.")
