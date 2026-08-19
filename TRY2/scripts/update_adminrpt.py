import sys
import re

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'r', encoding='utf-8') as f:
    content = f.read()

# Replace LoadHeader DCOMFTR
old_dcomftr = "     C                   EVAL      DCOMFTR = 'F3=Exit F5=Refresh F9=More Dtl'"
new_dcomftr = "     C                   EVAL      *IN49 = *OFF\n     C                   EVAL      DCOMFTR = 'F3=Exit F5=Refresh F9=More Details'"
content = content.replace(old_dcomftr, new_dcomftr)

# Add DispSfl tag in DSPSFLCTL
old_dspsflctl = "     C     DSPSFLCTL     BEGSR"
new_dspsflctl = "     C     DSPSFLCTL     BEGSR\n     C     DispSfl       TAG"
content = content.replace(old_dspsflctl, new_dspsflctl)

# Add F9 toggle logic in MainLoop
f9_logic = """
      * Fold/Drop Toggle (F9)
     C                   IF        *IN09 = *ON
     C                   IF        *IN49 = *OFF
     C                   EVAL      *IN49 = *ON
     C                   EVAL      DCOMFTR = 'F3=Exit F5=Refresh F9=Less Details'
     C                   ELSE
     C                   EVAL      *IN49 = *OFF
     C                   EVAL      DCOMFTR = 'F3=Exit F5=Refresh F9=More Details'
     C                   ENDIF
     C                   SETOFF                                       09
     C                   GOTO      DispSfl
     C                   ENDIF
"""
# Insert F9 logic after F5 check
f5_check = "     C     *IN05         CABEQ     *ON           Refresh\n"
content = content.replace(f5_check, f5_check + f9_logic)

with open('d:/CASE STUDY/TRY2/ADMINRPT.SQLRPGLE', 'w', encoding='utf-8') as f:
    f.write(content)

print("Updated ADMINRPT.SQLRPGLE")
