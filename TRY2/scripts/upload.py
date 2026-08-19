import paramiko
import os
import sys

host = "pub400.com"
port = 2222
user = "deepsing2"
password = "123456"

exts = ['.sqlrpgle', '.rpgle', '.clle', '.dspf', '.prtf']
files_to_upload = [
    f for f in os.listdir(r'D:/CASE STUDY/TRY2')
    if os.path.isfile(os.path.join(r'D:/CASE STUDY/TRY2', f)) and any(f.lower().endswith(ext) for ext in exts)
]

def run():
    print("Connecting to IBM i...")
    ssh = paramiko.SSHClient()
    ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    ssh.connect(host, port, user, password)
    
    print("Opening SFTP...")
    sftp = ssh.open_sftp()
    
    remote_dir = "/home/deepsing2/TRY2"
    
    try:
        sftp.mkdir(remote_dir)
    except IOError:
        pass # Directory likely exists
        
    for file in files_to_upload:
        local_path = os.path.join(r'D:/CASE STUDY/TRY2', file)
        remote_path = f"{remote_dir}/{file}"
        print(f"Uploading {file} to {remote_path}...")
        sftp.put(local_path, remote_path)
        
        # Then convert to QSYS.LIB
        mbr_name = file.split('.')[0]
        ext = file.split('.')[1]
        print(f"Copying to DEEPSING21/TRY2({mbr_name})...")
        
        # First try to add the physical file member (ignore error if it exists)
        ext_upper = ext.upper()
        src_type = "SQLRPGLE" if ext_upper == "SQLRPGLE" else ("RPGLE" if ext_upper == "RPGLE" else ("CLLE" if ext_upper == "CLLE" else ("DSPF" if ext_upper == "DSPF" else "PRTF")))
        dlt_cmd = f"system \"RMVM FILE(DEEPSING21/TRY2) MBR({mbr_name})\""
        ssh.exec_command(dlt_cmd)
        add_cmd = f"system \"ADDPFM FILE(DEEPSING21/TRY2) MBR({mbr_name}) SRCTYPE({src_type})\""
        ssh.exec_command(add_cmd)

        cmd = f"system \"CPYFRMSTMF FROMSTMF('{remote_path}') TOMBR('/QSYS.LIB/DEEPSING21.LIB/TRY2.FILE/{mbr_name}.MBR') MBROPT(*REPLACE)\""
        stdin, stdout, stderr = ssh.exec_command(cmd)
        err = stderr.read().decode().strip()
        out = stdout.read().decode().strip()
        if err:
            print(f"Error copying {file}: {err}")
        if out:
            print(f"Output copying {file}: {out}")

    print("Executing Build Script...")
    stdin, stdout, stderr = ssh.exec_command("system \"CALL DEEPSING21/BUILD\"")
    print(stdout.read().decode())
    print(stderr.read().decode())
    
    print("Compiling BANKMSGF...")
    stdin, stdout, stderr = ssh.exec_command("system \"CRTBNDCL PGM(DEEPSING21/BANKMSGF) SRCFILE(DEEPSING21/TRY2) SRCMBR(BANKMSGF) REPLACE(*YES) DBGVIEW(*SOURCE)\"")
    print(stdout.read().decode())
    print(stderr.read().decode())
    
    print("Running BANKMSGF...")
    stdin, stdout, stderr = ssh.exec_command("system \"CALL DEEPSING21/BANKMSGF\"")
    print(stdout.read().decode())
    print(stderr.read().decode())
    
    sftp.close()
    ssh.close()
    print("Done!")

if __name__ == "__main__":
    run()
