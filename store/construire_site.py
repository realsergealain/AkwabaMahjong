# Met à jour store/site : images, APK, version, taille et empreinte. À lancer après exporter_apk.ps1 -Public.
#   python store/construire_site.py
import datetime, hashlib, os, re, shutil
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
JEU = os.path.dirname(ICI)
SITE, IMG = os.path.join(ICI, 'site'), os.path.join(ICI, 'site', 'img')
os.makedirs(IMG, exist_ok=True)

SYMBOLES = [
    ('Mangue', "Juteuse et sucrée, elle remplit les étals en saison."),
    ('Éléphant', "L'emblème de la Côte d'Ivoire."),
    ('Cacao', "Le pays en est le premier producteur au monde."),
    ('Ananas', "Doré, avec sa couronne verte."),
    ('Djembé', "Le tambour qui lance la fête."),
    ('Noix de cola', "On l'offre pour accueillir et honorer."),
    ('Hibiscus', "Sa cousine rouge donne le bissap."),
    ('Banane plantain', "Pour le foutou comme pour l'alloco."),
    ('Poisson', "Braisé, il fait la joie des maquis."),
    ('Bijou en or', "Inspiré des parures akan."),
    ('Noix de coco', "Le goût des plages du littoral."),
    ('Pagne', "Des fils tissés et des losanges de couleur."),
    ('Café', "Ses cerises rouges cachent les grains."),
    ('Palmier', "Il donne l'huile, les graines et l'ombre."),
    ('Alloco', "Banane plantain frite, avec un peu de piment."),
    ('Piment', "Rouge ou jaune, il réveille tous les plats."),
]


def webp(src, dst, size=None, q=84):
    im = Image.open(src)
    im = im.convert('RGBA' if im.mode in ('RGBA', 'LA', 'P') else 'RGB')
    if size:
        im = im.resize(size, Image.LANCZOS)
    im.save(os.path.join(IMG, dst), quality=q, method=6)


A = os.path.join(JEU, 'assets')
webp(f'{A}/bg_home.png', 'lagune.webp', q=78)
webp(f'{A}/logo.png', 'logo.webp')
webp(f'{A}/tile.png', 'tuile.webp')
webp(f'{A}/dev.png', 'createur.webp')
for i in range(16):
    webp(f'{A}/sym_{i:02d}.png', f'sym_{i:02d}.webp')
for i in range(1, 6):
    webp(f'{ICI}/images/capture_{i}.png', f'capture_{i}.webp', (540, 960))
Image.open(f'{ICI}/images/icone_512.png').resize((192, 192), Image.LANCZOS).save(f'{IMG}/icone.png', optimize=True)
Image.open(f'{ICI}/images/banniere_1024x500.png').convert('RGB').save(f'{IMG}/banniere.jpg', quality=86)

apk = os.path.join(JEU, 'build', 'AkwabaMahjong-public.apk')   # vraies publicités
shutil.copy2(apk, os.path.join(SITE, 'AkwabaMahjong.apk'))
data = open(apk, 'rb').read()
version = re.search(r'config/version="([^"]+)"', open(os.path.join(JEU, 'project.godot'), encoding='utf-8').read()).group(1)
MOIS = 'janvier février mars avril mai juin juillet août septembre octobre novembre décembre'.split()
d = datetime.date.fromtimestamp(os.path.getmtime(apk))
page = open(os.path.join(ICI, 'site_modele.html'), encoding='utf-8').read()
for cle, valeur in {
    'VERSION': version,
    'TAILLE': str(round(len(data) / 1048576)),
    'DATE': f"{'1er' if d.day == 1 else d.day} {MOIS[d.month - 1]} {d.year}",
    'SHA': hashlib.sha256(data).hexdigest(),
    'SYMBOLES': '\n'.join(f'      <li><span class="face"><img src="img/sym_{i:02d}.webp" width="240" height="288" loading="lazy" alt=""></span><span><strong>{n}</strong>{t}</span></li>' for i, (n, t) in enumerate(SYMBOLES)),
}.items():
    page = page.replace(f'@@{cle}@@', valeur)
assert '@@' not in page
open(os.path.join(SITE, 'index.html'), 'w', encoding='utf-8', newline='\n').write(page)
total = sum(os.path.getsize(os.path.join(IMG, f)) for f in os.listdir(IMG))
print(f'Site prêt : version {version}, images {total // 1024} Ko')
