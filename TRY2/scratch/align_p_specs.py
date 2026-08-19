import os
import re

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

new_lines = []
tags = ['Refresh', 'ShowCusMgt', 'ShowAccMgt', 'ShowLonMgt', 'ShowDeposit', 
        'ShowWithdraw', 'ShowFundTx', 'ShowCusEnq', 'ShowCusReport', 
        'ShowAccReport', 'ShowTrnReport', 'ShowLoanReport', 'ShowAudRpt', 
        'ShowUsers', 'ShowEmployees', 'ShowAudit', 'ShowReports', 
        'NewEmpSetup', 'NewCusAccStp', 'EndPgm']

for line in lines:
    # Match '     p Name   B' or '     D Name   PI' or '     P Name   B'
    match_b = re.search(r'^     ([pP])\s+([A-Za-z0-9_]+)\s+B\s*$', line)
    match_pi = re.search(r'^     D\s+([A-Za-z0-9_]+)\s+PI\s*$', line)
    match_e = re.search(r'^     ([pP])\s+([A-Za-z0-9_]+)\s+E\s*$', line)
    
    if match_b:
        spec = match_b.group(1)
        name = match_b.group(2)
        # We want the B to start at index 23
        # index 5 is spec, index 7 is name. 23 - 7 = 16 chars for name and spaces
        new_lines.append(f'     {spec} {name:<16}B\n')
    elif match_pi:
        name = match_pi.group(1)
        new_lines.append(f'     D {name:<16}PI\n')
    elif match_e:
        spec = match_e.group(1)
        name = match_e.group(2)
        new_lines.append(f'     {spec} {name:<16}E\n')
    else:
        new_lines.append(line)

with open(filepath, 'w') as f:
    f.writelines(new_lines)
print("P/PI specs aligned.")
