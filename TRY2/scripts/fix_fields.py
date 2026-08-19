import sys

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("""     A            RDUSRSTS       2Y 0B 18 39SNGCHCFLD
     A                                      CHOICE(1 'Active')
     A                                      CHOICE(2 'Inactive')
     A  89                                  DSPATR(PR)
     A            DSPRDUSR       8A  H""", """     A N89        RDUSRSTS       2Y 0B 18 39SNGCHCFLD
     A                                      CHOICE(1 'Active')
     A                                      CHOICE(2 'Inactive')
     A  89        DSPRDUSR       8A  O 18 55""")

content = content.replace("""     A            RDEMPSTS       2Y 0B 18 31SNGCHCFLD
     A                                      CHOICE(1 'Active')
     A                                      CHOICE(2 'Inactive')
     A  89                                  DSPATR(PR)
     A            DSPRDEMP       8A  H""", """     A N89        RDEMPSTS       2Y 0B 18 31SNGCHCFLD
     A                                      CHOICE(1 'Active')
     A                                      CHOICE(2 'Inactive')
     A  89        DSPRDEMP       8A  O 18 55""")

content = content.replace("""     A                                      SFLPAG(0005)""", """     A                                      SFLPAG(0004)""")

with open('d:/CASE STUDY/TRY2/LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
    f.write(content)

print("Replaced fields successfully.")
