import sys
import re

files = [
    'd:/CASE STUDY/TRY2/PRCMGT.RPGLE',
    'd:/CASE STUDY/TRY2/MGTSRV.SQLRPGLE'
]

for file_path in files:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # The 10A is shifted by 1 space. So we remove one space.
    content = content.replace("InpActOpnDt                   10A", "InpActOpnDt                  10A")
    
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)

print("Fixed RPGLE columns successfully.")
