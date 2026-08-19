import sys
import re

with open('C:/Users/deepak/.gemini/antigravity-ide/brain/30ea5a2a-df66-44f8-a157-a9a41d9040ca/.system_generated/tasks/task-4703.log', 'r', encoding='utf-8') as f:
    lines = f.readlines()

out_lines = []
started = False

for line in lines:
    if 'Data Description Source' in line:
        started = True
        continue
    if started and 'E N D   O F   S O U R C E' in line:
        break
    if started:
        if line.startswith('*'):
            continue
        m = re.match(r'^\s*\d+\s+(.*)', line)
        if m:
            out_lines.append(m.group(1).rstrip() + '\n')

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.writelines(out_lines)

print("Restored " + str(len(out_lines)) + " lines.")
