import re

file_path = "/Users/mustaphamelemustapha/Code/vtu-master-platform/backend-core/vtu-backend/app/api/v1/endpoints/services.py"
with open(file_path, "r") as f:
    content = f.read()

if "from fastapi import BackgroundTasks" not in content:
    content = content.replace(
        "from fastapi import APIRouter, Depends, HTTPException, Request, Response",
        "from fastapi import APIRouter, Depends, HTTPException, Request, Response, BackgroundTasks"
    )

content = content.replace(
    "def purchase_airtime(request: Request, payload: AirtimePurchaseRequest, user: User = Depends(get_current_user), db: Session = Depends(get_db)):",
    "def purchase_airtime(request: Request, payload: AirtimePurchaseRequest, background_tasks: BackgroundTasks, user: User = Depends(get_current_user), db: Session = Depends(get_db)):\n    return _purchase_airtime_impl(request, payload, background_tasks, user, db)\n\ndef _purchase_airtime_impl(request: Request, payload: AirtimePurchaseRequest, background_tasks: BackgroundTasks, user: User, db: Session):"
)

split_marker = "    provider = get_bills_provider()"
lines = content.split('\n')

start_idx = -1
for i, line in enumerate(lines):
    if line.startswith("def _purchase_airtime_impl"):
        start_idx = i
        break

split_idx = -1
end_idx = -1
if start_idx != -1:
    for i in range(start_idx, len(lines)):
        if lines[i].startswith(split_marker) and split_idx == -1:
            split_idx = i
        if lines[i].startswith("@router"):
            if split_idx != -1:
                end_idx = i
                break
if end_idx == -1:
    end_idx = len(lines)

if split_idx != -1:
    top_part = lines[:split_idx]
    bottom_part = lines[split_idx:end_idx]
    rest = lines[end_idx:]
    
    for i in range(len(top_part)):
        if "db.close()" in top_part[i] and i > start_idx:
            top_part[i] = "    # db.close() removed as it's handled by FastAPI"
            
    top_code = "\n".join(top_part)
    
    injection = """
    background_tasks.add_task(
        _process_airtime_purchase_bg,
        tx_id, user_id, fcm_token, reference,
        payload.dict() if hasattr(payload, 'dict') else payload,
        float(base_amount), float(charge_amount)
    )
    
    return {
        "status": "pending",
        "message": "Airtime purchase request is being processed. Please check your transaction history shortly.",
        "transaction_id": tx_id
    }

def _process_airtime_purchase_bg(
    tx_id, user_id, fcm_token, reference,
    payload_dict, base_amount_float, charge_amount_float
):
    base_amount = base_amount_float
    charge_amount = charge_amount_float
"""
    new_bottom = []
    for line in bottom_part:
        if line.startswith("    "):
            pass
        # rename payload to payload_dict?
        line = line.replace("payload.network", "payload_dict.get('network')")
        line = line.replace("payload.phone_number", "payload_dict.get('phone_number')")
        line = line.replace("payload.user_promo_id", "payload_dict.get('user_promo_id')")
        line = line.replace("getattr(payload, \"user_promo_id\", None)", "payload_dict.get('user_promo_id')")
        new_bottom.append(line)
        
    bottom_code = "\n".join(new_bottom)
    
    final_content = top_code + "\n" + injection + bottom_code + "\n" + "\n".join(rest)
    
    with open(file_path, "w") as f:
        f.write(final_content)
    print("Successfully refactored services.py")
else:
    print("Could not find split point")
