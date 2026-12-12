#!/usr/bin/env python3
"""Build the source-backed ranch model (assets/Map.rbxm), with no external models or scripts.

v3 art pass (Dec 12, 2026): one continuous ground made of concentric zone rings, so lanes no longer float
over the void; clean throw lanes (decor moved into the gaps between lanes); toy-style props from a small
palette; wooden gate arches carry the zone names; a compact ranch yard with paths, a barn, pond and windmill;
low rolling hills and mesas on the horizon. Gameplay geometry (plots, ThrowSpot, pens, Field, Gate, ZoneSign,
TrainingPost, PlotSign, BackupSpawn) keeps its names, hierarchy and positions."""
import json, math, random, subprocess, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RNG = random.Random(931)

# ---- palette (ART_DIRECTION section 2) ----
WOOD = (185,128,75)
DARK = (122,78,45)
CREAM = (255,246,229)
PATH = (227,193,139)
STONE = (168,172,176)
STONE_DARK = (138,142,148)
RED = (214,84,72)
HAY = (255,201,92)
BLOOMS = ((255,133,127), CREAM, (255,209,67), (176,92,255))
LEAF = ((97,178,72), (82,160,64), (120,196,86))
PINE = ((62,140,78), (74,156,88), (88,170,98))
HUB_GROUND = (150,214,104)
RING = {"Meadow": (139,212,94), "Forest": (95,174,82), "Desert": (233,196,120)}
FIELD = {"Meadow": (126,217,87), "Forest": (76,170,105), "Desert": (242,193,78)}
EDGE = {"Meadow": (95,174,62), "Forest": (47,125,79), "Desert": (207,150,67)}
SAND = (233,196,120)
MESA = ((214,150,92), (226,166,104), (199,136,84))
HILL = ((112,182,82), (124,192,90), (104,170,78))

PIVOT = 106
LANES = (-75,-45,-15,15,45,75)
BANDS = (("Meadow",0,90), ("Forest",90,180), ("Desert",180,300))

def model(cls="Model", **children):
    return {"$className": cls, **children}

def orient(prop, yaw=0, roll=0):
    x,y,z=prop["CFrame"][:3]
    sy,cy=math.sin(math.radians(yaw)),math.cos(math.radians(yaw))
    sr,cr=math.sin(math.radians(roll)),math.cos(math.radians(roll))
    prop["CFrame"]=[x,y,z,cy*cr,-cy*sr,sy,sr,cr,0,-sy*cr,sy*sr,cy]

def part(parent, name, xyz, size, color, material="SmoothPlastic",
         shape="Block", angle=0, collide=True, cls="Part", roll=0):
    prop = dict(Anchored=True, CFrame=[*xyz,1,0,0,0,1,0,0,0,1], Size=size, Material=material,
                Color=[v/255 for v in color], CanCollide=collide, TopSurface="Smooth",
                BottomSurface="Smooth", CastShadow=min(size) >= .65)
    if cls == "Part":
        prop["Shape"] = shape
    if angle or roll:
        orient(prop,yaw=angle,roll=roll)
    parent[name] = {"$className": cls, "$properties": prop}
    return prop

def ball(parent, name, xyz, size, color, material="SmoothPlastic"):
    return part(parent, name, xyz, size, color, material, shape="Ball", collide=False)

def disc(parent, name, xyz, height, diameter, color, material="SmoothPlastic", collide=False):
    """Vertical-axis cylinder (Roblox cylinders run along X; roll 90 stands them up)."""
    return part(parent, name, xyz, [height,diameter,diameter], color, material, "Cylinder", collide=collide, roll=90)

def polar(r, deg, y=0.0):
    a=math.radians(deg)
    return [math.sin(a)*r, y, math.cos(a)*r]

# ---- props: few, chunky, consistent ----
def round_tree(parent, name, xyz, s):
    x,y,z=xyz
    m=parent[name]=model()
    disc(m,"Trunk",[x,y+1.6*s,z],3.2*s,1.1*s,DARK,"Wood")
    c=LEAF[RNG.randrange(3)]
    ball(m,"Crown",[x,y+4.4*s,z],[4.6*s,4.2*s,4.6*s],c)
    ball(m,"CrownTop",[x+.5*s,y+5.6*s,z-.3*s],[3.0*s,2.7*s,3.0*s],tuple(min(255,v+18) for v in c))

