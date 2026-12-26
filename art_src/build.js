// Génère toutes les images du jeu : node art_src/build.js [filtre]
const fs = require('fs'), path = require('path'), os = require('os'), { execFileSync } = require('child_process');
const { S, ORDER, lg, rg, range } = require('./symbols.js');
const CHROME = process.env.CHROME || 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const OUT = path.join(__dirname, '..', 'assets');
const TMP = fs.mkdtempSync(path.join(os.tmpdir(), 'akwaba-'));
fs.mkdirSync(OUT, { recursive: true });
const only = process.argv[2];

const BASE = `<filter id="b1" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="1.5"/></filter>
<filter id="b3" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="3.5"/></filter>
<filter id="b10" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="10"/></filter>
<filter id="b30" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="30"/></filter>`;
// Bois : bruit étiré, éclairé, multiplié sur la couleur
const wood = (id, bx, by, seed, a, b) => `<filter id="${id}" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB">
<feTurbulence type="fractalNoise" baseFrequency="${bx} ${by}" numOctaves="5" seed="${seed}" result="n"/>
<feColorMatrix in="n" type="matrix" values="1.9 0 0 0 -.45 1.9 0 0 0 -.45 1.9 0 0 0 -.45 0 0 0 0 1" result="g"/>
<feComponentTransfer in="g" result="c"><feFuncR type="table" tableValues="${a[0]} ${b[0]}"/><feFuncG type="table" tableValues="${a[1]} ${b[1]}"/><feFuncB type="table" tableValues="${a[2]} ${b[2]}"/></feComponentTransfer>
<feComposite in="c" in2="SourceAlpha" operator="in"/></filter>`;
const WOOD_D = (id, bx, by, seed = 3) => wood(id, bx, by, seed, [.17, .07, .03], [.5, .25, .1]);
const WOOD_L = (id, bx, by, seed = 5) => wood(id, bx, by, seed, [.45, .22, .08], [.85, .53, .25]);
const GOLD = lg('gold', [[0, '#FFF6C2'], [.25, '#F6C544'], [.5, '#B8740F'], [.72, '#FFDf7C'], [1, '#8A5206']]);

function svg(name, w, h, body, vb) {
  if (only && !name.includes(only)) return;
  const f = path.join(TMP, name + '.html');
  fs.writeFileSync(f, `<!doctype html><meta charset="utf-8"><style>*{margin:0}body{overflow:hidden;background:transparent}svg{display:block}</style><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="${vb || `0 0 ${w} ${h}`}">${BASE}${body}</svg>`);
  // Fenêtre plus haute que l'image : Chrome réserve une marge ; on recadre ensuite.
  const png = path.join(TMP, name + '.png');
  execFileSync(CHROME, ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', '--default-background-color=00000000',
    '--user-data-dir=' + path.join(TMP, 'profile'), `--window-size=${Math.max(w, 600)},${h + 200}`, `--screenshot=${png}`, 'file:///' + f.replace(/\\/g, '/')], { stdio: 'ignore' });
  execFileSync('python', ['-c', `import sys
from PIL import Image
im=Image.open(sys.argv[1]).convert('RGBA').crop((0,0,int(sys.argv[3]),int(sys.argv[4])))
if im.getextrema()[3][0]==255: im=im.convert('RGB')
im.save(sys.argv[2],optimize=True)`, png, path.join(OUT, name + '.png'), String(w), String(h)]);
  console.log(name);
}

