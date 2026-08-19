import os

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

new_lines = []
for line in lines:
    if 'p Refresh     B' in line or 'p Refresh         B' in line:
        new_lines.append('     C                   ENDDO\n     C                   RETURN\n\n')
    new_lines.append(line)

with open(filepath, 'w') as f:
    f.writelines(new_lines)
print("ENDDO inserted.")
