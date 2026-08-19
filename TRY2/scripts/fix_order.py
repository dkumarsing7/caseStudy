import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace ADM41SFL
sfl_start = """     A          R ADM41SFL                  SFL
     A            CUSTID    R        O 13  3REFFLD(CUSTPFR/CUSTID *LIBL/CUSTPF)"""
sfl_end = """     A            CUSADDR   R        O 14 82REFFLD(CUSTPFR/CUSADDR *LIBL/CUSTPF)
     A                                      COLOR(RED)"""
sfl_new = """     A          R ADM41SFL                  SFL
     A            CUSTID    R        O 13  3REFFLD(CUSTPFR/CUSTID *LIBL/CUSTPF)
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
     A                                      COLOR(RED)"""

idx1 = content.find(sfl_start)
idx2 = content.find(sfl_end)
if idx1 >= 0 and idx2 >= 0:
    content = content[:idx1] + sfl_new + content[idx2+len(sfl_end):]
else:
    print("SFL block not found!")

# Erase MF_ fields from wherever they are in ADM41CTL
content = content.replace("     A            MF_1           8A  B  8  4COLOR(TRQ)\n", "")
content = content.replace("     A            MF_2          30A  B  8 15COLOR(TRQ)\n", "")
content = content.replace("     A            MF_3          10A  B  8 48COLOR(TRQ)\n", "")
content = content.replace("     A            MF_4          20A  B  8 61COLOR(TRQ)\n", "")
content = content.replace("     A            MF_5           1A  B  8 84COLOR(TRQ)\n", "")
content = content.replace("     A            MF_6          10A  B  8 92COLOR(TRQ)\n", "")
content = content.replace("     A            MF_8            L  B  8107DATFMT(*ISO)\n     A                                      COLOR(TRQ)\n", "")
content = content.replace("     A            MF_9            L  B  8120DATFMT(*ISO)\n     A                                      COLOR(TRQ)\n", "")

# Replace ADM41CTL constants block
ctl_start = """     A                                  7  3'Cust Id'
     A                                      COLOR(BLU)"""
ctl_end = """     A                                 11 82'Address'
     A                                      DSPATR(UL)"""
ctl_new = """     A                                  7  3'Cust Id'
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
     A                                      DSPATR(UL)"""

idx1 = content.find(ctl_start)
idx2 = content.find(ctl_end)
if idx1 >= 0 and idx2 >= 0:
    content = content[:idx1] + ctl_new + content[idx2+len(ctl_end):]
else:
    print("CTL block not found!")

content = content.replace("24  3'F9=More/Less Detail'", "24  3'F9=More details / Less details'")
content = content.replace("24  3'F9=More details/Less details'", "24  3'F9=More details / Less details'")

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.write(content)

print("Replaced SFL and CTL blocks successfully.")
