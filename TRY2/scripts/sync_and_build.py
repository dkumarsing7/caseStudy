import paramiko
import os

host = "pub400.com"
port = 2222
user = "deepsing2"
password = "123456"

files_to_sync = ['ADMINEMP.SQLRPGLE', 'ADMINUSR.SQLRPGLE', 'ADMINAUD.SQLRPGLE', 'BOFCUS.SQLRPGLE', 'bofacc.sqlrpgle', 'boflon.sqlrpgle']

print("Connecting to PUB400...")
ssh = paramiko.SSHClient()
ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
ssh.connect(host, port, user, password)

sftp = ssh.open_sftp()
remote_dir = "/home/deepsing2/TRY2"

for file in files_to_sync:
    local_path = os.path.join(r'D:/CASE STUDY/TRY2', file)
    remote_path = f"{remote_dir}/{file}"
    print(f"Uploading {file}...")
    sftp.put(local_path, remote_path)
    
    mbr_name = file.split('.')[0].upper()
    src_type = "SQLRPGLE"
    
    ssh.exec_command(f'system "ADDPFM FILE(DEEPSING21/TRY2) MBR({mbr_name}) SRCTYPE({src_type})"')
    cmd = f'system "CPYFRMSTMF FROMSTMF(\'{remote_path}\') TOMBR(\'/QSYS.LIB/DEEPSING21.LIB/TRY2.FILE/{mbr_name}.MBR\') MBROPT(*REPLACE)"'
    stdin, stdout, stderr = ssh.exec_command(cmd)
    stdout.read()

print("Triggering BUILD...")
stdin, stdout, stderr = ssh.exec_command('system "CALL DEEPSING21/BUILD"')
out = stdout.read().decode()
err = stderr.read().decode()

print("BUILD Output:\n", out)
if err:
    print("BUILD Errors:\n", err)

sftp.close()
ssh.close()
print("ALL DONE!")
