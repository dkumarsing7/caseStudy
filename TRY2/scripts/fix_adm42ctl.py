import sys
import re

file_path = 'd:/CASE STUDY/TRY2/LOGINDSPF.DSPF'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Remove CF09 from ADM42CTL
# Look for ADM42CTL and then replace the block
pattern_cf09 = r"(     A\s+R ADM42CTL\s+SFLCTL\(ADM42SFL\).*?)     A\s+CF09\(09 'Fold/Drop'\)\n"
content = re.sub(pattern_cf09, r'\1', content, flags=re.DOTALL)

pattern_drop = r"     A N49\s+SFLDROP\(CA24\)\n"
content = re.sub(pattern_drop, '', content)

pattern_fold = r"     A  49\s+SFLFOLD\(CA24\)\n"
content = re.sub(pattern_fold, '', content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
print("Updated LOGINDSPF.DSPF successfully.")