// ---------- Tuile : face 256x320 + épaisseur vers le bas-droite (16,34) ----------
const TW = 256, TH = 320, DX = 16, DY = 34, R = 36;
const tile = () => {
  let ex = '';
  for (let i = DY; i >= 0; i--) {
    const t = i / DY, x = 2 + DX * t, y = 2 + i, green = t > .5;
    ex += `<rect x="${x}" y="${y}" width="${TW}" height="${TH}" rx="${R}" fill="url(#${green ? 'gr' : 'iv'})"/>`;
    if (Math.abs(t - .5) < .5 / DY + .001) ex += `<rect x="${x}" y="${y}" width="${TW}" height="${TH}" rx="${R}" fill="#0A4A28"/>`;
  }
  return lg('gr', [[0, '#0F7A41'], [.7, '#19A45A'], [.93, '#12804A'], [1, '#063D21']]) +
    lg('iv', [[0, '#CDBE98'], [.6, '#D9CBA6'], [.92, '#EADFC0'], [1, '#A8946A']]) +
    lg('face', [[0, '#FFFFFB'], [.45, '#FCF7E8'], [1, '#EFE4C8']], .7, 1) + lg('gl', [[0, '#ffffff'], [1, '#ffffff00']]) +
    `<filter id="gn"><feTurbulence type="fractalNoise" baseFrequency=".02 .16" numOctaves="3" seed="8"/><feColorMatrix values="0 0 0 0 .55 0 0 0 0 .42 0 0 0 0 .2 .5 0 0 0 -.2"/></filter>` +
    `<clipPath id="fc"><rect x="2" y="2" width="${TW}" height="${TH}" rx="${R}"/></clipPath>` + ex +
    `<rect x="2" y="2" width="${TW}" height="${TH}" rx="${R}" fill="url(#face)"/>` +
    `<g clip-path="url(#fc)"><rect width="280" height="340" filter="url(#gn)" opacity=".16"/>` +
    `<rect x="-3" y="-3" width="${TW + 2}" height="${TH + 2}" rx="${R}" fill="none" stroke="#A48A55" stroke-width="13" opacity=".5" filter="url(#b3)" transform="translate(3 3)"/>` +
    `<path d="M10 ${TH - 30} V40 Q10 10 40 10 H${TW - 30}" stroke="#fff" stroke-width="9" fill="none" stroke-linecap="round" filter="url(#b1)"/></g>` +
    `<rect x="19" y="19" width="${TW - 34}" height="${TH - 34}" rx="24" fill="none" stroke="#C9AE6E" stroke-width="2" opacity=".55"/>` +
    `<rect x="2.6" y="2.6" width="${TW - 1.2}" height="${TH - 1.2}" rx="${R}" fill="none" stroke="#fff" stroke-width="1.6" opacity=".9"/>`;
};
svg('tile', 280, 364, tile());
svg('tile_shadow', 380, 460, `<filter id="s" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="15"/></filter><rect x="50" y="50" width="272" height="354" rx="40" fill="#000" opacity=".75" filter="url(#s)"/>`);
svg('tile_glow', 380, 460, `<filter id="s" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="14"/></filter><rect x="50" y="50" width="256" height="320" rx="38" fill="none" stroke="#FFC21F" stroke-width="34" filter="url(#s)"/><rect x="50" y="50" width="256" height="320" rx="38" fill="none" stroke="#FFE88A" stroke-width="10"/>`);
svg('tile_mask', 280, 364, `<rect x="2" y="2" width="256" height="320" rx="36" fill="#fff"/><rect x="18" y="36" width="256" height="320" rx="36" fill="#fff"/><path d="M4 300 L18 330 M240 4 L262 40" stroke="#fff" stroke-width="20"/>`);

// Symboles : relief peint (ombre interne + liseré clair dessous)
const ENGR = `<filter id="eng" x="-15%" y="-15%" width="130%" height="130%" color-interpolation-filters="sRGB">
<feOffset in="SourceAlpha" dx="1.5" dy="3" result="o"/><feFlood flood-color="#fff"/><feComposite in2="o" operator="in" result="hi"/>
<feGaussianBlur in="SourceAlpha" stdDeviation="2.4" result="bl"/><feOffset in="bl" dx="2.5" dy="4" result="bo"/><feComposite in="SourceAlpha" in2="bo" operator="out" result="inn"/>
<feFlood flood-color="#2A1200" flood-opacity=".5"/><feComposite in2="inn" operator="in" result="ish"/>
<feGaussianBlur in="SourceAlpha" stdDeviation="3"/><feOffset dx="3" dy="5" result="ds"/><feFlood flood-color="#6B4A17" flood-opacity=".42"/><feComposite in2="ds" operator="in" result="dsh"/>
<feMerge><feMergeNode in="dsh"/><feMergeNode in="hi"/><feMergeNode in="SourceGraphic"/><feMergeNode in="ish"/></feMerge></filter>`;
ORDER.forEach((k, i) => svg('sym_' + String(i).padStart(2, '0'), 240, 288, `${ENGR}<g filter="url(#eng)"><g>${S[k]}</g></g>`, '-6 -8 212 254.4'));

