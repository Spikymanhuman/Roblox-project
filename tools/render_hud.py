#!/usr/bin/env python3
"""Mock-render the HUD layout (from shared/HudLayout via tools/dump_hud.luau) over a map preview.
usage: render_hud.py backdrop.png outdir"""
import json, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
F = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
PAL = {"Sun": ((255,201,60),(255,159,28)), "Green": ((126,217,87),(61,187,78)), "Sky": ((110,200,255),(58,141,255)),
       "Coral": ((255,107,107),(232,69,69)), "Grape": ((176,92,255),(123,63,228)), "Cream": ((255,246,229),(243,221,179))}
LOOK = {"Cash": ("Cream", "$ 1,250\n+$12/s"), "Strength": (None, "ARM 14"), "Pen": ("Cream", "PEN 6 / 8"),
        "MenuToggle": ("Cream", "≡"), "Shop": ("Coral", "SHOP"), "Index": ("Sky", "INDEX"), "Rewards": ("Green", "REWARDS"),
        "Rebirth": ("Grape", "REBIRTH"), "Settings": ("Cream", "⚙ SETTINGS"), "Throw": ("Sun", "THROW"), "Train": ("Green", "TRAIN"),
        "Auto": ("Sky", "AUTO OFF"), "Hint": (None, "Hold THROW. Release in the green."), "Meter": ("Meter", ""),
        "Stampede": ("Grape", "STAMPEDE 1:42"), "Toast": ("Sky", "Welcome back! +$320"), "Reveal": ("Cream", "PUFFBALL SHEEP\nCOMMON • $1/s • NEW!")}
INK = (43,29,58)

def grad(draw, box, c1, c2, radius):
    x0,y0,x1,y1 = box
    draw.rounded_rectangle(box, radius=radius, fill=c2, outline=INK, width=3)
    draw.rounded_rectangle((x0+3,y0+3,x1-3,(y0+y1)/2), radius=max(1,radius-3), fill=c1)

def fit(draw, text, box, maxsize):
    x0,y0,x1,y1 = box
    for size in range(int(maxsize), 7, -1):
        font = ImageFont.truetype(F, size)
        bb = draw.multiline_textbbox((0,0), text, font=font, align="center")
        if bb[2]-bb[0] <= (x1-x0)*.9 and bb[3]-bb[1] <= (y1-y0)*.8: break
    bb = draw.multiline_textbbox((0,0), text, font=font, align="center")
    draw.multiline_text(((x0+x1)/2-(bb[2]-bb[0])/2, (y0+y1)/2-(bb[3]-bb[1])/2-bb[1]), text, font=font, fill=INK, align="center")

def render(shot, backdrop, out, menu_open, popups):
    W, H = shot["w"], shot["h"]
    img = Image.open(backdrop).convert("RGB").resize((W, H))
    d = ImageDraw.Draw(img, "RGBA")
    if shot["thumb"]:
        x,y,w,h = shot["thumb"]
        d.rectangle((x,y,x+w,y+h), fill=(255,255,255,40), outline=(255,255,255,160), width=2)
        d.ellipse((x+w*.18, y+h*.25, x+w*.18+min(w,h)*.55, y+h*.25+min(w,h)*.55), outline=(255,255,255,200), width=4)
        d.text((x+8, y+6), "thumbstick zone (kept clear)", fill=(255,255,255,230), font=ImageFont.truetype(F, 12))
    if shot["jump"]:
        x,y,w,h = shot["jump"]
        d.ellipse((x+8,y+8,x+w-8,y+h-8), fill=(255,255,255,70), outline=(255,255,255,200), width=3)
        d.text((x+w/2-14, y+h/2-7), "JUMP", fill=(255,255,255,230), font=ImageFont.truetype(F, 11))
    rects = shot["rects"]
    order = ["Cash","Strength","Pen","MenuToggle","Settings","Shop","Index","Rewards","Rebirth","Hint","Stampede","Meter","Auto","Train","Throw","Toast","Reveal"]
    collapsed = shot["collapsed"]
    if collapsed and menu_open:
        x,y,w,h = rects["MenuPanel"]
        d.rounded_rectangle((x,y,x+w,y+h), radius=14, fill=(43,29,58,150))
    for name in order:
        if name not in rects: continue
        if name in ("Toast","Reveal") and not popups: continue
        if collapsed and name in ("Shop","Index","Rewards","Rebirth","Settings") and not menu_open: continue
        x,y,w,h = rects[name]
        box = (x, y, x+w, y+h)
        pal, text = LOOK[name]
        if pal == "Meter":
            d.rounded_rectangle(box, radius=h/2, fill=(255,246,229), outline=INK, width=3)
            segs = [(255,107,107),(255,201,60),(126,217,87),(110,200,255),(176,92,255)]
            for i,c in enumerate(segs):
                d.rectangle((x+6+(w-12)*i/5, y+6, x+6+(w-12)*(i+1)/5, y+h-6), fill=c)
            d.rectangle((x+w*.43, y+2, x+w*.57, y+h-2), outline=(233,255,169), width=3)
            d.rectangle((x+w*.6, y+1, x+w*.6+5, y+h-1), fill=(255,255,255), outline=INK)
            continue
        if pal is None:
            fit(d, text, box, h*.8)
            continue
        c1, c2 = PAL[pal]
        radius = h/2 if name in ("Throw","Pen","MenuToggle","Hint") else 12
        grad(d, box, c1, c2, radius)
        fit(d, text, box, h*.45 if "\n" in text else h*.5)
    d.text((8, H-18), f'{shot["name"]}  ({shot["mode"]}, menu {"open" if menu_open else "closed"})  layout problems: {shot["problems"]}', fill=(255,255,255,255), font=ImageFont.truetype(F, 12), stroke_width=2, stroke_fill=INK)
    img.save(out)

def main():
    backdrop, outdir = sys.argv[1], Path(sys.argv[2])
    outdir.mkdir(parents=True, exist_ok=True)
    lines = subprocess.run(["luau", str(ROOT/"tools/dump_hud.luau")], capture_output=True, text=True, check=True).stdout.splitlines()
    for line in lines:
        shot = json.loads(line)
        render(shot, backdrop, outdir/f'hud_{shot["name"]}.png', False, False)
        if shot["collapsed"]:
            render(shot, backdrop, outdir/f'hud_{shot["name"]}_menu_open.png', True, True)
        print(shot["name"], "problems", shot["problems"])

if __name__ == "__main__":
    main()
