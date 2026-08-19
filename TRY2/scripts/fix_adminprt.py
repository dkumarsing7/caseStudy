import re

file_path = r"d:\CASE STUDY\PRTF\ADMINPRT.PRTF"
with open(file_path, "r", encoding="utf-8") as f:
    lines = f.readlines()

new_lines = []
i = 0
while i < len(lines):
    line = lines[i]
    if "DEEPSING21" in line:
        # Check if the next line is a continuation (starts with PF)
        if i + 1 < len(lines) and "PF)" in lines[i+1]:
            # It's a broken REFFLD
            match = re.search(r"REFFLD\((.*?)\s+DEEPSING21/(.*?)-\s*$", line)
            if match:
                ref_field = match.group(1)
                ref_file_start = match.group(2)
                # Next line has the rest
                next_line = lines[i+1]
                ref_file_end = next_line.strip().replace(")", "")
                
                # Combine them
                ref_file = ref_file_start + ref_file_end
                new_line = f"     A                                      REFFLD({ref_field} *LIBL/{ref_file})\n"
                new_lines.append(new_line)
                i += 2
                continue
    new_lines.append(line)
    i += 1

with open(file_path, "w", encoding="utf-8") as f:
    f.writelines(new_lines)
print("Fixed DEEPSING21 references in ADMINPRT.PRTF")
