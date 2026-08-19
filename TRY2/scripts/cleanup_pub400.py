import paramiko

host = 'pub400.com'
port = 2222
user = 'deepsing2'
password = '123456'

ssh = paramiko.SSHClient()
ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
ssh.connect(host, port, user, password)

print('Clearing QPRINT...')
ssh.exec_command('system "CLROUTQ OUTQ(QPRINT)"')
print('Clearing QEZJOBLOG...')
ssh.exec_command('system "CLROUTQ OUTQ(QEZJOBLOG)"')
print('Done!')
