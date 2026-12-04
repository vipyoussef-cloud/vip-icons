import numpy as np
from PIL import Image, ImageDraw
def ios_squircle_mask(size=1024, corner_radius=225, exponent=4.0):
    y, x = np.ogrid[:size, :size]
    cx = cy = size / 2
    half = size / 2
    nx = (x - cx) / half
    ny = (y - cy) / half
    equation = (np.abs(nx) ** exponent + np.abs(ny) ** exponent)
    mask = np.clip(1.5 - equation * 1.2, 0, 1)
    mask = (mask * 255).astype(np.uint8)
    return Image.fromarray(mask, mode='L')
def make_ios_icon(input_image_path, output_path="ios_icon.png"):
    size = 1024
    img = Image.open(input_image_path).convert("RGBA")
    img = img.resize((size, size), Image.LANCZOS)
    mask = ios_squircle_mask(size=size)
    output = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    output.paste(img, (0, 0), mask)
    output.save(output_path, "PNG")
    print(f"تم ✅ اتحفظ في {output_path}")
make_ios_icon("app.png")
