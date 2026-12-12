#!/usr/bin/env python3
"""Offline preview renderer for Workspace.Map (no Studio). Flat-shaded painter's-algorithm render of
every Part/SpawnLocation in a Rojo-built .rbxlx. Approximate only: no textures, terrain, GUIs or lighting FX.
usage: render_map.py place.rbxlx outdir [prefix]"""
import math, os, sys, xml.etree.ElementTree as ET
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

def parts_from(path):
    root = ET.parse(path).getroot()
    out = []
    def walk(item, trail):
        name = item.findtext("Properties/string[@name='Name']") or ""
        here = trail + [name]
        if item.get("class") in ("Part", "SpawnLocation", "WedgePart"):
            p = item.find("Properties")
            cf = p.find("CoordinateFrame[@name='CFrame']")
            v = [float(cf.findtext(k)) for k in ("X","Y","Z","R00","R01","R02","R10","R11","R12","R20","R21","R22")]
            s = p.find("Vector3[@name='size']")
            size = [float(s.findtext(k)) for k in "XYZ"]
            c = int(p.findtext("Color3uint8[@name='Color3uint8']") or 0)
            col = ((c >> 16) & 255, (c >> 8) & 255, c & 255)
            shape = int(p.findtext("token[@name='shape']") or 1) if item.get("class") != "WedgePart" else 3
            tr = float(p.findtext("float[@name='Transparency']") or 0)
            out.append(dict(name=name, path="/".join(here), pos=np.array(v[:3]), rot=np.array(v[3:]).reshape(3,3),
                            size=np.array(size), color=col, shape=shape, transparency=tr))
        for child in item.findall("Item"):
            walk(child, here)
    for item in root.findall("Item"):
        walk(item, [])
    return [p for p in out if p["path"].startswith("Workspace/Map")]

def polys(p):
    """Return list of (world_vertices Nx3, solid) faces."""
    R, P, S = p["rot"], p["pos"], p["size"] / 2
    def w(local):
        return P + R @ (np.array(local) * S)
    faces = []
    if p["shape"] == 1 or p["shape"] == 3:
        c = [w([x,y,z]) for x in (-1,1) for y in (-1,1) for z in (-1,1)]
        if p["shape"] == 3:  # wedge: slope from top-back to bottom-front
            c[2] = w([-1,-1,-1]); c[6] = w([1,-1,-1])  # (x,1,-1)->collapsed
        idx = [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
        faces = [np.array([c[i] for i in f]) for f in idx]
    elif p["shape"] == 0:
        n1, n2 = 10, 7
        for i in range(n1):
            for j in range(n2):
                pts = []
                for a, b in ((i,j),(i+1,j),(i+1,j+1),(i,j+1)):
                    th, ph = a * 2*math.pi/n1, -math.pi/2 + b*math.pi/n2
                    pts.append(w([math.cos(ph)*math.cos(th), math.sin(ph), math.cos(ph)*math.sin(th)]))
                faces.append(np.array(pts))
    elif p["shape"] == 2:  # cylinder along local X
        n = 14
        ring = [(math.cos(k*2*math.pi/n), math.sin(k*2*math.pi/n)) for k in range(n)]
        faces.append(np.array([w([1,cy,cz]) for cy,cz in ring]))
        faces.append(np.array([w([-1,cy,cz]) for cy,cz in reversed(ring)]))
        for k in range(n):
            a, b = ring[k], ring[(k+1) % n]
            faces.append(np.array([w([-1,a[0],a[1]]), w([1,a[0],a[1]]), w([1,b[0],b[1]]), w([-1,b[0],b[1]])]))
    return faces

LIGHT = np.array([-.45, .8, .35]); LIGHT /= np.linalg.norm(LIGHT)

def render(parts, cam, look, out, size=(1280,720), fov=60, ortho=None, labels=None, title=""):
    W, H = size
    fwd = np.array(look, float) - np.array(cam, float); fwd /= np.linalg.norm(fwd)
    right = np.cross(fwd, [0,1,0]); right /= np.linalg.norm(right)
    up = np.cross(right, fwd)
    f = (H/2) / math.tan(math.radians(fov)/2)
    cam = np.array(cam, float)
    near = .5
    def to_cam(v):
        d = v - cam
        return np.array([d @ right, d @ up, d @ fwd])
    def clip(poly):
        if ortho: return poly
        out = []
        for i in range(len(poly)):
            a, b = poly[i], poly[(i+1) % len(poly)]
            ina, inb = a[2] >= near, b[2] >= near
            if ina: out.append(a)
            if ina != inb:
                t = (near - a[2]) / (b[2] - a[2])
                out.append(a + (b - a) * t)
        return out
    def proj2(q):
        if ortho: return (W/2 + q[0]*ortho, H/2 - q[1]*ortho)
        return (W/2 + f*q[0]/q[2], H/2 - f*q[1]/q[2])
    def proj(v):
        q = to_cam(v)
        if ortho: return (W/2 + q[0]*ortho, H/2 - q[1]*ortho, q[2])
        if q[2] < near: return None
        return (W/2 + f*q[0]/q[2], H/2 - f*q[1]/q[2], q[2])
    FLAT = ("Field","PlotBase","Yard","Footwalk","Edge","Green","Bank","Water","Floor","Outskirts","DesertRing","ForestRing","MeadowRing")
    items = []
    for p in parts:
        if p["transparency"] >= .99: continue
        center = p["pos"]
        flat = p["name"].startswith(FLAT) or p["name"].startswith("Path") and p["size"][1] < 1
        for face in polys(p):
            c = face.mean(axis=0)
            n = np.cross(face[1]-face[0], face[2]-face[0])
            if np.linalg.norm(n) < 1e-9 and len(face) > 3: n = np.cross(face[2]-face[0], face[3]-face[0])
            nn = np.linalg.norm(n)
            if nn < 1e-9: continue
            n = n / nn
            if np.dot(n, c - center) < 0: n = -n
            view = (c - cam) if not ortho else fwd
            if np.dot(n, view) > 0: continue  # back face
            cpoly = clip([to_cam(v) for v in face])
            if len(cpoly) < 3: continue
            pts = [proj2(q) for q in cpoly]
            # Flat ground layers are painted first, lowest first; everything else back-to-front.
            depth = (1e9 - p["pos"][1]*1000 - (face[:,1].max())) if flat else float(np.mean([q[2] for q in cpoly]))
            shade = .55 + .45 * max(0, float(np.dot(n, LIGHT)))
            col = tuple(int(min(255, ch*shade)) for ch in p["color"])
            items.append((depth, pts, col, p["transparency"]))
    items.sort(key=lambda t: -t[0])
    img = Image.new("RGB", size, (178, 216, 245))
    sky = ImageDraw.Draw(img)
    for yy in range(H):  # simple sky gradient
        t = yy / H
        sky.line([(0,yy),(W,yy)], fill=(int(150+80*t), int(200+40*t), int(245+5*t)))
    draw = ImageDraw.Draw(img, "RGBA")
    for depth, pts, col, tr in items:
        a = int(255 * (1 - tr))
        draw.polygon(pts, fill=col + (a,))
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 14)
        big = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
    except OSError:
        font = big = ImageFont.load_default()
    boxes = []
    for lab in labels or []:
        q = proj(np.array(lab["pos"], float))
        if not q: continue
        dist = q[2] if not ortho else 50
        if dist > lab.get("max", 1e9): continue
        hw = lab["w"]/2*(f/dist if not ortho else ortho); hh = lab["h"]/2*(f/dist if not ortho else ortho)
        if hw < 6: continue
        box = (q[0]-hw, q[1]-hh, q[0]+hw, q[1]+hh)
        boxes.append((box, lab["text"]))
        draw.rounded_rectangle(box, radius=max(2, hh*.4), fill=(43,29,58,225))
        tw = draw.textlength(lab["text"], font=font)
        fs = font
        draw.text((q[0]-tw/2, q[1]-8), lab["text"], fill=lab.get("color", (255,246,229)), font=fs)
    if title and not os.environ.get("NOTITLE"): draw.text((12, 10), title, fill=(43,29,58), font=big)
    img.save(out)
    overlaps = 0
    for i in range(len(boxes)):
        for j in range(i+1, len(boxes)):
            a, b = boxes[i][0], boxes[j][0]
            if a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]: overlaps += 1
    return overlaps, len(boxes)

