import os
import re

filepath = 'd:/CASE STUDY/TRY2/MENUS.SQLRPGLE'
with open(filepath, 'r') as f:
    lines = f.readlines()

new_lines = []
for line in lines:
    if 'P MainLoop        B' in line:
        continue
    if 'D MainLoop        PI' in line:
        new_lines.append('     C                   DOU       *INLR = *ON\n')
        continue
    if 'CALLP     MainLoop' in line:
        continue
    if 'P MainLoop        E' in line:
        new_lines.append('     C                   ENDDO\n')
        continue
    new_lines.append(line)

with open(filepath, 'w') as f:
    f.writelines(new_lines)
