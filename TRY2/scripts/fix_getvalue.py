import sys

with open('d:/CASE STUDY/TRY2/PRCADM.RPGLE', 'r', encoding='utf-8') as f:
    content = f.read()

if 'GetValue' not in content:
    insert_text = """      /IF NOT DEFINED(GETVALUE_PR)
      /DEFINE GETVALUE_PR
     D GetValue        PR           500A   VARYING EXTPROC('GETVALUE')
     D  File                        128A   VARYING CONST
     D  Field                       128A   VARYING CONST
     D  KeyFld                      128A   VARYING CONST
     D  KeyVal                      500A   VARYING CONST
      /ENDIF
"""
    content = content + "\n" + insert_text

with open('d:/CASE STUDY/TRY2/PRCADM.RPGLE', 'w', encoding='utf-8') as f:
    f.write(content)


with open('d:/CASE STUDY/TRY2/PRCLGN.RPGLE', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("""  Dcl-Pr GetValue Varchar(500) ExtProc('GETVALUE');
     pTable        Varchar(128) Const;
     pSelectCol    Varchar(128) Const;
     pWhereCol     Varchar(128) Const;
     pWhereValue   Varchar(500) Const;
  End-Pr;""", """      /IF NOT DEFINED(GETVALUE_PR)
      /DEFINE GETVALUE_PR
  Dcl-Pr GetValue Varchar(500) ExtProc('GETVALUE');
     pTable        Varchar(128) Const;
     pSelectCol    Varchar(128) Const;
     pWhereCol     Varchar(128) Const;
     pWhereValue   Varchar(500) Const;
  End-Pr;
      /ENDIF""")

with open('d:/CASE STUDY/TRY2/PRCLGN.RPGLE', 'w', encoding='utf-8') as f:
    f.write(content)

print("GetValue fixed.")