def text_labels(parts, own="Plot3"):
    """World labels as the game creates them at runtime (PlotService). w/h are studs."""
    labels = []
    zones = {"Meadow": ("Sunny Meadow", (126,217,87)), "Forest": ("Whisper Forest  $2.5K", (76,170,105)), "Desert": ("Dusty Dunes  $25K", (242,193,78))}
    for p in parts:
        segs = p["path"].split("/")
        if p["name"] == "ZoneSign" and len(segs) > 2 and own and own not in segs:
            continue  # the client hides other plots' zone signs (UIController)
        if p["name"] == "ZoneSign" and own in segs and "Desert" in segs:
            continue  # ...and gates past the next locked one (fresh save shown)
        if p["name"] == "ZoneSign" and len(segs) > 2:
            text, col = zones.get(segs[-2], ("Zone", (255,255,255)))
            labels.append(dict(pos=p["pos"], w=p["size"][0]*.92, h=p["size"][1]*.8, text=text, color=col, max=230 if "$" in text else 80))
        elif p["name"] == "PlotSign":
            labels.append(dict(pos=p["pos"], w=p["size"][0]*.92, h=p["size"][1]*.8, text="Owner's Ranch", max=70))
        elif p["name"] == "Title" and "Welcome" in p["path"]:
            labels.append(dict(pos=p["pos"], w=p["size"][0]*.92, h=p["size"][1]*.8, text="LASSO CRITTERS!", color=(255,201,60), max=160))
    return labels

def views(parts, outdir, prefix):
    outdir = Path(outdir); outdir.mkdir(parents=True, exist_ok=True)
    labels = text_labels(parts)
    report = {}
    # Plot3 sits at yaw -15 deg; a player stands on its deck looking out along the lane.
    a = math.radians(-15); s, c = math.sin(a), math.cos(a)
    deck = np.array([s*106, 0, c*106]); out = np.array([s, 0, c])
    shots = {
        "top": dict(cam=[0, 900, 140], look=[0, 0, 141], ortho=1.65, fov=60),
        "overview": dict(cam=[0, 150, -170], look=[0, 0, 110], fov=55),
        "player_view": dict(cam=list(deck - out*16 + [0, 9, 0]), look=list(deck + out*70), fov=70),
        "hub_view": dict(cam=[0, 16, -62], look=[0, 4, 60], fov=70),
    }
    for name, kw in shots.items():
        o, n = render(parts, kw["cam"], kw["look"], outdir / f"{prefix}{name}.png", fov=kw["fov"], ortho=kw.get("ortho"),
                      labels=None if name == "top" else labels, title=f"{prefix}{name}")
        report[name] = (o, n)
    return report

if __name__ == "__main__":
    parts = parts_from(sys.argv[1])
    print(len(parts), "parts")
    print(views(parts, sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else ""))
