import os

def fix_file_by_index(filename, option_type, search_term, replace_block):
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        lines = f.readlines()

    start_idx = None
    end_idx = None

    for idx, line in enumerate(lines):
        if option_type == '2':
            if "WHEN      DOPT = '2'" in line and search_term in lines[idx+1]:
                start_idx = idx
                for offset in range(1, 100):
                    if "WHEN      DOPT = " in lines[idx+offset]:
                        end_idx = idx + offset
                        break
                break
        elif option_type == '5':
            if "WHEN      DOPT = '5'" in line and search_term in lines[idx+1]:
                start_idx = idx
                for offset in range(1, 100):
                    if "ENDSL" in lines[idx+offset]:
                        end_idx = idx + offset
                        break
                break

    if start_idx is not None and end_idx is not None:
        print(f"File {filename} Option {option_type}: replacing lines {start_idx+1} to {end_idx}")
        new_lines = lines[:start_idx] + [line + '\n' for line in replace_block.split('\n')] + lines[end_idx:]
        with open(filename, 'w', encoding='utf-8') as f:
            f.writelines(new_lines)
        print(f"File {filename} Option {option_type} successfully updated!")
    else:
        print(f"Error: could not find option {option_type} block in {filename}")

adminusr_opt2 = """     C                   WHEN      DOPT = '2'
     C                   EXSR      EditUsr
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   FOR       Idx = 1 TO UsrCount
     C                   IF        UsrArray(Idx).UsrId = USRID
     C                   EVAL      USRROLE = UsrArray(Idx).UsrRole
     C                   EVAL      USRSTS = UsrArray(Idx).UsrSts
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

adminusr_opt5 = """     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayUsr
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM1SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM1SFL
     C                   ENDIF
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

adminemp_opt2 = """     C                   WHEN      DOPT = '2'
     C                   EXSR      EditEmp
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   FOR       Idx = 1 TO EmpCount
     C                   IF        EmpArray(Idx).EmpId = EMPID
     C                   EVAL      EMPNAME = EmpArray(Idx).EmpName
     C                   EVAL      EMPSTS = EmpArray(Idx).EmpSts
     C                   EVAL      EMPDESG = EmpArray(Idx).EmpDesg
     C                   EVAL      EMPMAIL = EmpArray(Idx).EmpMail
     C                   EVAL      EMPPHN = EmpArray(Idx).EmpPhn
     C                   EVAL      EMPJOIN = EmpArray(Idx).EmpJoin
     C                   EVAL      EMPAADHR = EmpArray(Idx).EmpAadhr
     C                   LEAVE
     C                   ENDIF
     C                   ENDFOR
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

adminemp_opt5 = """     C                   WHEN      DOPT = '5'
     C                   EXSR      DisplayEmp
     C                   EVAL      RRN = SelRRNs(LoopI)
     C     RRN           CHAIN     ADM2SFL
     C                   IF        %FOUND
     C                   EVAL      DOPT = *BLANKS
     C                   SETOFF                                       94        SFLNXTCHG
     C                   SETOFF                                       95        Reverse Image
     C                   EXSR      SetSflCol
     C                   UPDATE    ADM2SFL
     C                   ENDIF
     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

if __name__ == '__main__':
    fix_file_by_index('ADMINUSR.SQLRPGLE', '2', 'EditUsr', adminusr_opt2)
    fix_file_by_index('ADMINUSR.SQLRPGLE', '5', 'DisplayUsr', adminusr_opt5)
    fix_file_by_index('ADMINEMP.SQLRPGLE', '2', 'EditEmp', adminemp_opt2)
    fix_file_by_index('ADMINEMP.SQLRPGLE', '5', 'DisplayEmp', adminemp_opt5)
