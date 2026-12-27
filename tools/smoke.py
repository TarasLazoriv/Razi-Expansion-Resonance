"""Run Windows Factorio in a disposable directory, with a copy of the installation profile."""
import argparse
import gzip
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
parser.add_argument("--route", type=Path, help="Trace progression on a save copy and write a compressed prototype and research report")
parser.add_argument("--no-uk", action="store_true", help="Disable razi-protocol-uk in the isolated copy")
parser.add_argument("--zip", type=Path, help="Test the packaged ZIP instead of source")
parser.add_argument("--expansion", type=Path, help="Standalone Expansion for the first pass of a migration test")
parser.add_argument("--compare-split", action="store_true", help="Compare the same save before and after bundling Expansion")
parser.add_argument("--fresh", action="store_true", help="Create a new map in the temporary profile first")
parser.add_argument("--legacy-ore", action="store_true", help="Check ore, fluids, barrels and filter migration on a seeded map")
parser.add_argument("--previous-zip", type=Path, help="Use 0.1.0 for an ore fixture or 0.1.1 for --compare-split")
parser.add_argument("--production", action="store_true", help="Simulate full batches, including the 180-second recovery recipe")
parser.add_argument("--prepare-labs", action="store_true", help="Keep the old lab layout for the stock exchange test")
parser.add_argument("--seed", default="482967", type=int, help="Map seed for --fresh")
args = parser.parse_args()
if args.route and (not args.save or args.fresh or args.legacy_ore or args.production or args.compare_split):
    parser.error("--route requires --save and runs separately from other simulations")
if args.legacy_ore and args.fresh:
    parser.error("--legacy-ore already creates its own test save")
if args.legacy_ore and args.save and args.previous_zip:
    parser.error("choose an existing fixture save or a previous ZIP, not both")
if args.compare_split and (not args.previous_zip or args.fresh or args.legacy_ore or args.production):
    parser.error("--compare-split needs --previous-zip and an existing save, without fixture or production flags")
if args.previous_zip and not ((args.legacy_ore or args.compare_split) and args.zip):
    parser.error("--previous-zip needs --zip and either --legacy-ore or --compare-split")
