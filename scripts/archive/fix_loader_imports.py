import os

target_dir = '/Users/mustaphamelemustapha/Code/vtu-master-platform/mobile-core/lib'

for root, _, files in os.walk(target_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        path = os.path.join(root, f)
        with open(path, 'r') as file:
            content = file.read()
            
        if 'kulloma_data_loader.dart' in content:
            new_content = content.replace('kulloma_data_loader.dart', 'dynamic_brand_loader.dart')
            with open(path, 'w') as file:
                file.write(new_content)
            print(f"Fixed import in {path}")
