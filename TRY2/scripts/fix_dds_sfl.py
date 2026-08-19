import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()

start_str = """     A          R ADM41SFL                  SFL
     A            CUSTID    R        O 13  3REFFLD(CUSTPFR/CUSTID *LIBL/CUSTPF)"""

end_str = """     A            CUSADDR   R        O 14 82REFFLD(CUSTPFR/CUSADDR *LIBL/CUSTPF)
     A                                      COLOR(RED)"""

new_str = """     A          R ADM41SFL                  SFL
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

idx1 = content.find(start_str)
idx2 = content.find(end_str)

if idx1 >= 0 and idx2 >= 0:
    new_content = content[:idx1] + new_str + content[idx2+len(end_str):]
    with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
        f.write(new_content)
    print("Replaced successfully.")
else:
    print("Could not find start or end string.")
    print("start_str found:", idx1 >= 0)
    print("end_str found:", idx2 >= 0)
