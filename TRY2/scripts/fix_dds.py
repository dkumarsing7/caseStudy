import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()

start_str = """     A                                  1  2'==================================-
     A                                      ===================================-
     A                                      ===================================-
     A                                      ========================='
     A                                      COLOR(TRQ)
     A            DDATE          8A  O  2 18COLOR(TRQ)"""

end_str = """     A                                 24  3'F9=More/Less Detail'
     A                                      COLOR(BLU)"""

new_str = """     A                                  1  2'==================================-
     A                                      ===================================-
     A                                      ===================================-
     A                                      ========================='
     A                                      COLOR(TRQ)
     A                                  2  3'Date . . . . :'
     A                                      COLOR(WHT)
     A            DDATE          8A  O  2 18COLOR(TRQ)
     A                                  2 54'BANKING MANAGEMENT SYSTEM'
     A                                      COLOR(WHT)
     A                                  2115'Time :'
     A                                      COLOR(WHT)
     A            DTIME          8A  O  2122COLOR(TRQ)
     A                                  3  3'Welcome User :'
     A                                      COLOR(WHT)
     A            DUSERID       20A  O  3 18
     A                                      COLOR(TRQ)
     A            DTITLE        25A  O  3 54COLOR(YLW)
     A                                  3107'Employee Id  :'
     A                                      COLOR(WHT)
     A            DEMP           8A  O  3122
     A                                      COLOR(TRQ)
     A                                  4  2'==================================-
     A                                      ===================================-
     A                                      ===================================-
     A                                      ========================='
     A                                      COLOR(TRQ)
     A                                  7  3'Cust Id'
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
     A                                 24  3'F9=More details/Less details'
     A                                      COLOR(BLU)"""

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
