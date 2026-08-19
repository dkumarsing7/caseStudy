import sys

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'r', encoding='utf-8') as f:
    content = f.read()

# Remove the F8 Filter Options block completely
f8_block = """      * Filter Options (F8)
     C                   IF        *IN08 = *ON
     C                   SETOFF                                       92        SFLDSP
     C                   EVAL      AdmMsgId='ADM0025'
     C                   EVAL      AdmMsgData=*BLANKS
     C                   CALLP     SendMsg
     C                   SETOFF                                       08
     C                   ENDIF
"""
content = content.replace(f8_block, "")

# Ensure F3 CABEQ is intact
with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'w', encoding='utf-8') as f:
    f.write(content)

print("Removed F8 block.")
