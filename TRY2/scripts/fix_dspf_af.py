import sys
import re

file_path = 'd:/CASE STUDY/TRY2/LOGINDSPF.DSPF'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Specifically replace the lines in ADM42CTL
# Let's target the exact string matches
replacements = {
    "MF_1           8   B  8  3": "AF_1           8A  B  8  3",
    "MF_2           7   B  8 13": "AF_2           7A  B  8 13",
    "MF_3          10   B  8 23": "AF_3          10A  B  8 23",
    "MF_4          10   B  8 53": "AF_4          10A  B  8 53",
    "MF_5           1   B  8 67": "AF_5           1A  B  8 67",
    "MF_8          10   B  8106": "AF_8            L  B  8106DATFMT(*ISO)",
    "MF_9          10   B  8119": "AF_9            L  B  8119DATFMT(*ISO)",
}

for old, new in replacements.items():
    content = content.replace(old, new)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated LOGINDSPF.DSPF successfully.")