// ---------- Fond de jeu ----------
const motif = `<g fill="none" stroke-width="5"><path d="M120 14 L226 120 L120 226 L14 120Z"/><path d="M120 58 L182 120 L120 182 L58 120Z"/><path d="M120 96 L144 120 L120 144 L96 120Z"/><path d="M0 0 L40 40 M240 0 L200 40 M0 240 L40 200 M240 240 L200 200"/></g>`;
svg('bg_game', 1440, 2400, rg('g', [[0, '#23946A'], [.45, '#0F6147'], [1, '#032A20']], 50, 42, 68) +
  `<pattern id="m" width="240" height="240" patternUnits="userSpaceOnUse"><g stroke="#00180F" opacity=".5" transform="translate(2 3)">${motif}</g><g stroke="#5AD6A2" opacity=".32">${motif}</g></pattern>` +
  `<filter id="felt" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".55" numOctaves="3" seed="2"/><feColorMatrix values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1.5 0 0 0 -.55"/></filter>` +
  `<rect width="1440" height="2400" fill="url(#g)"/><rect width="1440" height="2400" fill="url(#m)" opacity=".34"/><rect width="1440" height="2400" filter="url(#felt)" opacity=".38"/>`);

// ---------- Barres de bois ----------
const frieze = (y, h, n = 24) => range(n).map(i => { const w = 1600 / n, x = i * w, c = ['#F77F00', '#FFF4DA', '#0E9A5C'][i % 3]; return `<path d="M${x} ${y} L${x + w / 2} ${y + h} L${x + w} ${y}Z" fill="${c}"/><path d="M${x + w * .28} ${y} L${x + w / 2} ${y + h * .45} L${x + w * .72} ${y}Z" fill="#3A1B0A"/>`; }).join('');
const bar = (flip) => WOOD_D('w', .004, .06, flip ? 9 : 3) + GOLD + lg('sh', [[0, '#ffffff33'], [.2, '#ffffff00'], [.75, '#00000000'], [1, '#000000aa']]) +
  `<rect y="${flip ? 40 : 0}" width="1600" height="400" filter="url(#w)"/><rect y="${flip ? 40 : 0}" width="1600" height="400" fill="url(#sh)"/>`;
svg('bar_top', 1600, 480, bar(false) + `<rect y="400" width="1600" height="60" fill="#000" opacity=".55" filter="url(#b10)"/><rect y="352" width="1600" height="52" fill="#24100599"/>${frieze(356, 40)}<rect y="342" width="1600" height="12" fill="url(#gold)"/><rect y="398" width="1600" height="14" fill="url(#gold)"/>`);
svg('bar_bottom', 1600, 440, `<rect y="26" width="1600" height="40" fill="#000" opacity=".6" filter="url(#b10)"/>` + bar(true) + `<rect y="52" width="1600" height="48" fill="#24100599"/>${frieze(56, 40)}<rect y="40" width="1600" height="14" fill="url(#gold)"/><rect y="98" width="1600" height="12" fill="url(#gold)"/>`);

