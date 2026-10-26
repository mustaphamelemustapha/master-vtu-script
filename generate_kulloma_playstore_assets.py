import os
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

OUTPUT_DIR = "kulloma-playstore-assets"
ASSET_DIR = "kulloma asset"
BRAND_DIR = "mobile-core/assets/brand"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# -------------------------------------------------------------
# Fonts setup
# -------------------------------------------------------------
FONT_BOLD_PATH = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
FONT_REGULAR_PATH = "/System/Library/Fonts/HelveticaNeue.ttc"

def get_font(size, bold=True):
    try:
        if bold:
            return ImageFont.truetype(FONT_BOLD_PATH, size)
        else:
            return ImageFont.truetype(FONT_REGULAR_PATH, size)
    except Exception:
        return ImageFont.load_default()

# -------------------------------------------------------------
# Color Utilities
# -------------------------------------------------------------
def create_vertical_gradient(width, height, top_color, bottom_color):
    base = Image.new("RGBA", (width, height), top_color + (255,))
    top_r, top_g, top_b = top_color
    bot_r, bot_g, bot_b = bottom_color
    draw = ImageDraw.Draw(base)
    for y in range(height):
        ratio = y / float(height)
        r = int(top_r + (bot_r - top_r) * ratio)
        g = int(top_g + (bot_g - top_g) * ratio)
        b = int(top_b + (bot_b - top_b) * ratio)
        draw.line([(0, y), (width, y)], fill=(r, g, b, 255))
    return base

def add_glow(base_img, cx, cy, radius, color, max_alpha=50):
    glow = Image.new("RGBA", (radius * 2, radius * 2), (0, 0, 0, 0))
    draw = ImageDraw.Draw(glow)
    r_col, g_col, b_col = color
    steps = 40
    for i in range(steps):
        r = radius * (1 - i / steps)
        alpha = int(max_alpha * ((1 - i / steps) ** 1.6))
        draw.ellipse([radius - r, radius - r, radius + r, radius + r], fill=(r_col, g_col, b_col, alpha))
    glow = glow.filter(ImageFilter.GaussianBlur(12))
    base_img.paste(glow, (int(cx - radius), int(cy - radius)), glow)

