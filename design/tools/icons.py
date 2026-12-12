"""Icon generator: writes SVG sources and renders PNG with PIL (4x supersample).
Shapes: ('line', [(x,y),...], width) round caps/joins; ('dot', (x,y), r);
('arc', (cx,cy), r, start_deg, end_deg, width) round caps (deg clockwise from 12 o'clock);
('rect', (x0,y0,x1,y1), radius, width) outline; ('circle', (cx,cy), r, width) outline."""
import math, sys, os
from PIL import Image, ImageDraw, ImageFont

def _pt(cx, cy, r, deg):
    a = math.radians(deg - 90)
    return (cx + r * math.cos(a), cy + r * math.sin(a))

def svg(shapes, size, fg, bg=None, bg_radius=0):
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">']
    if bg:
        out.append(f'  <rect width="{size}" height="{size}" rx="{bg_radius}" fill="{bg}"/>')
    g = f'  <g fill="none" stroke="{fg}" stroke-linecap="round" stroke-linejoin="round">'
    out.append(g)
    for s in shapes:
        k = s[0]
        if k == 'line':
            pts = ' '.join(f'{x:g},{y:g}' for x, y in s[1])
            out.append(f'    <polyline points="{pts}" stroke-width="{s[2]:g}"/>')
        elif k == 'dot':
            (x, y), r = s[1], s[2]
            out.append(f'    <circle cx="{x:g}" cy="{y:g}" r="{r:g}" fill="{fg}" stroke="none"/>')
        elif k == 'circle':
            (x, y), r, w = s[1], s[2], s[3]
            out.append(f'    <circle cx="{x:g}" cy="{y:g}" r="{r:g}" stroke-width="{w:g}"/>')
        elif k == 'rect':
            (x0, y0, x1, y1), rad, w = s[1], s[2], s[3]
            out.append(f'    <rect x="{x0:g}" y="{y0:g}" width="{x1-x0:g}" height="{y1-y0:g}" rx="{rad:g}" stroke-width="{w:g}"/>')
        elif k == 'arc':
            (cx, cy), r, a0, a1, w = s[1], s[2], s[3], s[4], s[5]
            p0 = _pt(cx, cy, r, a0); p1 = _pt(cx, cy, r, a1)
            large = 1 if (a1 - a0) % 360 > 180 else 0
            out.append(f'    <path d="M{p0[0]:.2f},{p0[1]:.2f} A{r:g},{r:g} 0 {large} 1 {p1[0]:.2f},{p1[1]:.2f}" stroke-width="{w:g}"/>')
    out.append('  </g>')
    out.append('</svg>')
    return '\n'.join(out) + '\n'

def render(shapes, size, px, fg, bg=None, bg_radius=0, ss=4):
    S = px * ss; k = S / size
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if bg:
        d.rounded_rectangle((0, 0, S - 1, S - 1), radius=bg_radius * k, fill=bg)
    def cap(p, w):
        r = w * k / 2
        d.ellipse((p[0]*k - r, p[1]*k - r, p[0]*k + r, p[1]*k + r), fill=fg)
    for s in shapes:
        t = s[0]
        if t == 'line':
            pts, w = s[1], s[2]
            for a, b in zip(pts, pts[1:]):
                d.line((a[0]*k, a[1]*k, b[0]*k, b[1]*k), fill=fg, width=max(1, round(w*k)))
            for p in pts: cap(p, w)
        elif t == 'dot':
            (x, y), r = s[1], s[2]
            d.ellipse(((x-r)*k, (y-r)*k, (x+r)*k, (y+r)*k), fill=fg)
        elif t == 'circle':
            (x, y), r, w = s[1], s[2], s[3]
            d.ellipse(((x-r)*k, (y-r)*k, (x+r)*k, (y+r)*k), outline=fg, width=max(1, round(w*k)))
        elif t == 'rect':
            (x0, y0, x1, y1), rad, w = s[1], s[2], s[3]
            d.rounded_rectangle((x0*k, y0*k, x1*k, y1*k), radius=rad*k, outline=fg, width=max(1, round(w*k)))
        elif t == 'arc':
            (cx, cy), r, a0, a1, w = s[1], s[2], s[3], s[4], s[5]
            ro = r + w / 2
            d.arc(((cx-ro)*k, (cy-ro)*k, (cx+ro)*k, (cy+ro)*k), a0 - 90, a1 - 90, fill=fg, width=max(1, round(w*k)))
            cap(_pt(cx, cy, r, a0), w); cap(_pt(cx, cy, r, a1), w)
    return im.resize((px, px), Image.LANCZOS)
