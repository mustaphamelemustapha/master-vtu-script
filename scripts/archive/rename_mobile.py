import os
import re

target_dir = 'mobile-core/lib'

replacements = [
    ('assets/brand/meledata-icon.png', 'assets/brand/KullomaData.jpeg'),
    ('assets/brand/meledata-icon-clean.png', 'assets/brand/KullomaData.jpeg'),
    ('assets/brand/meledata_playstore_icon_512.png', 'assets/brand/KullomaData.jpeg'),
    ('assets/brand/meledata-logo.png', 'assets/brand/KullomaData.jpeg'),
    ('assets/brand/meledata-receipt-logo.jpg', 'assets/brand/KullomaData.jpeg'),
    ('MeleDataLoader', 'KullomaDataLoader'),
    ('tiktok.com/@meledata_ng', 'tiktok.com/@kullomadata'),
    ('meledata_users', 'kullomadata_users'),
    ('meledata_', 'kullomadata_')
]

for root, _, files in os.walk(target_dir):
    for f in files:
        if not f.endswith('.dart'):
            continue
        path = os.path.join(root, f)
        with open(path, 'r') as file:
            content = file.read()
            
        new_content = content
        for old, new in replacements:
            new_content = new_content.replace(old, new)
            
        if new_content != content:
            with open(path, 'w') as file:
                file.write(new_content)
            print(f"Updated {path}")
