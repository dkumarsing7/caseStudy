import sys

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("     C                   EVAL      DCOMFTR = 'F3=Exit F5=Refresh F9=More Details'", "     C                   EVAL      DCOMFTR = 'F3=Exit F5=Refresh F9=More Dtl'")

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'w', encoding='utf-8') as f:
    f.write(content)

print("Fixed ADMINRPT apostrophe limit.")
