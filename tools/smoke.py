"""Run Windows Factorio in a disposable directory, with a copy of the installation profile."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

repo = Path(__file__).resolve().parents[1]
info = json.loads((repo / "info.json").read_bytes())
name, version = info["name"], info["version"]
probe = "rxr-runtime-tests"
fixture = "rxr-ore-fixture"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--game", required=True, type=Path, help="Factorio install directory")
parser.add_argument("--profile", type=Path, default=Path(os.environ.get("APPDATA", "."))/"Factorio")
parser.add_argument("--save", type=Path, help="Save ZIP to copy, defaults to newest")
parser.add_argument("--no-uk", action="store_true", help="Disable razi-protocol-uk in the isolated copy")
parser.add_argument("--zip", type=Path, help="Test the packaged ZIP instead of source")
parser.add_argument("--expansion", type=Path, help="Load the matching Expansion ZIP on the test pass only")
parser.add_argument("--fresh", action="store_true", help="Create a new map in the temporary profile first")
parser.add_argument("--legacy-ore", action="store_true", help="Check ore, fluids, barrels and filter migration on a seeded map")
parser.add_argument("--previous-zip", type=Path, help="Use an earlier 0.1.0 ZIP for the --legacy-ore setup")
parser.add_argument("--production", action="store_true", help="Simulate full batches, including the 180-second recovery recipe")
parser.add_argument("--seed", default="482967", type=int, help="Map seed for --fresh")
args = parser.parse_args()
if args.legacy_ore and args.fresh:
    parser.error("--legacy-ore already creates its own test save")
if args.legacy_ore and args.save and args.previous_zip:
    parser.error("choose an existing fixture save or a previous ZIP, not both")
if args.previous_zip and not (args.legacy_ore and args.zip):
    parser.error("--previous-zip needs --legacy-ore and --zip")


def test(root):
    source = args.profile / "mods"
    mods, wd, config, binary = root/"mods", root/"user", root/"config", root/"bin/x64"
    for p in (mods, wd, config, binary):
        p.mkdir(parents=True)
    for f in ("factorio.exe", "steam_api64.dll"):
        if (args.game/"bin/x64"/f).is_file():
            shutil.copyfile(args.game/"bin/x64"/f, binary/f)
    (root/"config-path.cfg").write_text("config-path="+config.as_posix()+"\nuse-system-read-write-data-directories=false\n")
    cfg = config/"config.ini"
    cfg.write_text("[path]\nread-data="+(args.game/"data").resolve().as_posix()+"\nwrite-data="+wd.as_posix()+
                   "\n[general]\nlocale="+("en" if args.no_uk else "uk")+"\n", encoding="utf-8")
    state = json.loads((source/"mod-list.json").read_bytes())
    state["mods"] = [m for m in state["mods"] if m["name"] not in (name, probe, fixture)]
    for m in state["mods"]:
        if m["name"] == "razi-protocol-ru" or args.no_uk and m["name"] == "razi-protocol-uk":
            m["enabled"] = False
    active = {m["name"] for m in state["mods"] if m["enabled"]}
    print(f"Copying active mods for {len(active)} enabled entries", flush=True)
    for p in source.glob("*.zip"):
        if p.stem.rsplit("_", 1)[0] in active:
            shutil.copyfile(p, mods/p.name)
    if (source/"mod-settings.dat").is_file():
        shutil.copyfile(source/"mod-settings.dat", mods/"mod-settings.dat")
    seed_fixture = args.legacy_ore and not args.save
    def install_expansion():
        if not args.expansion:
            return
        with zipfile.ZipFile(args.expansion) as z:
            base = json.loads(z.read(args.expansion.stem+"/info.json"))
        assert base["name"] == "razi-protocol-balance" and args.expansion.stem == base["name"]+"_"+base["version"]
        shutil.copyfile(args.expansion, mods/args.expansion.name)
        entry = next(m for m in state["mods"] if m["name"] == base["name"])
        entry.update(enabled=True, version=base["version"])
    if not seed_fixture:
        install_expansion()
    if args.previous_zip:
        assert args.previous_zip.name.startswith(name+"_") and args.previous_zip.suffix == ".zip"
        shutil.copyfile(args.previous_zip, mods/args.previous_zip.name)
    elif args.zip:
        shutil.copyfile(args.zip, mods/f"{name}_{version}.zip")
    else:
        addon = mods/f"{name}_{version}"
        addon.mkdir()
        for p in repo.iterdir():
            if p.is_file() and p.suffix in {".json", ".lua", ".png", ".txt"}:
                shutil.copyfile(p, addon/p.name)
            elif p.name in {"locale", "prototypes", "migrations", "shared", "scripts", "graphics"}:
                shutil.copytree(p, addon/p.name)
    helper = mods/(probe+"_0.0.1")
    helper.mkdir()
    (helper/"info.json").write_text(json.dumps(dict(name=probe, version="0.0.1", author="Test", title="RXR checks",
                                                 factorio_version="2.1", dependencies=[name])))
    for file in ("control.lua", "data-final-fixes.lua"):
        shutil.copyfile(repo/"tests"/file, helper/file)
    if args.legacy_ore:
        setup = mods/(fixture+"_0.0.1")
        setup.mkdir()
        (setup/"info.json").write_text(json.dumps(dict(name=fixture, version="0.0.1", author="Test", title="Ore fixture",
            factorio_version="2.1", dependencies=["razi-protocol-balance", "exotic-space-industries-razi"])))
        shutil.copyfile(repo/"tests"/"ore-fixture.lua", setup/"control.lua")
        state["mods"].append(dict(name=fixture, enabled=True))
    state["mods"].append(dict(name=name, enabled=not seed_fixture or bool(args.previous_zip)))
    state["mods"].append(dict(name=probe, enabled=not seed_fixture))
    (mods/"mod-list.json").write_text(json.dumps(state))
    command = [binary/"factorio.exe", "--config", cfg, "--mod-directory", mods]
    def run(argv):
        p = subprocess.run(command+argv, cwd=root, capture_output=True, timeout=750,
                           env=dict(os.environ, SteamAppId="427520", SteamGameId="427520"),
                           creationflags=subprocess.CREATE_NO_WINDOW)
        logpath = wd/"factorio-current.log"
        log = logpath.read_text(encoding="utf-8", errors="replace") if logpath.exists() else ""
        notes = [l for l in log.splitlines() if "[rxr-check]" in l or "Loading mod "+name+" " in l]
        print("\n".join(notes[-12:]), flush=True)
        if p.returncode:
            print(log[-2300:] or (p.stdout+p.stderr).decode("utf-8", errors="replace")[-2300:])
            raise SystemExit(p.returncode)
        return log

    save = root/"test-save.zip"
    if args.fresh or seed_fixture:
        print("Creating a new isolated map", flush=True)
        run(["--create", save, "--map-gen-seed", str(args.seed)])
        if args.legacy_ore:
            install_expansion()
            if args.previous_zip:
                (mods/args.previous_zip.name).unlink()
                shutil.copyfile(args.zip, mods/f"{name}_{version}.zip")
            for m in state["mods"]:
                if m["name"] in (name, probe):
                    m["enabled"] = True
            (mods/"mod-list.json").write_text(json.dumps(state))
    else:
        shutil.copyfile(args.save or max((args.profile/"saves").glob("*.zip"), key=lambda f: f.stat().st_mtime), save)
    print("Testing copied profile and map", flush=True)
    ticks = "11010" if args.production else "5"
    log = run(["--benchmark", save, "--benchmark-ticks", ticks, "--benchmark-runs", "1"])
    report = wd/"script-output"/"rxr.json"
    if not report.exists():
        raise RuntimeError(log[-1900:])
    result = json.loads(report.read_bytes())
    print(json.dumps(result, indent=2))
    if result["version"] != version:
        raise RuntimeError(f"Expected {version}, got {result['version']}")
    if result["failures"]:
        raise SystemExit(1)
    if args.legacy_ore and not result.get("ore_migration"):
        raise RuntimeError("Missing ore and fluid migration check")
    if args.production and result.get("production_cycles") != 92:
        raise RuntimeError("Incomplete manufacturing simulation")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="factorio-rxr-") as folder:
        test(Path(folder))
    assert not Path(folder).exists()
