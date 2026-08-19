import paramiko

host = "pub400.com"
port = 2222
user = "deepsing2"
password = "123456"

print("Connecting to IBM i...")
ssh = paramiko.SSHClient()
ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
ssh.connect(host, port, user, password)

print("Copying from QSYS.LIB to IFS...")
cmd = "system \"CPYTOSTMF FROMMBR('/QSYS.LIB/DEEPSING21.LIB/TRY2.FILE/LOGINDSPF.MBR') TOSTMF('/home/deepsing2/TRY2/LOGINDSPF.DSPF') STMFOPT(*REPLACE) STMFCCSID(1208)\""
stdin, stdout, stderr = ssh.exec_command(cmd)
print(stdout.read().decode())
print(stderr.read().decode())

print("Opening SFTP...")
sftp = ssh.open_sftp()
sftp.get("/home/deepsing2/TRY2/LOGINDSPF.DSPF", "LOGINDSPF.DSPF")
sftp.close()
ssh.close()
print("Done!")
