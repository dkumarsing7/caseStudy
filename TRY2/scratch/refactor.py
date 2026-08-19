import re

with open('d:/CASE STUDY/TRY2/MENUS.SQLRPGLE', 'r') as f:
    lines = f.readlines()

tags = ['Refresh', 'ShowCusMgt', 'ShowAccMgt', 'ShowLonMgt', 'ShowDeposit', 
        'ShowWithdraw', 'ShowFundTx', 'ShowCusEnq', 'ShowCusReport', 
        'ShowAccReport', 'ShowTrnReport', 'ShowLoanReport', 'ShowAudRpt', 
        'ShowUsers', 'ShowEmployees', 'ShowAudit', 'ShowReports', 
        'NewEmpSetup', 'NewCusAccStp', 'EndPgm']

in_sub = False
for i in range(len(lines)):
    line = lines[i]
    
    # Replace GOTO <tag> with EXSR <tag>
    for t in tags:
        if 'GOTO      ' + t in line:
            lines[i] = line.replace('GOTO      ' + t, 'EXSR      ' + t)
            break
            
    # Check for TAG to BEGSR
    for t in tags:
        # Match 'C     TagName       TAG'
        if re.search(r'^     C     ' + t + r'\s+TAG', line):
            lines[i] = re.sub(r'TAG$', 'BEGSR', line.rstrip()) + '\n'
            in_sub = True
            break
            
    # Check for end of subroutine
    if in_sub:
        if 'GOTO      MainLoop' in line:
            lines[i] = line.replace('GOTO      MainLoop', 'ENDSR           ')
            in_sub = False
        elif 'RETURN' in line and 'EndPgm' in tags:
            # EndPgm has RETURN instead of GOTO MainLoop
            # We need to add ENDSR after RETURN
            lines[i] = line + '     C                   ENDSR\n'
            in_sub = False

# Insert GOTO MainLoop after the outermost ENDSL (around line 177)
# Let's find the line index for MainLoop TAG
for i in range(len(lines)):
    if 'Refresh       BEGSR' in lines[i]:
        # Insert GOTO MainLoop right before this, skipping empty lines
        idx = i - 1
        while idx > 0 and lines[idx].strip() == '':
            idx -= 1
        # Now lines[idx] is the ENDSL
        lines.insert(idx + 1, '     C                   GOTO      MainLoop\n')
        break

with open('d:/CASE STUDY/TRY2/MENUS.SQLRPGLE', 'w') as f:
    f.writelines(lines)
