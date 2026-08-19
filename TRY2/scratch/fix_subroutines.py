import os

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

refresh_idx = 0
for i in range(len(lines)):
    if 'Refresh       BEGSR' in lines[i]:
        refresh_idx = i
        break

for i in range(refresh_idx, len(lines)):
    if 'GOTO      MainLoop' in lines[i]:
        lines[i] = lines[i].replace('GOTO      MainLoop', 'ENDSR           ')

with open(filepath, 'w') as f:
    f.writelines(lines)
