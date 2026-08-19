import os

# Create 30 records for each table in data.sql with expanded LOANTYP values (<= 10 chars)

roles = ['ADMIN', 'BANK OFFICER', 'CASHIER']
desgs = ['ADMIN', 'CASHIER', 'BANK OFFICER', 'CLERK', 'BRANCH MANAGER', 'LOAN OFFICER', 'IT SUPPORT']
secqs = [
    ("01", "WHAT WAS THE NAME OF YOUR FIRST PET?", "A"),
    ("02", "WHAT IS YOUR MOTHER'S MAIDEN NAME?", "A"),
    ("03", "WHAT CITY WERE YOU BORN IN?", "A"),
    ("04", "WHAT WAS THE MAKE OF YOUR FIRST CAR?", "A"),
    ("05", "WHAT IS YOUR FAVORITE BOOK?", "A")
]

emp_names = [
    "JOHN DOE", "JANE SMITH", "MICHAEL BROWN", "EMILY DAVIS", "WILLIAM WILSON",
    "OLIVIA TAYLOR", "JAMES ANDERSON", "SOPHIA THOMAS", "BENJAMIN JACKSON", "ISABELLA WHITE",
    "LUCAS HARRIS", "MIA MARTIN", "ETHAN CLARK", "AVA RODRIGUEZ", "ALEXANDER LEWIS",
    "CHARLOTTE LEE", "DANIEL WALKER", "AMELIA HALL", "MATTHEW ALLEN", "HARPER YOUNG",
    "HENRY HERNANDEZ", "EVELYN KING", "JOSEPH WRIGHT", "ABIGAIL SCOTT", "SAMUEL TORRES",
    "EMMA NGUYEN", "DAVID HILL", "ELIZABETH FLORES", "LOGAN GREEN", "SOFIA ADAMS"
]

addresses = [
    "123 MAIN ST, NY", "456 ELM ST, CA", "789 OAK AVE, TX", "321 PINE RD, FL", "654 CEDAR LN, WA",
    "987 BIRCH DR, IL", "147 MAPLE ST, OH", "258 ASH WAY, GA", "369 SPRUCE CT, NC", "159 WALNUT BLVD, MI",
    "753 WILLOW DR, PA", "951 CHERRY ST, VA", "147 POPLAR ST, CO", "258 CHESTNUT DR, OR", "369 HICKORY AVE, AZ",
    "741 CYPRESS LN, NV", "852 MAGNOLIA RD, SC", "963 BEECH ST, TN", "159 ALDER CT, WI", "357 SEQUOIA DR, UT",
    "468 REDWOOD AVE, KY", "579 PALM ST, AL", "680 SYCAMORE RD, OK", "791 CYPRESS DR, KS", "802 PINE ST, IA",
    "913 MAPLE AVE, ID", "024 ELM LN, NH", "135 OAK CT, VT", "246 CEDAR DR, ME", "357 BIRCH RD, NM"
]

emp_desgs = [
    "ADMIN", "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER",
    "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER",
    "CASHIER", "BANK OFFICER", "ADMIN", "CASHIER", "BANK OFFICER",
    "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER",
    "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER",
    "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER"
]

emp_roles = [
    "ADMIN", "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER",
    "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER",
    "CASHIER", "BANK OFFICER", "ADMIN", "CASHIER", "BANK OFFICER",
    "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER",
    "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER",
    "CASHIER", "BANK OFFICER", "CASHIER", "BANK OFFICER", "CASHIER"
]

customer_names = [
    "ALICE WONDERLAND", "BOB BUILDER", "CHARLIE BROWN", "DAVID COPPERFIELD", "EMMA WATSON",
    "FRANK SINATRA", "GRACE HOPPER", "HENRY FORD", "ISABELLA SWAN", "JACK SPARROW",
    "KAREN SMITH", "LEONARDO DICAPRIO", "MARGARET THATCHER", "NEIL ARMSTRONG", "OPRAH WINFREY",
    "PETER PARKER", "QUEEN ELIZABETH", "ROBERT DOWNEY", "SERENA WILLIAMS", "TOM HANKS",
    "UNA STUBBS", "VICTOR HUGO", "WALT DISNEY", "XAVIER CHARLES", "YOKO ONO",
    "ZACK SNYDER", "ARTHUR PENDELTON", "BEATRICE POTTER", "CHRISTOPHER NOLAN", "DIANA PRINCE"
]

