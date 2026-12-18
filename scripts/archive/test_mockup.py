import os
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

def create_gradient(width, height, top_color, bottom_color):
    base = Image.new("RGB", (width, height), top_color)
    top_r, top_g, top_b = top_color
    bot_r, bot_g, bot_b = bottom_color
    draw = ImageDraw.Draw(base)
    for y in range(height):
        ratio = y / float(height)
        r = int(top_r + (bot_r - top_r) * ratio)
        g = int(top_g + (bot_g - top_g) * ratio)
        b = int(top_b + (bot_b - top_b) * ratio)
        draw.line([(0, y), (width, y)], fill=(r, g, b))
    return base

def add_glow_orb(img, center_x, center_y, radius, color):
    orb = Image.new("RGBA", (radius * 2, radius * 2), (0, 0, 0, 0))
    draw = ImageDraw.Draw(orb)
    r_col, g_col, b_col = color
    for r in range(radius, 0, -2):
        alpha = int(45 * (1.0 - (r / radius)) ** 1.8)
        draw.ellipse(
            [radius - r, radius - r, radius + r, radius + r],
            fill=(r_col, g_col, b_col, alpha)
        )
    orb = orb.filter(ImageFilter.GaussianBlur(18))
    img.paste(orb, (center_x - radius, center_y - radius), orb)

def round_corners(im, radius):
    mask = Image.new("L", im.size, 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle([(0, 0), im.size], radius, fill=255)
    result = Image.new("RGBA", im.size, (0, 0, 0, 0))
    result.paste(im, (0, 0), mask)
    return result

print("Helper functions ready")
