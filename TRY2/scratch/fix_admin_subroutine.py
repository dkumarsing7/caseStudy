import os

def fix_file(filename, sfl_rec):
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # 1. Clean up any existing SETSFLCOL definitions
    import re
    pattern = re.compile(r'\s*\*---------------------------------------------------------\s*\n\s*\* Subroutine: SETSFLCOL\s*\n\s*\*---------------------------------------------------------\s*\n\s*C\s+SetSflCol\s+BEGSR.*?\n\s*C\s+ENDSR\n', re.DOTALL | re.IGNORECASE)
    content, count = pattern.subn("", content)
    print(f"Removed {count} old SETSFLCOL definitions from {filename}")
    
    pattern2 = re.compile(r'\s*C\s+SetSflCol\s+BEGSR.*?\n\s*C\s+ENDSR\n', re.DOTALL | re.IGNORECASE)
    content, count2 = pattern2.subn("", content)
    print(f"Removed {count2} loose SETSFLCOL definitions from {filename}")

    # 2. Add the correct SETSFLCOL definition in the main section
    sub_def_usr = '''      *---------------------------------------------------------
      * Subroutine: SETSFLCOL
      *---------------------------------------------------------
     C     SetSflCol     BEGSR
     C                   EVAL      *IN81 = (WrkFltId <> *BLANKS)
     C                   EVAL      *IN86 = (WrkFltEmpId <> *BLANKS)
     C                   EVAL      *IN82 = (WrkFltName <> *BLANKS)
     C                   EVAL      *IN87 = (WrkFltRole <> *BLANKS)
     C                   SELECT
     C                   WHEN      FilterSts = 'A'
     C                   SETON                                        83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   WHEN      FilterSts = 'I'
     C                   SETOFF                                        83        Active Yellow
     C                   SETON                                        84        Inactive Red
     C                   OTHER
     C                   SETOFF                                       83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   ENDSL
     C                   ENDSR
'''

    sub_def_emp = '''      *---------------------------------------------------------
      * Subroutine: SETSFLCOL
      *---------------------------------------------------------
     C     SetSflCol     BEGSR
     C                   EVAL      *IN81 = (WrkFltId <> *BLANKS)
     C                   EVAL      *IN82 = (WrkFltName <> *BLANKS)
     C                   EVAL      *IN87 = (WrkFltDesg <> *BLANKS)
     C                   SELECT
     C                   WHEN      FilterSts = 'A'
     C                   SETON                                        83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   WHEN      FilterSts = 'I'
     C                   SETOFF                                        83        Active Yellow
     C                   SETON                                        84        Inactive Red
     C                   OTHER
     C                   SETOFF                                       83        Active Yellow
     C                   SETOFF                                       84        Inactive Red
     C                   ENDSL
     C                   ENDSR
'''

    sub_def = sub_def_usr if filename == 'ADMINUSR.SQLRPGLE' else sub_def_emp

    first_subproc = "     P SendMsg         B"
    if first_subproc in content:
        content = content.replace(first_subproc, sub_def + first_subproc)
        print(f"Subroutine SETSFLCOL added in the main section of {filename}")
    else:
        pos = content.find("\n     P ")
        if pos != -1:
            content = content[:pos+1] + sub_def + content[pos+1:]
            print(f"Subroutine SETSFLCOL added before first P spec in {filename}")
        else:
            print(f"Error: Could not find SendMsg or P spec in {filename}")

    # 3. Ensure option 2 cancel check is correct
    if filename == 'ADMINUSR.SQLRPGLE':
        old_pattern = (
            "     C                   WHEN      DOPT = '2'\n"
            "     C                   EXSR      EditUsr\n"
            "     C                   EVAL      RRN = SelRRNs(LoopI)"
        )
        new_pattern = (
            "     C                   WHEN      DOPT = '2'\n"
            "     C                   EXSR      EditUsr\n"
            "     C                   IF        *IN12 = *ON\n"
            "     C                   SETOFF                                       12        Cancel\n"
            "     C                   LEAVE\n"
            "     C                   ENDIF\n"
            "     C                   EVAL      RRN = SelRRNs(LoopI)"
        )
        if old_pattern in content:
            content = content.replace(old_pattern, new_pattern)
            print("ADMINUSR option 2 block updated to check *IN12 before CHAIN")

    elif filename == 'ADMINEMP.SQLRPGLE':
        old_pattern = (
            "     C                   WHEN      DOPT = '2'\n"
            "     C                   EXSR      EditEmp\n"
            "     C                   EVAL      RRN = SelRRNs(LoopI)"
        )
        new_pattern = (
            "     C                   WHEN      DOPT = '2'\n"
            "     C                   EXSR      EditEmp\n"
            "     C                   IF        *IN12 = *ON\n"
            "     C                   SETOFF                                       12        Cancel\n"
            "     C                   LEAVE\n"
            "     C                   ENDIF\n"
            "     C                   EVAL      RRN = SelRRNs(LoopI)"
        )
        if old_pattern in content:
            content = content.replace(old_pattern, new_pattern)
            print("ADMINEMP option 2 block updated to check *IN12 before CHAIN")

    # Save file
    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

if __name__ == '__main__':
    fix_file('ADMINUSR.SQLRPGLE', 'ADM1SFL')
    fix_file('ADMINEMP.SQLRPGLE', 'ADM2SFL')
