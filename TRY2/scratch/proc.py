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

# Add PR to D specs
insert_idx = -1
for i in range(len(lines)):
    if 'ClearMsgs       PR' in lines[i]:
        insert_idx = i + 1
        break

if insert_idx != -1:
    pr_lines = []
    for t in tags:
        pr_lines.append(f'     D {t:<14}PR\n')
    # only insert if not already there
    if 'Refresh         PR' not in lines[insert_idx]:
        lines = lines[:insert_idx] + pr_lines + lines[insert_idx:]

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
        if f'{t:<14}BEGSR' in line:
            lines[i] = f'     p {t:<12}B\n     D {t:<12}PI\n'
            current_proc = t
            break
            
    # Replace ENDSR with P spec E
    if current_proc and 'ENDSR' in line:
        lines[i] = line.replace('ENDSR           ', 'ENDSR').replace('ENDSR', '').rstrip() + f'\n     p {t:<12}E\n'
        current_proc = None

with open(filepath, 'w') as f:
    f.writelines(lines)