// ---------- Boutons ----------
const G = 'stroke="url(#ic)" fill="none" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"';
const ICONS = {
  shuffle: `<path ${G} d="M66 94 H88 C116 94 124 146 152 146 H172 M66 146 H88 C98 146 105 139 111 130 M129 110 C135 101 142 94 152 94 H172 M156 76 L174 94 L156 112 M156 128 L174 146 L156 164"/>`,
  hint: `<path d="M120 58 C90 58 72 80 72 104 C72 126 90 134 96 152 H144 C150 134 168 126 168 104 C168 80 150 58 120 58Z" fill="url(#ic)"/><path ${G} stroke-width="11" d="M100 166 H140 M107 182 H133"/><path d="M104 124 L112 100 L120 114 L128 100 L136 124" stroke="#7A3F08" stroke-width="6" fill="none" stroke-linejoin="round" stroke-linecap="round"/>`,
  undo: `<path ${G} d="M76 98 H138 C162 98 174 114 174 132 C174 152 160 166 138 166 H100 M100 70 L72 98 L100 126"/>`,
  gear: `<path fill="url(#ic)" fill-rule="evenodd" d="${range(8).map(i => { const p = (r, a) => { const t = (i * 45 + a) * Math.PI / 180; return `${(120 + r * Math.cos(t)).toFixed(1)} ${(120 + r * Math.sin(t)).toFixed(1)}`; }; return `${i ? 'L' : 'M'}${p(46, -20)} L${p(64, -12)} L${p(64, 12)} L${p(46, 20)}`; }).join(' ')}Z M120 100 a20 20 0 1 0 .1 0Z"/>`,
  home: `<path fill="url(#ic)" d="M120 62 L182 116 H166 V172 H134 V138 H106 V172 H74 V116 H58Z" stroke="url(#ic)" stroke-width="7" stroke-linejoin="round"/>`,
  close: `<path ${G} stroke-width="19" d="M86 86 L154 154 M154 86 L86 154"/>`,
};
Object.entries(ICONS).forEach(([k, ic]) => svg('btn_' + k, 240, 250, WOOD_D('w', .02, .09, 4) + GOLD + lg('ic', [[0, '#FFF8CF'], [.5, '#FFD04F'], [1, '#EE9A17']]) + rg('dk', [[0, '#ffffff22'], [.6, '#00000000'], [1, '#000000bb']], 40, 30, 72) +
  `<ellipse cx="120" cy="136" rx="100" ry="100" fill="#000" opacity=".6" filter="url(#b3)"/><circle cx="120" cy="120" r="106" fill="url(#gold)" stroke="#5A3203" stroke-width="2"/><circle cx="120" cy="120" r="93" fill="#1d0b03"/><circle cx="120" cy="120" r="90" filter="url(#w)"/><circle cx="120" cy="120" r="90" fill="url(#dk)"/>` +
  `<g opacity=".6" transform="translate(2 6)" filter="url(#b1)" style="filter:url(#b1) brightness(0)">${ic}</g>${ic}<path d="M48 88 A80 80 0 0 1 192 88 A110 74 0 0 0 48 88Z" fill="#fff" opacity=".16"/>`));
const pill = (name, a, b, c, edge) => svg(name, 760, 220, GOLD + lg('p', [[0, a], [.5, b], [1, c]]) + lg('g', [[0, '#ffffffcc'], [1, '#ffffff10']]) +
  `<rect x="26" y="34" width="708" height="168" rx="84" fill="#000" opacity=".6" filter="url(#b10)"/><rect x="20" y="14" width="720" height="180" rx="90" fill="${edge}"/><rect x="20" y="8" width="720" height="172" rx="86" fill="url(#gold)"/><rect x="34" y="21" width="692" height="146" rx="73" fill="url(#p)"/><rect x="58" y="27" width="644" height="56" rx="28" fill="url(#g)" opacity=".6"/>`);
pill('pill_orange', '#FFB13D', '#F77F00', '#C94F00', '#6E2B00');
pill('pill_green', '#3ED487', '#0E9A5C', '#06603A', '#02351F');
svg('plaque', 330, 120, GOLD + rg('d', [[0, '#134B38'], [1, '#04231A']], 50, 30, 80) + `<rect x="8" y="12" width="314" height="100" rx="30" fill="#000" opacity=".5" filter="url(#b3)"/><rect x="6" y="6" width="318" height="102" rx="30" fill="url(#gold)"/><rect x="12" y="12" width="306" height="90" rx="25" fill="url(#d)"/><rect x="14" y="14" width="302" height="16" rx="8" fill="#000" opacity=".4" filter="url(#b1)"/>`);
svg('panel', 940, 1160, WOOD_D('w', .006, .05, 12) + GOLD + rg('pp', [[0, '#FFFBEF'], [.7, '#F8ECD0'], [1, '#E2C997']], 50, 40, 75) +
  `<filter id="gn" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".03" numOctaves="4"/><feColorMatrix values="0 0 0 0 .5 0 0 0 0 .3 0 0 0 0 .1 .6 0 0 0 -.25"/><feComposite in2="SourceAlpha" operator="in"/></filter>` +
  `<rect x="34" y="44" width="872" height="1086" rx="70" fill="#000" opacity=".75" filter="url(#b10)"/><rect x="24" y="20" width="892" height="1100" rx="72" fill="url(#gold)"/><rect x="36" y="32" width="868" height="1076" rx="62" filter="url(#w)"/><rect x="76" y="72" width="788" height="996" rx="40" fill="url(#gold)"/><rect x="84" y="80" width="772" height="980" rx="34" fill="url(#pp)"/><rect x="84" y="80" width="772" height="980" rx="34" filter="url(#gn)" opacity=".35"/>` +
  [[100, 96, 0], [840, 96, 90], [840, 1044, 180], [100, 1044, 270]].map(([x, y, r]) => `<g transform="translate(${x} ${y}) rotate(${r})"><path d="M0 96 V0 H96 Z" fill="#F77F00"/><path d="M0 66 V0 H66 Z" fill="#FFF4DA"/><path d="M0 40 V0 H40 Z" fill="#0E9A5C"/></g>`).join(''));
