import os

build_file = 'd:/CASE STUDY/TRY2/BUILD.CLLE'
with open(build_file, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("REPLACE(*YES)", "REPLACE(*YES) DBGVIEW(*SOURCE)")

with open(build_file, 'w', encoding='utf-8') as f:
    f.write(content)

upload_file = 'd:/CASE STUDY/TRY2/upload.py'
with open(upload_file, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("REPLACE(*YES)", "REPLACE(*YES) DBGVIEW(*SOURCE)")

with open(upload_file, 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated BUILD.CLLE and upload.py")
