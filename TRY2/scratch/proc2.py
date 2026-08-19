import os
import re

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

tags = ['Refresh', 'ShowCusMgt', 'ShowAccMgt', 'ShowLonMgt', 'ShowDeposit', 
        'ShowWithdraw', 'ShowFundTx', 'ShowCusEnq', 'ShowCusReport', 
        'ShowAccReport', 'ShowTrnReport', 'ShowLoanReport', 'ShowAudRpt', 
        'ShowUsers', 'ShowEmployees', 'ShowAudit', 'ShowReports', 
        'NewEmpSetup', 'NewCusAccStp', 'EndPgm']

current_proc = None
for i in range(len(lines)):
    line = lines[i]
    
    # Replace EXSR with CALLP
    for t in tags:
        if f'EXSR      {t}' in line:
            lines[i] = line.replace(f'EXSR      {t}', f'CALLP     {t}')
            break
            
    # Replace BEGSR with P spec
    for t in tags:
        if re.search(r'^\s*C\s+' + t + r'\s+BEGSR', line):
            lines[i] = f'     p {t:<12}B\n     D {t:<12}PI\n'
            current_proc = t
            break
            
    # Replace ENDSR with P spec E
    if current_proc and 'ENDSR' in line:
        lines[i] = line.replace('ENDSR           ', 'ENDSR').replace('ENDSR', '').rstrip() + f'\n     p {current_proc:<12}E\n'
        current_proc = None

with open(filepath, 'w') as f:
    f.writelines(lines)
