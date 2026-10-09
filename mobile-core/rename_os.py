import os

replace_map = {
    "com.mmtech.axisvtu": "com.mmtech.kullomadata",
    "com.mmtech.meledata": "com.mmtech.kullomadata",
}

files_to_check = [
    "android/app/build.gradle.kts",
    "ios/Runner.xcodeproj/project.pbxproj",
]

for file_path in files_to_check:
    if os.path.exists(file_path):
        with open(file_path, "r") as f:
            content = f.read()
            
        new_content = content
        for k, v in replace_map.items():
            new_content = new_content.replace(k, v)
            
        if content != new_content:
            with open(file_path, "w") as f:
                f.write(new_content)
            print(f"Updated {file_path}")

print("Package ID renaming complete.")
