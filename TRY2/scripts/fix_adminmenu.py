import sys
import re

file_path = 'd:/CASE STUDY/TRY2/ADMINMENU.SQLRPGLE'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Change NotReady to ShowAccReport for DSELECTION = '2' in REPORTS menu
# Look for the specific block
reports_menu_block = r"(\s+C\s+WHEN\s+MenuState = 'REPORTS'\r?\n\s+C\s+SELECT\r?\n\s+C\s+WHEN\s+DSELECTION = '1'\r?\n\s+C\s+GOTO\s+ShowCusReport\r?\n\s+C\s+WHEN\s+DSELECTION = '2'\r?\n\s+C\s+GOTO\s+)NotReady"
content = re.sub(reports_menu_block, r'\1ShowAccReport', content)

# Modify ShowCusReport to pass ActionCode = '1'
cus_report_block = r"(\s+C\s+ShowCusReport\s+TAG\r?\n\s+C\s+CLEAR\s+DSELECTION\r?\n\s+C\s+EVAL\s+ActionCode = )\*(BLANKS)"
content = re.sub(cus_report_block, r"\1'1'", content)

# Add ShowAccReport subroutine right after ShowCusReport subroutine
acc_report_sub = """
       C     ShowAccReport TAG
       C                   CLEAR                   DSELECTION
       C                   EVAL      ActionCode = '2'
       C                   EVAL      NewEmpId = *BLANKS
       C                   CALL      'ADMINRPT'
       C                   PARM                    UserId
       C                   PARM                    ActionCode
       C                   PARM                    NewEmpId
       C                   EXSR      LoadHeader
       C                   GOTO      MainLoop"""

# Find the end of ShowCusReport which ends with GOTO MainLoop
# and inject ShowAccReport
cus_report_full = r"(\s+C\s+ShowCusReport\s+TAG.*?\s+C\s+GOTO\s+MainLoop)"
content = re.sub(cus_report_full, r"\1\n" + acc_report_sub, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated ADMINMENU.SQLRPGLE successfully.")
