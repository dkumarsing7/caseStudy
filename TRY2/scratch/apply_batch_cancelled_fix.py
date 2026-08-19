import os, re

def update_free_format(filename, sfl_name):
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # 1. Add Dcl-S BatchCancelled Ind Inz(*Off); to Dcl-Proc ProcessOptions
    proc_decl = "Dcl-Proc ProcessOptions;"
    if proc_decl in content and "BatchCancelled" not in content:
        content = content.replace(
            proc_decl,
            proc_decl + "\n   Dcl-S BatchCancelled Ind Inz(*Off);"
        )
        print(f"Added BatchCancelled declaration to {filename}")

    # 2. Reset BatchCancelled = *Off at top of ProcessOptions
    top_reset = "ErrRrn = 9999;\n   SelCount = 0;"
    if top_reset in content:
        content = content.replace(
            top_reset,
            top_reset + "\n   BatchCancelled = *Off;"
        )
        print(f"Added BatchCancelled = *Off reset to {filename}")

    # 3. Update Option 2 and Option 5 cancel blocks
    old_cancel_block = "If Cancel;\n                     Cancel = *Off;\n                     Leave;\n                  EndIf;"
    new_cancel_block = "If Cancel;\n                     BatchCancelled = *On;\n                     CURPOS = SelRrn(LoopI);\n                     Cancel = *Off;\n                     Leave;\n                  EndIf;"
    
    if old_cancel_block in content:
        content = content.replace(old_cancel_block, new_cancel_block)
        print(f"Updated cancel blocks in {filename}")

    # 4. Update check after For loop
    old_check = "If IacRrn > 0 And Not Exit And Not Cancel;"
    new_check = "If IacRrn > 0 And Not Exit And Not BatchCancelled;"
    if old_check in content:
        content = content.replace(old_check, new_check)
        print(f"Updated post-loop check in {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

def update_fixed_format_adminusr():
    filename = 'ADMINUSR.SQLRPGLE'
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # 1. Add D spec for BatchCancelled
    d_spec_target = "D SelCount        S              5S 0 INZ(0)"
    if d_spec_target in content and "BatchCancelled" not in content:
        content = content.replace(
            d_spec_target,
            d_spec_target + "\n     D BatchCancelled  S               N   INZ(*OFF)"
        )
        print(f"Added BatchCancelled D spec to {filename}")

    # 2. Reset BatchCancelled = *OFF in ProcessOptions
    sub_top_target = "     C                   EVAL      SelCount = 0"
    if sub_top_target in content:
        content = content.replace(
            sub_top_target,
            sub_top_target + "\n     C                   EVAL      BatchCancelled = *OFF"
        )
        print(f"Added BatchCancelled reset to {filename}")

    # 3. Update Option 2 and 5 cancel check
    old_cancel = """     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

    new_cancel = """     C                   IF        *IN12 = *ON
     C                   EVAL      BatchCancelled = *ON
     C                   EVAL      CURPOS = SelRRNs(LoopI)
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

    content = content.replace(old_cancel.replace('\n', '\r\n'), new_cancel.replace('\n', '\r\n'))
    content = content.replace(old_cancel, new_cancel)
    print(f"Updated cancel blocks in {filename}")

    # 4. Update check after FOR loop
    old_check = "     C                   IF        IacRRN > 0 AND *IN12 = *OFF"
    new_check = "     C                   IF        IacRRN > 0 AND *IN03 = *OFF AND BatchCancelled = *OFF"
    content = content.replace(old_check, new_check)
    print(f"Updated post-loop check in {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

def update_fixed_format_adminemp():
    filename = 'ADMINEMP.SQLRPGLE'
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # 1. Add D spec for BatchCancelled
    d_spec_target = "D SelCount        S              5S 0 INZ(0)"
    if d_spec_target in content and "BatchCancelled" not in content:
        content = content.replace(
            d_spec_target,
            d_spec_target + "\n     D BatchCancelled  S               N   INZ(*OFF)"
        )
        print(f"Added BatchCancelled D spec to {filename}")

    # 2. Reset BatchCancelled = *OFF in ProcessOptions
    sub_top_target = "     C                   EVAL      SelCount = 0"
    if sub_top_target in content:
        content = content.replace(
            sub_top_target,
            sub_top_target + "\n     C                   EVAL      BatchCancelled = *OFF"
        )
        print(f"Added BatchCancelled reset to {filename}")

    # 3. Update Option 2 and 5 cancel check
    old_cancel = """     C                   IF        *IN12 = *ON
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

    new_cancel = """     C                   IF        *IN12 = *ON
     C                   EVAL      BatchCancelled = *ON
     C                   EVAL      CURPOS = SelRRNs(LoopI)
     C                   SETOFF                                       12        Cancel
     C                   LEAVE
     C                   ENDIF"""

    content = content.replace(old_cancel.replace('\n', '\r\n'), new_cancel.replace('\n', '\r\n'))
    content = content.replace(old_cancel, new_cancel)
    print(f"Updated cancel blocks in {filename}")

    # 4. Update check after FOR loop
    old_check = "     C                   IF        IacRRN > 0 AND *IN12 = *OFF"
    new_check = "     C                   IF        IacRRN > 0 AND *IN03 = *OFF AND BatchCancelled = *OFF"
    content = content.replace(old_check, new_check)
    print(f"Updated post-loop check in {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

if __name__ == '__main__':
    update_free_format('BOFCUS.SQLRPGLE', 'BOF1SFL')
    update_free_format('BOFACC.SQLRPGLE', 'BOF2SFL')
    update_free_format('BOFLON.SQLRPGLE', 'BOF3SFL')
    update_fixed_format_adminusr()
    update_fixed_format_adminemp()
