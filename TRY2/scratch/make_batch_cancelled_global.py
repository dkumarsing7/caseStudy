import os

def fix_global_batch_cancelled(filename):
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()

    # If it's a free-format file (BOFCUS, BOFACC, BOFLON)
    if "Dcl-Proc ProcessOptions;" in content:
        # Remove local declaration inside ProcessOptions if present
        local_decl = "   Dcl-S BatchCancelled Ind Inz(*Off);\n"
        content = content.replace(local_decl, "")

        # Add global declaration under // --- Global Variables ---
        global_marker = "// --- Global Variables ---"
        global_decl = "// --- Global Variables ---\nDcl-S BatchCancelled Ind Inz(*Off);"
        if global_marker in content and "Dcl-S BatchCancelled" not in content:
            content = content.replace(global_marker, global_decl)
            print(f"Added global BatchCancelled to {filename}")

    # If it's a fixed-format file (ADMINUSR, ADMINEMP)
    else:
        # Check if D BatchCancelled is in D specs
        d_spec = "D BatchCancelled  S               N   INZ(*OFF)"
        if d_spec not in content:
            d_spec_target = "D SelCount        S              5S 0 INZ(0)"
            content = content.replace(d_spec_target, d_spec_target + "\n     " + d_spec)
            print(f"Added global BatchCancelled D spec to {filename}")

    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)

if __name__ == '__main__':
    fix_global_batch_cancelled('BOFCUS.SQLRPGLE')
    fix_global_batch_cancelled('BOFACC.SQLRPGLE')
    fix_global_batch_cancelled('BOFLON.SQLRPGLE')
    fix_global_batch_cancelled('ADMINUSR.SQLRPGLE')
    fix_global_batch_cancelled('ADMINEMP.SQLRPGLE')
