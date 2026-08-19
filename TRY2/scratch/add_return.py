import os

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

for i in range(len(lines)):
    if 'C                   ENDDO' in lines[i]:
        # ensure there is a RETURN right after ENDDO
        if i + 1 < len(lines) and 'RETURN' not in lines[i+1]:
            lines.insert(i+1, '     C                   RETURN\n')
            break

with open(filepath, 'w') as f:
    f.writelines(lines)
