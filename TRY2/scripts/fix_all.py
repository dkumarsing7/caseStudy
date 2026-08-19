import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
skip = False
for i, line in enumerate(lines):
    # Fix RDUSRSTS
    if "RDUSRSTS       2Y 0B 18 39SNGCHCFLD" in line:
        new_lines.append("     A N89        RDUSRSTS       2Y 0B 18 39SNGCHCFLD\n")
        continue
    if "89                                  DSPATR(PR)" in line and "DSPRDUSR" in lines[i+1]:
        continue # skip DSPATR(PR)
    if "DSPRDUSR       8A  H" in line:
        new_lines.append("     A  89        DSPRDUSR       8A  O 18 55\n")
        continue
        
    # Fix RDEMPSTS
    if "RDEMPSTS       2Y 0B 18 31SNGCHCFLD" in line:
        new_lines.append("     A N89        RDEMPSTS       2Y 0B 18 31SNGCHCFLD\n")
        continue
    if "89                                  DSPATR(PR)" in line and "DSPRDEMP" in lines[i+1]:
        continue # skip DSPATR(PR)
    if "DSPRDEMP       8A  H" in line:
        new_lines.append("     A  89        DSPRDEMP       8A  O 18 55\n")
        continue

    # Reorder ADM41SFL
    if "R ADM41SFL                  SFL" in line:
        skip = True
        new_lines.append(line)
        new_lines.append("""     A            CUSTID    R        O 13  3REFFLD(CUSTPFR/CUSTID *LIBL/CUSTPF)
     A  41                                  COLOR(PNK)
     A            CUSNAME   R        O 13 14REFFLD(CUSTPFR/CUSNAME *LIBL/CUSTPF)
     A  42                                  COLOR(PNK)
     A            CUSDOB    R        O 13 47REFFLD(CUSTPFR/CUSDOB *LIBL/CUSTPF)
     A  43                                  COLOR(PNK)
     A            CUSCITY   R        O 13 60REFFLD(CUSTPFR/CUSCITY *LIBL/CUSTPF)
     A  44                                  COLOR(PNK)
     A            CUSSTS    R        O 13 83REFFLD(CUSTPFR/CUSSTS *LIBL/CUSTPF)
     A  45                                  COLOR(PNK)
     A            CRTBY     R        O 13 91REFFLD(CUSTPFR/CRTBY *LIBL/CUSTPF)
     A            CRTDATE   R        O 13106REFFLD(CUSTPFR/CRTDATE *LIBL/CUSTPF)
     A  46                                  COLOR(PNK)
     A            CUSPHN    R        O 13119REFFLD(CUSTPFR/CUSPHN *LIBL/CUSTPF)
     A            CUSPAN    R        O 14  4REFFLD(CUSTPFR/CUSPAN *LIBL/CUSTPF)
     A                                      COLOR(RED)
     A            CUSAADHR  R        O 14 16REFFLD(CUSTPFR/CUSAADHR *LIBL/CUSTPF)
     A                                      COLOR(RED)
     A            CUSEMAIL  R        O 14 30REFFLD(CUSTPFR/CUSEMAIL *LIBL/CUSTPF)
     A                                      COLOR(RED)
     A            CUSADDR   R        O 14 82REFFLD(CUSTPFR/CUSADDR *LIBL/CUSTPF)
     A                                      COLOR(RED)
""")
        continue
    
    if skip and "R ADM41CTL                  SFLCTL(ADM41SFL)" in line:
        skip = False

    # Fix SFLPAG
    if "SFLPAG(0005)" in line and not skip:
        new_lines.append("     A                                      SFLPAG(0004)\n")
        continue

    # Reorder ADM41CTL body
    if "MF_1           8A  B  8  4COLOR(TRQ)" in line and not skip:
        skip = True
        new_lines.append("""     A                                  7  3'Cust Id'
     A                                      COLOR(BLU)
     A                                  7 14'CusName'
     A                                      COLOR(BLU)
     A                                  7 47'CusDOB'
     A                                      COLOR(BLU)
     A                                  7 60'CusCity'
     A                                      COLOR(BLU)
     A                                  7 83'CusSts'
     A                                      COLOR(BLU)
     A                                  7 91'CrtDate'
     A                                      COLOR(BLU)
     A                                  7106'From Date'
     A                                      COLOR(BLU)
     A                                  7119'To Date'
     A                                      COLOR(BLU)
     A            MF_1           8A  B  8  4COLOR(TRQ)
     A            MF_2          30A  B  8 15COLOR(TRQ)
     A            MF_3          10A  B  8 48COLOR(TRQ)
     A            MF_4          20A  B  8 61COLOR(TRQ)
     A            MF_5           1A  B  8 84COLOR(TRQ)
     A            MF_6          10A  B  8 92COLOR(TRQ)
     A            MF_8            L  B  8107DATFMT(*ISO)
     A                                      COLOR(TRQ)
     A            MF_9            L  B  8120DATFMT(*ISO)
     A                                      COLOR(TRQ)
     A                                 10  3'Cust Id'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10 14'CusName'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10 47'CusDOB'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10 60'CusCity'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10 83'CusSts'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10 91'CrtBy'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10106'CrtDate'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 10119'To Date'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 11  4'PAN'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 11 16'Adhaar'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 11 30'E-Mail'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 11 82'Address'
     A                                      DSPATR(UL)
     A                                      COLOR(WHT)
     A                                 24  3'F9=More details / Less details'
     A                                      COLOR(BLU)
""")
        continue
    
    if skip and "F9=More/Less Detail" in line:
        continue
    if skip and "COLOR(BLU)" in line and "F9=More/Less Detail" in lines[i-1]:
        skip = False
        continue

    if not skip:
        new_lines.append(line)

# Wait, the constants on line 7 and 10 might still be present if I didn't delete them.
# The original ADM41CTL block has 'Cust Id', 'CusName', etc. scattered around.
# Since I am using `skip=True` starting from `MF_1`, it will skip all of them until `F9=More/Less Detail`!
# BUT what is BEFORE `MF_1`?
# In task-4703, what is before `MF_1`? Let me check line 793.
# Wait, let me just run a script to see what lines get skipped.
