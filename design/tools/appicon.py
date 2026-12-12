import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from icons import svg, render
from PIL import Image, ImageDraw, ImageFont

OUT = ROOT + '/design/icon'
LIME = '#C6FF4A'; BG = '#0A0C10'
W = 92; R = 62

def fig(dx=0, dy=0, s=1.0, cx=512, cy=512, w=W, r=R, head=70):
    P = lambda x, y: (round(cx + (x - cx) * s + dx, 1), round(cy + (y - cy) * s + dy, 1))
    head_c = P(540, 270); sh = P(500, 410); hip = P(360, 600); kn = P(590, 640)
    an = P(480, 830); wr = P(720, 440)
    return [
        ('line', [sh, hip, kn, an], w * s if s < 1 else w),
        ('line', [sh, wr], w * s if s < 1 else w),
        ('dot', head_c, head * s),
        *[('dot', p, r * s) for p in (sh, hip, kn, an, wr)],
    ]

A = fig(dx=-28, dy=-40)
# B: the same figure on a rep ring
B = [('arc', (512, 512), 300, 20, 340, 44)] + fig(dx=-20, dy=-22, s=0.6, w=120, r=78, head=88)

variants = {'a': A, 'b': B}
for name, shapes in variants.items():
    open(f'{OUT}/mark-{name}.svg', 'w').write(svg(shapes, 1024, LIME, BG))
    open(f'{OUT}/mark-{name}-foreground.svg', 'w').write(svg(shapes, 1024, LIME))
    render(shapes, 1024, 1024, LIME, BG).convert('RGB').save(f'{OUT}/mark-{name}-1024.png')
    render(shapes, 1024, 1024, LIME).save(f'{OUT}/mark-{name}-foreground-1024.png')

# preview sheet: big, adaptive masks with safe zone, then 48 and 29 px at 1x and 3x
font = ImageFont.truetype(ROOT + '/assets/fonts/pretendard/Pretendard-SemiBold.otf', 26)
small = ImageFont.truetype(ROOT + '/assets/fonts/pretendard/Pretendard-Regular.otf', 20)
sheet = Image.new('RGB', (1500, 560 * len(variants) + 40), '#1E2530')
d = ImageDraw.Draw(sheet)
y = 30
cur = Image.open(ROOT + '/assets/icon/icon.png').convert('RGBA')
for name, shapes in variants.items():
    d.text((30, y), f'시안 {name.upper()}', fill='white', font=font)
    big = render(shapes, 1024, 300, LIME, BG)
    sheet.paste(big, (30, y + 50))
    # adaptive masks: circle and squircle-ish, with the 66% safe zone dashed
    for i, mask in enumerate(['circle', 'rounded']):
        m = Image.new('L', (300, 300), 0); md = ImageDraw.Draw(m)
        if mask == 'circle': md.ellipse((0, 0, 299, 299), fill=255)
        else: md.rounded_rectangle((0, 0, 299, 299), radius=70, fill=255)
        tile = render(shapes, 1024, 300, LIME, BG)
        sheet.paste(tile, (360 + i * 330, y + 50), m)
        dd = ImageDraw.Draw(sheet)
        o = 360 + i * 330; s0 = 300 * 0.17
        dd.ellipse((o + s0, y + 50 + s0, o + 300 - s0, y + 50 + 300 - s0), outline='#555b66', width=1)
    d.text((360, y + 360), '적응형 아이콘 가림(원·둥근 사각), 회색 원 = 가운데 66% 안전 영역', fill='#8B94A3', font=small)
    # small sizes: actual pixels (1x) and as seen on a 3x phone
    x = 1030
    for px in (48, 29):
        t1 = render(shapes, 1024, px, LIME, BG)
        sheet.paste(t1, (x, y + 60))
        t3 = render(shapes, 1024, px * 3, LIME, BG)
        sheet.paste(t3, (x, y + 130))
        d.text((x, y + 140 + px * 3), f'{px}px', fill='#8B94A3', font=small)
        x += px * 3 + 40
    d.text((1030, y + 400), '위: 실제 픽셀 1배 / 아래: 3배 화면에서 보이는 크기', fill='#8B94A3', font=small)
    y += 560
sheet.save(f'{OUT}/preview.png')

# before / after at 48 and 29
cmp = Image.new('RGB', (760, 300), '#1E2530'); cd = ImageDraw.Draw(cmp)
cd.text((20, 14), '지금 아이콘                     시안 A                       시안 B', fill='white', font=small)
for col, src in enumerate([cur, None, None]):
    for row, px in enumerate((48, 29)):
        if src is not None:
            t = src.resize((px * 3, px * 3), Image.LANCZOS)
        else:
            t = render(variants['ab'[col - 1]], 1024, px * 3, LIME, BG)
        cmp.paste(t, (20 + col * 250, 50 + row * 160), t if t.mode == 'RGBA' else None)
cmp.save(f'{OUT}/compare-small.png')
print('done')
