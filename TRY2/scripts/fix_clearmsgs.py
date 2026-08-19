import sys

file_path = 'd:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

target = """     P ClearMsgs       B
     D ClearMsgs       PI
     C                   IF        AdmMsgPending = *OFF
     C                   RETURN
     C                   ENDIF
     C                   CALLP     ClearProgramMsgs('ADMINRPT  ')
     C                   EVAL      AdmMsgPending = *OFF
     C                   SETON                                        98        Clear SFL
     C                   EVAL      SFLPGMQ='ADMINRPT  '
     C                   WRITE     MSGCTL
     C                   SETOFF                                       98        Clear SFL
     P ClearMsgs       E"""

replacement = """     P ClearMsgs       B
     D ClearMsgs       PI
     C                   CALLP     ClearProgramMsgs('ADMINRPT  ')
     C                   EVAL      AdmMsgPending = *OFF
     P ClearMsgs       E"""

if target in content:
    content = content.replace(target, replacement)
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)
    print("Fixed ClearMsgs in ADMINRPT.SQLRPGLE")
else:
    print("Could not find the target string.")
