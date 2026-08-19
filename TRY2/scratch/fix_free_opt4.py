import os

def fix_free_file(filename, sfl_name):
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        lines = f.readlines()

    start_idx = None
    end_idx = None

    for idx, line in enumerate(lines):
        if "If IacRrn > 0 And Not Exit And Not BatchCancelled;" in line:
            start_idx = idx
            # Find the closing EndIf for this block
            # The structure is:
            # If IacRrn > 0...
            #    ...
            #    If Not Exit And Not Cancel;
            #       ...
            #    Else;
            #       ...
            #    EndIf;  <-- inner EndIf
            # EndIf;  <-- outer EndIf
            inner_endif = False
            for offset in range(1, 100):
                if "EndIf;" in lines[idx+offset]:
                    if not inner_endif:
                        inner_endif = True
                    else:
                        end_idx = idx + offset
                        break
            break

    if start_idx is not None and end_idx is not None:
        print(f"File {filename}: found block at lines {start_idx+1} to {end_idx+1}")
        
        insert_code = f"""       ElseIf BatchCancelled And IacRrn > 0;
          For CnfLoopI = 1 To SelCount;
             If SelOpt(CnfLoopI) = '4';
                Chain SelRrn(CnfLoopI) {sfl_name};
                If %Found;
                   RestoreSflOut(SelRrn(CnfLoopI));
                   DOPT = '4';
                   SflNxtChg = *On;
                   OptRevImg = *Off;
                   Update {sfl_name};
                EndIf;
             EndIf;
          EndFor;
"""
        # Insert insert_code before end_idx (the outer EndIf;)
        new_lines = lines[:end_idx] + [line + '\n' for line in insert_code.split('\n') if line] + lines[end_idx:]
        with open(filename, 'w', encoding='utf-8') as f:
            f.writelines(new_lines)
        print(f"Updated {filename} successfully!")
    else:
        print(f"Error: could not locate block in {filename}")

if __name__ == '__main__':
    fix_free_file('BOFCUS.SQLRPGLE', 'BOF1SFL')
    fix_free_file('BOFACC.SQLRPGLE', 'BOF2SFL')
    fix_free_file('BOFLON.SQLRPGLE', 'BOF3SFL')
