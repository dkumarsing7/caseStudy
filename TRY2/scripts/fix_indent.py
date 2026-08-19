import sys

with open('d:/CASE STUDY/TRY2/ADMINMENU.SQLRPGLE', 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
for line in lines:
    # If the line starts with 7 spaces then C, replace with 5 spaces
    if line.startswith('       C'):
        new_lines.append(line.replace('       C', '     C', 1))
    else:
        new_lines.append(line)

with open('d:/CASE STUDY/TRY2/ADMINMENU.SQLRPGLE', 'w', encoding='utf-8') as f:
    f.writelines(new_lines)