def pine_tree(parent, name, xyz, s):
    """Toy tiered pine: stacked flat discs instead of lumpy spheres."""
    x,y,z=xyz
    m=parent[name]=model()
    disc(m,"Trunk",[x,y+1.0*s,z],2.0*s,.9*s,DARK,"Wood")
    c=PINE[RNG.randrange(3)]
    for j,(dy,d) in enumerate(((2.3,4.8),(3.7,3.6),(5.0,2.4))):
        disc(m,f"Tier{j}",[x,y+dy*s,z],1.5*s,d*s,c)
    ball(m,"Tip",[x,y+6.0*s,z],[1.1*s,1.1*s,1.1*s],c)

def hay_bale(parent, name, xyz, yaw):
    p=part(parent,name,[xyz[0],1.3,xyz[2]],[2.4,2.6,2.6],HAY,"SmoothPlastic","Cylinder",collide=False)
    orient(p,yaw=yaw)

def flower_patch(parent, name, xyz):
    m=parent[name]=model()
    x,_,z=xyz
    for n in range(4):
        dx,dz=RNG.uniform(-2.2,2.2),RNG.uniform(-2.2,2.2)
        disc(m,f"Stem{n}",[x+dx,.55,z+dz],1.1,.22,EDGE["Meadow"])
        ball(m,f"Bloom{n}",[x+dx,1.2,z+dz],[1.1,.55,1.1],BLOOMS[(n+RNG.randrange(4))%4])

def rock(parent, name, xyz, s):
    m=parent[name]=model()
    x,_,z=xyz
    yaw=RNG.uniform(0,90)
    part(m,"Stone",[x,.55*s,z],[2.6*s,1.3*s,2.0*s],STONE,"SmoothPlastic",angle=yaw,collide=False)
    part(m,"Pebble",[x+1.6*s,.35*s,z+.6*s],[1.2*s,.7*s,1.0*s],STONE_DARK,"SmoothPlastic",angle=yaw+25,collide=False)

def cactus(parent, name, xyz, s):
    m=parent[name]=model()
    x,_,z=xyz
    green=(76,164,96)
    disc(m,"Body",[x,2.4*s,z],4.8*s,1.3*s,green)
    ball(m,"Top",[x,4.8*s,z],[1.3*s,1.0*s,1.3*s],green)
    disc(m,"ArmL",[x-1.3*s,2.9*s,z],1.8*s,.8*s,green)
    part(m,"JointL",[x-.8*s,2.2*s,z],[1.2*s,.7*s,.7*s],green,collide=False)
    disc(m,"ArmR",[x+1.3*s,3.4*s,z],1.6*s,.8*s,green)
    part(m,"JointR",[x+.8*s,2.8*s,z],[1.2*s,.7*s,.7*s],green,collide=False)

def mesa(parent, name, xyz, s, yaw):
    m=parent[name]=model()
    x,_,z=xyz
    part(m,"Base",[x,1.6*s,z],[9*s,3.2*s,7*s],MESA[0],"SmoothPlastic",angle=yaw,collide=False)
    part(m,"Mid",[x,3.9*s,z],[6.4*s,1.6*s,5*s],MESA[1],"SmoothPlastic",angle=yaw,collide=False)
    part(m,"Cap",[x,5.0*s,z],[7*s,.6*s,5.6*s],MESA[2],"SmoothPlastic",angle=yaw,collide=False)