cities = [
    "NEW YORK", "CHICAGO", "AUSTIN", "SEATTLE", "BOSTON",
    "MIAMI", "DENVER", "DALLAS", "PHOENIX", "ORLANDO",
    "ATLANTA", "LA", "SAN FRANCISCO", "HOUSTON", "PHILADELPHIA",
    "SAN DIEGO", "SAN JOSE", "BALTIMORE", "CHARLOTTE", "DETROIT",
    "MEMPHIS", "NASHVILLE", "LOUISVILLE", "MILWAUKEE", "PORTLAND",
    "LAS VEGAS", "ALBUQUERQUE", "TUCSON", "SACRAMENTO", "MINNEAPOLIS"
]

sec_ans = [
    "FLUFFY", "SMITH", "NEW YORK", "HONDA", "1984",
    "MAX", "BROWN", "CHICAGO", "TOYOTA", "HARRY POTTER",
    "BUDDY", "MILLER", "AUSTIN", "FORD", "LORD OF RINGS",
    "CHARLIE", "DAVIS", "SEATTLE", "CHEVY", "THE HOBBIT",
    "BELLA", "WILSON", "BOSTON", "NISSAN", "MOCKINGBIRD",
    "LUCY", "TAYLOR", "MIAMI", "BMW", "GATSBY"
]

