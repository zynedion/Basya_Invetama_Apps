"""Render the limited Markdown syntax used in the adjacent privacy draft."""
from pathlib import Path
import html
import re

base = Path(__file__).resolve().parent
source = (base / 'kebijakan-privasi.md').read_text(encoding='utf-8')


def inline(text):
    text = html.escape(text)
    text = re.sub(r'\[([^\]]+)\]\(((?:https://|mailto:|#)[^\s)]+)\)',
                  r'<a href="\2">\1</a>', text)
    return re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', text)


blocks = []
listing = None
for line in source.splitlines():
    line = line.strip()
    match = re.match(r'^(?:- |\d+\. )(.+)$', line)
    kind = ('ul' if line.startswith('- ') else 'ol') if match else None
    if listing and listing != kind:
        blocks.append(f'</{listing}>')
        listing = None
    if not line:
        continue
    if match:
        if not listing:
            blocks.append(f'<{kind}>')
            listing = kind
        blocks.append(f'<li>{inline(match[1])}</li>')
    elif heading := re.match(r'^(#{1,3}) (.+)$', line):
        level = len(heading[1])
        title = heading[2]
        anchor = re.search(r' \{#([a-z][a-z0-9-]*)\}$', title)
        attrs = f' id="{anchor[1]}" tabindex="-1"' if anchor else ''
        if anchor:
            title = title[:anchor.start()]
        blocks.append(f'<h{level}{attrs}>{inline(title)}</h{level}>')
    else:
        draft_class = ' class="review"' if 'KONFIRMASI' in line or 'DRAF UNTUK' in line or 'NASKAH UNTUK' in line else ''
        blocks.append(f'<p{draft_class}>{inline(line)}</p>')
if listing:
    blocks.append(f'</{listing}>')

page = '''<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Kebijakan Privasi Basya Investama</title>
<style>
* { box-sizing: border-box; }
body { margin: 0; color: #202b28; background: #f5f7f5;
  font: 1rem/1.75 system-ui, sans-serif; }
main { max-width: 850px; margin: 0 auto; padding: 48px 32px 72px; background: #fff; }
h1 { font-size: clamp(1.7rem, 5vw, 2.4rem); line-height: 1.2; }
h2 { margin-top: 2.5rem; font-size: 1.35rem; line-height: 1.4; }
h3 { margin-top: 1.6rem; font-size: 1.08rem; }
:target { scroll-margin-top: 24px; background: #e8f5ef; outline: 2px solid #005a47; padding: 12px; }
p, li { overflow-wrap: anywhere; }
li { margin-bottom: .6rem; }
a { color: #005a47; text-underline-offset: .2em; }
a:focus-visible { outline: 3px solid #005a47; outline-offset: 4px; }
.review { background: #fff4d6; color: #573d00; padding: 16px; border-left: 4px solid #a16a00; }
@media (max-width: 480px) { main { padding: 24px 20px 48px; } }
@media print { body { background: white; } main { padding: 0; } h2, h3 { break-after: avoid; } }
</style>
</head>
<body><main>
''' + '\n'.join(blocks) + '\n</main></body></html>\n'
(base / 'kebijakan-privasi.html').write_text(page, encoding='utf-8')
print('Rendered kebijakan-privasi.html')
