"""Render a before/after Alt-mode fixture from the packaged ZIP in a disposable Windows profile."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
from zipfile import ZipFile

repo = Path(__file__).resolve().parents[1]
meta = json.loads((repo / "info.json").read_bytes())
stem = f"{meta['name']}_{meta['version']}"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--game", type=Path, required=True, help="Factorio install directory")
parser.add_argument("--profile", type=Path, default=Path(os.environ.get("APPDATA", ".")) / "Factorio")
args = parser.parse_args()


def render(root):
    mods, wd, config, binary = root/"mods", root/"user", root/"config", root/"bin/x64"
    for p in (mods, wd, config, binary):
        p.mkdir(parents=True)
    for f in ("factorio.exe", "steam_api64.dll"):
        source = args.game/"bin/x64"/f
        if source.is_file():
            shutil.copyfile(source, binary/f)
    (root/"config-path.cfg").write_text(
        f"config-path={config.as_posix()}\nuse-system-read-write-data-directories=false\n", encoding="utf8")
    cfg = config/"config.ini"
    cfg.write_text(f"[path]\nread-data={(args.game/'data').resolve().as_posix()}\nwrite-data={wd.as_posix()}\n"
                   "[general]\nlocale=en\n[graphics]\nfull-screen=false\n[sound]\nmaster-volume=0\n", encoding="utf8")
    name = "rxr-visual-test"
    helper = mods/(name+"_0.0.1")
    helper.mkdir()
    (helper/"info.json").write_text(json.dumps(dict(name=name, version="0.0.1", factorio_version="2.1",
        title="Lab layout test", author="Test", dependencies=["base", "Krastorio2Assets"])))
    assets = max((args.profile/"mods").glob("Krastorio2Assets_*.zip"),
                 key=lambda f: tuple(map(int, f.stem.split("_")[-1].split("."))))
    shutil.copyfile(assets, mods/assets.name)
    for f in ("data.lua", "control.lua"):
        shutil.copyfile(repo/"tests/lab-view"/f, helper/f)
    with ZipFile(repo/"dist"/(stem+".zip")) as z:
        layout = z.read(stem+"/prototypes/expansion/lab-icons.lua")
        (helper/"layout.lua").write_bytes(b"local mods = {['Krastorio2-spaced-out']=true}\n" + layout)
        for key in "wgqh":
            f = "pack-"+key+".png"
            (helper/f).write_bytes(z.read(stem+"/graphics/icons/"+f))
    save = root/"test.zip"

    def run(enabled, *flags):
        entries = [dict(name=n, enabled=n in ("base", "Krastorio2Assets") or (n == name and enabled))
                   for n in ("base", "quality", "elevated-rails", "space-age", "Krastorio2Assets", name)]
        (mods/"mod-list.json").write_text(json.dumps(dict(mods=entries)))
        startup = subprocess.STARTUPINFO()
        startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
        startup.wShowWindow = subprocess.SW_HIDE
        proc = subprocess.run([binary/"factorio.exe", "--config", cfg, "--mod-directory", mods, *flags],
                              cwd=root, capture_output=True, timeout=180, startupinfo=startup,
                              env=dict(os.environ, SteamAppId="427520", SteamGameId="427520"),
                              creationflags=subprocess.CREATE_NO_WINDOW)
        log = (wd/"factorio-current.log").read_text(encoding="utf8", errors="replace")
        if proc.returncode or "Failed to load mods" in log or (enabled and "RXR screenshot requested" not in log):
            raise RuntimeError(log[-1600:])

    run(False, "--create", save, "--map-gen-seed", "482967")
    run(True, "--benchmark-graphics", save, "--benchmark-ticks", "80", "--benchmark-runs", "1")
    result = repo/"dist"/"preview"/f"Resonance-{meta['version']}-labs.png"
    result.parent.mkdir(exist_ok=True)
    shutil.copyfile(wd/"script-output/test.png", result)
    print(result)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="rxr-lab-preview-") as folder:
        render(Path(folder))
    assert not Path(folder).exists()
