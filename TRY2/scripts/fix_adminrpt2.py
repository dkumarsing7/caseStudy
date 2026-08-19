import sys

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
in_loadsfl = False
for line in lines:
    if "C     LOADSFL       BEGSR" in line:
        # Instead of replacing, just add the IF block
        new_lines.append("     C                   IF        PrmAction = '2'\n")
        new_lines.append("     C                   EXSR      LOAD_ACC_SFL\n")
        new_lines.append("     C                   ELSE\n")
        new_lines.append("     C                   EXSR      LOAD_CUS_SFL\n")
        new_lines.append("     C                   ENDIF\n")
        new_lines.append("     C                   ENDSR\n\n")
        new_lines.append("     C     LOAD_CUS_SFL  BEGSR\n")
        continue

    # Also handle Refresh
    if "EVAL      MF_8 = d'0001-01-01'" in line:
        new_lines.append(line)
        new_lines.append("     C                   EVAL      AF_1 = *BLANKS\n")
        new_lines.append("     C                   EVAL      AF_2 = *BLANKS\n")
        new_lines.append("     C                   EVAL      AF_3 = *BLANKS\n")
        new_lines.append("     C                   EVAL      AF_4 = *BLANKS\n")
        new_lines.append("     C                   EVAL      AF_5 = *BLANKS\n")
        new_lines.append("     C                   EVAL      AF_8 = d'0001-01-01'\n")
        new_lines.append("     C                   EVAL      AF_9 = %DATE()\n")
        continue

    new_lines.append(line)

# Add LOAD_ACC_SFL at the end before EndPgm or just at the end of the file
# Actually, the previous Python script successfully modified CLRSFL and DSPSFLCTL, so we just need LOAD_ACC_SFL.
# Wait, did it modify CLRSFL and DSPSFLCTL? Let's check!
