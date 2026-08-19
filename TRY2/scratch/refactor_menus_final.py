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

# Let's locate where to put the prototypes (after ClearMsgs PR)
insert_pr_idx = -1
for i in range(len(lines)):
    if 'ClearMsgs       PR' in lines[i]:
        insert_pr_idx = i + 1
        break

current_proc = None

i = 0
while i < len(lines):
    line = lines[i]
    
    # 1. MainLoop TAG -> DOW *INLR = *OFF
    if 'MainLoop      TAG' in line:
        new_lines.append('     C                   DOW       *INLR = *OFF\n')
        i += 1
        continue
        
    # 2. GOTO MainLoop -> remove (unless it's in the middle, but here we just ignore it because we are inside a loop)
    # But wait, if we are inside a procedure, we replace GOTO MainLoop with the end of procedure 'p <procname> E'
    if 'GOTO      MainLoop' in line:
        if current_proc:
            new_lines.append(f'     p {current_proc:<12}E\n')
            current_proc = None
        # if not in a procedure (e.g. inside main loop), we just ignore the GOTO MainLoop
        i += 1
        continue
        
    # 3. IF-ELSE block to SELECT-WHEN in main loop (*IN03 block)
    if "*IN03 = *ON" in line:
        new_lines.append(line)
        # We expect:
        # C                   IF        UserRole = 'ADMIN' AND MenuState = 'REPORTS'
        # C                   EVAL      MenuState = 'MAIN'
        # C                   CALLP     LoadHeader
        # C                   GOTO      MainLoop
        # C                   ELSE
        # C                   GOTO      MainLoop
        # C                   ENDIF
        if (i + 7 < len(lines) and 
            "IF        UserRole = 'ADMIN' AND MenuState = 'REPORTS'" in lines[i+1] and
            "EVAL      MenuState = 'MAIN'" in lines[i+2] and
            "CALLP     LoadHeader" in lines[i+3] and
            "GOTO      MainLoop" in lines[i+4] and
            "ELSE" in lines[i+5] and
            "GOTO      MainLoop" in lines[i+6] and
            "ENDIF" in lines[i+7]):
            new_lines.append("     C                   SELECT\n")
            new_lines.append("     C                   WHEN      UserRole = 'ADMIN' AND MenuState = 'REPORTS'\n")
            new_lines.append("     C                   EVAL      MenuState = 'MAIN'\n")
            new_lines.append("     C                   CALLP     LoadHeader\n")
            new_lines.append("     C                   ENDSL\n")
            i += 8
            continue

    # 4. IF-ELSE block to SELECT-WHEN in NewEmpSetup and NewCusAccStp
    if "IF        ActionCode <> 'Y'" in line:
        else_idx = -1
        endif_idx = -1
        for j in range(i+1, i+20):
            if "ELSE" in lines[j]:
                else_idx = j
            if "ENDIF" in lines[j]:
                endif_idx = j
                break
        if else_idx != -1 and endif_idx != -1:
            new_lines.append("     C                   SELECT\n")
            new_lines.append("     C                   WHEN      ActionCode <> 'Y'\n")
            for k in range(i+1, else_idx):
                new_lines.append(lines[k])
            new_lines.append("     C                   OTHER\n")
            for k in range(else_idx+1, endif_idx):
                new_lines.append(lines[k])
            new_lines.append("     C                   ENDSL\n")
            i = endif_idx + 1
            continue

    # 5. GOTO <proc> -> CALLP <proc>
    goto_match = re.search(r'^\s*C\s+GOTO\s+([A-Za-z0-9_]+)', line)
    if goto_match:
        target = goto_match.group(1)
        if target in tags:
            new_line = line.replace('GOTO      ' + target, 'CALLP     ' + target)
            new_line = re.sub(r'GOTO\s+' + target, 'CALLP     ' + target, new_line)
            new_lines.append(new_line)
            i += 1
            continue

    # 6. TAG to Procedure spec
    tag_match = re.search(r'^\s*C\s+([A-Za-z0-9_]+)\s+TAG', line)
    if tag_match:
        t = tag_match.group(1)
        if t in tags:
            new_lines.append(f'     p {t:<12}B\n     D {t:<12}PI\n')
            current_proc = t
            i += 1
            continue

    # 7. End of Main Loop (before Refresh proc starts)
    if 'Refresh       TAG' in line:
        new_lines.append('     C                   ENDDO\n     C                   RETURN\n\n')
        new_lines.append(f'     p Refresh     B\n     D Refresh     PI\n')
        current_proc = 'Refresh'
        i += 1
        continue

    # 8. EndPgm procedure body and ending
    if current_proc == 'EndPgm' and 'RETURN' in line:
        new_lines.append(line)
        new_lines.append(f'     p EndPgm      E\n')
        current_proc = None
        i += 1
        continue

    new_lines.append(line)
    i += 1

# Insert prototypes in D-specs
if insert_pr_idx != -1:
    pr_lines = []
    for t in tags:
        pr_lines.append(f'     D {t:<14}PR\n')
    new_lines = new_lines[:insert_pr_idx] + pr_lines + new_lines[insert_pr_idx:]

with open(filepath, 'w') as f:
    f.writelines(new_lines)
print("Refactoring complete.")
