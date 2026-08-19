import json
log_path = r"C:\Users\deepak\.gemini\antigravity-ide\brain\a55140cc-efd2-4649-a26d-85e64df1ab4f\.system_generated\logs\transcript_full.jsonl"
with open(log_path, 'r', encoding='utf-8') as f:
    for i, line in enumerate(f):
        if "**FREE" in line:
            print(f"Line {i} has **FREE")
