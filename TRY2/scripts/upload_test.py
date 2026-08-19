import os
import subprocess
import time

ftp_script = """open pub400.com
user deepsing21 Password123
quote site namefmt 1
put TESTFOLD.DSPF /QSYS.LIB/DEEPSING21.LIB/QDDSSRC.FILE/TESTFOLD.MBR
quit
"""

with open('ftp_test.txt', 'w') as f:
    f.write(ftp_script)

os.system('ftp -n -s:ftp_test.txt')
print("Uploaded.")
