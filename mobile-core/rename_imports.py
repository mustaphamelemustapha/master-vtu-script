import os

for root, dirs, files in os.walk("lib"):
    for file in files:
        if file.endswith(".dart"):
            file_path = os.path.join(root, file)
            with open(file_path, "r") as f:
                content = f.read()
            new_content = content.replace("package:axisvtu_flutter", "package:kullomadata_flutter")
            new_content = new_content.replace("package:meledata_flutter", "package:kullomadata_flutter")
            if content != new_content:
                with open(file_path, "w") as f:
                    f.write(new_content)
print("Dart imports updated.")
