import paramiko
import sys
import time

host = "pub400.com"
port = 2222
user = "deepsing2"
password = "123456"

def run():
    ssh = paramiko.SSHClient()
    ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    ssh.connect(host, port, user, password)
    
    sftp = ssh.open_sftp()
    import os
    local_path = os.path.join(os.path.dirname(__file__), "ADMINRPT.SQLRPGLE")
    remote_path = "/home/deepsing2/TRY2/ADMINRPT.SQLRPGLE"
    sftp.put(local_path, remote_path)
    sftp.close()

    cmd1 = "system \"CPYFRMSTMF FROMSTMF('/home/deepsing2/TRY2/ADMINRPT.SQLRPGLE') TOMBR('/QSYS.LIB/DEEPSING21.LIB/TRY2.FILE/ADMINRPT.MBR') MBROPT(*REPLACE)\""
    ssh.exec_command(cmd1)

    cmd = "system \"CRTSQLRPGI OBJ(DEEPSING21/ADMINRPT) SRCFILE(DEEPSING21/TRY2) SRCMBR(ADMINRPT) OBJTYPE(*PGM) REPLACE(*YES)\""
    stdin, stdout, stderr = ssh.exec_command(cmd)
    out = stdout.read().decode().strip()
    err = stderr.read().decode().strip()
    print("STDOUT:", out)
    print("STDERR:", err)

if __name__ == "__main__":
    run()
