import sys

file_path = 'd:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

target = """     C                   ELSE
     C                   SETOFF                                       92        SFLDSP
     C                   EVAL      AdmMsgId='ADM0023'"""

replacement = """     C                   ELSE
     C                   SETOFF                                       92        SFLDSP
     C                   SETON                                        93        SFLDSPCTL
     C                   EVAL      AdmMsgId='ADM0023'"""

if target in content:
    content = content.replace(target, replacement)
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    print("Fixed ADMINRPT.SQLRPGLE")
else:
    print("Could not find the target string.")
