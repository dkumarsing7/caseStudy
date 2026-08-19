with open('LOGIN1.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
    for idx, line in enumerate(f):
        if 'LoadSecQuestion' in line or 'GetSecurityQuestion' in line or 'FPMSG' in line:
            print(f'{idx+1}: {line.strip()}')
