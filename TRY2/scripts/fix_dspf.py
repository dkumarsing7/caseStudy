import sys
import re

file_path = 'd:/CASE STUDY/TRY2/LOGINDSPF.DSPF'

# Example script to safely modify AS/400 DDS source files locally
# while preserving strict column alignments.

def modify_dds(pattern, replacement):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    new_content = re.sub(pattern, replacement, content)

    if content != new_content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print("Modification successful.")
    else:
        print("Pattern not found.")

if __name__ == "__main__":
    print("Example DDS Modifier Script")