def make_sql(lib_name):
    lines = []
    lines.append(f"-- 1. ROLEPF: The 3 requested roles")
    lines.append(f"INSERT INTO {lib_name}.ROLEPF (ROLENAME) VALUES ")
    lines.append("('ADMIN'),\n('BANK OFFICER'), \n('CASHIER');\n")

    lines.append(f"-- 2. DESGPF: Roles as designations + a few extra realistic ones")
    lines.append(f"INSERT INTO {lib_name}.DESGPF (DESGNAME) VALUES ")
    lines.append("('ADMIN'), \n('CASHIER'), \n('BANK OFFICER'),\n('CLERK'),\n('BRANCH MANAGER'),\n('LOAN OFFICER'),\n('IT SUPPORT');\n")

    lines.append(f"-- 3. PFSECQ: 5 Security Questions (UPPERCASE)")
    lines.append(f"INSERT INTO {lib_name}.SECQPF (SECQID, SECQUES, SECQSTS) VALUES ")
    q_vals = []
    for qid, qtxt, qsts in secqs:
        q_vals.append(f"('{qid}', '{qtxt}', '{qsts}')")
    lines.append(",\n".join(q_vals) + ";\n")

    # 4. EMPPF (30 records)
    lines.append(f"-- 4. EMPPF: 30 Realistic Employee Records (UPPERCASE)")
    lines.append(f"INSERT INTO {lib_name}.EMPPF (EMPID, EMPNAME, EMPMAIL, EMPPHN, EMPDESG, EMPJOIN, EMPSTS, EMPADDR, EMPAADHR) VALUES ")
    emp_rows = []
    for i in range(1, 31):
        emp_id = f"EMP{i:05d}"
        name = emp_names[i-1]
        mail = f"{name.split()[0]}.{name.split()[1]}@BANK.COM"
        phn = f"{9876543210 - (i*111111) % 1000000000:010d}"
        desg = emp_desgs[i-1]
        join_dt = f"2023-{(i%12)+1:02d}-{(i%28)+1:02d}"
        sts = 'I' if i in [11, 23] else 'A'
        addr = addresses[i-1]
        aadhr = f"{123456789012 + i*1111111111:012d}"
        emp_rows.append(f"('{emp_id}', '{name}', '{mail}', '{phn}', '{desg}', '{join_dt}', '{sts}', '{addr}', '{aadhr}')")
    lines.append(",\n".join(emp_rows) + ";\n")

    # 5. USERPF (30 records)
    lines.append(f"-- 5. USERPF: 30 Corresponding Users (UPPERCASE)")
    lines.append(f"INSERT INTO {lib_name}.USERPF (USRID, EMPID, USRPWD, USRROLE, SECQID, SECANS, USRSTS, USRLGNDT, USRLGNTM, USRCRTDT, USRCRTBY) VALUES ")
    usr_rows = []
    for i in range(1, 31):
        usr_id = f"USR{i:05d}"
        emp_id = f"EMP{i:05d}"
        pwd = "123" if i == 1 else f"WELCOME@{i:03d}"
        role = emp_roles[i-1]
        secq = f"{(i % 5) + 1:02d}"
        ans = sec_ans[i-1]
        sts = 'I' if i in [11, 23] else 'A'
        lgn_dt = f"2024-03-{(i%28)+1:02d}"
        lgn_tm = f"{(i%12)+8:02d}:{(i%60):02d}:00"
        crt_dt = f"2023-{(i%12)+1:02d}-{(i%28)+1:02d}"
        crt_by = "SYSTEM" if i == 1 else "USR00001"
        usr_rows.append(f"('{usr_id}', '{emp_id}', '{pwd}', '{role}', '{secq}', '{ans}', '{sts}', '{lgn_dt}', '{lgn_tm}', '{crt_dt}', '{crt_by}')")
    lines.append(",\n".join(usr_rows) + ";\n")

    # 6. AUDITPF (30 records)
    lines.append(f"-- 6. AUDITPF: 30 Audit Records")
    lines.append(f"INSERT INTO {lib_name}.AUDITPF (AUDID, USRID, ACTION, ENTKEY, OLDVAL, NEWVAL, RESULT, AUDDATE, AUDTIME) VALUES ")
    aud_rows = []
    actions = ['LOGIN', 'ADDEMP', 'ADDUSR', 'ADDCUS', 'OPNACC', 'DEP', 'WDR', 'TRF', 'ADDLOAN', 'EDTUSR']
    for i in range(1, 31):
        aud_id = f"AUD{i:05d}"
        usr_id = f"USR{((i-1)%30)+1:05d}"
        act = actions[(i-1)%10]
        ent = f"ACC24{((i-1)%30)+1:03d}" if act in ['DEP','WDR','TRF','OPNACC'] else f"EMP{((i-1)%30)+1:05d}"
        old_val = "-" if act in ['LOGIN','ADDEMP','ADDUSR','ADDCUS'] else f"{1000*i:.2f}"
        new_val = "Success" if act == 'LOGIN' else f"{1500*i:.2f}"
        res = 'F' if i == 15 else 'S'
        aud_dt = f"2026-07-{(i%28)+1:02d}"
        aud_tm = f"{(i%12)+8:02d}:{(i%60):02d}:30"
        aud_rows.append(f"('{aud_id}', '{usr_id}', '{act}', '{ent}', '{old_val}', '{new_val}', '{res}', '{aud_dt}', '{aud_tm}')")
    lines.append(",\n".join(aud_rows) + ";\n")

    # 7. CUSTPF (30 records)
    lines.append(f"-- 7. CUSTPF: 30 Customer Records")
    lines.append(f"INSERT INTO {lib_name}.CUSTPF (CUSTID, CUSNAME, CUSPHN, CUSEMAIL, CUSAADHR, CUSPAN, CUSDOB, CUSADDR, CUSCITY, CUSSTS, CRTDATE, CRTBY) VALUES ")
    cus_rows = []
    for i in range(1, 31):
        cus_id = f"CUST{i:04d}"
        name = customer_names[i-1]
        phn = f"{9123456789 - (i*99999) % 1000000000:010d}"
        email = f"{name.split()[0]}@MAIL.COM"
        aadhr = f"{123456789012 + i*2222222222:012d}"
        pan = f"ABCDE{1000+i:04d}F"
        dob = f"19{(80+i%20):02d}-{(i%12)+1:02d}-{(i%28)+1:02d}"
        addr = f"{i*15} {addresses[i-1]}"
        city = cities[i-1]
        sts = 'I' if i in [3, 8, 21] else 'A'
        crt_dt = f"2024-03-{(i%28)+1:02d}"
        crt_by = "SYSTEM" if i % 2 == 1 else "USR00001"
        cus_rows.append(f"('{cus_id}', '{name}', '{phn}', '{email}', '{aadhr}', '{pan}', '{dob}', '{addr}', '{city}', '{sts}', '{crt_dt}', '{crt_by}')")
    lines.append(",\n".join(cus_rows) + ";\n")

    # 8. ACCPF (30 records)
    lines.append(f"-- 8. ACCPF: 30 Account Records")
    lines.append(f"INSERT INTO {lib_name}.ACCPF (ACCTNO, CUSTID, ACCTYP, BALANCE, ACTOPNDT, ACTSTS, NOMNAME, NOMREL, CRTBY) VALUES ")
    acc_rows = []
    types = ['SAVINGS', 'CURRENT', 'SALARY']
    rels = ['BROTHER', 'WIFE', 'SISTER', 'FATHER', 'MOTHER', 'HUSBAND', 'SON', 'DAUGHTER']
    for i in range(1, 31):
        acc_no = f"ACC24{i:03d}"
        cus_id = f"CUST{i:04d}"
        acc_typ = types[(i-1)%3]
        bal = 5000.00 + (i * 3500.75)
        opn_dt = f"2024-{(i%5)+1:02d}-{(i%28)+1:02d}"
        sts = 'I' if i in [6, 18] else 'A'
        nom_name = f"NOMINEE {customer_names[i-1].split()[0]}"
        nom_rel = rels[(i-1)%len(rels)]
        crt_by = "SYSTEM"
        acc_rows.append(f"('{acc_no}', '{cus_id}', '{acc_typ}', {bal:.2f}, '{opn_dt}', '{sts}', '{nom_name}', '{nom_rel}', '{crt_by}')")
    lines.append(",\n".join(acc_rows) + ";\n")

    # 9. LOANPF (30 records) - Expanded LOANTYP <= 10 characters
    lines.append(f"-- 9. LOANPF: 30 Loan Records")
    lines.append(f"INSERT INTO {lib_name}.LOANPF (LOANID, CUSTID, LOANTYP, LOANAMT, INTREST, TENURE, EMIAMT, EMIPAID, OUTAMT, LOANSTS, APPLDT) VALUES ")
    lon_rows = []
    # Expanded loan types fit within 10-char limit:
    # PL -> PRSN LN (7 chars)
    # HL -> HOME LOAN (9 chars)
    # VL -> VEHICLE LN (10 chars)
    # EDU -> EDUCATION (9 chars)
    l_types = ['PRSN LN', 'HOME LOAN', 'VEHICLE LN', 'EDUCATION']
    for i in range(1, 31):
        lon_id = f"LON{i:05d}"
        cus_id = f"CUST{i:04d}"
        l_type = l_types[(i-1)%4]
        amt = 25000.00 + (i * 10000.00)
        intr = 7.50 + (i % 5) * 0.75
        tenure = 12 + (i % 5) * 12
        emi = amt / tenure + 150.00
        paid = (i * 2) % tenure
        out = max(0.0, amt - (emi * paid))
        sts = 'C' if out == 0 else ('P' if i % 7 == 0 else 'A')
        appl_dt = f"2023-{(i%12)+1:02d}-{(i%28)+1:02d}"
        lon_rows.append(f"('{lon_id}', '{cus_id}', '{l_type}', {amt:.2f}, {intr:.2f}, {tenure}, {emi:.2f}, {paid}, {out:.2f}, '{sts}', '{appl_dt}')")
    lines.append(",\n".join(lon_rows) + ";\n")

    # 10. TRANPF (30 records)
    lines.append(f"-- 10. TRANPF: 30 Transaction Records")
    lines.append(f"INSERT INTO {lib_name}.TRANPF (TRNID, ACCTNO, TRNTYP, TRNAMT, TRNDATE, TRNTIME, EMPID, TRNREF, TRNSTS, AVLBAL) VALUES ")
    trn_rows = []
    t_types = ['DEPOSIT', 'WITHDRAWAL', 'TRANSFER']
    for i in range(1, 31):
        trn_id = f"TRN{i:05d}"
        acc_no = f"ACC24{i:03d}"
        t_type = t_types[(i-1)%3]
        t_amt = 1000.00 + (i * 1500.00)
        t_dt = f"2024-{(i%5)+1:02d}-{(i%28)+1:02d}"
        t_tm = f"{(i%12)+8:02d}:{(i%60):02d}:00"
        emp_id = f"EMP{((i-1)%30)+1:05d}"
        t_ref = f"REF-T-{i:03d}"
        sts = 'S'
        bal = 10000.00 + (i * 2000.00)
        trn_rows.append(f"('{trn_id}', '{acc_no}', '{t_type}', {t_amt:.2f}, '{t_dt}', '{t_tm}', '{emp_id}', '{t_ref}', '{sts}', {bal:.2f})")
    lines.append(",\n".join(trn_rows) + ";\n")

    return "\n".join(lines)

sql31 = make_sql('deepsing31')
with open('data.sql', 'w', encoding='utf-8') as f:
    f.write(sql31)

sql21 = make_sql('deepsing21')
with open('TRY2/DATA.SQL', 'w', encoding='utf-8') as f:
    f.write(sql21)

print("Updated LOANTYP values to expanded descriptions within 10-char limit.")
