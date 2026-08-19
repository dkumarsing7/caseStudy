import sys
import re

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()

old_cf08 = "     A                                      CF08(08 'Filter')"
new_cf09 = "     A                                      SFLFOLD(CF09)"
content = content.replace(old_cf08, new_cf09)

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated LOGINDSPF.DSPF")