const starP = range(10).map(i => { const r = i % 2 ? 46 : 100, a = -Math.PI / 2 + i * Math.PI / 5; return `${120 + r * Math.cos(a)},${126 + r * Math.sin(a)}`; }).join(' ');
svg('star_on', 240, 240, GOLD + rg('s', [[0, '#FFFBD0'], [.5, '#FFC828'], [1, '#E07A00']]) + `<polygon points="${starP}" fill="#000" stroke="#000" stroke-width="22" stroke-linejoin="round" opacity=".4" filter="url(#b3)" transform="translate(0 6)"/><polygon points="${starP}" fill="url(#s)" stroke="#A85B00" stroke-width="20" stroke-linejoin="round"/><polygon points="${starP}" fill="url(#s)" stroke="url(#s)" stroke-width="10" stroke-linejoin="round"/>`);
const badge = (n, a, c, inner) => svg(n, 120, 120, GOLD + rg('r', [[0, a], [1, c]]) + `<circle cx="60" cy="64" r="50" fill="#000" opacity=".5" filter="url(#b3)"/><circle cx="60" cy="58" r="52" fill="url(#gold)"/><circle cx="60" cy="58" r="43" fill="url(#r)"/>${inner}`);
badge('badge', '#FF9A3D', '#C22A10', '');
badge('badge_ad', '#3ED487', '#06703F', '<path d="M47 36 L84 58 L47 80Z" fill="#fff" stroke="#fff" stroke-width="7" stroke-linejoin="round"/>');
svg('star_off', 240, 240, `<polygon points="${starP}" fill="#BFA77A" stroke="#9A8054" stroke-width="20" stroke-linejoin="round" opacity=".7"/>`);
svg('halo', 512, 512, `<radialGradient id="h"><stop offset="0" stop-color="#FFF4B8"/><stop offset=".35" stop-color="#FFD257" stop-opacity=".55"/><stop offset="1" stop-color="#FFC21F" stop-opacity="0"/></radialGradient><circle cx="256" cy="256" r="256" fill="url(#h)"/>`);
svg('spark', 64, 64, `<radialGradient id="h"><stop offset="0" stop-color="#fff"/><stop offset=".3" stop-color="#fff" stop-opacity=".8"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient><path d="M32 0 C34 24 40 30 64 32 C40 34 34 40 32 64 C30 40 24 34 0 32 C24 30 30 24 32 0Z" fill="#fff"/><circle cx="32" cy="32" r="20" fill="url(#h)"/>`);

