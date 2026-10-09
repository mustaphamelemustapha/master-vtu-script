import re

file_path = "/Users/mustaphamelemustapha/Code/vtu-master-platform/backend-core/vtu-backend/app/api/v1/endpoints/data.py"
with open(file_path, "r") as f:
    content = f.read()

# Make buy_data accept BackgroundTasks
content = content.replace(
    "def buy_data(request: Request, payload: BuyDataRequest, user: User = Depends(get_current_user), db: Session = Depends(get_db)):",
    "from fastapi import BackgroundTasks\ndef buy_data(request: Request, payload: BuyDataRequest, background_tasks: BackgroundTasks, user: User = Depends(get_current_user), db: Session = Depends(get_db)):"
)

content = content.replace(
    "return _buy_data_impl(request, payload, user, db)",
    "return _buy_data_impl(request, payload, background_tasks, user, db)"
)

content = content.replace(
    "def _buy_data_impl(request: Request, payload: BuyDataRequest, user: User, db: Session):",
    "def _buy_data_impl(request: Request, payload: BuyDataRequest, background_tasks: BackgroundTasks, user: User, db: Session):"
)

# Find the point where it executes the provider
split_marker = "    # 3. ROUTE TO PROVIDER"
if split_marker in content:
    print("Found split marker")
else:
    print("Split marker not found")

lines = content.split('\n')
split_idx = -1
for i, line in enumerate(lines):
    if line.startswith(split_marker):
        split_idx = i
        break

if split_idx != -1:
    top_part = lines[:split_idx]
    bottom_part = lines[split_idx:]
    
    # In top_part, remove db.close() because FastAPI dependency handles it for us (or maybe not if we explicitly closed it)
    # Actually, we should just remove db.close() because FastAPI get_db is a context manager!
    # If we close it, when get_db yields back it tries to close it again.
    
    # Wait, the code was doing db.close() to free it before the slow HTTP call.
    # Since we are returning immediately, the get_db will naturally close it.
    for i in range(len(top_part)):
        if "db.close()" in top_part[i]:
            top_part[i] = "    # db.close() removed as it's handled by FastAPI"
            
    # We will enqueue bottom_part to background_tasks
    # we need to capture all variables passed to bottom part.
    top_code = "\n".join(top_part)
    
    # we inject the background task call
    injection = """
    background_tasks.add_task(
        _process_data_purchase_bg,
        tx_id, user_id, fcm_token, reference, phone, price,
        plan_network, plan_provider, plan_provider_plan_id, plan_plan_code, plan_plan_name, plan_data_size, plan_fallback_provider, plan_fallback_provider_plan_id, plan_dispatch_count, plan_dispatch_plan_id, payload.dict() if hasattr(payload, 'dict') else payload
    )
    
    return {
        "status": "pending",
        "message": "Data purchase request is being processed. Please check your transaction history shortly.",
        "transaction_id": tx_id
    }

def _process_data_purchase_bg(
    tx_id, user_id, fcm_token, reference, phone, price,
    network_key, plan_provider, p_plan_id, plan_plan_code, plan_plan_name, plan_data_size, plan_fallback_provider, plan_fallback_provider_plan_id, plan_dispatch_count, plan_dispatch_plan_id, payload_dict
):
    plan_network = network_key
    target_ref = reference
"""
    # Replace references in bottom_part
    new_bottom = []
    for line in bottom_part:
        if line.startswith("    "): # unindent 1 level if needed? No, the original was indented 4 spaces
            pass
        # rename network_key to network_key if needed, but we passed it as network_key
        # rename payload to payload_dict?
        line = line.replace("payload.", "payload_dict.get(")
        new_bottom.append(line)
        
    bottom_code = "\n".join(new_bottom)
    bottom_code = bottom_code.replace("payload_dict.get(bypass_duplicate_check)", "payload_dict.get('bypass_duplicate_check')")
    
    final_content = top_code + "\n" + injection + bottom_code
    
    with open(file_path, "w") as f:
        f.write(final_content)
    print("Successfully refactored data.py")
else:
    print("Could not find split point")
