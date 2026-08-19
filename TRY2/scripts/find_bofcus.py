import json

log_path = r"C:\Users\deepak\.gemini\antigravity-ide\brain\a55140cc-efd2-4649-a26d-85e64df1ab4f\.system_generated\logs\transcript_full.jsonl"

with open(log_path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

found_content = None
for line in reversed(lines):
    try:
        data = json.loads(line)
        if data.get('type') == 'PLANNER_RESPONSE':
            # check tool calls
            for tc in data.get('tool_calls', []):
                if tc.get('function', {}).get('name') == 'default_api:write_to_file':
                    args = json.loads(tc.get('function', {}).get('arguments', '{}'))
                    if 'BOFCUS.SQLRPGLE' in args.get('TargetFile', ''):
                        found_content = args.get('CodeContent')
                        break
        elif data.get('type') == 'USER_INPUT':
            content = data.get('content', '')
            if 'The following changes were made by the USER' in content and 'BOFCUS.SQLRPGLE' in content:
                # wait, maybe the user sent the full file earlier?
                pass
    except:
        pass

if not found_content:
    # search for view_file output
    for line in reversed(lines):
        try:
            data = json.loads(line)
            if data.get('type') == 'TOOL_RESPONSE':
                content = data.get('content', '')
                if 'file:///d:/CASE%20STUDY/TRY2/BOFCUS.SQLRPGLE' in content and 'Total Lines: 632' in content:
                    # this is just a partial view
                    pass
        except:
            pass

# Since we might not find it, let's just write a script that dumps ALL instances of "**FREE" from the transcript to see what we have
with open(r"d:\CASE STUDY\TRY2\find_free.py", 'w') as f:
    f.write('''import json
log_path = r"C:\\Users\\deepak\\.gemini\\antigravity-ide\\brain\\a55140cc-efd2-4649-a26d-85e64df1ab4f\\.system_generated\\logs\\transcript_full.jsonl"
with open(log_path, 'r', encoding='utf-8') as f:
    for i, line in enumerate(f):
        if "**FREE" in line:
            print(f"Line {i} has **FREE")
''')