// ---------- Logo ----------
const T = (t, y, size, extra) => `<text x="520" y="${y}" text-anchor="middle" font-family="Cooper Black" font-size="${size}" ${extra}>${t}</text>`;
const logo = lg('lt', [[0, '#FFFCE0'], [.35, '#FFD754'], [.62, '#F59A12'], [1, '#C85A00']]) + lg('leaf', [[0, '#9BEB6A'], [.5, '#2E9E3F'], [1, '#0B5226']], 1, 1) +
  lg('rb', [[0, '#19B06C'], [1, '#07633B']]) + lg('mt', [[0, '#FFFFFF'], [1, '#FFE6B0']]) +
  `<g filter="url(#b10)" opacity=".75" transform="translate(0 16)">${T('Akwaba', 226, 204, 'fill="#1B0800" stroke="#1B0800" stroke-width="40" stroke-linejoin="round"')}</g>` +
  range(12).reverse().map(i => T('Akwaba', 216 + i * 1.6, 204, `fill="${i > 1 ? '#5A2004' : '#7E3208'}" stroke="${i > 1 ? '#5A2004' : '#7E3208'}" stroke-width="32" stroke-linejoin="round"`)).join('') +
  T('Akwaba', 216, 204, 'fill="#FFF3CC" stroke="#FFF3CC" stroke-width="13" stroke-linejoin="round"') + T('Akwaba', 216, 204, 'fill="url(#lt)"') +
  `<path d="M150 292 L96 352 L150 412 H890 L944 352 L890 292Z" fill="#000" opacity=".5" filter="url(#b10)" transform="translate(0 10)"/><path d="M150 288 L100 346 L150 404 H890 L940 346 L890 288Z" fill="#FFD257"/><path d="M155 297 L113 346 L155 395 H885 L927 346 L885 297Z" fill="url(#rb)"/>` +
  `<text x="530" y="377" text-anchor="middle" font-family="Cooper Black" font-size="86" letter-spacing="20" fill="#03331E" opacity=".7" transform="translate(0 5)">MAHJONG</text><text x="530" y="377" text-anchor="middle" font-family="Cooper Black" font-size="86" letter-spacing="20" fill="url(#mt)">MAHJONG</text>`;
svg('logo', 1040, 440, logo);

// ---------- Accueil : lagune Ébrié au coucher du soleil ----------
const W = 1440, H = 2400, HZ = 1310;
const palm = (x, y, s, flip = 1, c = '#1B0B12') => `<g transform="translate(${x} ${y}) scale(${s * flip} ${s})" fill="${c}"><path d="M-14 0 C10 -240 -10 -460 60 -700 L82 -694 C28 -460 52 -230 34 0Z"/>` +
  [[-175, 1], [-150, 1.12], [-120, 1], [-92, .85], [-60, 1], [-30, 1.12], [-5, 1.05], [22, .9], [-200, .9]].map(([r, k]) => {
    let d = 'M0 0 C70 -50 190 -60 300 40';
    let lf = range(30).map(i => { const t = (i + 1) / 31, u = 1 - t, px = 3 * u * u * t * 70 + 3 * u * t * t * 190 + t * t * t * 300, py = -3 * u * u * t * 50 - 3 * u * t * t * 60 + t * t * t * 40, L = 92 * Math.sin(Math.PI * (t * .8 + .15)); return `<path d="M${px} ${py} q${L * .24} ${L * .5} ${L * .3} ${L} q${-L * .3} ${-L * .45} ${-L * .4} ${-L * .97}Z"/>`; }).join('');
    return `<g transform="translate(70 -696) rotate(${r + 0}) scale(${k} ${Math.abs(r) > 90 ? -k : k})"><path d="${d}" stroke="${c}" stroke-width="9" fill="none"/>${lf}</g>`; }).join('') + `</g>`;
const blds = [[60, 130, 210], [170, 90, 300], [250, 120, 250], [360, 80, 380], [430, 130, 290], [545, 70, 430], [600, 110, 330], [690, 100, 260]];
const city = `<g>` + blds.map(([x, w, h], i) => `<rect x="${x}" y="${HZ - h}" width="${w}" height="${h}" fill="url(#ct)"/>` + range(Math.floor(h / 30)).flatMap(r => range(Math.floor(w / 22)).map(c => ((r * 7 + c * 5 + i * 3) % 4) ? '' : `<rect x="${x + 8 + c * 22}" y="${HZ - h + 14 + r * 30}" width="9" height="13" fill="#FFD98A" opacity=".85"/>`)).join('')).join('') +
  `<path d="M790 ${HZ} L880 ${HZ - 300} L970 ${HZ}Z" fill="url(#ct)"/>` + range(8).map(i => `<path d="M${880 - 11 * (i + 1)} ${HZ - 264 + i * 34} H${880 + 11 * (i + 1)}" stroke="#FFD98A" stroke-width="3" opacity=".5"/>`).join('') +
  // pont à haubans
  `<path d="M880 ${HZ - 66} H1440" stroke="#4A1D35" stroke-width="16"/><path d="M1180 ${HZ + 6} L1206 ${HZ - 420} L1232 ${HZ + 6}" stroke="#4A1D35" stroke-width="15" fill="none"/>` + range(9).map(i => `<path d="M1206 ${HZ - 400 + i * 22} L${1206 - 290 + i * 30} ${HZ - 68} M1206 ${HZ - 400 + i * 22} L${1206 + 290 - i * 30} ${HZ - 68}" stroke="#5B2740" stroke-width="3"/>`).join('') + `</g>`;
