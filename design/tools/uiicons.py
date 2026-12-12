import math, os, sys
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from icons import svg, render
from PIL import Image, ImageDraw, ImageFont

OUT = ROOT + '/design/icons-ui'
W = 2  # stroke

def band_arc():
    # sagging band between handle bottoms (4.75,10.5) and (19.25,10.5), lowest at y=19
    half, sag = 7.25, 8.5
    r = (half**2 + sag**2) / (2 * sag); cy = 19 - r
    def ang(x, y):
        return (math.degrees(math.atan2(y - cy, x - 12)) + 90) % 360
    a_right = ang(19.25, 10.5); a_left = ang(4.75, 10.5)
    return ('arc', (12, cy), r, a_right, a_left, W)

DUMBBELL = [('rect', (5, 7.5, 8.5, 16.5), 1.5, W), ('rect', (15.5, 7.5, 19, 16.5), 1.5, W),
            ('line', [(8.5, 12), (15.5, 12)], W), ('line', [(2.5, 10), (2.5, 14)], W), ('line', [(21.5, 10), (21.5, 14)], W)]

def joint_figure(scale=1.0, ox=0, oy=0):
    # same squat figure as the app icon (design/icon mark A), drawn on the 24 grid
    p = lambda x, y: (ox + x * scale, oy + y * scale)
    return [('dot', p(10, 4), 2.1 * scale),
            ('line', [p(15.5, 9.5), p(9.5, 9.5), p(6, 14.5), p(12.5, 15), p(10, 20.5)], W),
            ('dot', p(9.5, 9.5), 1.6 * scale), ('dot', p(6, 14.5), 1.6 * scale), ('dot', p(12.5, 15), 1.6 * scale),
            ('dot', p(15.5, 9.5), 1.6 * scale), ('dot', p(10, 20.5), 1.6 * scale)]

def bars(n):
    out = []
    for i, (x, top) in enumerate([(6, 15), (12, 11), (18, 7)]):
        out.append((('line', [(x, top), (x, 19)], 2.5), i < n))
    return out

ICONS = {
    # tabs
    'tab-today': [('circle', (12, 12), 4, W)] + [
        ('line', [(12 + 7 * math.cos(math.radians(a)), 12 + 7 * math.sin(math.radians(a))),
                  (12 + 9.25 * math.cos(math.radians(a)), 12 + 9.25 * math.sin(math.radians(a)))], W)
        for a in range(0, 360, 45)],
    'tab-plan': [('dot', (5, 7), 1.4), ('dot', (5, 12), 1.4), ('dot', (5, 17), 1.4),
                 ('line', [(9, 7), (19.5, 7)], W), ('line', [(9, 12), (19.5, 12)], W), ('line', [(9, 17), (15.5, 17)], W)],
    'tab-workout': DUMBBELL,
    'tab-records': [('rect', (3.5, 5, 20.5, 20.5), 3, W), ('line', [(3.5, 10), (20.5, 10)], W),
                    ('line', [(8, 3), (8, 6.5)], W), ('line', [(16, 3), (16, 6.5)], W), ('dot', (8.5, 14.75), 1.4)],
    # equipment
    'eq-dumbbell': DUMBBELL,
    'eq-kettlebell': [('circle', (12, 14.5), 6.5, W), ('arc', (12, 7), 4, 270, 450, W),
                      ('line', [(8, 7), (8, 9.4)], W), ('line', [(16, 7), (16, 9.4)], W), ('line', [(8.5, 20.5), (15.5, 20.5)], W)],
    'eq-band': [('rect', (3, 4.5, 6.5, 10.5), 1.5, W), ('rect', (17.5, 4.5, 21, 10.5), 1.5, W), band_arc()],
    'eq-barbell': [('line', [(2, 12), (22, 12)], W), ('rect', (4.5, 6.5, 7.5, 17.5), 1.2, W),
                   ('rect', (16.5, 6.5, 19.5, 17.5), 1.2, W)],
    'eq-machine': [('rect', (4, 3, 20, 21), 2, W), ('line', [(12, 3), (12, 11)], W),
                   ('rect', (8.5, 11, 15.5, 17.5), 1.2, W)],
    'eq-bar': [('line', [(2.5, 5), (21.5, 5)], W), ('line', [(5, 5), (5, 21)], W), ('line', [(19, 5), (19, 21)], W),
               ('line', [(9, 5), (9, 8.5)], W), ('line', [(15, 5), (15, 8.5)], W)],
    'eq-mat': [('circle', (7, 14), 4.5, W), ('circle', (7, 14), 1.5, W),
               ('line', [(7, 9.5), (21, 9.5), (21, 18.5), (7, 18.5)], W)],
    'eq-none': joint_figure(),
    # camera can count this exercise: small joint-dot mark
    'camera-countable': joint_figure(),
}
LEVELS = {f'level-{n}': bars(n) for n in (1, 2, 3)}

def write_svg(name, groups):
    # groups: list of (shapes, opacity)
    body = []
    for shapes, op in groups:
        inner = svg(shapes, 24, 'currentColor').splitlines()[1:-1]
        if op < 1:
            inner = [f'  <g opacity="{op}">'] + ['  ' + l for l in inner] + ['  </g>']
        body += inner
    txt = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24">\n' + '\n'.join(body) + '\n</svg>\n'
    open(f'{OUT}/{name}.svg', 'w').write(txt)

def render_groups(groups, px, fg):
    im = Image.new('RGBA', (px, px), (0, 0, 0, 0))
    for shapes, op in groups:
        layer = render(shapes, 24, px, fg)
        if op < 1:
            a = layer.split()[3].point(lambda v: int(v * op)); layer.putalpha(a)
        im = Image.alpha_composite(im, layer)
    return im

all_groups = {}
for k, v in ICONS.items():
    all_groups[k] = [(v, 1.0)]
for k, v in LEVELS.items():
    on = [s for s, act in v if act]; off = [s for s, act in v if not act]
    g = [(on, 1.0)]
    if off: g.append((off, 0.3))
    all_groups[k] = g
for k, g in all_groups.items():
    write_svg(k, g)

# preview sheet
font = ImageFont.truetype(ROOT + '/assets/fonts/pretendard/Pretendard-Regular.otf', 22)
names = list(all_groups)
cols = 6; cell = 220; rows = math.ceil(len(names) / cols)
sheet = Image.new('RGBA', (cols * cell, rows * cell + 40), '#0A0C10')
d = ImageDraw.Draw(sheet)
for i, n in enumerate(names):
    x = (i % cols) * cell; y = (i // cols) * cell + 20
    color = '#C6FF4A' if n.startswith(('tab', 'camera')) else '#F2F4F7'
    big = render_groups(all_groups[n], 96, color)
    sheet.alpha_composite(big, (x + 20, y + 10))
    s1 = render_groups(all_groups[n], 24, color); s3 = render_groups(all_groups[n], 72, color)
    sheet.alpha_composite(s3, (x + 130, y + 22)); sheet.alpha_composite(s1, (x + 154, y + 104))
    d.text((x + 20, y + 140), n, fill='#9AA3AF', font=font)
sheet.convert('RGB').save(f'{OUT}/preview.png')
print('ok', len(names))
