"""Draws the app icon (rounded square, blue gradient, lightning bolt) and
writes the Windows .ico and the macOS AppIcon set.

Run from the project root:  python tool/make_icon.py   (needs Pillow)
"""
from PIL import Image, ImageDraw, ImageFilter

S = 1024


def draw(size: int = S) -> Image.Image:
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    # Diagonal gradient from Flutter blue to teal.
    grad = Image.new("RGBA", (S, S))
    px = grad.load()
    a, b = (11, 116, 222), (0, 191, 165)
    for y in range(S):
        for x in range(S):
            t = (x + y) / (2 * S)
            px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)
    mask = Image.new("L", (S, S), 0)
    m = 64  # margin, like other desktop icons
    ImageDraw.Draw(mask).rounded_rectangle((m, m, S - m, S - m), radius=210, fill=255)
    img.paste(grad, (0, 0), mask)
    # Bolt with a soft shadow.
    bolt = [(560, 170), (300, 560), (480, 560), (420, 860), (730, 440), (545, 440), (640, 170)]
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).polygon([(x + 14, y + 22) for x, y in bolt], fill=(0, 0, 0, 90))
    img = Image.alpha_composite(img, shadow.filter(ImageFilter.GaussianBlur(18)))
    ImageDraw.Draw(img).polygon(bolt, fill=(255, 255, 255, 255))
    return img.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    big = draw()
    big.save("windows/runner/resources/app_icon.ico",
             sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    for n in (16, 32, 64, 128, 256, 512, 1024):
        big.resize((n, n), Image.LANCZOS).save(f"macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{n}.png")
    print("icons written")