const home = lg('sky', [[0, '#26164F'], [.22, '#6B2466'], [.42, '#D1455A'], [.6, '#FF8A3C'], [.78, '#FFC95C'], [1, '#FFE9A0']]) + lg('ct', [[0, '#6B2A48'], [1, '#A84A4A']]) +
  lg('lag', [[0, '#FFC766'], [.18, '#E9764A'], [.5, '#7E2D5C'], [1, '#22123F']]) + rg('sun', [[0, '#FFFFFF'], [.5, '#FFF6C9'], [1, '#FFD86B']], 50, 50, 50) + GOLD + WOOD_L('wl', .0025, .075, 7) + lg('ws', [[0, '#ffffff40'], [.1, '#00000000'], [1, '#000000d0']]) +
  `<filter id="cl" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".0016 .0075" numOctaves="5" seed="21"/><feColorMatrix values="0 0 0 0 1 0 0 0 0 .72 0 0 0 0 .55 2.6 0 0 0 -1.25"/></filter>` +
  `<filter id="wv" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".004 .06" numOctaves="4" seed="4"/><feColorMatrix values="0 0 0 0 1 0 0 0 0 .85 0 0 0 0 .55 3.4 0 0 0 -1.75"/></filter>` +
  `<filter id="b80" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="80"/></filter>` +
  `<rect width="${W}" height="${HZ}" fill="url(#sky)"/><rect width="${W}" height="${HZ}" filter="url(#cl)" opacity=".6"/>` +
  `<circle cx="720" cy="${HZ - 170}" r="420" fill="#FFE28A" opacity=".75" filter="url(#b80)"/><circle cx="720" cy="${HZ - 190}" r="190" fill="url(#sun)"/>` + `<g opacity=".93">${city}</g>` +
  `<rect y="${HZ - 90}" width="${W}" height="110" fill="#FFB45E" opacity=".55" filter="url(#b30)"/>` +
  `<rect y="${HZ}" width="${W}" height="800" fill="url(#lag)"/><g opacity=".28" transform="translate(0 ${2 * HZ}) scale(1 -1)" filter="url(#b3)">${city}</g><rect y="${HZ}" width="${W}" height="800" filter="url(#wv)" opacity=".5"/>` +
  range(26).map(i => `<ellipse cx="${720 + Math.sin(i * 2.4) * 22}" cy="${HZ + 14 + i * 20}" rx="${190 - i * 3 + Math.sin(i * 5) * 40}" ry="${3 + i * .22}" fill="#FFF3B8" opacity="${.8 - i * .026}" filter="url(#b1)"/>`).join('') +
  // pirogue
  `<g transform="translate(420 ${HZ + 190})" fill="#1B0B12"><path d="M-210 -26 C-140 24 120 28 220 -36 C170 44 -130 58 -210 -26Z"/><path d="M70 6 C66 -40 74 -84 92 -92 C112 -84 116 -30 112 4Z"/><circle cx="96" cy="-110" r="19"/><path d="M76 -113 C76 -142 116 -142 116 -113Z"/><path d="M44 -150 L150 70" stroke="#1B0B12" stroke-width="7"/><path d="M-90 10 q8 -54 34 -54 q26 0 30 54z"/></g><ellipse cx="430" cy="${HZ + 236}" rx="220" ry="14" fill="#120617" opacity=".45" filter="url(#b3)"/>` +
  palm(-30, 1960, 1.35) + palm(1480, 1980, 1.5, -1) +
  // table
  `<rect y="1880" width="${W}" height="90" fill="#000" opacity=".6" filter="url(#b30)"/><rect y="1930" width="${W}" height="470" filter="url(#wl)"/><rect y="1930" width="${W}" height="470" fill="url(#ws)"/><rect y="1922" width="${W}" height="14" fill="url(#gold)"/>` +
  `<rect width="${W}" height="520" fill="#150A33" opacity=".35" filter="url(#b80)" y="-260"/>`;
