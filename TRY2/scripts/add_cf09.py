import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("     A                                      CF08(08 'New Emp Setup')", "     A                                      CF08(08 'New Emp Setup')\n     A                                      CF09(09 'Ignore')")

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.write(content)

print("Added CF09 to MSGCTL.")
