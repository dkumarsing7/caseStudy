import paramiko
import time

host = 'pub400.com'
port = 2222
user = 'deepsing2'
password = '123456'

print('Connecting to IBM i to compile LOGINDSPF...')
ssh = paramiko.SSHClient()
ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
ssh.connect(host, port, user, password)

sftp = ssh.open_sftp()
sftp.put(r'd:\CASE STUDY\TRY2\LOGINDSPF.DSPF', '/home/deepsing2/LOGINDSPF.DSPF')
sftp.close()

ssh.exec_command('system "CPYFRMSTMF FROMSTMF(' + "'/home/deepsing2/LOGINDSPF.DSPF'" + ') TOMBR(' + "'/QSYS.LIB/DEEPSING2.LIB/QDDSSRC.FILE/LOGINDSPF.MBR'" + ') MBROPT(*REPLACE)"')
time.sleep(2)

print('Compiling...')
stdin, stdout, stderr = ssh.exec_command('system "CRTDSPF FILE(DEEPSING2/LOGINDSPF) SRCFILE(DEEPSING2/QDDSSRC) SRCMBR(LOGINDSPF) REPLACE(*YES)"')
print("STDOUT:", stdout.read().decode())
print("STDERR:", stderr.read().decode())

print("Checking spool files for compilation errors...")
stdin, stdout, stderr = ssh.exec_command('system "CPYSPLF FILE(LOGINDSPF) TOFILE(DEEPSING2/QDDSSRC) JOB(*) SPLNBR(*LAST) TOMBR(SPLF)"')
time.sleep(2)
stdin, stdout, stderr = ssh.exec_command('system "CPYTOSTMF FROMMBR(' + "'/QSYS.LIB/DEEPSING2.LIB/QDDSSRC.FILE/SPLF.MBR'" + ') TOSTMF(' + "'/home/deepsing2/splf.txt'" + ') STMFOPT(*REPLACE)"')
time.sleep(2)

sftp = ssh.open_sftp()
try:
    sftp.get('/home/deepsing2/splf.txt', r'd:\CASE STUDY\TRY2\splf.txt')
    print("Spool file downloaded.")
except Exception as e:
    print("Failed to get spool file:", e)
sftp.close()

ssh.close()
