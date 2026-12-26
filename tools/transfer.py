"""Build and test a private, single-save companion. The save and profile are read-only."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import hashlib
import json
import os
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
for key in ('game', 'save', 'resonance', 'out'):
    parser.add_argument('--'+key, type=Path, required=True)
parser.add_argument('--profile', type=Path, default=Path(os.environ['APPDATA'])/'Factorio')
args = parser.parse_args()
script = Path(__file__).with_suffix('.lua').read_text(encoding='utf-8')
source = args.profile/'mods'
base, rxr = 'razi-protocol-balance', 'razi-expansion-resonance'
private = 'razi-resonance-transfer'
with ZipFile(args.resonance) as z:
    bundle = json.loads(z.read(args.resonance.stem+'/info.json'))
version = bundle['version']
assert bundle['name']==rxr and args.resonance.stem==rxr+'_'+version
assert '! '+base in bundle['dependencies'], 'Select a combined Resonance ZIP'


def build(root):
    mods, wd, binary = root/'mods', root/'user', root/'bin/x64'
    for p in (mods,wd,binary,root/'config'):
        p.mkdir(parents=True)
    for name in ('factorio.exe','steam_api64.dll'):
        shutil.copyfile(args.game/'bin/x64'/name, binary/name)
    (root/'config-path.cfg').write_text('config-path='+(root/'config').as_posix()+'\nuse-system-read-write-data-directories=false\n')
    cfg = root/'config/config.ini'
    cfg.write_text('[path]\nread-data='+(args.game/'data').resolve().as_posix()+'\nwrite-data='+wd.as_posix()+'\n')
    state = json.loads((source/'mod-list.json').read_bytes())
    entries = {m['name']: m for m in state['mods'] if m['name'] != private}
    active = {n for n,m in entries.items() if m['enabled']}
    if base not in active:
        raise RuntimeError('Use the old profile with standalone Expansion enabled for the measurement pass.')
    for p in source.glob('*.zip'):
        if p.stem.rsplit('_',1)[0] in active:
            shutil.copyfile(p,mods/p.name)
    shutil.copyfile(source/'mod-settings.dat',mods/'mod-settings.dat')
    save = root/'copy.zip'
    shutil.copyfile(args.save,save)
    digest = hashlib.sha256(save.read_bytes()).hexdigest()
    print('Source copy',args.save.name,digest,flush=True)
    entries[private] = dict(name=private,enabled=True)
    folder = private+'_'+version
    output = mods/(folder+'.zip')

    def test(data=None):
        dependencies = ['base']
        if data:
            entries[base]['enabled'] = False
            shutil.copyfile(args.resonance, mods/args.resonance.name)
            entries[rxr] = dict(name=rxr,enabled=True,version=version)
            dependencies.append(rxr+' = '+version)
        else:
            dependencies.append(base)
        info = dict(name=private,version=version,factorio_version='2.1',author='Local',
                    title='Resonance - one-time buffer transfer ('+digest[:10]+')',
                    description='Private companion for a single save. Remove after saving the converted map.',
                    dependencies=dependencies)
        header = 'local snapshot = '+('helpers.json_to_table([==['+data+']==])' if data else 'nil')+'\n'
        with ZipFile(output,'w',compression=ZIP_DEFLATED) as z:
            z.writestr(folder+'/info.json',json.dumps(info))
            z.writestr(folder+'/control.lua',header+script)
            z.writestr(folder+'/locale/en/transfer.cfg','[transfer]\ndone=Restored __1__ melt buffers. Save in a new slot and disable the transfer helper.\n')
            z.writestr(folder+'/locale/uk/transfer.cfg','[transfer]\ndone=Відновлено буфери розплавів (__1__). Збережіть карту в новому слоті й вимкніть мод перенесення.\n')
        (mods/'mod-list.json').write_text(json.dumps(dict(mods=list(entries.values()))))
        result = subprocess.run([binary/'factorio.exe','--config',cfg,'--mod-directory',mods,
                                 '--benchmark',save,'--benchmark-ticks','3','--benchmark-runs','1'],
                                cwd=root,env=dict(os.environ,SteamAppId='427520',SteamGameId='427520'),
                                capture_output=True,timeout=550,creationflags=subprocess.CREATE_NO_WINDOW)
        log = (wd/'factorio-current.log').read_text(encoding='utf-8',errors='replace')
        for line in log.splitlines():
            if '[transfer]' in line:
                print(line,flush=True)
        if result.returncode:
            raise RuntimeError(log[-1500:])
        if data:
            assert f"Loading mod {rxr} {version} " in log and f"Loading mod {base} " not in log
        return log

    test()
    data = (wd/'script-output/buffers.json').read_text(encoding='utf-8')
    snap = json.loads(data)
    print('Measured',len(snap['buffers']),snap['totals'],flush=True)
    if not snap['buffers']:
        return
    log = test(data)
    if '[transfer] verified ' not in log:
        raise RuntimeError('The measured deficit could not be verified. No helper exported.')
    if hashlib.sha256(args.save.read_bytes()).hexdigest()!=digest:
        raise RuntimeError('The source save changed. No helper exported.')
    args.out.mkdir(parents=True,exist_ok=True)
    destination = args.out/output.name
    if destination.exists():
        raise FileExistsError(destination)
    shutil.copyfile(output,destination)
    print('Verified private transfer',destination)


if __name__=='__main__':
    with tempfile.TemporaryDirectory(prefix='factorio-rxr-transfer-') as folder:
        build(Path(folder))
