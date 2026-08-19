import os

def fix_adminaud_comments():
    filename = 'ADMINAUD.SQLRPGLE'
    with open(filename, 'r', encoding='utf-8', errors='replace') as f:
        lines = f.readlines()

    fixed_lines = []
    for idx, line in enumerate(lines):
        # Check if line is intended as a comment line containing '*'
        stripped = line.lstrip()
        if stripped.startswith('*'):
            # Reformat to have exactly 6 leading spaces so '*' lands on column 7
            comment_text = stripped.rstrip('\r\n')
            new_line = '      ' + comment_text + '\n'
            fixed_lines.append(new_line)
        else:
            fixed_lines.append(line)

    with open(filename, 'w', encoding='utf-8') as f:
        f.writelines(fixed_lines)

    print("Fixed comment alignments in ADMINAUD.SQLRPGLE")

if __name__ == '__main__':
    fix_adminaud_comments()
