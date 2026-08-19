with open(r'd:\CASE STUDY\TRY2\BOFCUS.SQLRPGLE', 'rb') as f:
    content = f.read().decode('utf-8', errors='ignore')

content = content.replace("AdmMsgId = 'ADM0033';", "AdmMsgId = 'ADM0036';")

with open(r'd:\CASE STUDY\TRY2\BOFCUS.SQLRPGLE', 'wb') as f:
    f.write(content.encode('utf-8'))

print("Updated BOFCUS.SQLRPGLE date message IDs successfully.")