svg('bg_home', W, H, home);

// ---------- Icône de l'app ----------
const T1 = (x, y, r, k, s) => `<g transform="translate(${x} ${y}) rotate(${r}) scale(${s})"><image href="file:///${path.join(OUT, 'tile_shadow.png').replace(/\\/g, '/')}" x="-172" y="-170"/><image href="file:///${path.join(OUT, 'tile.png').replace(/\\/g, '/')}" x="-130" y="-162"/><image href="file:///${path.join(OUT, `sym_${k}.png`).replace(/\\/g, '/')}" x="-105" y="-126" width="210" height="252"/></g>`;
svg('icon', 1024, 1024, rg('g', [[0, '#FFC23D'], [.55, '#F77F00'], [1, '#A83E00']], 50, 40, 75) + `<pattern id="m" width="240" height="240" patternUnits="userSpaceOnUse"><g stroke="#FFE9A0" opacity=".5">${motif}</g></pattern><rect width="1024" height="1024" fill="url(#g)"/><rect width="1024" height="1024" fill="url(#m)" opacity=".5"/>` + T1(330, 470, -13, '00', 1.75) + T1(670, 560, 9, '01', 1.95));
svg('android_bg', 432, 432, rg('g', [[0, '#FFC23D'], [.55, '#F77F00'], [1, '#A83E00']], 50, 40, 75) + `<pattern id="m" width="120" height="120" patternUnits="userSpaceOnUse"><g stroke="#FFE9A0" opacity=".5" transform="scale(.5)">${motif}</g></pattern><rect width="432" height="432" fill="url(#g)"/><rect width="432" height="432" fill="url(#m)" opacity=".5"/>`);
svg('android_fg', 432, 432, `<g transform="translate(76 72) scale(.272)">` + T1(330, 470, -13, '00', 1.75) + T1(670, 560, 9, '01', 1.95) + `</g>`);
svg('dev', 400, 400, GOLD + `<clipPath id="c"><circle cx="200" cy="196" r="172"/></clipPath><circle cx="200" cy="208" r="186" fill="#000" opacity=".5" filter="url(#b10)"/><circle cx="200" cy="196" r="188" fill="url(#gold)"/><image href="file:///${path.join(__dirname, 'dev_photo.webp').replace(/\\/g, '/')}" x="-34" y="-1" width="470" height="470" clip-path="url(#c)"/><circle cx="200" cy="196" r="173" fill="none" stroke="#5A3203" stroke-width="3"/>`);
svg('banniere', 1024, 500, `<g transform="translate(-208 -560)"><image href="file:///${path.join(OUT, 'bg_home.png').replace(/\\/g, '/')}" width="1440" height="2400"/></g><rect width="1024" height="500" fill="#1a0a20" opacity=".12"/><image href="file:///${path.join(OUT, 'logo.png').replace(/\\/g, '/')}" x="40" y="118" width="590" height="250"/>` + T1(702, 262, -10, '00', .55) + T1(938, 262, 10, '02', .55) + T1(820, 250, 0, '01', .68));
const LG = `<image href="file:///${path.join(OUT, 'logo.png').replace(/\\/g, '/')}" x="60" y="620" width="960"/>`;
svg('splash', 1080, 1920, `<radialGradient id="g" cx="50%" cy="44%" r="55%"><stop offset="0" stop-color="#1B7A58"/><stop offset="1" stop-color="#06291F"/></radialGradient><rect width="1080" height="1920" fill="#06291F"/><rect width="1080" height="1920" fill="url(#g)"/>${LG}<text x="540" y="1800" text-anchor="middle" font-family="Georgia" font-size="38" fill="#F3D9A0">Créé par @realsergealain</text>`);
fs.rmSync(TMP, { recursive: true, force: true, maxRetries: 5, retryDelay: 300 });
