#!/usr/bin/env python3
"""Build the actual Rojo project, compile every script, and exercise the server in Luau.

Run with Rojo 7 and the official Luau CLI tools on PATH (rojo, luau, luau-compile).
The mocked engine does not represent Studio graphics, audio, gestures, or live services.
"""
import json
import math
from pathlib import Path
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parent.parent
SERVER_ROOT = "ServerScriptService/Server"
CLIENT_ROOT = "StarterPlayer/StarterPlayerScripts/Client"
SHARED = "ReplicatedStorage/Shared"
NAME = "Properties/*[@name='Name']"


def iter_tree(element, prefix=""):
    for instance in element.findall("Item"):
        name = instance.findtext(NAME)
        assert name and "/" not in name
        path = prefix + name
        yield path, instance
        yield from iter_tree(instance, path + "/")


def check_tree(items):
    assert items[SERVER_ROOT+"/Main"].get("class") == "Script"
    assert items[CLIENT_ROOT+"/Main"].get("class") == "LocalScript"
    assert items[SHARED+"/GameConfig"].get("class") == "ModuleScript"
    assert items["Workspace/Map"].get("class") == "Model"
    locations=[]
    for plot in range(1,7):
        root=f"Workspace/Map/Plots/Plot{plot}"
        mark=items[root+"/ThrowSpot"].find("Properties/*[@name='CFrame']")
        x,z=float(mark.findtext("X")),float(mark.findtext("Z"))
        assert math.isclose(math.hypot(x,z),106,abs_tol=.001)
        locations.append((x,z))
        assert items[root+"/Pen/Floor"].get("class") == "Part"
        for zone in ("Meadow","Forest","Desert"):
            assert root+"/Lane/"+zone+"/Field" in items
        assert sum(key.startswith(root+"/") for key in items)<400
    assert len(set(locations))==6
    assert all(node.get("class") not in ("UnionOperation","SurfaceAppearance") for node in items.values())
    print("PASS baked ranch: six distinct radial plots, three bands each, spawn, no unsupported content",flush=True)


def main():
    with tempfile.TemporaryDirectory() as td:
        dir=Path(td)
        xml=dir/"LassoCritters.rbxlx"
        binary=dir/"LassoCritters.rbxl"
        for path in (xml,binary):
            subprocess.run(["rojo","build","-o",str(path)],cwd=ROOT,check=True)
        assert binary.read_bytes().startswith(b"<roblox!")
        items=dict(iter_tree(ET.parse(xml).getroot()))
        check_tree(items)
        harness=[(ROOT/"tests/engine_mock.luau").read_text()]
        world_names={"Workspace/Map":"map"}
        count=0
        for path, node in items.items():
            kind=node.get("class")
            name=path.split("/")[-1]
            if path.startswith("Workspace/Map/") and name in {"Plots","Hub","Welcome","Title","ThrowSpot","PlotSign","TrainingPost","Pen","Floor","Lane","Meadow","Forest","Desert","ZoneSign"} | {f"Plot{i}" for i in range(1,7)}:
                parent=world_names.get(path.rsplit("/",1)[0])
                if parent:
                    ref=f"map{len(world_names)}"
                    world_names[path]=ref
                    harness.append(f"local {ref}=child({parent},{json.dumps(name)},{json.dumps(kind)})\n")
                    cf=node.find("Properties/*[@name='CFrame']")
                    if cf is not None:
                        coords=",".join(cf.findtext(x) for x in "XYZ")
                        harness.append(f"{ref}.Position=Vector3.new({coords})\n")
            if kind not in {"Script","LocalScript","ModuleScript"}:
                continue
            src=node.findtext("Properties/*[@name='Source']")
            assert src and src.startswith("--!strict"),path
            filename=dir/f"{count:02}_{name}.luau"
            filename.write_text(src,encoding="utf-8")
            subprocess.run(["luau-compile","--null",str(filename)],stdout=subprocess.DEVNULL,check=True)
            count+=1
            parent=("shared" if path.startswith(SHARED+"/") else "services" if path.startswith(SERVER_ROOT+"/Services/")
                    else "server" if path.startswith(SERVER_ROOT+"/") else None)
            if parent:
                harness.append(f"do local script=child({parent},{json.dumps(name)},{json.dumps(kind)})\nfunction script.Load()\n{src}\nend\nend\n")
        assert count==37,count
        print(f"PASS all {count} packaged scripts compile in Luau",flush=True)
        for name in ("GameConfig","Meter","Rarity","Format","Bootstrap"):
            harness.append(f"local {name}=require(shared.{name})\n")
        for test in ("phase00_checks.luau","hud_checks.luau","integration.luau","datastore_checks.luau"):
            harness.append(f"do\n{(ROOT/'tests'/test).read_text(encoding='utf-8')}\nend\n")
        runner=dir/"check.luau"
        runner.write_text("".join(harness),encoding="utf-8")
        subprocess.run(["luau",str(runner)],check=True)


if __name__=="__main__":
    main()
