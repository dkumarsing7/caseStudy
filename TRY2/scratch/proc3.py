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

# First, fix Refresh ending which got mangled as "p EndPgm E"
for i in range(len(lines)):
    if 'p EndPgm      E' in lines[i]:
        # Check if we are inside Refresh block
        # We can just change it to '     p Refresh     E\n'
        # Wait, EndPgm doesn't have an E block yet, so this IS the broken Refresh one.
        lines[i] = lines[i].replace('p EndPgm      E', 'p Refresh     E')
        break

current_proc = None
for i in range(len(lines)):
    line = lines[i]
    
    # Replace BEGSR with P spec for remaining blocks
    match = re.search(r'^\s*C\s+([A-Za-z0-9_]+)\s+BEGSR', line)
    if match:
        t = match.group(1)
        if t in tags:
            lines[i] = f'     p {t:<12}B\n     D {t:<12}PI\n'
            current_proc = t
            continue
            
    # Replace ENDSR with P spec E
    if current_proc and 'ENDSR' in line:
        lines[i] = line.replace('ENDSR           ', 'ENDSR').replace('ENDSR', '').rstrip() + f'\n     p {current_proc:<12}E\n'
        current_proc = None

with open(filepath, 'w') as f:
    f.writelines(lines)