def round_image(im, radius):
    im = im.convert("RGBA")
    mask = Image.new("L", im.size, 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([(0, 0), im.size], radius, fill=255)
    result = Image.new("RGBA", im.size, (0, 0, 0, 0))
    result.paste(im, (0, 0), mask)
    return result

# -------------------------------------------------------------
# Phone Mockup Frame Builder
# -------------------------------------------------------------
def build_phone_mockup(screen_img_path, target_width=760, target_height=1620, corner_radius=52):
    bezel_width = 16
    frame_w = target_width + bezel_width * 2
    frame_h = target_height + bezel_width * 2
    
    # 1. Shadow layer
    shadow_pad = 70
    full_w = frame_w + shadow_pad * 2
    full_h = frame_h + shadow_pad * 2
    shadow_img = Image.new("RGBA", (full_w, full_h), (0, 0, 0, 0))
    s_draw = ImageDraw.Draw(shadow_img)
    
    # Layered realistic diffuse shadows
    s_draw.rounded_rectangle(
        [shadow_pad + 8, shadow_pad + 28, shadow_pad + frame_w - 8, shadow_pad + frame_h + 36],
        corner_radius + 4,
        fill=(0, 0, 0, 110)
    )
    shadow_img = shadow_img.filter(ImageFilter.GaussianBlur(32))
    
    # 2. Outer phone frame (Sleek Titanium / Midnight Black)
    device = Image.new("RGBA", (frame_w, frame_h), (0, 0, 0, 0))
    dev_draw = ImageDraw.Draw(device)
    
    # Outer bezel with metallic rim
    dev_draw.rounded_rectangle([(0, 0), (frame_w, frame_h)], corner_radius, fill=(18, 24, 38, 255))
    dev_draw.rounded_rectangle([(1, 1), (frame_w - 2, frame_h - 2)], corner_radius, outline=(60, 80, 115, 180), width=2)
    dev_draw.rounded_rectangle([(bezel_width - 2, bezel_width - 2), (frame_w - bezel_width + 1, frame_h - bezel_width + 1)], corner_radius - 6, outline=(10, 14, 24, 255), width=2)
    
    # 3. Load & scale screenshot
    with Image.open(screen_img_path) as s_raw:
        s_rgb = s_raw.convert("RGBA")
        # Crop system notification bar slightly if needed or fit cleanly
        s_scaled = s_rgb.resize((target_width, target_height), Image.Resampling.LANCZOS)
        s_rounded = round_image(s_scaled, corner_radius - 8)
        device.paste(s_rounded, (bezel_width, bezel_width), s_rounded)
        
    # 4. Camera punch-hole / speaker
    hole_radius = 11
    hole_cx = frame_w // 2
    hole_cy = bezel_width + 24
    dev_draw.ellipse(
        [hole_cx - hole_radius, hole_cy - hole_radius, hole_cx + hole_radius, hole_cy + hole_radius],
        fill=(8, 10, 16, 255),
        outline=(30, 41, 59, 200),
        width=1
    )
    # Lens glint
    dev_draw.ellipse(
        [hole_cx - 3, hole_cy - 4, hole_cx + 1, hole_cy],
        fill=(30, 60, 120, 220)
    )
    
    # Combine shadow + device
    final_mockup = Image.new("RGBA", (full_w, full_h), (0, 0, 0, 0))
    final_mockup.paste(shadow_img, (0, 0), shadow_img)
    final_mockup.paste(device, (shadow_pad, shadow_pad), device)
    return final_mockup

# -------------------------------------------------------------
# Generate 1080x2400 Showcase Screenshots
# -------------------------------------------------------------
SLIDES = [
    {
        "filename": "01_screenshot_home_dashboard.png",
        "image": f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.33.04.jpeg",
        "badge": "⚡ AUTOMATED VTU PLATFORM",
        "badge_color": (0, 198, 255), # Cyan
        "title": "Instant Airtime & Data Top-Up",
        "subtitle": "Sub-second fulfillment, automated wallet funding & multi-network services.",
        "gradient": ((8, 15, 36), (15, 23, 42)), # Deep navy to dark slate
        "glow": (11, 79, 210), # Electric blue
    },
    {
        "filename": "02_screenshot_buy_data.png",
        "image": f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.33.04 (1).jpeg",
        "badge": "📶 WHOLESALE DATA RATES",
        "badge_color": (245, 158, 11), # Amber
        "title": "Cheapest SME & Gifting Plans",
        "subtitle": "Direct server connection for MTN, Airtel, Glo & 9mobile at rock-bottom prices.",
        "gradient": ((12, 10, 34), (20, 15, 50)), # Midnight purple
        "glow": (139, 92, 246), # Royal violet
    },
    {
        "filename": "03_screenshot_services_hub.png",
        "image": f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.32.05 (3).jpeg",
        "badge": "🛠 ALL-IN-ONE UTILITIES",
        "badge_color": (16, 185, 129), # Emerald green
        "title": "Complete Digital Bill Hub",
        "subtitle": "Pay electricity tokens, renew cable TV, purchase WAEC/JAMB PINs instantly.",
        "gradient": ((6, 20, 26), (10, 32, 40)), # Deep teal
        "glow": (16, 185, 129), # Emerald
    },
    {
        "filename": "04_screenshot_virtual_banking.png",
        "image": f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.32.05 (1).jpeg",
        "badge": "💳 DEDICATED ACCOUNTS",
        "badge_color": (0, 198, 255), # Cyan
        "title": "Zero-Fee Auto Wallet Funding",
        "subtitle": "Dedicated personal virtual accounts powered by Wema Bank & Moniepoint MFB.",
        "gradient": ((10, 18, 40), (14, 28, 60)), # Deep cobalt
        "glow": (0, 198, 255), # Cyan
    },
    {
        "filename": "05_screenshot_wholesale_pricing.png",
        "image": f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.32.05 (2).jpeg",
        "badge": "💼 PARTNER & RESELLER TIER",
        "badge_color": (245, 158, 11), # Gold/Amber
        "title": "Wholesale Reseller Pricing",
        "subtitle": "Unlock VIP agent rates, automate customer deliveries and earn steady profit.",
        "gradient": ((20, 12, 10), (36, 20, 15)), # Warm deep mahogany
        "glow": (245, 158, 11), # Amber
    },
    {
        "filename": "06_screenshot_profile_rewards.png",
        "image": f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.32.06.jpeg",
        "badge": "🏆 VIP LEADERBOARD & REWARDS",
        "badge_color": (236, 72, 153), # Rose pink
        "title": "Senior Men Board & Promos",
        "subtitle": "Earn generous referral bonuses, claim campaign rewards and climb the ranks.",
        "gradient": ((20, 8, 26), (36, 14, 46)), # Rich plum
        "glow": (217, 70, 239), # Fuchsia
    },
]

print("Starting generation of 6 showcase screenshots (1080x2400)...")
for idx, slide in enumerate(SLIDES):
    W, H = 1080, 2400
    canvas = create_vertical_gradient(W, H, slide["gradient"][0], slide["gradient"][1])
    
    # Atmospheric glows
    add_glow(canvas, W // 2, 280, 480, slide["glow"], max_alpha=40)
    add_glow(canvas, W // 2, 1600, 600, slide["glow"], max_alpha=25)
    
    draw = ImageDraw.Draw(canvas)
    
    # 1. Badge Pill
    badge_text = slide["badge"]
    font_badge = get_font(30, bold=True)
    b_bbox = font_badge.getbbox(badge_text)
    bw = b_bbox[2] - b_bbox[0]
    bh = b_bbox[3] - b_bbox[1]
    
    pill_pad_x = 24
    pill_pad_y = 10
    pill_w = bw + pill_pad_x * 2
    pill_h = bh + pill_pad_y * 2
    pill_x = (W - pill_w) // 2
    pill_y = 120
    
    # Draw pill background & border
    r, g, b = slide["badge_color"]
    draw.rounded_rectangle(
        [(pill_x, pill_y), (pill_x + pill_w, pill_y + pill_h)],
        radius=pill_h // 2,
        fill=(r, g, b, 32),
        outline=(r, g, b, 120),
        width=2
    )
    draw.text((pill_x + pill_pad_x, pill_y + pill_pad_y - 2), badge_text, font=font_badge, fill=(r, g, b, 255))
    
    # 2. Main Title
    font_title = get_font(60, bold=True)
    title_text = slide["title"]
    t_bbox = font_title.getbbox(title_text)
    tw = t_bbox[2] - t_bbox[0]
    draw.text(((W - tw) // 2, pill_y + pill_h + 30), title_text, font=font_title, fill=(255, 255, 255, 255))
    
    # 3. Subtitle
    font_sub = get_font(32, bold=False)
    sub_text = slide["subtitle"]
    # Simple word wrap for subtitle
    words = sub_text.split(" ")
    lines = []
    curr = []
    for w in words:
        test = " ".join(curr + [w])
        if font_sub.getbbox(test)[2] > W - 140:
            lines.append(" ".join(curr))
            curr = [w]
        else:
            curr.append(w)
    if curr:
        lines.append(" ".join(curr))
        
    sub_y = pill_y + pill_h + 105
    for line in lines:
        lw = font_sub.getbbox(line)[2] - font_sub.getbbox(line)[0]
        draw.text(((W - lw) // 2, sub_y), line, font=font_sub, fill=(160, 178, 205, 240))
        sub_y += 42
        
    # 4. Device Mockup
    mockup = build_phone_mockup(slide["image"], target_width=760, target_height=1640, corner_radius=54)
    # Center mockup horizontally and place it floating from bottom
    mockup_x = (W - mockup.width) // 2
    mockup_y = 520
    canvas.paste(mockup, (mockup_x, mockup_y), mockup)
    
    out_path = os.path.join(OUTPUT_DIR, slide["filename"])
    canvas.convert("RGB").save(out_path, quality=95)
    print(f"Generated: {out_path}")

# -------------------------------------------------------------
# Generate 1024x500 Feature Graphic
# -------------------------------------------------------------
print("Generating Google Play Feature Graphic (1024x500)...")
FW, FH = 1024, 500
f_canvas = create_vertical_gradient(FW, FH, (7, 14, 34), (13, 22, 45))
add_glow(f_canvas, 180, 250, 260, (11, 79, 210), max_alpha=55) # Left glow
add_glow(f_canvas, 820, 250, 300, (0, 198, 255), max_alpha=45) # Right glow

f_draw = ImageDraw.Draw(f_canvas)

# 1. Left side branding
logo_path = f"{BRAND_DIR}/kullomadata_playstore_icon_512.png"
if os.path.exists(logo_path):
    with Image.open(logo_path) as l_raw:
        l_thumb = l_raw.resize((96, 96), Image.Resampling.LANCZOS)
        l_round = round_image(l_thumb, 22)
        # Subtle glow border around icon
        f_draw.rounded_rectangle([(56, 46), (56 + 100, 46 + 100)], 24, outline=(0, 198, 255, 140), width=2)
        f_canvas.paste(l_round, (58, 48), l_round)

# App Name & Subheading
f_title_font = get_font(42, bold=True)
f_draw.text((176, 50), "KULLOMA DATA", font=f_title_font, fill=(255, 255, 255, 255))

f_tag_font = get_font(20, bold=True)
f_draw.text((178, 102), "Fast, Reliable Airtime & Utility Top-Ups", font=f_tag_font, fill=(0, 198, 255, 255))

# 4 Key Value Prop Cards / Badges
bullet_items = [
    ("⚡ Instant Data & Airtime", "Sub-second delivery across MTN, Airtel, Glo & 9mobile"),
    ("💳 Automated Virtual Accounts", "Zero-fee funding via Wema Bank & Moniepoint MFB"),
    ("💼 Wholesale Partner Rates", "Scale your telecom reseller business with high margins"),
    ("🔒 Secure Biometric & PIN", "Bank-grade encrypted wallet & transaction safety")
]

item_y = 168
font_item_title = get_font(21, bold=True)
font_item_sub = get_font(15, bold=False)

for title, sub in bullet_items:
    # Pill box
    f_draw.rounded_rectangle([(56, item_y), (520, item_y + 60)], 14, fill=(18, 28, 55, 180), outline=(45, 65, 105, 120), width=1)
    # Title
    f_draw.text((72, item_y + 8), title, font=font_item_title, fill=(255, 255, 255, 255))
    # Sub
    f_draw.text((72, item_y + 34), sub, font=font_item_sub, fill=(155, 175, 205, 230))
    item_y += 72

# 2. Right side: Dual floating phones showing Real App Screens!
# Phone 1 (Back, angled or offset): Buy Data screen
phone1_src = f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.33.04 (1).jpeg"
p1_mockup = build_phone_mockup(phone1_src, target_width=240, target_height=520, corner_radius=22)
# Resize whole mockup
p1_scale = p1_mockup.resize((int(p1_mockup.width * 0.72), int(p1_mockup.height * 0.72)), Image.Resampling.LANCZOS)
f_canvas.paste(p1_scale, (740, 50), p1_scale)

# Phone 2 (Front hero): Home screen
phone2_src = f"{ASSET_DIR}/WhatsApp Image 2026-10-26 at 12.33.04.jpeg"
p2_mockup = build_phone_mockup(phone2_src, target_width=250, target_height=540, corner_radius=24)
p2_scale = p2_mockup.resize((int(p2_mockup.width * 0.82), int(p2_mockup.height * 0.82)), Image.Resampling.LANCZOS)
f_canvas.paste(p2_scale, (570, 70), p2_scale)

feature_out = os.path.join(OUTPUT_DIR, "00_feature_graphic_1024x500.png")
f_canvas.convert("RGB").save(feature_out, quality=95)
print(f"Generated: {feature_out}")

print("\nAll Google Play Store assets successfully generated in:", OUTPUT_DIR)
