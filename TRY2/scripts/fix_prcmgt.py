import sys
import re

file_path = 'd:/CASE STUDY/TRY2/PRCMGT.RPGLE'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add AccSflData_t
acc_sfl_ds = """
     D AccSflData_t    DS                  QUALIFIED TEMPLATE
     D   CustId                       8A
     D   AcctNo                       7A
     D   AccTyp                      10A
     D   Balance                     10P 2
     D   ActOpnDt                      D
     D   ActSts                       1A
     D   NomName                     25A
     D   NomRel                      10A
     D   CrtBy                       20A
"""

# Find CusSflData_t definition and insert before it
pattern_cus = r"(     D CusSflData_t    DS                  QUALIFIED TEMPLATE)"
content = re.sub(pattern_cus, acc_sfl_ds + r"\n\1", content)

# Add GetAccSflData prototype
acc_sfl_pr = """
     D GetAccSflData   PR            10I 0
     D  OutArray                           LIKEDS(AccSflData_t) DIM(9999)
     D  InpCustId                     8A   CONST OPTIONS(*NOPASS)
     D  InpAcctNo                     7A   CONST OPTIONS(*NOPASS)
     D  InpAccTyp                    10A   CONST OPTIONS(*NOPASS)
     D  InpActOpnDt                   10A   CONST OPTIONS(*NOPASS)
     D  InpActSts                     1A   CONST OPTIONS(*NOPASS)
     D  InpFromDt                      D   CONST OPTIONS(*NOPASS)
     D  InpToDt                        D   CONST OPTIONS(*NOPASS)
"""

# Find GetCusSflData definition and insert before it
pattern_getcus = r"(     D GetCusSflData   PR            10I 0)"
content = re.sub(pattern_getcus, acc_sfl_pr + r"\n\1", content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated PRCMGT.RPGLE successfully.")
