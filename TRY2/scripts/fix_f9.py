import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()
content = content.replace('SFLDROP(CF09)', 'SFLFOLD(CF09)')
with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.write(content)

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'r', encoding='utf-8') as f:
    content = f.read()
content = content.replace('F3=Exit F5=Refresh F8=Print', 'F3=Exit F5=Refresh F9=More Details')
with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'w', encoding='utf-8') as f:
    f.write(content)

with open('d:/CASE STUDY/TRY2/BANKMSGF.CLLE', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("""             ADDMSGD    MSGID(ADM0022) MSGF(DEEPSING21/BANKMSGF) +
                            MSG('Future date cannot be accepted.')""", """             ADDMSGD    MSGID(ADM0022) MSGF(DEEPSING21/BANKMSGF) +
                            MSG('Future date cannot be accepted.')
             ADDMSGD    MSGID(ADM0023) MSGF(DEEPSING21/BANKMSGF) +
                            MSG('No customer records found.')""")

with open('d:/CASE STUDY/TRY2/BANKMSGF.CLLE', 'w', encoding='utf-8') as f:
    f.write(content)

print("Fixes applied.")
