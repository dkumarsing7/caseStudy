import sys

with open('d:/CASE STUDY/TRY2/scripts/upload.py', 'r') as f:
    content = f.read()

content = content.replace("os.path.dirname(__file__)", "r'D:/CASE STUDY/TRY2'")

with open('d:/CASE STUDY/TRY2/scripts/upload.py', 'w') as f:
    f.write(content)
