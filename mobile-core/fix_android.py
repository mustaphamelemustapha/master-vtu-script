import os
import shutil

# Fix AndroidManifest.xml package attribute if necessary
manifest_path = "android/app/src/main/AndroidManifest.xml"
if os.path.exists(manifest_path):
    with open(manifest_path, "r") as f:
        content = f.read()
    new_content = content.replace('package="com.mmtech.axisvtu"', 'package="com.mmtech.kullomadata"')
    new_content = new_content.replace('package="com.mmtech.meledata"', 'package="com.mmtech.kullomadata"')
    if new_content != content:
        with open(manifest_path, "w") as f:
            f.write(new_content)
        print("Updated AndroidManifest.xml")

# Rename the kotlin directory
old_dir = "android/app/src/main/kotlin/com/mmtech/axisvtu"
old_dir2 = "android/app/src/main/kotlin/com/mmtech/meledata"
new_dir = "android/app/src/main/kotlin/com/mmtech/kullomadata"

if os.path.exists(old_dir):
    os.rename(old_dir, new_dir)
    print(f"Renamed {old_dir} to {new_dir}")
elif os.path.exists(old_dir2):
    os.rename(old_dir2, new_dir)
    print(f"Renamed {old_dir2} to {new_dir}")
    
# Update MainActivity.kt
main_activity_path = os.path.join(new_dir, "MainActivity.kt")
if os.path.exists(main_activity_path):
    with open(main_activity_path, "r") as f:
        content = f.read()
    new_content = content.replace("package com.mmtech.axisvtu", "package com.mmtech.kullomadata")
    new_content = new_content.replace("package com.mmtech.meledata", "package com.mmtech.kullomadata")
    if new_content != content:
        with open(main_activity_path, "w") as f:
            f.write(new_content)
        print("Updated MainActivity.kt")
        
