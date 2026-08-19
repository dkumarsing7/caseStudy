import os

def update_logindspf():
    with open('LOGINDSPF.DSPF', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    old_cf08 = "CF08(08 'Filter')"
    new_cf08 = "CF08(08 'Print')"

    # Find ADM3CTL section and update CF08
    idx = content.find("R ADM3CTL")
    if idx != -1:
        part1 = content[:idx]
        part2 = content[idx:]
        if old_cf08 in part2:
            part2 = part2.replace(old_cf08, new_cf08, 1)
            content = part1 + part2
            print("LOGINDSPF.DSPF updated successfully.")

    with open('LOGINDSPF.DSPF', 'w', encoding='utf-8') as f:
        f.write(content)

def update_adminaud():
    with open('ADMINAUD.SQLRPGLE', 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # 1. Add FADMINPRT file spec if not present
    if "FADMINPRT" not in content:
        f_spec = "FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP) SFILE(ADM3SFL:RRN)\n     FADMINPRT  O    E             PRINTER OFLIND(*IN88)"
        content = content.replace("FLOGINDSPF CF   E             WORKSTN IGNORE(BOF3DSP) SFILE(ADM3SFL:RRN)", f_spec)
        print("Added FADMINPRT to ADMINAUD.SQLRPGLE")

    # 2. Add D specs
    d_target = "D MFilterActive   S               N   INZ(*OFF)"
    d_addition = """D DateVal         S              8A
     D TimeVal         S              8A
     D DATE            S               D
     D TIME            S               T
     D PRTUSR          S             10A
     D PRTTTL          S             20A
     D PRTEMP          S              8A"""
    if d_target in content and "DateVal" not in content:
        content = content.replace(d_target, d_target + "\n     " + d_addition)
        print("Added D specs to ADMINAUD.SQLRPGLE")

    # 3. Update F8 in MainLoop
    old_f8 = """      * Filter Options (F8)
     C                   IF        *IN08 = *ON
     C                   CALLP     ToggleFilter
     C                   GOTO      MainLoop
     C                   ENDIF"""

    new_f8 = """      * Print Report (F8)
     C                   IF        *IN08 = *ON
     C                   SETOFF                                       08
     C                   EXSR      PRINT_AUDIT
     C                   EVAL      AdmMsgId = 'ADM0027'
     C                   CALLP     SendMsg
     C                   GOTO      MainLoop
     C                   ENDIF"""

    if old_f8 in content:
        content = content.replace(old_f8, new_f8)
        print("Updated F8 in MainLoop in ADMINAUD.SQLRPGLE")

    # 4. Add PRINT_AUDIT subroutine before subprocedures
    print_subroutine = """       *---------------------------------------------------------
       * Subroutine: PRINT_AUDIT
       * Description: Print Audit Log Report
       *---------------------------------------------------------
     C     PRINT_AUDIT   BEGSR
     C                   EVAL      PRTUSR = %SUBST(UserId:1:10)
     C                   EVAL      PRTEMP = DEMP
     C                   CALLP     GetDateTime(DateVal:TimeVal)
     C                   EVAL      DATE = %DATE(DateVal:*DMY)
     C                   EVAL      TIME = %TIME(TimeVal:*HMS)
     C                   EVAL      PRTTTL = ' Audit Log Report'
     C                   WRITE     PRTHDR
     C                   WRITE     RCD002
     C                   WRITE     PRTSEP
     C                   WRITE     PRTAUD
     C                   WRITE     PRTSEP
     C
     C                   IF        AudCount > 0
     C                   FOR       LoopI = 1 TO AudCount
     C                   EVAL      AUDID = AudArray(LoopI).AudId
     C                   EVAL      USRID = AudArray(LoopI).UsrId
     C                   EVAL      ENTKEY = AudArray(LoopI).EntKey
     C                   EVAL      ACTION = AudArray(LoopI).Action
     C                   EVAL      OLDVAL = AudArray(LoopI).OldVal
     C                   EVAL      NEWVAL = AudArray(LoopI).NewVal
     C                   EVAL      RESULT = AudArray(LoopI).Result
     C                   EVAL      AUDDATE = AudArray(LoopI).AudDate
     C                   EVAL      AUDTIME = AudArray(LoopI).AudTime
     C                   WRITE     RCD021
     C                   ENDFOR
     C                   ENDIF
     C                   WRITE     PRTSEP
     C                   ENDSR

"""

    proc_target = "       *=========================================================\n       * Procedure: LoadHeader"
    if proc_target in content and "PRINT_AUDIT" not in content:
        content = content.replace(proc_target, print_subroutine + proc_target)
        print("Added PRINT_AUDIT subroutine to ADMINAUD.SQLRPGLE")

    # 5. Update LoadFooter
    old_footer = """     C                   SELECT
     C                   WHEN      FilterRes = *BLANKS
     C                   EVAL      DCOMFTR = 'F3=Exit  F5=Refresh  F8=Success'
     C                   WHEN      FilterRes = 'S'
     C                   EVAL      DCOMFTR = 'F3=Exit  F5=Refresh  F8=Fail   '
     C                   WHEN      FilterRes = 'F'
     C                   EVAL      DCOMFTR = 'F3=Exit  F5=Refresh  F8=Success'
     C                   ENDSL"""

    new_footer = "     C                   EVAL      DCOMFTR = 'F3=Exit  F5=Refresh  F8=Print'"

    if old_footer in content:
        content = content.replace(old_footer, new_footer)
        print("Updated LoadFooter in ADMINAUD.SQLRPGLE")

    with open('ADMINAUD.SQLRPGLE', 'w', encoding='utf-8') as f:
        f.write(content)

if __name__ == '__main__':
    update_logindspf()
    update_adminaud()
