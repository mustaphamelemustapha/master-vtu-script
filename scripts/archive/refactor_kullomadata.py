import os
import re

target_dir = '/Users/mustaphamelemustapha/Code/vtu-master-platform/mobile-core/lib'

config_content = """class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'AXISVTU_API_BASE',
    defaultValue: 'https://vtu-backend-8gsi.onrender.com/api/v1',
  );
  
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'KULLOMA DATA',
  );
  
  static const String primaryHex = String.fromEnvironment(
    'PRIMARY_COLOR',
    defaultValue: '0xFF0B4FD2',
  );

  static const String logoAssetPath = String.fromEnvironment(
    'LOGO_ASSET',
    defaultValue: 'assets/brand/KullomaData.jpeg',
  );

  static const String supportDomain = String.fromEnvironment(
    'SUPPORT_DOMAIN',
    defaultValue: 'kullomadata.com',
  );

  static const String topicName = String.fromEnvironment(
    'TOPIC_NAME',
    defaultValue: 'kullomadata_users',
  );

  static const String prefixName = String.fromEnvironment(
    'PREFIX_NAME',
    defaultValue: 'kullomadata',
  );
}
"""
with open(os.path.join(target_dir, 'config.dart'), 'w') as f:
    f.write(config_content)

def fix_content(content):
    modified = False

    # Replacements that don't depend on complex interpolation
    reps = [
        ("'kullomadata.com'", "AppConfig.supportDomain"),
        ('"kullomadata.com"', "AppConfig.supportDomain"),
        ("'kullomadata_users'", "AppConfig.topicName"),
        ('"kullomadata_users"', "AppConfig.topicName"),
    ]
    for old, new in reps:
        if old in content:
            content = content.replace(old, new)
            modified = True
            
    # For urls: https://kullomadata.com/... -> https://${AppConfig.supportDomain}/...
    if "https://kullomadata.com" in content:
        content = content.replace("https://kullomadata.com", "https://${AppConfig.supportDomain}")
        modified = True
        
    # For prefixes: kullomadata_... -> ${AppConfig.prefixName}_...
    if "kullomadata_" in content and "kullomadata_users" not in content:
        content = content.replace("kullomadata_", "${AppConfig.prefixName}_")
        modified = True
        
    if "tiktok.com/@kullomadata" in content:
        content = content.replace("tiktok.com/@kullomadata", "tiktok.com/@${AppConfig.prefixName}")
        modified = True

    # Check for standalone class KullomaDataLoader
    if "class KullomaDataLoader" in content or "KullomaDataLoader(" in content or "<KullomaDataLoader>" in content:
        content = content.replace("KullomaDataLoader", "DynamicBrandLoader")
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
            if "AppConfig" in new_content and "config.dart" not in new_content:
                import_stmt = "import 'package:axisvtu_flutter/config.dart';\n"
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
            
# Also rename kulloma_data_loader.dart to dynamic_brand_loader.dart
loader_path = os.path.join(target_dir, 'widgets', 'kulloma_data_loader.dart')
if os.path.exists(loader_path):
    new_loader_path = os.path.join(target_dir, 'widgets', 'dynamic_brand_loader.dart')
    os.rename(loader_path, new_loader_path)
    print("Renamed loader file.")
