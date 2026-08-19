import sys
import re

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update CLRSFL
clrsfl_old = """     C     CLRSFL        BEGSR
     C                   SETON                                        90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   WRITE     ADM41CTL"""

clrsfl_new = """     C     CLRSFL        BEGSR
     C                   SETON                                        90        Clear SFL
     C                   SETOFF                                       92        SFLDSP
     C                   SETOFF                                       93        SFLDSPCTL
     C                   IF        PrmAction = '2'
     C                   WRITE     ADM42CTL
     C                   ELSE
     C                   WRITE     ADM41CTL
     C                   ENDIF"""
content = content.replace(clrsfl_old, clrsfl_new)

# 2. Update DSPSFLCTL
dsp_old = """     C     DSPSFLCTL     BEGSR
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      SFLPGMQ='ADMINRPT  '
     C                   WRITE     MSGCTL
     C                   WRITE     COMFTR
     C                   EXFMT     ADM41CTL"""

dsp_new = """     C     DSPSFLCTL     BEGSR
     C                   CALLP     GetDateTime(DDATE:DTIME)
     C                   EVAL      SFLPGMQ='ADMINRPT  '
     C                   WRITE     MSGCTL
     C                   IF        PrmAction = '2'
     C                   WRITE     COMFTR
     C                   EXFMT     ADM42CTL
     C                   ELSE
     C                   WRITE     COMFTR
     C                   EXFMT     ADM41CTL
     C                   ENDIF"""
content = content.replace(dsp_old, dsp_new)

# 3. Update Refresh
refresh_old = """     C     Refresh       TAG
     C                   EVAL      MF_1 = *BLANKS
     C                   EVAL      MF_2 = *BLANKS
     C                   EVAL      MF_3 = *BLANKS
     C                   EVAL      MF_4 = *BLANKS
     C                   EVAL      MF_5 = *BLANKS
     C                   EVAL      MF_6 = *BLANKS
     C                   EVAL      MF_8 = d'0001-01-01'
     C                   EVAL      MF_9 = %DATE()"""

refresh_new = refresh_old + """
     C                   EVAL      AF_1 = *BLANKS
     C                   EVAL      AF_2 = *BLANKS
     C                   EVAL      AF_3 = *BLANKS
     C                   EVAL      AF_4 = *BLANKS
     C                   EVAL      AF_5 = *BLANKS
     C                   EVAL      AF_8 = d'0001-01-01'
     C                   EVAL      AF_9 = %DATE()"""
content = content.replace(refresh_old, refresh_new)

# 4. Refactor LOADSFL
# We need to find the entire LOADSFL subroutine
loadsfl_start = "     C     LOADSFL       BEGSR"
dspsfl_start = "     C     DSPSFLCTL     BEGSR"

start_idx = content.find(loadsfl_start)
end_idx = content.find(dspsfl_start)

loadsfl_full = content[start_idx:end_idx]

# Replace the BEGSR of LOADSFL to LOAD_CUS_SFL
loadcus_full = loadsfl_full.replace("     C     LOADSFL       BEGSR", "     C     LOAD_CUS_SFL  BEGSR")

new_loadsfl = """     C     LOADSFL       BEGSR
     C                   IF        PrmAction = '2'
     C                   EXSR      LOAD_ACC_SFL
     C                   ELSE
     C                   EXSR      LOAD_CUS_SFL
     C                   ENDIF
     C                   ENDSR

"""

loadacc = """     C     LOAD_ACC_SFL  BEGSR
     C                   EXSR      CLRSFL
     C                   Z-ADD     0             RRN

      * Validation: From Date > To Date
     C                   IF        AF_8 > AF_9
     C                   SETOFF                                       92        SFLDSP
     C                   EVAL      AdmMsgId='ADM0022'
     C                   CALLP     SendMsg
     C                   LEAVESR
     C                   ENDIF

     C                   EVAL      AccCount = GetAccSflData(AccArray:
     C                                        AF_1:AF_2:AF_3:AF_4:AF_5:
     C                                        AF_8:AF_9)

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

     C                   IF        AF_1 <> *BLANKS
     C                   SETON                                        41
     C                   ELSE
     C                   SETOFF                                       41
     C                   ENDIF
     C                   IF        AF_2 <> *BLANKS
     C                   SETON                                        42
     C                   ELSE
     C                   SETOFF                                       42
     C                   ENDIF
     C                   IF        AF_3 <> *BLANKS
     C                   SETON                                        43
     C                   ELSE
     C                   SETOFF                                       43
     C                   ENDIF
     C                   IF        AF_4 <> *BLANKS
     C                   SETON                                        44
     C                   ELSE
     C                   SETOFF                                       44
     C                   ENDIF
     C                   IF        AF_5 <> *BLANKS
     C                   SETON                                        45
     C                   ELSE
     C                   SETOFF                                       45
     C                   ENDIF
     C                   IF        AF_8 <> d'0001-01-01' OR
     C                             AF_9 <> %DATE()
     C                   SETON                                        46
     C                   ELSE
     C                   SETOFF                                       46
     C                   ENDIF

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
     C                   ENDSR

"""

content = content[:start_idx] + new_loadsfl + loadcus_full + loadacc + content[end_idx:]

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'w', encoding='utf-8') as f:
    f.write(content)

print("ADMINRPT.SQLRPGLE updated with precise logic.")
