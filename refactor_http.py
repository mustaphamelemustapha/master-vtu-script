import re
import os

files = [
    "/Users/mustaphamelemustapha/Code/vtu-master-platform/backend-core/vtu-backend/app/services/amigo.py",
    "/Users/mustaphamelemustapha/Code/vtu-master-platform/backend-core/vtu-backend/app/services/bills.py",
]

for file_path in files:
    with open(file_path, "r") as f:
        content = f.read()

    # Add a global client definition
    if "import httpx" in content and "GLOBAL_HTTP_CLIENT = httpx.Client" not in content:
        content = content.replace(
            "import httpx",
            "import httpx\n\nGLOBAL_HTTP_CLIENT = httpx.Client(timeout=30.0)\nGLOBAL_HTTP_CLIENT_FOLLOW = httpx.Client(timeout=30.0, follow_redirects=True)"
        )
        
    # Replace `with httpx.Client(timeout=self.timeout) as client:`
    # with `client = GLOBAL_HTTP_CLIENT` and fix indentation.
    lines = content.split('\n')
    new_lines = []
    
    in_with_block = False
    indent_level = 0
    
    for i, line in enumerate(lines):
        if "with httpx.Client(timeout=self.timeout) as client:" in line:
            indent_level = len(line) - len(line.lstrip())
            new_lines.append(line[:indent_level] + "client = GLOBAL_HTTP_CLIENT")
            in_with_block = True
            continue
        if "with httpx.Client(timeout=self.timeout, follow_redirects=True) as client:" in line:
            indent_level = len(line) - len(line.lstrip())
            new_lines.append(line[:indent_level] + "client = GLOBAL_HTTP_CLIENT_FOLLOW")
            in_with_block = True
            continue
            
        if in_with_block:
            current_indent = len(line) - len(line.lstrip())
            if current_indent <= indent_level and line.strip() != "":
                in_with_block = False
            else:
                if line.startswith(" " * (indent_level + 4)):
                    line = line[:indent_level] + line[indent_level+4:]
        new_lines.append(line)
        
    with open(file_path, "w") as f:
        f.write("\n".join(new_lines))
        
print("Refactored httpx clients for connection pooling!")
