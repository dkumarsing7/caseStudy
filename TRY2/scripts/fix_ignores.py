import os
import re

def fix_fixed_format(filename, used_formats):
    with open(filename, 'r') as f:
        lines = f.readlines()
    
    all_formats = [
        "LOGINR", "FGTPWD", "ADMIN", 
        "ADM1SFL", "ADM1CTL", "ADM1DSP", 
        "ADM2SFL", "ADM2CTL", "ADM2DSP", 
        "ADM3SFL", "ADM3CTL", 
        "ADM41SFL", "ADM41CTL", "ADM42SFL", "ADM42CTL", 
        "ADM43SFL", "ADM43CTL", "ADM44SFL", "ADM44CTL", "ADM45SFL", "ADM45CTL", 
        "COMFTR", "F4WDW", "F4SFL", "F4CTL", 
        "IACSFL", "INACTL", 
        "BOF1SFL", "BOF1CTL", "BOF1DSP", 
        "BOF2SFL", "BOF2CTL", "BOF2DSP", 
        "BOF3SFL", "BOF3CTL", "BOF3REC",
        "MSGSFL", "MSGCTL"
    ]
    
    ignore_formats = [fmt for fmt in all_formats if fmt not in used_formats]
    
    ignore_lines = []
    current_line = "     F                                     IGNORE("
    for i, fmt in enumerate(ignore_formats):
        if len(current_line) + len(fmt) + 1 > 79:
            current_line += ":"
            ignore_lines.append(current_line + "\n")
            current_line = "     F                                     " + fmt
        else:
            if current_line.endswith("("):
                current_line += fmt
            elif current_line.endswith("     "):
                current_line += fmt
            else:
                current_line += ":" + fmt
                
    if current_line:
        current_line += ")"
        ignore_lines.append(current_line + "\n")
        
    last_fspec_idx = -1
    in_logindspf = False
    for i, line in enumerate(lines):
        if line.startswith("     FLOGINDSPF"):
            in_logindspf = True
            last_fspec_idx = i
        elif in_logindspf and line.startswith("     F"):
            last_fspec_idx = i
        elif in_logindspf and not line.startswith("     F"):
            in_logindspf = False
            
    if last_fspec_idx != -1:
        if any("IGNORE" in l for l in lines[last_fspec_idx-5:last_fspec_idx+1]):
            print(f"{filename} already has IGNORE")
            return
            
        lines[last_fspec_idx:last_fspec_idx+1] = [lines[last_fspec_idx]] + ignore_lines
        
        with open(filename, 'w') as f:
            f.writelines(lines)
        print(f"Fixed {filename}")

def fix_free_format(filename, used_formats):
    with open(filename, 'r') as f:
        content = f.read()
        
    all_formats = [
        "LOGINR", "FGTPWD", "ADMIN", 
        "ADM1SFL", "ADM1CTL", "ADM1DSP", 
        "ADM2SFL", "ADM2CTL", "ADM2DSP", 
        "ADM3SFL", "ADM3CTL", 
        "ADM41SFL", "ADM41CTL", "ADM42SFL", "ADM42CTL", 
        "ADM43SFL", "ADM43CTL", "ADM44SFL", "ADM44CTL", "ADM45SFL", "ADM45CTL", 
        "COMFTR", "F4WDW", "F4SFL", "F4CTL", 
        "IACSFL", "INACTL", 
        "BOF1SFL", "BOF1CTL", "BOF1DSP", 
        "BOF2SFL", "BOF2CTL", "BOF2DSP", 
        "BOF3SFL", "BOF3CTL", "BOF3REC",
        "MSGSFL", "MSGCTL"
    ]
    ignore_formats = [fmt for fmt in all_formats if fmt not in used_formats]
    ignore_str = "Ignore(" + ":".join(ignore_formats) + ")"
    
    if "Ignore(" in content or "IGNORE(" in content:
        print(f"{filename} already has Ignore")
        return
        
    import re
    pattern = re.compile(r'(Dcl-F\s+LOGINDSPF\s+[^;]+);', re.IGNORECASE | re.DOTALL)
    
    def repl(m):
        return m.group(1) + "\n                " + ignore_str + ";"
        
    new_content = pattern.sub(repl, content)
    if new_content != content:
        with open(filename, 'w') as f:
            f.write(new_content)
        print(f"Fixed {filename}")

os.chdir(r"d:\CASE STUDY\TRY2")
fix_fixed_format("ADMINRPT.SQLRPGLE", ["ADM41SFL", "ADM41CTL", "ADM42SFL", "ADM42CTL", "ADM43SFL", "ADM43CTL", "ADM44SFL", "ADM44CTL", "ADM45SFL", "ADM45CTL", "COMFTR", "MSGCTL", "MSGSFL"])
fix_fixed_format("ADMINUSR.SQLRPGLE", ["ADM1SFL", "ADM1CTL", "ADM1DSP", "COMFTR", "MSGCTL", "MSGSFL"])
fix_fixed_format("MENUS.SQLRPGLE", ["ADMIN", "COMFTR", "MSGCTL", "MSGSFL"])

fix_free_format("BOFCUS.SQLRPGLE", ["BOF1SFL", "BOF1CTL", "BOF1DSP", "IACSFL", "INACTL", "COMFTR", "MSGCTL", "MSGSFL"])
fix_free_format("bofacc.sqlrpgle", ["BOF2SFL", "BOF2CTL", "BOF2DSP", "IACSFL", "INACTL", "COMFTR", "MSGCTL", "MSGSFL"])
fix_free_format("LOGIN1.SQLRPGLE", ["LOGINR", "FGTPWD", "F4SFL", "F4CTL", "F4WDW", "MSGCTL", "MSGSFL"])