if bool(args.expansion) != (args.compare_split or (args.legacy_ore and not args.save)):
    parser.error("supply --expansion only for the pre-merge phase of a migration test")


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
    retired = ("razi-protocol-balance", "razi-resonance-transfer")
    state["mods"] = [m for m in state["mods"] if m["name"] not in (name, probe, fixture, *retired)]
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
    if seed_fixture or args.compare_split:
        with zipfile.ZipFile(args.expansion) as z:
            base = json.loads(z.read(args.expansion.stem+"/info.json"))
        assert base["name"] == "razi-protocol-balance" and args.expansion.stem == base["name"]+"_"+base["version"]
        shutil.copyfile(args.expansion, mods/args.expansion.name)
        state["mods"].append(dict(name=base["name"],enabled=True,version=base["version"]))
    if args.previous_zip:
        assert args.previous_zip.name.startswith(name+"_") and args.previous_zip.suffix == ".zip"
        shutil.copyfile(args.previous_zip, mods/args.previous_zip.name)
    elif args.zip and not seed_fixture:
        shutil.copyfile(args.zip, mods/f"{name}_{version}.zip")
    elif not args.zip:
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
                                                 factorio_version="2.1", dependencies=[name,"razi-protocol"])))
    if args.route:
        shutil.copyfile(repo/"tests/route-control.lua",helper/"control.lua")
        shutil.copyfile(repo/"tests/route-data.lua",helper/"data-final-fixes.lua")
    elif args.compare_split:
        shutil.copyfile(repo/"tests/compare.lua",helper/"control.lua")
    else:
        # Only the disposable probe sets this. Leave the profile and distribution untouched.
        value = "true" if args.prepare_labs else "false"
        (helper/"settings-updates.lua").write_text(
            'local s=data.raw["bool-setting"]["rxr-prepare-labs"]\n'
            f's.hidden=true\ns.forced_value={value}\ns.default_value={value}\n', encoding="utf8")
        for file in ("control.lua", "data-final-fixes.lua", "lab-icons.lua", "science.lua"):
            shutil.copyfile(repo/"tests"/file, helper/file)
    if args.legacy_ore:
        setup = mods/(fixture+"_0.0.1")
        setup.mkdir()
        (setup/"info.json").write_text(json.dumps(dict(name=fixture, version="0.0.1", author="Test", title="Ore fixture",
            factorio_version="2.1", dependencies=["exotic-space-industries-razi", "? razi-protocol-balance", "? "+name])))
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
        notes = [l for l in log.splitlines() if "[rxr-check]" in l or "Loading mod "+name+" " in l or "[rxr-science]" in l]
        print("\n".join(notes[-12:]), flush=True)
        if p.returncode:
            print(log[-2300:] or (p.stdout+p.stderr).decode("utf-8", errors="replace")[-2300:])
            raise SystemExit(p.returncode)
        return log

    def switch_to_bundle():
        (mods/args.expansion.name).unlink()
        state["mods"] = [m for m in state["mods"] if m["name"] not in retired]
        if args.previous_zip:
            (mods/args.previous_zip.name).unlink()
        if args.zip:
            shutil.copyfile(args.zip, mods/f"{name}_{version}.zip")
        for m in state["mods"]:
            if m["name"] in (name, probe):
                m["enabled"] = True
        (mods/"mod-list.json").write_text(json.dumps(state))

    save = root/"test-save.zip"
    if args.fresh or seed_fixture:
        print("Creating a new isolated map", flush=True)
        run(["--create", save, "--map-gen-seed", str(args.seed)])
        if args.legacy_ore:
            switch_to_bundle()
    else:
        shutil.copyfile(args.save or max((args.profile/"saves").glob("*.zip"), key=lambda f: f.stat().st_mtime), save)
    print("Testing copied profile and map", flush=True)
    if args.route:
        log = run(["--benchmark",save,"--benchmark-ticks","1100","--benchmark-runs","1"])
        data = {k:{} for k in "BIPRTCW"}
        for line in log.splitlines():
            if "RXDATA|" in line:
                key,n,body=line.split("RXDATA|",1)[1].split("|",2)
                data[key][n] = json.loads(body)
        print({k:len(v) for k,v in data.items()})
        route=json.loads((wd/"script-output/route.json").read_bytes())
        data["run"]=route
        args.route.parent.mkdir(exist_ok=True,parents=True)
        with gzip.open(args.route,"wt",encoding="utf8") as f:
            json.dump(data,f,separators=(",",":"))
        print({k:len(v) if isinstance(v,(dict,list)) else v for k,v in route.items()})
        if not route["ignition"] or route["blocked"] or route["skipped"]:
            raise SystemExit(1)
        return
    if args.compare_split:
        def snapshot(split):
            target = wd/"script-output/compare.json"
            target.unlink(missing_ok=True)
            log = run(["--benchmark",save,"--benchmark-ticks","2","--benchmark-runs","1"])
            assert ("Loading mod razi-protocol-balance " in log) == split
            expected = args.previous_zip.stem.rsplit("_",1)[1] if split else version
            assert f"Loading mod {name} {expected} " in log
            result = json.loads(target.read_bytes())
            print({k:len(v) for k,v in result.items() if isinstance(v,(dict,list))},flush=True)
            return result
        before = snapshot(True)
        switch_to_bundle()
        after = snapshot(False)
        if before != after:
            for key in before:
                if before[key] != after.get(key):
                    a,b = before[key],after.get(key)
                    if isinstance(a,dict) and isinstance(b,dict):
                        changed = sorted(k for k in a.keys() | b.keys() if a.get(k)!=b.get(k))
                        print(key,len(changed),changed[:20])
                    else:
                        print(key,a,b)
            raise RuntimeError("Save state changed during merge")
        print("Save state matches the split installation")
        return
    ticks = "11010" if args.production else "5"
    log = run(["--benchmark", save, "--benchmark-ticks", ticks, "--benchmark-runs", "1"])
    assert not any(list(mods.glob(n+"_*.zip")) for n in retired)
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
    if args.production and result.get("production_cycles") != result["machine_assignments"]:
        raise RuntimeError("Incomplete manufacturing simulation")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="factorio-rxr-") as folder:
        test(Path(folder))
    assert not Path(folder).exists()
