
import sys

def process(filepath):
    with open(filepath, 'r') as f:
        lines = f.readlines()
        
    out = []
    i = 0
    while i < len(lines):
        line = lines[i]
        
        # 1. Update DSPSFLCTL
        if 'WRITE     MSGCTL' in line:
            out.append(line)
            out.append('     C                   EXSR      LoadFooter\n')
            i += 1
            continue
            
        # 2. Update LoadHeader & add LoadFooter
        if 'EVAL      DCOMFTR =' in line and 'F3=Exit' in line and not 'Less' in line:
            if 'PrmAction = \'2\'' in lines[i-3] or 'PrmAction = \'2\'' in lines[i-2] or 'PrmAction = \'2\'' in lines[i-1]:
                # In LoadHeader (Account report branch)
                out.append('     C                   EXSR      LoadFooter\n')
                i += 1
                continue
            elif 'PrmAction = \'2\'' in lines[i-4] or 'PrmAction = \'2\'' in lines[i-5]:
                # In LoadHeader (Customer report branch)
                i += 1
                continue
            else:
                # In F9 branch
                out.append(line)
                i += 1
                continue
                
        if 'EVAL      DCOMFTR =' in line and 'Less Details' in line:
            # In F9 branch, skip this line
            i += 1
            continue
            
        if 'ENDSR' in line and 'EVAL      MF_9 = %DATE()' in lines[i-1]:
            # End of LoadHeader, add LoadFooter subroutine after
            out.append(line)
            out.append('\n')
            out.append('      *=========================================================\n')
            out.append('      * Subroutine: LoadFooter\n')
            out.append('      *=========================================================\n')
            out.append('     C     LoadFooter    BEGSR\n')
            out.append('     C                   IF        PrmAction = \'2\'\n')
            out.append('     C                   EVAL      DCOMFTR = \'F3=Exit F5=Refresh\'\n')
            out.append('     C                   ELSE\n')
            out.append('     C                   IF        *IN49 = *ON\n')
            out.append('     C                   EVAL      DCOMFTR = \'F3=Exit F5=Refresh F9=More Details\'\n')
            out.append('     C                   ELSE\n')
            out.append('     C                   EVAL      DCOMFTR = \'F3=Exit F5=Refresh F9=Less Details\'\n')
            out.append('     C                   ENDIF\n')
            out.append('     C                   ENDIF\n')
            out.append('     C                   ENDSR\n')
            i += 1
            continue
            
        out.append(line)
        i += 1
        
    with open(filepath, 'w') as f:
        f.writelines(out)

process('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE')
