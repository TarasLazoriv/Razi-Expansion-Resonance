"""Build two offline guides and gallery assets without rebuilding the mod."""
import base64
from html import escape
import json
from pathlib import Path
import re
import shutil
from zipfile import ZipFile, ZIP_DEFLATED

repo = Path(__file__).resolve().parents[1]
docs = repo / "docs"
output = repo / "dist" / "mod-page"
output.mkdir(exist_ok=True, parents=True)
version = json.loads((repo / "info.json").read_bytes())["version"]
prefix = f"Resonance-{version}"
# Use the repository gallery for development versions until the new artwork is published.
art_ref = {"0.1.3": "c43cb1a9a34c7be7d0edc9d40988f8fcfa54f4dd"}.get(version, "main")
image_base = ("https://raw.githubusercontent.com/TarasLazoriv/Razi-Expansion-Resonance/"
              f"{art_ref}/docs/")

STYLE = """
*{box-sizing:border-box}body{margin:0;background:#0a1121;color:#e7efff;
font:18px/1.6 system-ui,sans-serif}main,header{width:min(100% - 32px, 900px);margin:auto}
header{display:flex;gap:1em;align-items:center;justify-content:space-between;padding:24px 0;
font:bold 13px/1.4 ui-monospace,monospace;letter-spacing:.06em;color:#ffc65c}
header a{color:#8dd7ff}h1,h2{line-height:1.14;letter-spacing:-.035em;text-wrap:balance}
h1{font-size:clamp(36px,6vw,64px);margin:.45em 0}h2{font-size:clamp(25px,4vw,36px);
margin-top:2em;border-top:1px solid #2c4262;padding-top:1em}
p{color:#cbd9ed;max-width:74ch}strong{color:#4be7cb}p a{color:#8dd7ff}img{width:100%;display:block;
border-radius:12px;border:1px solid #294469}figure{margin:30px 0}
figure a{display:block;cursor:zoom-in}figcaption{display:flex;flex-wrap:wrap;gap:12px;
font-size:14px;margin:8px 0;color:#a7bad6}figcaption a{color:#60def1;cursor:pointer}
footer{margin:42px 0 70px;border-top:1px solid #2c4262;padding-top:16px;font-size:14px}
footer a{color:#ffcf67}dialog{width:100%;height:100%;max-width:100%;max-height:100%;
background:#081120;padding:0;border:none;margin:0;cursor:zoom-out}
dialog img{width:auto;min-width:100%;max-width:none;border:0}button{position:fixed;
right:18px;top:18px;border:1px solid #aacae8;border-radius:60px;width:46px;height:46px;
color:white;background:#091529;font:28px/1 system-ui;cursor:pointer}
@media print{body,header,p,strong,footer a{color:#142238;background:white}figure{break-inside:avoid}
h2{break-after:avoid}header a,figcaption,footer,dialog{display:none}}
"""
ZOOM = """
const modal = document.querySelector('dialog');
for(const link of document.querySelectorAll('[data-zoom]')){
  link.addEventListener('click',event=>{
    if(!modal.showModal)return;
    event.preventDefault();
    modal.querySelector('img').src=link.firstElementChild.src;
    modal.showModal();
    modal.scrollTo(0,0);
  });
}
modal.addEventListener('click',()=>modal.close());
"""


def build(lang, archive):
    en = lang == "en"
    filename = 'mod-page.md' if en else 'mod-page.uk.md'
    src = (docs / filename).read_text(encoding='utf-8')
    chunks, text, figures = [], [], []
    for block in src.strip().split('\n\n'):
        match = re.fullmatch(r'!\[(.+?)\]\((.+?)\)', block)
        if match:
            alt, file = match.groups()
            png = docs / file
            assert png.parent == docs / 'diagrams' / lang
            text.append(f'![{alt}]({image_base}{file})')
            figures.append(png.stem)
            data = base64.b64encode(png.read_bytes()).decode()
            caption = 'Open full size' if en else 'Відкрити на весь розмір'
            label = 'Save PNG' if en else 'Зберегти PNG'
            index = len(figures)
            chunks.append(f'<figure><a href="#fig-{index}" data-zoom title="{caption}">'
                          f'<img id="fig-{index}" alt="{escape(alt)}" src="data:image/png;base64,{data}"></a>'
                          f'<figcaption>{index:02d} · {escape(alt)} '
                          f'<a href="#fig-{index}" data-save="{lang}-{png.name}">{label}</a></figcaption></figure>')
            for asset in (png, png.with_suffix(".svg")):
                archive.write(asset, f'{lang}/{index:02d}-{asset.name}')
            continue
        if block.startswith("# "):
            chunks.append(f'<h1>{escape(block[2:])}</h1>')
            continue
        text.append(block)
        if block.startswith("## "):
            chunks.append(f'<h2>{escape(block[3:])}</h2>')
        else:
            body = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', escape(block))
            body = re.sub(r'\[([^\]]+)\]\((https://[^\s)]+)\)', r'<a href="\2">\1</a>', body)
            chunks.append(f'<p>{body}</p>')
    assert figures == ['integration','ore','yield','steel','research','matrix']
    switch = 'Українською' if en else 'English'
    other = 'uk' if en else 'en'
    close = 'Close' if en else 'Закрити'
    top = 'Back to top' if en else 'До початку'
    body = '\n'.join(chunks)
    html = f"""<!doctype html><html lang="{lang}"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Razi Expansion - Resonance · {lang.upper()}</title><style>{STYLE}</style>
<header id="top">FACTORIO 2.1 / RESONANCE {version} <a href="{prefix}-{other}.html">{switch}</a></header>
<main>{body}<footer><a href="#top">{top} ↑</a></footer></main>
<dialog><button aria-label="{close}">×</button><img alt=""></dialog>
<script>{ZOOM}
document.querySelectorAll('[data-save]').forEach(a=>{{
  a.download=a.dataset.save;
  a.href=a.closest('figure').querySelector('img').src;
}});
</script></html>"""
    for file, content in [(f'{prefix}-{lang}.html',html),
                          (f'{prefix}-description-{lang}.txt','\n\n'.join(text)+'\n')]:
        (output / file).write_text(content,encoding='utf-8')
        archive.writestr(file,content)


if __name__ == "__main__":
    with ZipFile(output / f"{prefix}-gallery.zip", "w", compression=ZIP_DEFLATED) as archive:
        for language in ('en', 'uk'):
            build(language,archive)
            gallery = Path('gallery') / language
            (output / gallery).mkdir(parents=True, exist_ok=True)
            for name in ('01-resonance', '02-machines', '03-superconductors'):
                image = gallery / (name + '.png')
                shutil.copyfile(docs / 'diagrams' / image, output / image)
                archive.write(output / image, image.as_posix())
    print(output)
