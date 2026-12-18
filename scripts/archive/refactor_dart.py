import os
import re

target_dir = '/Users/mustaphamelemustapha/Code/vtu-master-platform/mobile-core/lib'

def fix_content(content):
    modified = False
    
    # 1. Replace logo path
    if "'assets/brand/KullomaData.jpeg'" in content or '"assets/brand/KullomaData.jpeg"' in content:
        content = content.replace("'assets/brand/KullomaData.jpeg'", "AppConfig.logoAssetPath")
        content = content.replace('"assets/brand/KullomaData.jpeg"', "AppConfig.logoAssetPath")
        modified = True
        
    # 2. Replace KULLOMA DATA
    # Inside strings: '... KULLOMA DATA ...' -> '... ${AppConfig.appName} ...'
    # We can use regex to find KULLOMA DATA inside quotes and replace it with ${AppConfig.appName}
    if "KULLOMA DATA" in content:
        content = re.sub(r'KULLOMA DATA', r'${AppConfig.appName}', content)
        # But wait! If it's a standalone string like 'KULLOMA DATA' -> '${AppConfig.appName}'
        # or we could just do: 'KULLOMA DATA' -> AppConfig.appName
        # Let's clean up '${AppConfig.appName}' if it's the whole string:
        content = content.replace("'${AppConfig.appName}'", "AppConfig.appName")
        content = content.replace('"${AppConfig.appName}"', "AppConfig.appName")
        modified = True

    return content, modified

for root, _, files in os.walk(target_dir):
    for f in files:
        if not f.endswith('.dart') or f == 'config.dart':
            continue
        path = os.path.join(root, f)
        with open(path, 'r') as file:
            content = file.read()
            
        new_content, modified = fix_content(content)
        
        if modified:
            # check if we need to add import
            if "AppConfig" in new_content and "config.dart" not in new_content:
                # Add import to the top
                import_stmt = "import 'package:axisvtu_flutter/config.dart';\n"
                # find first import
                lines = new_content.split("\n")
                for i, line in enumerate(lines):
                    if line.startswith("import "):
                        lines.insert(i, import_stmt)
                        break
                else:
                    lines.insert(0, import_stmt)
                new_content = "\n".join(lines)
                
            with open(path, 'w') as file:
                file.write(new_content)
            print(f"Updated {path}")
