import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    lines = f.readlines()

out = []
for line in lines:
    if line.strip():
        # if the line doesn't start with '     A' or '     *', add 5 spaces
        if not (line.startswith('     ') or line.startswith('*')):
            out.append('     ' + line)
        else:
            out.append(line)
    else:
        out.append(line)

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.writelines(out)

print("Added spaces.")
