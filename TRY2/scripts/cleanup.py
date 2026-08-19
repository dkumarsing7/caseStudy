import paramiko

host = "pub400.com"
port = 2222
user = "deepsing2"
password = "123456"

ssh = paramiko.SSHClient()
ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
ssh.connect(host, port, user, password)

print("Deleting massive custpf.txt file...")
stdin, stdout, stderr = ssh.exec_command("rm -f /home/deepsing2/custpf.txt")
print(stdout.read().decode())

print("Clearing Spooled Files...")
stdin, stdout, stderr = ssh.exec_command("system \"DLTSPLF FILE(*SELECT) SELECT(*CURRENT)\"")
print(stdout.read().decode())
print(stderr.read().decode())

ssh.close()
