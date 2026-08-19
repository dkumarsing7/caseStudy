import paramiko

host = "pub400.com"
port = 2222
user = "deepsing2"
password = "123456"

ssh = paramiko.SSHClient()
ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
ssh.connect(host, port, user, password)

cmd = "QSH CMD('db2 \"SELECT COLUMN_NAME, DATA_TYPE, LENGTH FROM QSYS2.SYSCOLUMNS WHERE TABLE_SCHEMA = ''DEEPSING21'' AND TABLE_NAME = ''CUSTPF''\" > /home/deepsing2/custpf.txt')"
stdin, stdout, stderr = ssh.exec_command(f"system \"{cmd}\"")
print(stdout.read().decode())

stdin, stdout, stderr = ssh.exec_command("cat /home/deepsing2/custpf.txt")
print("CUSTPF columns:\n", stdout.read().decode())

ssh.close()
