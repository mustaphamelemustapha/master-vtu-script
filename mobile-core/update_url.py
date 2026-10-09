import os

config_path = "/Users/mustaphamelemustapha/Code/vtu-master-platform/mobile-core/lib/config.dart"
with open(config_path, "r") as f:
    content = f.read()

new_content = content.replace(
    "'https://vtu-backend-8gsi.onrender.com/api/v1'", 
    "'https://api.kullomadata.com/api/v1'"
)

with open(config_path, "w") as f:
    f.write(new_content)
    
print("Updated config.dart with new Coolify URL!")
