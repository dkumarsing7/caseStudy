import os

def fix_adminusr_all_updates():
    with open('ADMINUSR.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        lines = f.readlines()
        
    new_lines = []
    for line in lines:
        if "UPDATE    ADM1SFL" in line:
            # check if previous line is already calling SetSflCol
            # if not, add it
            if new_lines and "SetSflCol" not in new_lines[-1]:
                # Insert EXSR SetSflCol before UPDATE ADM1SFL
                indent = "     C                   "
                new_lines.append(f"{indent}EXSR      SetSflCol\n")
        new_lines.append(line)
        
    with open('ADMINUSR.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.writelines(new_lines)
    print('All UPDATE ADM1SFL calls in ADMINUSR prefixed with EXSR SetSflCol')

def fix_adminemp_all_updates():
    with open('ADMINEMP.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        lines = f.readlines()
        
    new_lines = []
    for line in lines:
        if "UPDATE    ADM2SFL" in line:
            if new_lines and "SetSflCol" not in new_lines[-1]:
                indent = "     C                   "
                new_lines.append(f"{indent}EXSR      SetSflCol\n")
        new_lines.append(line)
        
    with open('ADMINEMP.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.writelines(new_lines)
    print('All UPDATE ADM2SFL calls in ADMINEMP prefixed with EXSR SetSflCol')

if __name__ == '__main__':
    fix_adminusr_all_updates()
    fix_adminemp_all_updates()
