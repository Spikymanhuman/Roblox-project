#!/usr/bin/env python3
"""Build and optionally save a Roblox place version. Never prints credentials."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
from urllib.error import HTTPError, URLError
from urllib.request import HTTPRedirectHandler, Request, build_opener

ROOT = Path(__file__).resolve().parent.parent
UNIVERSE, PLACE = "3193921418", "8346597761"


class NoRedirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, hdrs, newurl):
        return None


def get_target():
    config = {}
    path = ROOT / ".env"
    if path.is_file():
        for line in path.read_text(encoding="utf-8").splitlines():
            key, separator, value = line.partition("=")
            if separator and key.strip() in ("ROBLOX_UNIVERSE_ID", "ROBLOX_PLACE_ID"):
                config[key.strip()] = value.strip()
    ids = tuple(os.environ.get(key) or config.get(key) for key in ("ROBLOX_UNIVERSE_ID", "ROBLOX_PLACE_ID"))
    if ids != (UNIVERSE, PLACE):
        raise SystemExit("This project is restricted to the owner's Lasso Critters! universe and place. Check .env.")
    return ids


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--type", choices=("Saved", "Published"), default="Saved")
    args.add_argument("--backup-place", type=Path)
    args.add_argument("--studio-map-exported", action="store_true")
    args.add_argument("--build-only", action="store_true")
    choice = args.parse_args()
    universe, place = get_target()
    if not (ROOT / "assets/Map.rbxm").is_file():
        raise SystemExit("Missing assets/Map.rbxm. Export Workspace.Map first.")
    if not choice.build_only:
        if not choice.backup_place or not choice.backup_place.is_file() or choice.backup_place.suffix.lower() not in {".rbxl", ".rbxlx"}:
            raise SystemExit("Back up the existing Roblox place locally, then pass --backup-place PATH.")
        if not choice.studio_map_exported:
            raise SystemExit("Export the build’s Workspace.Map from Studio to assets/Map.rbxm before any upload.")
        secret = os.environ.get("ROBLOX_API_KEY", "").strip()
        if not secret:
            raise SystemExit("ROBLOX_API_KEY is not set on this computer. See START_HERE.md.")
        if choice.type == "Published":
            if not sys.stdin.isatty() or input("Only after the owner approves this release, type PUBLISH: ").strip() != "PUBLISH":
                raise SystemExit("No published release was authorized. Nothing sent.")
    output = ROOT / "build/LassoCritters-upload.rbxlx"
    output.parent.mkdir(exist_ok=True)
    try:
        subprocess.run(["rojo", "build", "-o", str(output)], cwd=ROOT, check=True)
    except FileNotFoundError:
        raise SystemExit("Install Rojo first, then reopen your terminal.")
    except subprocess.CalledProcessError:
        raise SystemExit("Build failed. Nothing sent.")
    payload = output.read_bytes()
    if len(payload) < 10_000 or not payload[:32].lstrip().startswith(b"<roblox"):
        raise SystemExit("The output is not a valid-looking place build. Nothing sent.")
    if choice.build_only:
        print(f"Build complete: {output.name} ({len(payload):,} bytes). Nothing uploaded.")
        return
    url = f"https://apis.roblox.com/universes/v1/{universe}/places/{place}/versions?versionType={choice.type}"
    request = Request(url, data=payload, method="POST",
                      headers={"x-api-key": secret, "Content-Type": "application/xml"})
    try:
        with build_opener(NoRedirects()).open(request, timeout=50) as response:
            version = json.loads(response.read(65536)).get("versionNumber")
            if not isinstance(version, int) or version <= 0:
                raise ValueError()
    except HTTPError as e:
        reasons = {400: "Roblox rejected the build.", 401: "The key was not accepted or has expired.",
                   403: "The key lacks the required permission.", 404: "The target place wasn’t found.",
                   409: "The place does not match the universe.", 429: "Roblox is rate limiting requests."}
        raise SystemExit(f"Roblox returned {e.code}. {reasons.get(e.code, 'Check version history before retrying.')}")
    except (URLError, TimeoutError, ValueError):
        raise SystemExit("The upload outcome is unclear. Check Roblox Version History before retrying.")
    print(f"{choice.type} Roblox version {version}.")
    print(f"https://create.roblox.com/dashboard/creations/experiences/{universe}/places/{place}/configure")


if __name__ == "__main__":
    main()
