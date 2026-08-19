import os

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

for i in range(len(lines)):
    if 'EndPgm       BEGSR' in lines[i]:
        # find RETURN
        for j in range(i, i+5):
            if 'RETURN' in lines[j]:
                lines.insert(j+1, '     C                   ENDSR\n')
                break
        break

with open(filepath, 'w') as f:
    f.writelines(lines)