def build():
    m=model()
    hub=m["Hub"]=model()
    # ---- one continuous ground: concentric rings line up with the zone bands of every lane ----
    ground=hub["Ground"]=model()
    disc(ground,"Outskirts",[0,-.9,40],1.0,1100,SAND,"Sand",True)
    disc(ground,"DesertRing",[0,-.62,0],.5,2*(PIVOT+300)+20,RING["Desert"],"Sand",True)
    disc(ground,"ForestRing",[0,-.57,0],.5,2*(PIVOT+180),RING["Forest"],"Grass",True)
    disc(ground,"MeadowRing",[0,-.52,0],.5,2*(PIVOT+90),RING["Meadow"],"Grass",True)
    disc(ground,"Green",[0,-.47,0],.5,2*(PIVOT-10),HUB_GROUND,"Grass",True)
    # Ranch yard with a stone rim, and a path from the yard to every plot.
    disc(hub,"Yard",[0,-.18,0],.3,56,PATH,"Ground")
    for i in range(16):
        a=i*360/16
        x,_,z=polar(29,a)
        part(hub,f"YardStone{i}",[x,0,z],[3.2,.5,1.6],STONE,angle=a+90,collide=False)
    for i,a in enumerate(LANES,1):
        x,_,z=polar(55,a)
        part(hub,f"Path{i}",[x,-.14,z],[7,.3,50],PATH,"Ground",angle=a)
    # Welcome sign at the back of the yard, readable from the plots (faces +Z).
    sign=hub["Welcome"]=model()
    for x in (-9.5,9.5):
        part(sign,f"Post{int(x+10)}",[x,3.6,-33],[1.4,7.2,1.4],DARK,"Wood")
    part(sign,"Title",[0,6.2,-33],[18,4.2,.7],WOOD,"WoodPlanks")
    part(sign,"Trim",[0,8.6,-33],[19.4,.6,1.1],CREAM)
    spawn=part(hub,"BackupSpawn",[0,.55,-14],[11,1,11],HUB_GROUND,"Grass",cls="SpawnLocation")
    spawn.update(Neutral=True,Duration=0,Transparency=1,CanCollide=False)
    # Barn (left-back) with a gable roof from two tilted planks.
    barn=hub["Barn"]=model()
    bx,bz=-46,-46
    part(barn,"Walls",[bx,5,bz],[16,10,12],RED,"WoodPlanks",angle=35)
    part(barn,"Door",[bx+3.4,3.6,bz+5.0],[5,7.2,.4],CREAM,"WoodPlanks",angle=35,collide=False)
    for side in (-1,1):
        p=part(barn,f"Roof{side+1}",[bx-side*2.0*math.cos(math.radians(35)),11.6,bz+side*2.0*math.sin(math.radians(35))],[17,.8,7.6],DARK,"Wood",collide=False)
        # Tilt each roof plank around the barn's long axis.
        yaw=math.radians(35); t=math.radians(-side*28)
        c,s=math.cos(yaw),math.sin(yaw); ct,st=math.cos(t),math.sin(t)
        # R = Ry(yaw) * Rx(t)
        p["CFrame"]=p["CFrame"][:3]+[c, s*st, s*ct, 0, ct, -st, -s, c*st, c*ct]
    part(barn,"Ridge",[bx,13.0,bz],[17.4,.6,.9],CREAM,angle=35,collide=False)
    # Windmill (right-back).
    mill=hub["Windmill"]=model()
    mx,mz=44,-44
    part(mill,"Tower",[mx,9,mz],[4.6,18,4.6],WOOD,"WoodPlanks")
    part(mill,"Cap",[mx,18.8,mz],[6.2,1.8,6.2],DARK,"Wood")
    ball(mill,"Hub",[mx,19.6,mz+3.4],[1.8,1.8,1.8],CREAM)
    for i in range(4):
        r=45+i*90
        a=math.radians(r)
        part(mill,f"Blade{i}",[mx+4.2*math.cos(a),19.6+4.2*math.sin(a),mz+3.6],[7.6,1.3,.35],CREAM,"WoodPlanks",collide=False,roll=r)
    # Pond with a stone rim.
    pond=hub["Pond"]=model()
    px,pz=44,-22
    disc(pond,"Bank",[px,-.12,pz],.4,24,EDGE["Meadow"],"Grass")
    disc(pond,"Water",[px,.02,pz],.3,20,(99,201,224),"Glass")
    pond["Water"]["$properties"]["Transparency"]=.15
    for i in range(7):
        a=i*360/7+10
        x,_,z=polar(11.3,a)
        part(pond,f"Rim{i}",[px+x,.25,pz+z],[2.6,.9,1.8],STONE,angle=a,collide=False)
    # Trees frame the back of the yard only (never in front of a plot).
    trees=hub["Trees"]=model()
    for i,a in enumerate((128,148,166,194,212,232)):
        round_tree(trees,f"YardTree{i}",polar(RNG.uniform(70,80),a),RNG.uniform(1.4,1.8))
    for i,(x,z) in enumerate(((-22,-26),(22,-30),(-60,-14),(60,-22))):
        rock(trees,f"YardRock{i}",[x,0,z],RNG.uniform(.8,1.1))
    for i,(x,z) in enumerate(((-14,-40),(16,-42),(-30,-30),(56,-8))):
        flower_patch(trees,f"YardFlowers{i}",[x,0,z])

    # ---- decor lives in the gaps between lanes, matching each zone ring ----
    wild=hub["Wilds"]=model()
    gaps=[-90,-60,-30,0,30,60,90]
    for gi,g in enumerate(gaps):
        flank=abs(g)==90
        spread=6 if flank else 2.2
        flower_patch(wild,f"Flowers{gi}",polar(150,g+RNG.uniform(-1,1)))
        hay_bale(wild,f"Hay{gi}",polar(178,g+RNG.uniform(-spread,spread)),g+90)
        for k,r in enumerate((212,240,266)):
            off=RNG.uniform(-spread,spread)*(.7 if k==1 else 1)
            (pine_tree if (k+gi)%2==0 else round_tree)(wild,f"Tree{gi}_{k}",polar(r,g+off),RNG.uniform(1.6,2.1))
        cactus(wild,f"Cactus{gi}",polar(310,g+RNG.uniform(-spread,spread)),RNG.uniform(1.1,1.4))
        rock(wild,f"DesertRock{gi}",polar(340,g+RNG.uniform(-spread,spread)),1.3)
        mesa(wild,f"Mesa{gi}",polar(378,g),RNG.uniform(1.3,1.7),g)
    # Outer flanks: a tidy forest edge.
    for side in (-1,1):
        for k,r in enumerate(range(120,300,26)):
            a=side*(104+(k%2)*7)
            pine_tree(wild,f"FlankPine{side+1}_{k}",polar(r,a),RNG.uniform(1.8,2.3))

    # ---- horizon: low mounds and mesas that sit ON the ground ----
    horizon=m["Backdrop"]=model()
    for i in range(30):
        a=i*12+RNG.uniform(-3,3)
        r=RNG.uniform(470,505)
        w=RNG.uniform(70,110); h=RNG.uniform(26,42)
        col=MESA[i%3] if -70<=((a+180)%360-180)<=70 else HILL[i%3]
        if col in MESA:
            mesa(horizon,f"FarMesa{i}",polar(r,a),RNG.uniform(2.0,2.8),a)
        else:
            x,_,z=polar(r,a)
            ball(horizon,f"Hill{i}",[x,-h*.25,z],[w,h,w],col,"Grass")

    plots=m["Plots"]=model("Folder")
    for i,a in enumerate(LANES,1):
        rad=math.radians(a)
        s,c=math.sin(rad),math.cos(rad)
        def at(x,y,d):
            return [c*x+s*(PIVOT+d),y,-s*x+c*(PIVOT+d)]
        def piece(parent,name,x,y,z,size,color,material="SmoothPlastic", coll=True):
            return part(parent,name,at(x,y,z),size,color,material,angle=a,collide=coll)
        plot=plots[f"Plot{i}"]=model()
        piece(plot,"Footwalk",0,-.1,-17,[7,.3,20],PATH,"Ground")
        piece(plot,"PlotBase",0,-.45,-5,[49,.5,36],HUB_GROUND,"Grass")
        piece(plot,"Deck",0,.64,-1,[14,1.22,14],WOOD,"WoodPlanks")
        piece(plot,"DeckTrim",0,1.31,-1,[14.25,.15,14.25],DARK,"Wood")
        for j in range(3):
            piece(plot,f"Step{j+1}",0,.18+j*.18,-11+j*1.75,[8,.36+j*.36,1.75],WOOD,"WoodPlanks")
        piece(plot,"ThrowSpot",0,1.45,0,[7,.13,7],CREAM,"WoodPlanks",False)
        for x in (-6.4,6.4):
            piece(plot,"RailPost"+str(x),x,2.3,3,[.8,2,.8],DARK,"Wood")
            piece(plot,"Rail"+str(x),x,2.5,-.3,[.68,.65,6.1],WOOD,"Wood")
        piece(plot,"TrainingPost",16,1.6,-6,[3.8,3.4,3.8],HAY,"Fabric")
        piece(plot,"TrainingBase",16,.12,-6,[6,.3,6],DARK,"WoodPlanks")
        # Owner nameplate: a wide plank on two posts beside the path (text is a SurfaceGui added by PlotService).
        piece(plot,"PlotSign",-9,3.6,-14,[8,2.4,.5],WOOD,"WoodPlanks",False)
        for x in (-12.6,-5.4):
            piece(plot,"PlotSignPost"+str(int(x)),x,1.8,-14,[.6,3.6,.6],DARK,"Wood")
        pen=plot["Pen"]=model()
        piece(pen,"Floor",-15,.03,0,[15,.18,17],(167,215,110),"Grass")
        for j,x in enumerate((-22.5,-18.75,-15,-11.25,-7.5)):
            for side,z in enumerate((-8.5,8.5)):
                piece(pen,f"Post{j}_{side}",x,1.13,z,[.8,2.4,.8],DARK,"Wood")
        for j,z in enumerate((-4.25,0,4.25)):
            for side,x in enumerate((-22.5,-7.5)):
                piece(pen,f"SidePost{j}_{side}",x,1.13,z,[.8,2.4,.8],DARK,"Wood")
        for k,y in enumerate((.8,1.72)):
            for side,z in enumerate((-8.5,8.5)):
                piece(pen,f"RailFB{k}_{side}",-15,y,z,[15,.45,.53],WOOD,"WoodPlanks")
            for side,x in enumerate((-22.5,-7.5)):
                piece(pen,f"RailLR{k}_{side}",x,y,0,[.53,.45,17],WOOD,"WoodPlanks")
        piece(pen,"Trough",-15,.6,-6.6,[5,1,1.4],DARK,"Wood",False)
        piece(pen,"TroughWater",-15,1.02,-6.6,[4.4,.12,.9],(99,201,224),"SmoothPlastic",False)
        lane=plot["Lane"]=model()
        for zi,(name,lo,hi) in enumerate(BANDS):
            zone=lane[name]=model()
            piece(zone,"Field",0,-.3,(lo+hi)/2,[49,.5,hi-lo],FIELD[name],"Sand" if name=="Desert" else "Grass")
            for side in (-1,1):
                piece(zone,f"Edge{side}",side*24.3,-.02,(lo+hi)/2,[.6,.1,hi-lo],EDGE[name],"SmoothPlastic",False)
            if zi==0:
                # The first zone's name sits low on the left, beside the pen, facing the deck.
                piece(zone,"ZoneSign",-20.5,3.4,15,[7.5,2.2,.5],WOOD,"WoodPlanks",False)
                piece(zone,"ZonePost",-20.5,1.4,15.4,[.6,2.8,.6],DARK,"Wood")
            else:
                # A wooden arch over the gate carries the zone name and unlock price.
                for side in (-1,1):
                    piece(zone,f"ArchPost{side+1}",side*25.2,5.5,lo,[1.2,11,1.2],DARK,"Wood")
                piece(zone,"ArchBeam",0,11.4,lo,[51.6,1.0,1.2],WOOD,"Wood",False)
                piece(zone,"ZoneSign",0,9.0,lo,[22,3.4,.6],WOOD,"WoodPlanks",False)
                piece(zone,"ZonePost",0,10.6,lo,[.4,.9,.4],DARK,"Wood",False)
                gate=piece(zone,"Gate",0,2.6,lo,[48.4,5.2,.4],FIELD[name],"ForceField",False)
                gate["Transparency"]=.6
        # Rounded boulders mark the end of the lane.
        for x in (-18,-6,6,18):
            px,py,pz=at(x,0,299)
            ball(lane,"FarRock"+str(x),[px,.4,pz],[5.2,2.8,4.2],MESA[abs(x)//6%3])
    return {"name":"Map","tree":m}

def main():
    with tempfile.TemporaryDirectory() as tmp:
        project=Path(tmp)/"map.project.json"
        project.write_text(json.dumps(build()),encoding="utf-8")
        subprocess.run(["rojo","build",str(project),"-o",str(ROOT/"assets/Map.rbxm")],check=True)
if __name__=="__main__":
    main()
